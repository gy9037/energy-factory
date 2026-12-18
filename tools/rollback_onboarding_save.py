#!/usr/bin/env python3
"""Rollback recovery tool for Energy Factory onboarding-redesign saves.

Strips optional post-redesign keys (`onboarding`, `claimed_rewards`) from
schema-1 `world-*.json` envelopes (including files already moved into
`quarantine/` by an older `origin/main` build as `world-<seq>.json.q-*`),
re-signs each envelope's SHA-256 checksum, mirrors `world.claimed_rewards`
strictly into `navigation-progress.txt`, archives processed quarantine files
into the timestamped backup directory for idempotency, and uses a sibling
in-progress journal marker (`<save_dir>.rollback-in-progress.json`) plus
two-phase atomic swaps so interrupted commits resume cleanly without ever
returning a false `noop` or losing save data.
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


def _marker_path_for(save_dir: Path) -> Path:
    return save_dir.parent / f"{save_dir.name}.rollback-in-progress.json"


def _sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _snapshot_manifest(root: Path) -> dict[str, str]:
    manifest: dict[str, str] = {}
    for p in sorted(root.rglob("*")):
        if p.is_file() and not p.is_symlink():
            manifest[p.relative_to(root).as_posix()] = _sha256_file(p)
    return manifest


def _verify_snapshot_manifest(snapshot_dir: Path, expected: dict[str, str]) -> tuple[bool, str]:
    if not snapshot_dir.is_dir() or snapshot_dir.is_symlink():
        return False, f"snapshot directory missing: {snapshot_dir}"
    if not isinstance(expected, dict) or not expected:
        return False, "marker file manifest is empty or invalid"
    for rel, want_sha in expected.items():
        if not isinstance(rel, str) or not isinstance(want_sha, str):
            return False, "marker file manifest entry has invalid type"
        target = snapshot_dir / rel
        if not target.is_file() or target.is_symlink():
            return False, f"snapshot missing file: {rel}"
        actual_sha = _sha256_file(target)
        if actual_sha != want_sha:
            return False, f"snapshot checksum mismatch for {rel}"
    return True, ""


def _write_marker_atomic(marker_path: Path, data: dict) -> None:
    tmp_path = marker_path.parent / f".{marker_path.name}.tmp.{os.getpid()}"
    try:
        tmp_path.write_text(json.dumps(data, ensure_ascii=False, indent=2, sort_keys=True), encoding="utf-8")
        os.replace(tmp_path, marker_path)
    except Exception:
        try:
            if tmp_path.is_file() and not tmp_path.is_symlink():
                tmp_path.unlink()
        except OSError:
            pass
        raise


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


def build_navigation_progress_text(source_dir: Path, latest_payload: dict) -> str:
    """Build main-compatible navigation-progress.txt strictly from authoritative world fields.

    Never inherits ahead-of-world `claimed:` entries from an older navigation-progress.txt.
    """
    nav_path = source_dir / "navigation-progress.txt"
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


def _scan_save_source(source_dir: Path) -> tuple[dict[int, tuple[Path, dict]], list[Path]]:
    candidates: dict[int, tuple[Path, dict]] = {}
    quarantine_new_files: list[Path] = []
    scan_paths: list[tuple[Path, bool]] = []
    for p in sorted(source_dir.iterdir()):
        if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
            scan_paths.append((p, False))
    quar_dir = source_dir / "quarantine"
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
    return candidates, quarantine_new_files


def rollback_save_dir(save_dir: Path, *, keep: int = 3, backup: bool = True, dry_run: bool = False, force: bool = False) -> dict:
    if not save_dir.is_dir():
        raise FileNotFoundError(f"Save directory does not exist: {save_dir}")
    lock_dir = save_dir / "writer.lock"
    if lock_dir.exists() and not force:
        raise RuntimeError(f"Active writer lock detected at {lock_dir}; close the game first or pass --force.")

    marker_path = _marker_path_for(save_dir)
    resuming = False
    resume_snapshot_dir: Path | None = None
    resume_backup_dir: Path | None = None
    resume_temp_snapshot_dir: Path | None = None
    resume_old_undo_dir: Path | None = None

    if marker_path.exists():
        if marker_path.is_symlink() or not marker_path.is_file():
            raise RuntimeError(
                f"Incomplete rollback marker is not a regular file: {marker_path}. "
                f"Refusing to return noop; inspect and restore manually from any rollback snapshot."
            )
        try:
            marker_data = json.loads(marker_path.read_text(encoding="utf-8"))
        except Exception as exc:
            raise RuntimeError(
                f"Incomplete rollback marker at {marker_path} is unreadable/corrupt ({exc}). "
                f"Refusing to return noop; restore manually from your rollback snapshot and remove {marker_path}."
            ) from exc
        if not isinstance(marker_data, dict) or not marker_data.get("snapshot_dir"):
            raise RuntimeError(
                f"Incomplete rollback marker at {marker_path} is missing snapshot_dir. "
                f"Refusing to return noop; restore manually and remove {marker_path}."
            )
        snap_p = Path(str(marker_data["snapshot_dir"]))
        ok_snap, snap_err = _verify_snapshot_manifest(snap_p, marker_data.get("files", {}))
        if not ok_snap:
            raise RuntimeError(
                f"Incomplete rollback marker found at {marker_path}, but snapshot verification failed ({snap_err}). "
                f"Refusing to return noop; manually recover save files before removing {marker_path}."
            )
        resuming = True
        resume_snapshot_dir = snap_p
        if marker_data.get("backup_dir"):
            resume_backup_dir = Path(str(marker_data["backup_dir"]))
        if marker_data.get("temp_snapshot_dir"):
            resume_temp_snapshot_dir = Path(str(marker_data["temp_snapshot_dir"]))
        if marker_data.get("undo_dir"):
            resume_old_undo_dir = Path(str(marker_data["undo_dir"]))

    source_dir = resume_snapshot_dir if resuming and resume_snapshot_dir is not None else save_dir
    candidates, source_quarantine_new_files = _scan_save_source(source_dir)

    if not candidates:
        raise RuntimeError(f"No recoverable schema-1 world-*.json found in {source_dir} (including quarantine/).")

    new_fmt_seqs = [
        seq for seq, (_, pl) in candidates.items()
        if any(k in pl for k in STRIP_KEYS)
    ]

    # Idempotency guard: ONLY allowed when NO in-progress marker exists AND neither top-level
    # nor quarantine/ holds any new-format world.
    if not new_fmt_seqs:
        if resuming:
            raise RuntimeError(
                f"Incomplete rollback marker at {marker_path} points to snapshot {source_dir} with no new-format saves. "
                f"Refusing to return noop; inspect {source_dir} and remove {marker_path} after manual verification."
            )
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

    # Pre-encode and verify all target payloads in memory before conflict checks or touching disk.
    cleaned_targets: dict[int, dict] = {}
    encoded_worlds: dict[int, bytes] = {}
    for seq in sorted(top_seqs):
        _, payload = candidates[seq]
        cleaned = {k: v for k, v in payload.items() if k not in STRIP_KEYS}
        if sorted(cleaned.keys()) != EXPECTED_WORLD_KEYS:
            raise RuntimeError(f"Cleaned payload key mismatch for seq={seq}")
        cleaned_targets[seq] = cleaned
        encoded_worlds[seq] = encode_envelope(cleaned)

    # Guard against overwriting newer OR same-generation diverged progress (BOTH new-format AND
    # origin/main-compatible saves) across BOTH top-level save_dir AND save_dir/quarantine/.
    # Applies to BOTH fresh runs AND resume runs (including when origin/main quarantined a newer
    # new-format seq=20/21 into quarantine/world-20.json.q-* before the rollback rerun):
    # 1) Any valid world file in save_dir or save_dir/quarantine/ with seq > max_new_seq.
    # 2) Any valid world file in save_dir or save_dir/quarantine/ with seq in cleaned_targets
    #    whose stripped payload differs from cleaned_targets[seq].
    # In both cases, refuse with non-zero exit and 0 mutations, preserving active saves, quarantine/,
    # marker, and snapshot intact.
    live_worlds: list[tuple[int, Path, dict, bool]] = []
    for p in sorted(save_dir.iterdir()):
        if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
            pl, _ = parse_envelope(p)
            if pl is None:
                continue
            bkeys = sorted(k for k in pl.keys() if k not in STRIP_KEYS)
            if bkeys != EXPECTED_WORLD_KEYS:
                continue
            live_worlds.append((int(pl["seq"]), p, pl, False))
    live_quar_dir = save_dir / "quarantine"
    if live_quar_dir.is_dir() and not live_quar_dir.is_symlink():
        for qp in sorted(live_quar_dir.iterdir()):
            if qp.is_file() and not qp.is_symlink() and QUAR_WORLD_RE.match(qp.name):
                qpl, _ = parse_envelope(qp)
                if qpl is None:
                    continue
                bkeys = sorted(k for k in qpl.keys() if k not in STRIP_KEYS)
                if bkeys != EXPECTED_WORLD_KEYS:
                    continue
                live_worlds.append((int(qpl["seq"]), qp, qpl, True))
    if live_worlds:
        max_new_seq = max(new_fmt_seqs)
        higher = [item for item in live_worlds if item[0] > max_new_seq]
        if higher:
            higher.sort(key=lambda x: x[0], reverse=True)
            h_seq, h_path, h_pl, h_from_quar = higher[0]
            live_fmt = "new-format" if any(k in h_pl for k in STRIP_KEYS) else "origin/main-compatible"
            loc_desc = f"quarantine/{h_path.name}" if h_from_quar else h_path.name
            if resuming:
                raise RuntimeError(
                    f"Diverged save conflict during resume: active directory already contains newer "
                    f"{live_fmt} {loc_desc} (seq={h_seq}), "
                    f"which is newer than rollback snapshot target seq={max_new_seq}. Refusing to overwrite "
                    f"newer progress (0 files modified; active save, quarantine/, marker {marker_path}, and snapshot "
                    f"{source_dir} preserved intact). To keep seq={h_seq}, remove {marker_path} "
                    f"and archive/remove {source_dir}; to inspect seq={max_new_seq}, copy {source_dir} elsewhere."
                )
            raise RuntimeError(
                f"Diverged save conflict: active directory already contains newer {live_fmt} "
                f"{loc_desc} (seq={h_seq}), which is newer than "
                f"new-format save seq={max_new_seq}. Refusing to overwrite newer progress (0 files modified). "
                f"To keep your continued seq={h_seq} save, move or delete the older new-format "
                f"files in {save_dir / 'quarantine'}; to inspect seq={max_new_seq}, copy it to a separate folder."
            )
        for seq, lp, live_pl, l_from_quar in sorted(live_worlds, key=lambda x: x[0], reverse=True):
            if seq in cleaned_targets:
                live_cleaned = {k: v for k, v in live_pl.items() if k not in STRIP_KEYS}
                if live_cleaned != cleaned_targets[seq]:
                    live_fmt = "new-format" if any(k in live_pl for k in STRIP_KEYS) else "origin/main-compatible"
                    loc_desc = f"quarantine/{lp.name}" if l_from_quar else lp.name
                    if resuming:
                        raise RuntimeError(
                            f"Same-generation diverged save conflict during resume: active directory contains "
                            f"{live_fmt} {loc_desc} (seq={seq}) whose content differs from "
                            f"rollback snapshot target seq={seq}. Refusing to overwrite diverged progress "
                            f"(0 files modified; active save, quarantine/, marker {marker_path}, and snapshot {source_dir} "
                            f"preserved intact). To keep the active seq={seq} save, remove {marker_path} and "
                            f"archive/remove {source_dir}; to inspect the snapshot seq={seq}, copy {source_dir} elsewhere."
                        )
                    raise RuntimeError(
                        f"Same-generation diverged save conflict: active directory contains {live_fmt} "
                        f"{loc_desc} (seq={seq}) whose content differs from new-format save seq={seq}. "
                        f"Refusing to overwrite diverged progress (0 files modified). Inspect {save_dir / 'quarantine'} "
                        f"or copy the conflicting files to a separate folder before retrying."
                    )
    nav_text = build_navigation_progress_text(source_dir, latest_orig)

    if dry_run:
        return {
            "status": "dry_run",
            "resuming": resuming,
            "modified": False,
            "save_dir": str(save_dir),
            "backup_dir": str(resume_backup_dir) if resume_backup_dir else None,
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

    ts = time.strftime("%Y%m%d-%H%M%S")
    backup_dir: Path | None = None
    temp_snapshot_dir: Path | None = None
    if resuming and resume_snapshot_dir is not None:
        snapshot_dir = resume_snapshot_dir
        backup_dir = resume_backup_dir
        temp_snapshot_dir = resume_temp_snapshot_dir
    elif backup:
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

    # Locate live quarantine new-format files in save_dir/quarantine (even when resuming from snapshot).
    quar_dir = save_dir / "quarantine"
    live_quarantine_new_files: list[Path] = []
    if resuming:
        if quar_dir.is_dir() and not quar_dir.is_symlink():
            for qp in sorted(quar_dir.iterdir()):
                if qp.is_file() and not qp.is_symlink() and QUAR_WORLD_RE.match(qp.name):
                    qpl, _ = parse_envelope(qp)
                    if qpl is not None and any(k in qpl for k in STRIP_KEYS):
                        live_quarantine_new_files.append(qp)
    else:
        live_quarantine_new_files = source_quarantine_new_files

    # Phase 1 (pre-mutation): write ALL .pending files first while original files remain 100% untouched.
    mutated = False
    preserve_snapshot = resuming
    marker_written_this_run = False
    staged_pending: list[tuple[Path, Path]] = []
    attempted_pending: list[Path] = []
    undo_dir: Path | None = None
    moved_originals: list[tuple[Path, Path]] = []
    created_targets: list[Path] = []
    moved_quar_pairs: list[tuple[Path, Path]] = []
    moved_quarantine: list[str] = []

    try:
        for seq in sorted(top_seqs):
            out_path = save_dir / f"world-{seq}.json"
            pending = save_dir / f"world-{seq}.json.pending"
            attempted_pending.append(pending)
            pending.write_bytes(encoded_worlds[seq])
            staged_pending.append((pending, out_path))
        nav_path = save_dir / "navigation-progress.txt"
        nav_pending = save_dir / "navigation-progress.txt.pending"
        attempted_pending.append(nav_pending)
        nav_pending.write_text(nav_text, encoding="utf-8")
        staged_pending.append((nav_pending, nav_path))

        # Phase 2 (reversible rename-based commit): create undo_dir & persist in-progress marker
        # BEFORE mutating ANY original file in save_dir.
        undo_dir = save_dir.parent / f".{save_dir.name}-rollback-undo-{ts}-{os.getpid()}"
        u_idx = 1
        while undo_dir.exists():
            undo_dir = save_dir.parent / f".{save_dir.name}-rollback-undo-{ts}-{os.getpid()}-{u_idx}"
            u_idx += 1
        undo_dir.mkdir(parents=True, exist_ok=False)

        if not resuming:
            marker_payload = {
                "v": 1,
                "save_dir": str(save_dir),
                "snapshot_dir": str(snapshot_dir),
                "backup_dir": str(backup_dir) if backup_dir else None,
                "temp_snapshot_dir": str(temp_snapshot_dir) if temp_snapshot_dir else None,
                "undo_dir": str(undo_dir),
                "latest_seq": latest_seq,
                "files": _snapshot_manifest(snapshot_dir),
            }
            _write_marker_atomic(marker_path, marker_payload)
            marker_written_this_run = True

        restored_names: set[str] = {f"world-{seq}.json" for seq in top_seqs}
        for pend, out_path in staged_pending:
            if out_path.exists():
                undo_path = undo_dir / out_path.name
                os.replace(out_path, undo_path)
                moved_originals.append((out_path, undo_path))
                mutated = True
            else:
                created_targets.append(out_path)
            os.replace(pend, out_path)
            mutated = True

        for p in list(save_dir.iterdir()):
            if p.is_file() and not p.is_symlink() and p.name.startswith("world-") and p.name.endswith(".json"):
                if p.name not in restored_names:
                    undo_path = undo_dir / p.name
                    os.replace(p, undo_path)
                    moved_originals.append((p, undo_path))
                    mutated = True

        # Move processed new-format quarantine files out of quarantine/ so reruns are idempotent.
        if live_quarantine_new_files:
            quar_archive = (backup_dir / "quarantine-moved") if backup_dir is not None else (undo_dir / "quarantine-removed")
            quar_archive.mkdir(parents=True, exist_ok=True)
            for qp in live_quarantine_new_files:
                if qp.is_file() and not qp.is_symlink():
                    dst = quar_archive / qp.name
                    os.replace(qp, dst)
                    moved_quar_pairs.append((qp, dst))
                    moved_quarantine.append(qp.name)
                    mutated = True
            if quar_dir.is_dir() and not any(quar_dir.iterdir()):
                quar_dir.rmdir()

        # Commit 100% succeeded: clear in-progress marker and allow cleanup of temp snapshot/undo dirs.
        if marker_path.is_file() and not marker_path.is_symlink():
            marker_path.unlink()
        preserve_snapshot = False
    except Exception as orig_exc:
        # Clean up any newly created .pending files first.
        for pend in attempted_pending:
            try:
                if pend.is_file() and not pend.is_symlink():
                    pend.unlink()
            except OSError:
                pass

        if not mutated:
            # Phase 1 failed before touching ANY original file: original save_dir is 100% untouched.
            if marker_written_this_run and marker_path.is_file() and not marker_path.is_symlink():
                try:
                    marker_path.unlink()
                except OSError:
                    pass
            raise

        # Phase 2 failed mid-commit: reverse-replay renames in place (NEVER rmtree save_dir!).
        recovery_errors: list[str] = []
        for qp, dst in reversed(moved_quar_pairs):
            try:
                qp.parent.mkdir(parents=True, exist_ok=True)
                if dst.exists():
                    os.replace(dst, qp)
            except OSError as rec_exc:
                recovery_errors.append(f"restore {qp.name}: {rec_exc}")

        for out_path in reversed(created_targets):
            try:
                if out_path.is_file() and not out_path.is_symlink():
                    out_path.unlink()
            except OSError as rec_exc:
                recovery_errors.append(f"remove created {out_path.name}: {rec_exc}")

        for orig_path, undo_path in reversed(moved_originals):
            try:
                if undo_path.exists():
                    os.replace(undo_path, orig_path)
            except OSError as rec_exc:
                recovery_errors.append(f"restore {orig_path.name}: {rec_exc}")

        if recovery_errors:
            # Recovery itself hit persistent I/O failure: MUST preserve complete snapshot_dir AND
            # in-progress marker (even with --no-backup) so rerun after fault clears resumes cleanly!
            preserve_snapshot = True
            raise RuntimeError(
                f"{orig_exc}; rollback recovery also failed ({'; '.join(recovery_errors)}). "
                f"Complete readable snapshot preserved at: {snapshot_dir} (resume marker: {marker_path})"
            ) from orig_exc

        # Reverse-replay cleanly restored save_dir to pre-run state: remove marker if written this run.
        if marker_written_this_run and not resuming and marker_path.is_file() and not marker_path.is_symlink():
            try:
                marker_path.unlink()
            except OSError:
                pass
        raise
    finally:
        if undo_dir is not None and undo_dir.exists() and not preserve_snapshot:
            shutil.rmtree(undo_dir, ignore_errors=True)
        if resume_old_undo_dir is not None and resume_old_undo_dir.exists() and not preserve_snapshot:
            shutil.rmtree(resume_old_undo_dir, ignore_errors=True)
        if temp_snapshot_dir is not None and temp_snapshot_dir.exists() and not preserve_snapshot:
            shutil.rmtree(temp_snapshot_dir, ignore_errors=True)

    return {
        "status": "restored",
        "resumed": resuming,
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
