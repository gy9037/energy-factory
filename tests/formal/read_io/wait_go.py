"""Ordinary-shell C controller: wait first, one nonroot go, then offline analyze.

Never starts sudo/fs_usage or handles a password. Start C before preparing B.
The 90-second milestone proves this controller is live before B is prefilled.
"""
import argparse
import datetime as dt
import importlib.util
import json
import os
from pathlib import Path
import shlex
import subprocess as sp
import time

spec=importlib.util.spec_from_file_location('read_io_operator_driver',Path(__file__).with_name('driver.py'))
driver=importlib.util.module_from_spec(spec); spec.loader.exec_module(driver)


def related_tracers(rows,pid):
    matches=[]
    for line in rows.splitlines():
        fields=line.strip().split(None,2)
        if len(fields)!=3 or fields[1]!='0': continue
        if fields[2].split(None,1)[0] not in ('fs_usage','/usr/bin/fs_usage'): continue
        try: args=shlex.split(fields[2])
        except ValueError: raise AssertionError('Unparseable root fs_usage argv')
        args[0]='/usr/bin/fs_usage'
        if str(pid) in args[1:]:
            matches.append(dict(tracer_pid=int(fields[0]),uid=0,argv=args,
                                exact=args==driver.TRACE_ARGS+[str(pid)]))
    return matches


def poll_deadline(ready_wall,now_wall):
    return min(now_wall+driver.BOOT_WAIT_SECONDS,ready_wall+driver.BOOT_WAIT_SECONDS-1)


def run_controller(run):
    assert os.geteuid()!=0, 'C must be an ordinary user shell'
    assert run.is_absolute() and run==run.resolve()
    assert (run/'source'/driver.REL/'wait_go.py').read_bytes()==Path(__file__).read_bytes(), 'Fixed controller source required'
    ready,process,manifest=driver.target(run)
    assert ready['state']=='WAIT_BOOT_GO'
    assert not (run/'go.json').exists() and not (run/'tracer.json').exists()
    audit=run.with_name(run.name+'-preflight'); assert audit.is_dir()
    pid=process['pid']; started=time.monotonic()
    deadline=poll_deadline(ready['clock']['lo_us']/1e6,time.time())
    assert deadline-time.time()>100, 'Insufficient A window; preserve, use a fresh authorized run'
    def write(name,value): driver.write(audit/name,value)
    def finish(status,**detail):
        write('operator-C-result.json',dict(status=status,wall_utc=dt.datetime.now(dt.timezone.utc).isoformat(),**detail))
        print(status,detail,flush=True)
        return 0 if status=='ANALYZED' else 1
    def execute(step):
        argv=['python3','-B',str(Path(__file__).with_name('driver.py')),step,'--run',str(run)]
        began=time.time()
        result=sp.run(argv,cwd=driver.ROOT,stdin=sp.DEVNULL,capture_output=True,timeout=30)
        for suffix,data in [('stdout.txt',result.stdout),('stderr.txt',result.stderr)]:
            with (audit/('operator-C-'+step+'-'+suffix)).open('xb') as f:f.write(data)
        write('operator-C-'+step+'-result.json',dict(argv=argv,uid=os.getuid(),exit=result.returncode,started_wall=began,ended_wall=time.time()))
        print(step,result.returncode,result.stdout.decode(errors='backslashreplace'),result.stderr.decode(errors='backslashreplace'),flush=True)
        return result.returncode
    write('operator-C-start.json',dict(pid=pid,nonce=manifest['nonce'],uid=os.getuid(),deadline_wall=deadline,
                                      poll_limit_s=driver.BOOT_WAIT_SECONDS,minimum_before_B_s=90,starts_root_tracer=False))
    print('POLLING C ACTIVE: do not prefill B before operator-C-90s.json; no root command started',flush=True)
    milestone=False; heartbeat=0; polls=0
    while time.time()<deadline:
        polls+=1
        state=driver.read(run/'ready.json')
        if state['pid']!=pid or state['nonce']!=manifest['nonce'] or state['state']!='WAIT_BOOT_GO' or (run/'game-exit.json').exists():
            return finish('FAIL_BEFORE_GO',ready=state,polls=polls)
        elapsed=time.monotonic()-started
        if elapsed>90 and not milestone:
            write('operator-C-90s.json',dict(pid=pid,nonce=manifest['nonce'],elapsed_s=elapsed,deadline_wall=deadline,
                                          remaining_s=deadline-time.time(),state='POLLING'))
            milestone=True; print('POLLING >90s CONFIRMED: B may now be prepared, not submitted by assistant',flush=True)
        rows=sp.check_output(['ps','-ww','-axo','pid=,uid=,command='],text=True)
        matches=related_tracers(rows,pid)
        if len(matches)>1 or any(not item['exact'] for item in matches):
            return finish('FAIL_IDENTITY',matches=matches,polls=polls)
        if (run/'trace.txt').is_file() and len(matches)==1:
            write('operator-C-detected-tracer.json',dict(matches=matches,polls=polls,wall=time.time()))
            if execute('go')!=0: return finish('FAIL_GO',polls=polls)
            break
        if elapsed-heartbeat>=10:
            print('POLLING',dict(elapsed_s=round(elapsed,1),remaining_s=round(deadline-time.time(),1),
                                 trace_exists=(run/'trace.txt').is_file(),exact_tracers=len(matches)),flush=True)
            heartbeat=elapsed
        time.sleep(.25)
    else:
        return finish('FAIL_TIMEOUT_NO_GO',polls=polls,trace_exists=(run/'trace.txt').exists())
    print('GO once succeeded; awaiting A/protection/tracer shutdown before offline analyze',flush=True)
    end=time.monotonic()+95
    while time.monotonic()<end:
        if (run/'game-exit.json').is_file() and (run/'protection-result.json').is_file(): break
        time.sleep(.5)
    else: return finish('PARTIAL_WAIT_A',reason='No end/protection in 95s; no root process stopped')
    if execute('analyze')!=0: return finish('FAIL_ANALYZE')
    return finish('ANALYZED',final=driver.read(run/'final.json'))


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__); ap.add_argument('--run',required=True,type=Path)
    raise SystemExit(run_controller(ap.parse_args().run))
