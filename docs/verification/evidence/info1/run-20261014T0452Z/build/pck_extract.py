#!/usr/bin/env python3
"""Extract named entries from an unencrypted Godot 4 .pck (format 2-4) and check each against its stored md5.

Usage: pck_extract.py <a.pck> <out dir> <res path> [<res path> ...]
Writes <out dir>/<res path without "res://"> and prints "path|size|md5|md5-ok". Read-only on the pck.
File offsets are taken relative to the header's file base (pack flag 2, PACK_REL_FILEBASE, with the
pck starting at offset 0 of its own file).
"""
import hashlib, os, struct, sys


def read_dir(f):
    if f.read(4) != b'GDPC':
        raise SystemExit('not a pck')
    fmt = struct.unpack('<4I', f.read(16))[0]
    flags = struct.unpack('<I', f.read(4))[0]
    file_base = struct.unpack('<Q', f.read(8))[0]
    dir_offset = struct.unpack('<Q', f.read(8))[0] if fmt >= 3 else None
    f.read(16 * 4)
    if dir_offset is not None:
        f.seek(dir_offset)
    if flags & 1:
        raise SystemExit('encrypted directory, not supported')
    out = {}
    for _ in range(struct.unpack('<I', f.read(4))[0]):
        n = struct.unpack('<I', f.read(4))[0]
        name = f.read(n).rstrip(b'\0').decode('utf-8')
        off, size = struct.unpack('<QQ', f.read(16))
        md5 = f.read(16).hex()
        fl = struct.unpack('<I', f.read(4))[0]
        out[name] = (file_base + off, size, md5, fl)
    return out


pck, outdir, names = sys.argv[1], sys.argv[2], sys.argv[3:]
with open(pck, 'rb') as f:
    d = read_dir(f)
    for name in names:
        off, size, md5, fl = d[name]
        f.seek(off)
        data = f.read(size)
        ok = hashlib.md5(data).hexdigest() == md5
        p = os.path.join(outdir, name.replace('res://', ''))
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'xb') as o:
            o.write(data)
        print(f'{name}|{size}|{md5}|{"md5-ok" if ok else "MD5-MISMATCH"}')
