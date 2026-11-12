#!/usr/bin/env python3
"""Read OTF name/head/OS2/cmap tables with the standard library only (read-only; files are not modified).
Usage: python3 -I otf_info.py OUT_JSON FONT.otf [FONT.otf ...]
Writes name records, version, weight class, glyph count and the full cmap codepoint list per font."""
import json, struct, sys, hashlib, os


def tables(b):
    tag = b[:4]
    if tag not in (b"OTTO", b"\x00\x01\x00\x00", b"true"):
        raise ValueError("not a single sfnt: %r" % tag)
    n = struct.unpack(">H", b[4:6])[0]
    t = {}
    for i in range(n):
        tg, _cs, off, ln = struct.unpack(">4sIII", b[12 + 16 * i: 28 + 16 * i])
        t[tg.decode("latin-1")] = (off, ln)
    return tag.decode("latin-1"), t


def names(b, off):
    _fmt, count, so = struct.unpack(">HHH", b[off:off + 6])
    out = []
    for i in range(count):
        pid, eid, lid, nid, ln, o = struct.unpack(">HHHHHH", b[off + 6 + 12 * i: off + 18 + 12 * i])
        raw = b[off + so + o: off + so + o + ln]
        if pid in (0, 3):
            s = raw.decode("utf-16-be", "replace")
        else:
            s = raw.decode("mac_roman", "replace")
        out.append({"platform": pid, "encoding": eid, "language": hex(lid), "nameID": nid, "string": s})
    return out


def cmap(b, off):
    _v, n = struct.unpack(">HH", b[off:off + 4])
    subs = []
    for i in range(n):
        pid, eid, so = struct.unpack(">HHI", b[off + 4 + 8 * i: off + 12 + 8 * i])
        subs.append((pid, eid, off + so))
    best = None
    for pid, eid, so in subs:
        fmt = struct.unpack(">H", b[so:so + 2])[0]
        if fmt == 12 and (pid, eid) in ((3, 10), (0, 4), (0, 6)):
            best = (fmt, so, pid, eid)
    if best is None:
        for pid, eid, so in subs:
            fmt = struct.unpack(">H", b[so:so + 2])[0]
            if fmt == 4 and (pid, eid) in ((3, 1), (0, 3)):
                best = (fmt, so, pid, eid)
    fmt, so, pid, eid = best
    cps = set()
    if fmt == 12:
        ngroups = struct.unpack(">I", b[so + 12: so + 16])[0]
        for g in range(ngroups):
            s, e, _gid = struct.unpack(">III", b[so + 16 + 12 * g: so + 28 + 12 * g])
            cps.update(range(s, e + 1))
    else:
        segx2 = struct.unpack(">H", b[so + 6: so + 8])[0]
        seg = segx2 // 2
        ends = struct.unpack(">%dH" % seg, b[so + 14: so + 14 + segx2])
        starts = struct.unpack(">%dH" % seg, b[so + 16 + segx2: so + 16 + 2 * segx2])
        deltas = struct.unpack(">%dh" % seg, b[so + 16 + 2 * segx2: so + 16 + 3 * segx2])
        roff_pos = so + 16 + 3 * segx2
        roffs = struct.unpack(">%dH" % seg, b[roff_pos: roff_pos + segx2])
        for i in range(seg):
            for c in range(starts[i], ends[i] + 1):
                if c == 0xFFFF:
                    continue
                if roffs[i] == 0:
                    gid = (c + deltas[i]) & 0xFFFF
                else:
                    p = roff_pos + 2 * i + roffs[i] + 2 * (c - starts[i])
                    gid = struct.unpack(">H", b[p:p + 2])[0]
                    if gid:
                        gid = (gid + deltas[i]) & 0xFFFF
                if gid:
                    cps.add(c)
    return {"subtable": "platform %d encoding %d format %d" % (pid, eid, fmt)}, cps


def main():
    out_path = sys.argv[1]
    result = {}
    for path in sys.argv[2:]:
        b = open(path, "rb").read()
        sfnt, t = tables(b)
        info = {"bytes": len(b), "sha256": hashlib.sha256(b).hexdigest(), "sfnt_version": sfnt,
                "tables": sorted(t.keys())}
        ho = t["head"][0]
        rev = struct.unpack(">i", b[ho + 4: ho + 8])[0] / 65536.0
        info["head_fontRevision"] = round(rev, 5)
        info["maxp_numGlyphs"] = struct.unpack(">H", b[t["maxp"][0] + 4: t["maxp"][0] + 6])[0]
        info["OS2_usWeightClass"] = struct.unpack(">H", b[t["OS/2"][0] + 4: t["OS/2"][0] + 6])[0]
        info["OS2_fsType"] = struct.unpack(">H", b[t["OS/2"][0] + 8: t["OS/2"][0] + 10])[0]
        nm = names(b, t["name"][0])
        info["name_records_en_or_win"] = [r for r in nm if r["nameID"] in (0, 1, 2, 3, 4, 5, 6, 13, 14, 16, 17)
                                          and (r["platform"] == 3)]
        meta, cps = cmap(b, t["cmap"][0])
        info["cmap"] = meta
        info["cmap_count"] = len(cps)
        info["cmap_codepoints"] = sorted(cps)
        result[os.path.basename(path)] = info
    json.dump(result, open(out_path, "w"), ensure_ascii=False, indent=1)
    for k, v in result.items():
        print(k, v["bytes"], v["head_fontRevision"], v["OS2_usWeightClass"], v["maxp_numGlyphs"], v["cmap"], v["cmap_count"],
              "fsType", v["OS2_fsType"])
        for r in v["name_records_en_or_win"]:
            if r["language"] in ("0x409", "0x804") and r["nameID"] in (1, 2, 4, 5, 6, 16, 17):
                print("  ", r["language"], r["nameID"], r["string"])


if __name__ == "__main__":
    main()
