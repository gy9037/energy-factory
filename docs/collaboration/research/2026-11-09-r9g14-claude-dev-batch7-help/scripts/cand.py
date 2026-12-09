#!/usr/bin/env python3
"""Batch7: build /tmp runtime probe/cand.json from (label, paragraph) variants and run probe/cand.gd."""
import json, re, subprocess, sys
P = "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2"
O = "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch7-help"
RT = "/tmp/r9g14b7-rt"
def bodies():
    s = open(P + "/src/formal/ui/help_panel.gd", encoding="utf-8").read()
    out = {}
    for m in re.finditer(r'"(H\d\d)": "((?:[^"\\]|\\.)*)"', s[s.index("const BODIES"):s.index("const ANCHORS")]):
        out[m.group(1)] = re.sub(r"\\u([0-9a-fA-F]{4})", lambda x: chr(int(x.group(1), 16)), m.group(2)).replace("\\n", "\n").replace('\\"', '"')
    return out
def run(cands):
    json.dump(cands, open(RT + "/probe/cand.json", "w"), ensure_ascii=False)
    subprocess.run(["cp", O + "/probe/cand.gd", RT + "/probe/"])
    r = subprocess.run(["zsh", O + "/scripts/gd.sh", RT, "--script", "probe/cand.gd"], capture_output=True, text=True)
    for l in r.stdout.splitlines():
        if l.startswith(("OK", "BAD")) or "ERROR" in l: print(l)
if __name__ == "__main__":
    B = bodies()
    exec(open(sys.argv[1], encoding="utf-8").read())
