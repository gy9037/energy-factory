#!/usr/bin/env python3
"""Batch6: like FL extract_chars.py, but decodes GDScript \\uXXXX / \\UXXXXXX escapes and also scans tests-free
src/formal *.gd + content *.json; reports chars missing from the cmap (Cf format chars listed separately).
Usage: python3 -I scan_chars_escapes.py P_ROOT OTF_INFO_JSON OUT_JSON"""
import json, os, re, sys, unicodedata
P, INFO, OUT = sys.argv[1:4]
info = json.load(open(INFO))
STR_RE = re.compile(r'"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'')
ESC = re.compile(r'\\u([0-9a-fA-F]{4})|\\U([0-9a-fA-F]{6})')
def dec(s): return ESC.sub(lambda m: chr(int(m.group(1) or m.group(2), 16)), s)
chars = {}
for r in ("src/formal", "content"):
    for d, _, fs in os.walk(os.path.join(P, r)):
        for f in sorted(fs):
            p = os.path.join(d, f); rel = os.path.relpath(p, P)
            if f.endswith(".gd"):
                for ln, line in enumerate(open(p, encoding="utf-8"), 1):
                    code = line
                    # strip trailing comment outside strings (simple state machine)
                    q = None; out = []
                    i = 0
                    while i < len(code):
                        c = code[i]
                        if q:
                            out.append(c)
                            if c == "\\" and i + 1 < len(code): out.append(code[i+1]); i += 2; continue
                            if c == q: q = None
                        else:
                            if c == "#": break
                            if c in "\"'": q = c
                            out.append(c)
                        i += 1
                    for m in STR_RE.finditer("".join(out)):
                        for ch in dec(m.group(1) if m.group(1) is not None else m.group(2)):
                            if ord(ch) >= 0x20: chars.setdefault(ch, "%s:%d" % (rel, ln))
            elif f.endswith(".json"):
                def walk(o):
                    if isinstance(o, str):
                        for ch in o:
                            if ord(ch) >= 0x20: chars.setdefault(ch, rel)
                    elif isinstance(o, list):
                        for x in o: walk(x)
                    elif isinstance(o, dict):
                        for k, v in o.items(): walk(k); walk(v)
                walk(json.load(open(p, encoding="utf-8")))
res = {"chars": len(chars), "fonts": {}}
for font, v in info.items():
    if "Bold" in font: continue
    cps = set(v["cmap_codepoints"])
    miss = [{"char": c, "cp": "U+%04X" % ord(c), "name": unicodedata.name(c, "?"), "cat": unicodedata.category(c), "first": chars[c]} for c in sorted(chars) if ord(c) not in cps]
    res["fonts"][font] = {"missing_visible": [m for m in miss if m["cat"] != "Cf"], "missing_format_Cf": [m for m in miss if m["cat"] == "Cf"]}
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
