"""Real GUI closure/revisit recorder. No virtual clock or accelerated sleep."""
import datetime, hashlib, json, pathlib, subprocess, time, os, sys

root = pathlib.Path(__file__).resolve().parents[1]
evidence = root / 'docs/verification/evidence/p3' / datetime.datetime.now(datetime.timezone.utc).strftime('mac-%Y%m%dT%H%M%SZ')
evidence.mkdir()
save = evidence / 'save'
exe = root / 'builds/macos/p3/Energy Factory P3.app/Contents/MacOS/Energy Factory P3'
wait_seconds = int(sys.argv[1]) if len(sys.argv)>1 else 1801
report = {'binarySHA256': hashlib.sha256(exe.read_bytes()).hexdigest(), 'sourceHead': subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(), 'recorderPID':os.getpid(), 'waitSeconds':wait_seconds, 'runs': [], 'fixture': 'natural empty new save; time persistence only, not production coverage'}

def run(label):
    started = time.monotonic()
    with (evidence / (label + '.log')).open('w') as log:
        proc = subprocess.Popen([str(exe), '--', f'--verification-dir={save}', '--verification-seconds=10'], stdout=log, stderr=subprocess.STDOUT)
        try:
            proc.wait(timeout=60)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()
    assert proc.returncode == 0
    text = (evidence / (label + '.log')).read_text()
    assert 'ERROR:' not in text and 'P3_CAPTURE result=0' in text and 'P3_EXIT' in text
    raw = (save / 'save.json').read_bytes()
    envelope = json.loads(raw)
    assert hashlib.sha256(envelope['payload'].encode()).hexdigest() == envelope['checksum']
    payload = json.loads(envelope['payload'])
    (evidence / (label + '-envelope.json')).write_bytes(raw)
    (evidence / (label + '.png')).write_bytes((save / 'viewport.png').read_bytes())
    report['runs'].append({'label': label, 'pid': proc.pid, 'exit': proc.returncode, 'wallSeconds': time.monotonic()-started, 'payload': payload})

try:
    run('initial')
    closed = time.monotonic()
    report['closedUTC'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    report['dueUTC'] = (datetime.datetime.now(datetime.timezone.utc)+datetime.timedelta(seconds=wait_seconds)).isoformat()
    report['status'] = 'waiting-real-wall-clock'
    (evidence / 'result.json').write_text(json.dumps(report, indent=2))
    time.sleep(wait_seconds)
    report['closedWallSeconds'] = time.monotonic()-closed
    run('reopen')
    assert report['runs'][-1]['payload']['report']['processed_seconds'] >= min(wait_seconds,28800)
    report['status'] = 'real-revisit-pass'
except Exception as exc:
    report['status'] = 'failed'
    report['error'] = repr(exc)
    raise
finally:
    report['recordedUTC'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    (evidence / 'result.json').write_text(json.dumps(report, indent=2))
    print(json.dumps({'evidence': str(evidence), 'status': report['status']}))
