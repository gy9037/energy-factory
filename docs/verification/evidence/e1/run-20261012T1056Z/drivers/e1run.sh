#!/bin/bash
# Usage: e1run.sh <case-dir-name> <label> <seconds> [extra engine args...]
# Launches the fixed exported binary with an independent verification dir under $VD/<case>/<label>,
# records argv/pid/times/exit and default-user-dir metadata before/after into $EV/<case>/<label>/.
source /tmp/e1env.sh
CASE="$1"; LABEL="$2"; SECS="$3"; shift 3
D="$VD/$CASE/$LABEL"; E="$EV/$CASE/$LABEL"
mkdir -p "$D/save" "$E"
meta() { find "$DEFAULT_USER" -maxdepth 3 \( -name save.json -o -name backup.json -o -name '*.tmp' \) -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | sed "s|$DEFAULT_USER|<default>|" | sort; }
meta > "$E/default-save-meta-before.txt"
ARGV=("$BIN" "$@" --log-file "$D/engine.log" -- "--verification-dir=$D/save" "--verification-seconds=$SECS")
printf '%s\n' "${ARGV[@]}" > "$E/argv.txt"
START=$(python3 -c 'import time;print(time.time())')
"${ARGV[@]}" > "$D/stdout.log" 2>&1 &
PID=$!
echo "$PID" > "$E/pid.txt"
wait $PID; CODE=$?
END=$(python3 -c 'import time;print(time.time())')
meta > "$E/default-save-meta-after.txt"
python3 - "$E" "$D" "$START" "$END" "$CODE" "$PID" <<'PY'
import json,sys,hashlib,os
e,d,s,t,code,pid=sys.argv[1:]
files={}
for root,_,names in os.walk(d):
    for n in sorted(names):
        p=os.path.join(root,n);files[os.path.relpath(p,d)]={"bytes":os.path.getsize(p),"sha256":hashlib.sha256(open(p,'rb').read()).hexdigest()}
same=open(os.path.join(e,'default-save-meta-before.txt')).read()==open(os.path.join(e,'default-save-meta-after.txt')).read()
json.dump({"pid":int(pid),"exit":int(code),"start_unix":float(s),"end_unix":float(t),"wall":float(t)-float(s),
  "verification_dir":d,"files":files,"default_save_files_unchanged":same},open(os.path.join(e,'run.json'),'w'),ensure_ascii=False,indent=1)
print(json.dumps({"exit":int(code),"wall":round(float(t)-float(s),2),"default_unchanged":same,"files":sorted(files)},ensure_ascii=False))
PY
