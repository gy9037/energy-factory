#!/usr/bin/env python3
"""List the file directory of a Godot 4 .pck: path, offset, size and the md5 the pck stores per file.

Usage: pck_dir.py <a.pck> [<b.pck>]
  one pck : prints "path|size|md5" per entry, sorted by path;
  two pcks: prints, per path, "same" or "differs" (by stored md5 and size), plus paths only in one.

Reads the header only (magic GDPC, format 2 or 3); no file data is decoded. Encrypted directories
are not supported (the P5 export is not encrypted). Read-only.
"""
import struct, sys


def read_dir(path):
    with open(path, 'rb') as f:
        if f.read(4) != b'GDPC':
            raise SystemExit(f'{path}: not a pck (no GDPC magic at offset 0)')
        fmt, vmaj, vmin, vpat = struct.unpack('<4I', f.read(16))
        flags = struct.unpack('<I', f.read(4))[0]
        file_base = struct.unpack('<Q', f.read(8))[0]
        if fmt >= 3:
            dir_offset = struct.unpack('<Q', f.read(8))[0]
        f.read(16 * 4)  # reserved
        if fmt >= 3:
            f.seek(dir_offset)
        if flags & 1:
            raise SystemExit(f'{path}: encrypted directory, not supported')
        count = struct.unpack('<I', f.read(4))[0]
        out = {}
        for _ in range(count):
            n = struct.unpack('<I', f.read(4))[0]
            name = f.read(n).rstrip(b'\0').decode('utf-8')
            off, size = struct.unpack('<QQ', f.read(16))
            md5 = f.read(16).hex()
            fl = struct.unpack('<I', f.read(4))[0]
            out[name] = (size, md5, fl)
        return {'format': fmt, 'engine': f'{vmaj}.{vmin}.{vpat}', 'flags': flags, 'count': count}, out


if len(sys.argv) == 2:
    head, d = read_dir(sys.argv[1])
    print(f"# {sys.argv[1]}: format {head['format']}, engine {head['engine']}, flags {head['flags']}, {head['count']} entries")
    for k in sorted(d):
        print(f'{k}|{d[k][0]}|{d[k][1]}')
else:
    ha, a = read_dir(sys.argv[1])
    hb, b = read_dir(sys.argv[2])
    print(f"# A {sys.argv[1]}: format {ha['format']}, engine {ha['engine']}, {ha['count']} entries")
    print(f"# B {sys.argv[2]}: format {hb['format']}, engine {hb['engine']}, {hb['count']} entries")
    for k in sorted(set(a) | set(b)):
        if k not in a:
            print(f'only-B  {k}')
        elif k not in b:
            print(f'only-A  {k}')
        else:
            print(('same    ' if a[k][:2] == b[k][:2] else 'differs ') + k)
