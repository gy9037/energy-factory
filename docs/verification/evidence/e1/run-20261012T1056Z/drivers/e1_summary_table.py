import json, os, glob, hashlib, datetime, re, sys
os.chdir(sys.argv[1])
def t(x):
    try:
        return datetime.datetime.fromtimestamp(float(x)).strftime("%H:%M:%S")
    except Exception:
        return str(x)
for rj in sorted(glob.glob("*/*/run.json")):
    d = os.path.dirname(rj)
    try:
        r = json.load(open(rj))
    except Exception as e:
        print(d, "BAD", e)
        continue
    st = r.get("start_unix", r.get("start"))
    en = r.get("end_unix", r.get("end"))
    ex = r.get("exit", r.get("exit_code"))
    res = ""
    so = os.path.join(d, "stdout.log")
    if os.path.exists(so):
        txt = open(so, errors="replace").read()
        m = re.findall(r"E1RESULT[^\n]*|P\d\w*_RESULT[^\n]*", txt)
        res = " | ".join(m[-1:]) if m else ""
        res += "  [P%d/F%d]" % (txt.count("E1CHK PASS"), txt.count("E1CHK FAIL"))
    outs = glob.glob(os.path.join(d, "out", "*_result.json"))
    sha = hashlib.sha256(open(outs[0], "rb").read()).hexdigest()[:8] if outs else "-"
    print("%-52s %s-%s exit=%s %s %s" % (d, t(st), t(en), ex, sha, res[:140]))
