#!/usr/bin/env python3
"""Batch6: windowed cold-start / help timing, N runs per runtime. Measures process spawn -> first drawn frame (wall
clock, unix time printed by the probe) and the probe's own timings. Usage: python3 -I perf_run.py OUT_JSON RUNS RT..."""
import json, os, subprocess, sys, time, shutil
ENGINE = "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
out, runs, rts = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
res = {"engine": ENGINE, "runs": []}
for i in range(runs):
    for rt in rts:
        d = f"/tmp/r9g14b6-perfdir-{os.path.basename(rt)}-{i}"
        shutil.rmtree(d, ignore_errors=True)
        env = dict(os.environ, HOME=rt + ".home", XDG_CONFIG_HOME=rt + ".home/.config", XDG_DATA_HOME=rt + ".home/.local/share", XDG_CACHE_HOME=rt + ".home/.cache")
        t_spawn = time.time()
        p = subprocess.run([ENGINE, "--path", rt, "--resolution", "1280x720", "--script", "perf_probe.gd", "++", "--dir=" + d], cwd=rt, env=env, capture_output=True, text=True, timeout=300)
        t_exit = time.time()
        line = next((l for l in p.stdout.splitlines() if l.startswith("PERF ")), None)
        rec = {"runtime": rt, "run": i, "exit": p.returncode, "process_wall_s": round(t_exit - t_spawn, 3)}
        if line:
            j = json.loads(line[5:]); rec.update(j)
            rec["spawn_to_first_draw_ms"] = round((j["unix_first_draw"] - t_spawn) * 1000, 1)
        else:
            rec["stdout_tail"] = p.stdout[-800:]; rec["stderr_tail"] = p.stderr[-800:]
        res["runs"].append(rec); print(json.dumps({k: rec.get(k) for k in ["runtime", "run", "exit", "spawn_to_first_draw_ms", "init_to_first_draw_ms", "default_font"]}), {k: rec.get(k, {}).get("open_to_drawn_ms") for k in ["H02_first", "H02_second", "H05_first"]}, flush=True)
json.dump(res, open(out, "w"), indent=1)
