#!/usr/bin/env python3
"""Rollback recovery tool for Energy Factory onboarding-redesign saves.

Strips optional post-redesign keys (`onboarding`, `claimed_rewards`) from
schema-1 `world-*.json` envelopes (including files already moved into
`quarantine/` by an older `origin/main` build as `world-<seq>.json.q-*`),
re-signs each envelope's SHA-256 checksum, mirrors `world.claimed_rewards`
strictly into `navigation-progress.txt`, archives processed quarantine files
into the timestamped backup directory for idempotency, and performs a safe
two-phase atomic swap so write failures never damage existing save files.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import sys
import time
from pathlib import Path

STRIP_KEYS = ("onboarding", "claimed_rewards")
EXPECTED_WORLD_KEYS = sorted([
    "achievements", "bankrupt", "catalog_sha256", "catchup", "coins_uC", "content",
    "devices", "fields", "first_aid_used", "format", "last_report", "layout_txn_log",
    "next_device_id", "next_job", "researched", "round_index", "rp_uRP", "rules",
    "schema", "seq", "t", "tutorial", "wall_consumed_ms",
])
VALID_NAV_PAGES = ("region", "build", "research", "devices", "operations")
QUAR_WORLD_RE = re.compile(r"^world-\d+\.json(\.q-\d+-\d+)?$")


def parse_envelope(path: Path) -> tuple[dict | None, str]:
    # Never swallow OSError (EIO / EACCES / PermissionError): propagate immediately to abort with 0 mutations.
    raw = path.read_bytes()
    if len(raw) > 1048576:
        return None, "exceeds 1 MiB limit"
    try:
        env = json.loads(raw.decode("utf-8"))
    except Exception as exc:
        return None, f"invalid envelope json: {exc}"
    if not isinstance(env, dict) or set(env.keys()) != {"payload", "sha256"}:
        return None, "envelope shape mismatch"
    payload_txt = env.get("payload")
    sha = env.get("sha256")
    if not isinstance(payload_txt, str) or not isinstance(sha, str):
        return None, "envelope field types invalid"
    actual_sha = hashlib.sha256(payload_txt.encode("utf-8")).hexdigest()
    if actual_sha != sha:
        return None, "envelope sha256 mismatch"
    try:
        payload = json.loads(payload_txt)
    except Exception as exc:
        return None, f"invalid payload json: {exc}"
    if not isinstance(payload, dict):
        return None, "payload is not an object"
    if payload.get("schema") != 1:
        return None, f"unsupported schema: {payload.get('schema')}"
    seq = payload.get("seq")
    if not isinstance(seq, int) or seq < 1:
        return None, f"invalid seq: {seq}"
    return payload, ""


def encode_envelope(payload: dict) -> bytes:
    payload_txt = json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    sha = hashlib.sha256(payload_txt.encode("utf-8")).hexdigest()
    env_txt = json.dumps({"payload": payload_txt, "sha256": sha}, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    return env_txt.encode("utf-8")


def build_navigation_progress_text(save_dir: Path, latest_payload: dict) -> str:
    """Build main-compatible navigation-progress.txt strictly from authoritative world fields.

    Never inherits ahead-of-world `claimed:` entries from an older navigation-progress.txt.
    """
    nav_path = save_dir / "navigation-progress.txt"
    pages = {"region", "build"}
    flags: set[str] = set()
    if nav_path.is_file() and not nav_path.is_symlink():
        for line in nav_path.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip()
            if s in VALID_NAV_PAGES:
                pages.add(s)
            elif s in ("devices_visited", "offline_settled"):
                flags.add(s)
    ob = latest_payload.get("onboarding")
    if isinstance(ob, dict):
        if ob.get("skipped") or ob.get("done") or ob.get("legacy"):
            flags.add("guide_skipped")
    claimed: set[str] = set()
    for tid in latest_payload.get("claimed_rewards", []) or []:
        if isinstance(tid, str) and tid:
            claimed.add(tid)
    lines = [p for p in VALID_NAV_PAGES if p in pages]
    for fl in ("guide_skipped", "devices_visited", "offline_settled"):
        if fl in flags:
            lines.append(fl)
    for tid in sorted(claimed):
        lines.append(f"claimed:{tid}")
    return "\n".join(lines)


def _check_writable_target(path: Path) -> None:
    if path.is_symlink():
        raise RuntimeError(f"Refusing to write through symlink: {path}")
    if path.exists() and not path.is_file():
        raise RuntimeError(f"Target path is not a regular file (blocked by directory/special entry): {path}")


def rollback_save_dir(save_dir: Path, *, keep: int = 3, backup: bool = True, dry_run: bool = False, force: bool = False) -> dict:
    if not save_dir.is_dir():
        raise FileNotFoundError(f"Save directory does not exist: {save_dir}")
    lock_dir = save_dir / "writer.lock"
    if lock_dir.exists() and not force:
        raise RuntimeError(f"Active writer lock detected at {lock_dir}; close the game first or pass --force.")

    candidates: dict[int, tuple[Path, dict]] = {}
    quarantine_new_files: list[Path] = []
    scan_paths: list[tuple[Path, bool]] = []
    for p in sorted(save_dir.iterdir()):
        if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
            scan_paths.append((p, False))
    quar_dir = save_dir / "quarantine"
    if quar_dir.is_dir() and not quar_dir.is_symlink():
        for p in sorted(quar_dir.iterdir()):
            if p.is_file() and not p.is_symlink() and QUAR_WORLD_RE.match(p.name):
                scan_paths.append((p, True))

    for p, from_quar in scan_paths:
        payload, _ = parse_envelope(p)
        if payload is None:
            continue
        seq = int(payload["seq"])
        base_keys = sorted(k for k in payload.keys() if k not in STRIP_KEYS)
        if base_keys != EXPECTED_WORLD_KEYS:
            continue
        is_new_fmt = any(k in payload for k in STRIP_KEYS)
        if from_quar and is_new_fmt:
            quarantine_new_files.append(p)
        if seq not in candidates or (is_new_fmt and not any(k in candidates[seq][1] for k in STRIP_KEYS)):
            candidates[seq] = (p, payload)

    if not candidates:
        raise RuntimeError(f"No recoverable schema-1 world-*.json found in {save_dir} (including quarantine/).")

    new_fmt_seqs = [
        seq for seq, (_, pl) in candidates.items()
        if any(k in pl for k in STRIP_KEYS)
    ]

    # Idempotency guard: if neither top-level nor quarantine/ holds any new-format world,
    # the directory is already origin/main-compatible -> 0 modifications, preserve latest progress.
    if not new_fmt_seqs:
        latest_existing = max(candidates.keys())
        pl = candidates[latest_existing][1]
        return {
            "status": "noop",
            "message": "无需重复回退：目录与隔离区中均无新版格式存档，已保留当前进度。",
            "modified": False,
            "save_dir": str(save_dir),
            "backup_dir": None,
            "restored_seqs": sorted(candidates.keys())[-keep:],
            "latest_seq": latest_existing,
            "restored_files": [],
            "coins_uC": pl.get("coins_uC"),
            "rp_uRP": pl.get("rp_uRP"),
            "device_count": len(pl.get("devices", {}).get("rows", [])),
            "researched": pl.get("researched", []),
            "dry_run": dry_run,
        }

    top_seqs = sorted(new_fmt_seqs, reverse=True)[:keep]
    latest_seq = top_seqs[0]
    latest_orig = candidates[latest_seq][1]

    # Pre-encode and verify all payloads in memory before touching disk.
    encoded_worlds: dict[int, bytes] = {}
    for seq in sorted(top_seqs):
        _, payload = candidates[seq]
        cleaned = {k: v for k, v in payload.items() if k not in STRIP_KEYS}
        if sorted(cleaned.keys()) != EXPECTED_WORLD_KEYS:
            raise RuntimeError(f"Cleaned payload key mismatch for seq={seq}")
        encoded_worlds[seq] = encode_envelope(cleaned)
    nav_text = build_navigation_progress_text(save_dir, latest_orig)

    if dry_run:
        return {
            "status": "dry_run",
            "modified": False,
            "save_dir": str(save_dir),
            "backup_dir": None,
            "restored_seqs": sorted(top_seqs),
            "latest_seq": latest_seq,
            "restored_files": [f"world-{seq}.json" for seq in sorted(top_seqs)],
            "coins_uC": latest_orig.get("coins_uC"),
            "rp_uRP": latest_orig.get("rp_uRP"),
            "device_count": len(latest_orig.get("devices", {}).get("rows", [])),
            "researched": latest_orig.get("researched", []),
            "dry_run": True,
        }

    # Pre-flight path conflict check BEFORE deleting or modifying ANY existing save file.
    for seq in sorted(top_seqs):
        _check_writable_target(save_dir / f"world-{seq}.json")
        _check_writable_target(save_dir / f"world-{seq}.json.pending")
    _check_writable_target(save_dir / "navigation-progress.txt")
    _check_writable_target(save_dir / "navigation-progress.txt.pending")

    # Full pre-mutation snapshot for backup AND full-transaction rollback on any Phase-2 failure.
    ts = time.strftime("%Y%m%d-%H%M%S")
    backup_dir: Path | None = None
    temp_snapshot_dir: Path | None = None
    if backup:
        backup_dir = save_dir.parent / f"{save_dir.name}-rollback-backup-{ts}"
        idx = 1
        while backup_dir.exists():
            backup_dir = save_dir.parent / f"{save_dir.name}-rollback-backup-{ts}-{idx}"
            idx += 1
        shutil.copytree(save_dir, backup_dir, symlinks=True)
        snapshot_dir = backup_dir
    else:
        temp_snapshot_dir = save_dir.parent / f".{save_dir.name}-rollback-tx-{ts}-{os.getpid()}"
        idx = 1
        while temp_snapshot_dir.exists():
            temp_snapshot_dir = save_dir.parent / f".{save_dir.name}-rollback-tx-{ts}-{os.getpid()}-{idx}"
            idx += 1
        shutil.copytree(save_dir, temp_snapshot_dir, symlinks=True)
        snapshot_dir = temp_snapshot_dir

    def _restore_save_dir_from_snapshot() -> None:
        """Restore save_dir byte-for-byte to pre-transaction snapshot without calling os.replace."""
        # Remove any files/dirs created or modified during the aborted transaction.
        for child in list(save_dir.iterdir()):
            if child.is_symlink() or child.is_file():
                child.unlink()
            elif child.is_dir():
                shutil.rmtree(child)
        # Copy original entries back from snapshot_dir (skip quarantine-moved if created inside backup_dir).
        for src_child in snapshot_dir.iterdir():
            if src_child.name == "quarantine-moved":
                continue
            dst_child = save_dir / src_child.name
            if src_child.is_symlink():
                os.symlink(os.readlink(src_child), dst_child)
            elif src_child.is_dir():
                shutil.copytree(src_child, dst_child, symlinks=True)
            else:
                shutil.copy2(src_child, dst_child)

    staged_pending: list[tuple[Path, Path]] = []
    moved_quarantine: list[str] = []
    try:
        # Phase 1: stage ALL pending files without deleting any existing world-*.json.
        for seq in sorted(top_seqs):
            out_path = save_dir / f"world-{seq}.json"
            pending = save_dir / f"world-{seq}.json.pending"
            pending.write_bytes(encoded_worlds[seq])
            staged_pending.append((pending, out_path))
        nav_path = save_dir / "navigation-progress.txt"
        nav_pending = save_dir / "navigation-progress.txt.pending"
        nav_pending.write_text(nav_text, encoding="utf-8")
        staged_pending.append((nav_pending, nav_path))

        # Phase 2: atomically replace ALL targets, remove obsolete worlds, and archive quarantine.
        restored_names: set[str] = {f"world-{seq}.json" for seq in top_seqs}
        for pend, out_path in staged_pending:
            os.replace(pend, out_path)

        for p in list(save_dir.iterdir()):
            if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
                if p.name not in restored_names:
                    p.unlink()

        # Move processed new-format quarantine files out of quarantine/ so reruns are idempotent.
        if quarantine_new_files:
            quar_archive = (backup_dir / "quarantine-moved") if backup_dir is not None else None
            if quar_archive is not None:
                quar_archive.mkdir(parents=True, exist_ok=True)
            for qp in quarantine_new_files:
                if qp.is_file() and not qp.is_symlink():
                    if quar_archive is not None:
                        shutil.move(str(qp), str(quar_archive / qp.name))
                    else:
                        qp.unlink()
                    moved_quarantine.append(qp.name)
            if quar_dir.is_dir() and not any(quar_dir.iterdir()):
                quar_dir.rmdir()
    except Exception:
        # Full transactional rollback: restore save_dir completely to pre-run state so no half-commit
        # can ever leave ahead-of-world navigation or cause a subsequent retry to mis-return noop.
        _restore_save_dir_from_snapshot()
        raise
    finally:
        if temp_snapshot_dir is not None and temp_snapshot_dir.exists():
            shutil.rmtree(temp_snapshot_dir, ignore_errors=True)

    return {
        "status": "restored",
        "modified": True,
        "save_dir": str(save_dir),
        "backup_dir": str(backup_dir) if backup_dir else None,
        "restored_seqs": sorted(top_seqs),
        "latest_seq": latest_seq,
        "restored_files": [f"world-{seq}.json" for seq in sorted(top_seqs)],
        "archived_quarantine_files": moved_quarantine,
        "coins_uC": latest_orig.get("coins_uC"),
        "rp_uRP": latest_orig.get("rp_uRP"),
        "device_count": len(latest_orig.get("devices", {}).get("rows", [])),
        "researched": latest_orig.get("researched", []),
        "dry_run": False,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Rollback onboarding-redesign save files to origin/main (1d003ccc) compatible schema-1 format.")
    parser.add_argument("save_dir", type=Path, help="Path to the Energy Factory save directory")
    parser.add_argument("--keep", type=int, default=3, help="Number of latest world generations to restore (default: 3)")
    parser.add_argument("--no-backup", action="store_true", help="Skip creating a timestamped backup directory")
    parser.add_argument("--dry-run", action="store_true", help="Inspect recoverable worlds without modifying disk")
    parser.add_argument("--force", action="store_true", help="Proceed even if writer.lock exists")
    args = parser.parse_args(argv)

    try:
        res = rollback_save_dir(
            args.save_dir.resolve(),
            keep=max(1, args.keep),
            backup=not args.no_backup,
            dry_run=args.dry_run,
            force=args.force,
        )
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    print(json.dumps(res, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
