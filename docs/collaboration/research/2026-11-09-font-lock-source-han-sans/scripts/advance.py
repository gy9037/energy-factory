#!/usr/bin/env python3
"""Advance widths (units/em) of selected characters from cmap format 12 + hmtx. Usage: python3 -I advance.py FONT.otf"""
import struct, sys

b = open(sys.argv[1], "rb").read()
n = struct.unpack(">H", b[4:6])[0]
t = {}
for i in range(n):
    tg, _c, off, ln = struct.unpack(">4sIII", b[12 + 16 * i: 28 + 16 * i])
    t[tg.decode()] = off
upem = struct.unpack(">H", b[t["head"] + 18: t["head"] + 20])[0]
nhm = struct.unpack(">H", b[t["hhea"] + 34: t["hhea"] + 36])[0]
co = t["cmap"]; nsub = struct.unpack(">H", b[co + 2: co + 4])[0]
gmap = {}
for i in range(nsub):
    pid, eid, so = struct.unpack(">HHI", b[co + 4 + 8 * i: co + 12 + 8 * i])
    if (pid, eid) == (3, 10):
        s = co + so
        ng = struct.unpack(">I", b[s + 12: s + 16])[0]
        for g in range(ng):
            a, e, gid = struct.unpack(">III", b[s + 16 + 12 * g: s + 28 + 12 * g])
            for c in range(a, e + 1):
                gmap[c] = gid + c - a


def adv(gid):
    gid = min(gid, nhm - 1)
    return struct.unpack(">H", b[t["hmtx"] + 4 * gid: t["hmtx"] + 4 * gid + 2])[0]


print("unitsPerEm", upem)
for ch in "0 1,.-×·→✓、，（）：%":
    print("U+%04X %s advance %s" % (ord(ch), ch, adv(gmap[ord(ch)]) if ord(ch) in gmap else "absent"))
