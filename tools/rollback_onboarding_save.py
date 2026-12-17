#!/usr/bin/env python3
"""Rollback recovery tool for Energy Factory onboarding-redesign saves.

Strips optional post-redesign keys (`onboarding`, `claimed_rewards`) from
schema-1 `world-*.json` envelopes (including files already moved into
`quarantine/` by an older `origin/main` build), re-signs each envelope's
SHA-256 checksum, mirrors claimed/skip flags into `navigation-progress.txt`,
and creates a full timestamped backup of the original save directory first.

Zero gameplay progress (coins, RP, devices, fields, research, achievements,
layout receipts) is lost.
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
    try:
        raw = path.read_bytes()
    except OSError as exc:
        return None, f"read failed: {exc}"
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


def merge_navigation_progress(save_dir: Path, latest_payload: dict) -> None:
    nav_path = save_dir / "navigation-progress.txt"
    pages = {"region", "build"}
    flags: set[str] = set()
    claimed: set[str] = set()
    if nav_path.is_file() and not nav_path.is_symlink():
        for line in nav_path.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip()
            if s in VALID_NAV_PAGES:
                pages.add(s)
            elif s in ("guide_skipped", "devices_visited", "offline_settled"):
                flags.add(s)
            elif s.startswith("claimed:") and len(s) > 8:
                claimed.add(s[8:])
    ob = latest_payload.get("onboarding")
    if isinstance(ob, dict):
        if ob.get("skipped") or ob.get("done") or ob.get("legacy"):
            flags.add("guide_skipped")
    for tid in latest_payload.get("claimed_rewards", []) or []:
        if isinstance(tid, str) and tid:
            claimed.add(tid)
    lines = [p for p in VALID_NAV_PAGES if p in pages]
    for fl in ("guide_skipped", "devices_visited", "offline_settled"):
        if fl in flags:
            lines.append(fl)
    for tid in sorted(claimed):
        lines.append(f"claimed:{tid}")
    pending = save_dir / "navigation-progress.txt.pending"
    pending.write_text("\n".join(lines), encoding="utf-8")
    os.replace(pending, nav_path)


def rollback_save_dir(save_dir: Path, *, keep: int = 3, backup: bool = True, dry_run: bool = False, force: bool = False) -> dict:
    if not save_dir.is_dir():
        raise FileNotFoundError(f"Save directory does not exist: {save_dir}")
    lock_dir = save_dir / "writer.lock"
    if lock_dir.exists() and not force:
        raise RuntimeError(f"Active writer lock detected at {lock_dir}; close the game first or pass --force.")

    candidates: dict[int, tuple[Path, dict]] = {}
    scan_paths: list[Path] = []
    for p in sorted(save_dir.iterdir()):
        if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
            scan_paths.append(p)
    quar_dir = save_dir / "quarantine"
    if quar_dir.is_dir() and not quar_dir.is_symlink():
        for p in sorted(quar_dir.iterdir()):
            if p.is_file() and not p.is_symlink() and QUAR_WORLD_RE.match(p.name):
                scan_paths.append(p)

    for p in scan_paths:
        payload, err = parse_envelope(p)
        if payload is None:
            continue
        seq = int(payload["seq"])
        base_keys = sorted(k for k in payload.keys() if k not in STRIP_KEYS)
        if base_keys != EXPECTED_WORLD_KEYS:
            continue
        if seq not in candidates:
            candidates[seq] = (p, payload)

    if not candidates:
        raise RuntimeError(f"No recoverable schema-1 world-*.json found in {save_dir} (including quarantine/).")

    # Prefer upgraded (new-format) worlds over older or post-downgrade fallback worlds,
    # so even if origin/main auto-recovered an older seq and bumped seq_hw after quarantining
    # the new-format worlds, we always recover the true latest upgraded progress.
    new_fmt_seqs = [
        seq for seq, (_, pl) in candidates.items()
        if any(k in pl for k in STRIP_KEYS)
    ]
    pool_seqs = new_fmt_seqs if new_fmt_seqs else list(candidates.keys())
    top_seqs = sorted(pool_seqs, reverse=True)[:keep]
    latest_seq = top_seqs[0]
    latest_orig = candidates[latest_seq][1]

    backup_dir: Path | None = None
    if backup and not dry_run:
        ts = time.strftime("%Y%m%d-%H%M%S")
        backup_dir = save_dir.parent / f"{save_dir.name}-rollback-backup-{ts}"
        idx = 1
        while backup_dir.exists():
            backup_dir = save_dir.parent / f"{save_dir.name}-rollback-backup-{ts}-{idx}"
            idx += 1
        shutil.copytree(save_dir, backup_dir, symlinks=True)

    restored_files: list[str] = []
    if not dry_run:
        # Remove current top-level world-*.json that will be replaced
        for p in list(save_dir.iterdir()):
            if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
                p.unlink()
        for seq in sorted(top_seqs):
            _, payload = candidates[seq]
            cleaned = {k: v for k, v in payload.items() if k not in STRIP_KEYS}
            out_path = save_dir / f"world-{seq}.json"
            pending = save_dir / f"world-{seq}.json.pending"
            pending.write_bytes(encode_envelope(cleaned))
            os.replace(pending, out_path)
            restored_files.append(out_path.name)
        merge_navigation_progress(save_dir, latest_orig)

    return {
        "save_dir": str(save_dir),
        "backup_dir": str(backup_dir) if backup_dir else None,
        "restored_seqs": sorted(top_seqs),
        "latest_seq": latest_seq,
        "restored_files": restored_files,
        "coins_uC": latest_orig.get("coins_uC"),
        "rp_uRP": latest_orig.get("rp_uRP"),
        "device_count": len(latest_orig.get("devices", {}).get("rows", [])),
        "researched": latest_orig.get("researched", []),
        "dry_run": dry_run,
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
