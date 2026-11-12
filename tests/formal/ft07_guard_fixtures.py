#!/usr/bin/env python3
"""Test-only fixtures for tests/formal/ft07_store_runner.gd B05 (never used by the product).

The AF_UNIX path limit on macOS is shorter than the protected-run scratch path, so a socket is
bound under /tmp and its directory entry is then moved to the requested path. This creates a
static socket node; no process stays bound to it.
"""
import os
import socket
import sys
import tempfile

kind, path = sys.argv[1], sys.argv[2]
if kind != "socket":
    raise SystemExit("unknown fixture: " + kind)
fd, tmp = tempfile.mkstemp(prefix="ft07g-", dir="/tmp")
os.close(fd)
os.unlink(tmp)
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.bind(tmp)
s.close()
os.replace(tmp, path)
