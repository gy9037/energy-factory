"""FT-02 v1.0.1/v1.0.2: extract the Godot 4.7.2-stable source lines cited by the proposal.

Reads local copies of the tagged raw files (default /tmp/gsrc), checks each file's
sha256 against the recorded value, and writes the cited line ranges verbatim with
immutable commit links. Read-only; no engine or game run.

  python3 -B docs/ft02/ft02_source_excerpts.py --src /tmp/gsrc --output <out.txt>
"""
import argparse
import hashlib
import os
import sys

COMMIT = "ed1daf0bf001b61586d9930840f2f1394092c079"
BASE = "https://github.com/godotengine/godot/blob/%s/" % COMMIT
RAW = "https://raw.githubusercontent.com/godotengine/godot/%s/" % COMMIT

FILES = {
    "core/io/file_access.h": "af758291657da9a3f454e6783923d8633e3e2b2516295cf0f5331394a6bca9fd",
    "core/io/file_access.cpp": "4059251adffe2fa633572ee917578f78abfb8e813f4cf3f19578366d8a8d5ca5",
    "drivers/unix/file_access_unix.cpp": "06a957f49525afd96a7563dd653583867d738763d38c39f5b17c874a9a298dcd",
    "drivers/unix/dir_access_unix.cpp": "07aeda127111457212a2b9cd859c246a901c2c6c60f89dcfc435125aea298598",
    "drivers/windows/file_access_windows.cpp": "edf1a55501f5b55e6e7ccc2e07e271f3016c557e973fb182c2a40cbb7f9f7139",
    "drivers/windows/dir_access_windows.cpp": "5dfc05882fb39e5e8bb10ea89ef97d5fc44299d70811cc13eaacaadb2d6a0730",
    "editor/editor_node.cpp": "ca8e106bffb9501c82cacc196075dfa968a7b9a44130bb84af357202215e3ca6",
    "main/main.cpp": "1831257f5c8eb0707d278f04b21b1e4b3ba863f8dca5cab36022d4b19e36b8c1",
    "core/os/time.cpp": "002ab44a4406ebff0766bd3d5e5e843e140e420de7562313bf516e2a6596540a",
    "scene/main/node.h": "e2825e0196dfe645b872adab78f8039ddc4de4032f975e1d7d8370fe2cadf528",
    "core/io/logger.cpp": "0e62bdfbc75ee6eb99e208bc96d9cca847e3118db9b52b3081ad2dc6c784d6d7",
}

CITES = [
    ("core/io/file_access.h", 145, 145, "backup_save defaults to false"),
    ("editor/editor_node.cpp", 8428, 8428, "only the editor enables backup_save"),
    ("drivers/unix/file_access_unix.cpp", 329, 331, "flush = fflush only"),
    ("drivers/windows/file_access_windows.cpp", 375, 378, "flush = fflush only"),
    ("drivers/unix/dir_access_unix.cpp", 401, 421, "rename = ::rename; EXDEV falls back to copy+remove"),
    ("drivers/unix/dir_access_unix.cpp", 463, 479, "is_link (lstat S_ISLNK)"),
    ("drivers/unix/dir_access_unix.cpp", 481, 500, "read_link (readlink, one hop)"),
    ("drivers/windows/dir_access_windows.cpp", 306, 346, "rename: remove existing target, then MoveFileW"),
    ("drivers/windows/dir_access_windows.cpp", 469, 478, "is_link (reparse point)"),
    ("drivers/windows/dir_access_windows.cpp", 481, 500, "read_link (GetFinalPathNameByHandleW)"),
    ("main/main.cpp", 1517, 1517, "--log-file argument"),
    ("main/main.cpp", 2261, 2261, "ensure_user_data_dir at every startup"),
    ("main/main.cpp", 2317, 2317, "file logging setting"),
    ("main/main.cpp", 2325, 2342, "file logging under user dir"),
    ("core/os/time.cpp", 380, 382, "get_unix_time_from_system returns double"),
    ("core/os/time.cpp", 388, 390, "get_ticks_usec"),
    ("scene/main/node.h", 502, 505, "application resumed/paused/focus notifications"),
    ("core/io/logger.cpp", 144, 171, "rotate_file: make_dir_recursive(base_dir), then open base_path for WRITE"),
    ("core/io/logger.cpp", 173, 177, "RotatedFileLogger constructor calls rotate_file"),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default="/tmp/gsrc")
    ap.add_argument("--output", required=True)
    a = ap.parse_args()
    lines = {}
    bad = []
    for path, want in FILES.items():
        fn = os.path.join(a.src, os.path.basename(path))
        data = open(fn, "rb").read()
        got = hashlib.sha256(data).hexdigest()
        if got != want:
            bad.append("%s sha256 %s expected %s" % (path, got, want))
        lines[path] = data.decode("utf-8").split("\n")
    out = []
    out.append("Godot 4.7.2-stable commit %s" % COMMIT)
    out.append("Raw file base: %s<path>" % RAW)
    out.append("")
    for path in FILES:
        out.append("file %s sha256 %s" % (path, FILES[path]))
    out.append("")
    for path, lo, hi, note in CITES:
        out.append("=== %s:%d-%d  (%s)" % (path, lo, hi, note))
        out.append("%s%s#L%d-L%d" % (BASE, path, lo, hi))
        for n in range(lo, hi + 1):
            out.append("%5d| %s" % (n, lines[path][n - 1]))
        out.append("")
    open(a.output, "w", encoding="utf-8").write("\n".join(out))
    for b in bad:
        print("MISMATCH", b)
    print("files=%d cites=%d mismatches=%d" % (len(FILES), len(CITES), len(bad)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
