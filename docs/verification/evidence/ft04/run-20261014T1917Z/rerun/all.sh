#!/bin/bash
# usage: all.sh <ROOT>  -- every mode in order (source modes first: the first --path run imports the snapshot)
set -u
ROOT="$1"
bash /tmp/ft03/defstat.sh rv-rerun-before
for m in probes-source probes-package control/probes-package-2253b74 ft03-model-source ft03-model-package ft04-model-source ft04-model-package; do
	echo "== $(date '+%H:%M:%S') $m"
	python3 -B "$ROOT/run-rv.py" "$ROOT" "$m"
	echo "rc=$?"
done
bash /tmp/ft03/defstat.sh rv-rerun-after
