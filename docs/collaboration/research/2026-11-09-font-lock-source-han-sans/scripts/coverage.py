#!/usr/bin/env python3
"""Compare product character sets with each font's cmap. Usage: python3 -I coverage.py OTF_INFO_JSON CHARS_JSON OUT_JSON"""
import json, sys

info = json.load(open(sys.argv[1]))
chars = json.load(open(sys.argv[2]))
res = {}
for font, v in info.items():
    cps = set(v["cmap_codepoints"])
    r = {}
    for setname in ("strings", "all_non_ascii"):
        miss = [e for e in chars[setname] if ord(e["char"]) not in cps]
        r[setname] = {"checked": len(chars[setname]), "missing_count": len(miss), "missing": miss}
    ascii_print = [c for c in range(0x20, 0x7F) if c not in cps]
    r["ascii_0x20_0x7E_missing"] = ["U+%04X" % c for c in ascii_print]
    extra = "0123456789,.%+-−()（）→←↑↓✓✗△▲▼▶×÷℃°·…—–“”‘’、。，：；！？［］【】《》～￥¥$€"
    r["extra_probe_missing"] = [c for c in extra if ord(c) not in cps]
    res[font] = r
    print(font, "strings missing", r["strings"]["missing_count"], "/", r["strings"]["checked"],
          "| all_non_ascii missing", r["all_non_ascii"]["missing_count"], "/", r["all_non_ascii"]["checked"],
          "| ascii missing", r["ascii_0x20_0x7E_missing"], "| extra probe missing", r["extra_probe_missing"])
    for e in r["all_non_ascii"]["missing"]:
        print("   missing", e["cp"], e["char"], e["name"], e["first_file"])
json.dump(res, open(sys.argv[3], "w"), ensure_ascii=False, indent=1)
