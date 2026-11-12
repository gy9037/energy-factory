#!/usr/bin/env python3
"""Collect the characters the product can show from P/src/formal (*.gd string literals) and P/content (*.json string
values). Read-only. Two sets are produced:
  strings  - characters inside GDScript string literals and JSON string values (player-visible candidates; also
             contains ids / format strings, so it is a superset of what is really shown)
  all      - every non-ASCII character in any of those files, comments included (widest superset)
Usage: python3 -I extract_chars.py P_ROOT OUT_JSON"""
import json, os, re, sys, unicodedata

P, OUT = sys.argv[1], sys.argv[2]
roots = [os.path.join(P, "src", "formal"), os.path.join(P, "content")]
STR_RE = re.compile(r'"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'')


def gd_strings(text):
    out = []
    for line in text.splitlines():
        # drop comments that are outside string literals
        buf, i, q = [], 0, None
        while i < len(line):
            c = line[i]
            if q:
                buf.append(c)
                if c == "\\" and i + 1 < len(line):
                    buf.append(line[i + 1]); i += 2; continue
                if c == q:
                    q = None
            else:
                if c == "#":
                    break
                if c in "\"'":
                    q = c
                buf.append(c)
            i += 1
        for m in STR_RE.finditer("".join(buf)):
            out.append(m.group(1) if m.group(1) is not None else m.group(2))
    return out


def json_strings(o, acc):
    if isinstance(o, str):
        acc.append(o)
    elif isinstance(o, list):
        for x in o: json_strings(x, acc)
    elif isinstance(o, dict):
        for k, v in o.items():
            acc.append(k); json_strings(v, acc)


strings_set, all_set, files = {}, {}, []
for r in roots:
    for d, _dirs, fs in os.walk(r):
        for f in sorted(fs):
            p = os.path.join(d, f)
            if not (f.endswith(".gd") or f.endswith(".json")):
                continue
            rel = os.path.relpath(p, P)
            text = open(p, encoding="utf-8").read()
            files.append(rel)
            for ch in text:
                if ord(ch) > 0x7E:
                    all_set.setdefault(ch, rel)
            lits = gd_strings(text) if f.endswith(".gd") else []
            if f.endswith(".json"):
                json_strings(json.loads(text), lits)
            for s in lits:
                for ch in s:
                    if ord(ch) >= 0x20:
                        strings_set.setdefault(ch, rel)


def desc(ch):
    return {"char": ch, "cp": "U+%04X" % ord(ch), "name": unicodedata.name(ch, "?"), "first_file": None}


def pack(dct):
    out = []
    for ch in sorted(dct):
        e = desc(ch); e["first_file"] = dct[ch]; out.append(e)
    return out


res = {
    "files_scanned": files,
    "strings": pack(strings_set),
    "all_non_ascii": pack(all_set),
}
res["strings_non_ascii_count"] = sum(1 for e in res["strings"] if ord(e["char"]) > 0x7E)
res["strings_ascii_count"] = sum(1 for e in res["strings"] if ord(e["char"]) <= 0x7E)
res["strings_han_count"] = sum(1 for e in res["strings"] if "CJK UNIFIED" in e["name"])
res["all_non_ascii_count"] = len(res["all_non_ascii"])
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1)
print("files", len(files), "strings chars", len(res["strings"]), "non-ascii", res["strings_non_ascii_count"],
      "han", res["strings_han_count"], "all non-ascii", res["all_non_ascii_count"])
print("non-Han non-ASCII in strings:", "".join(e["char"] for e in res["strings"] if ord(e["char"]) > 0x7E and "CJK UNIFIED" not in e["name"]))
