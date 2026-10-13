#!/usr/bin/env python3
"""Compare two Godot 4 .godot/uid_cache.bin files as (uid, path) entry sets.

Usage: uid_cache_compare.py <a uid_cache.bin> <b uid_cache.bin>
File layout read: uint32 count, then per entry int64 uid, uint32 length, path bytes. Read-only.
"""
import struct, sys


def rd(p):
    b = open(p, 'rb').read()
    n = struct.unpack_from('<I', b, 0)[0]
    o, out = 4, []
    for _ in range(n):
        uid = struct.unpack_from('<q', b, o)[0]
        o += 8
        ln = struct.unpack_from('<I', b, o)[0]
        o += 4
        out.append((uid, b[o:o + ln].rstrip(b'\0').decode('utf-8')))
        o += ln
    assert o == len(b), (p, o, len(b))
    return out


a, b = rd(sys.argv[1]), rd(sys.argv[2])
print(f'A {len(a)} entries, B {len(b)} entries; same set: {set(a) == set(b)}; same order: {a == b}')
for x in sorted(set(a) - set(b)):
    print('only-A', x)
for x in sorted(set(b) - set(a)):
    print('only-B', x)
