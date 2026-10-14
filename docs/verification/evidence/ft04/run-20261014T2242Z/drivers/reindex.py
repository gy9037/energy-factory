import hashlib, os, sys

# usage: reindex.py <ev dir> -- rewrite INDEX-SHA256SUMS.txt only (same format as summ.py's index section)
EV = sys.argv[1]
idx = []
for root, _, fs in os.walk(EV):
    for f in fs:
        p = os.path.join(root, f)
        r = os.path.relpath(p, EV)
        if r == "INDEX-SHA256SUMS.txt":
            continue
        idx.append("%s  %s" % (hashlib.sha256(open(p, "rb").read()).hexdigest(), r))
idx.sort(key=lambda x: x.split("  ", 1)[1])
open(os.path.join(EV, "INDEX-SHA256SUMS.txt"), "w").write("\n".join(idx) + "\n")
print("index entries:", len(idx))
