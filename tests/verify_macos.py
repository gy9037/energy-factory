"""Runs an exported GUI process in a new test save directory, never a user save."""
import datetime, hashlib, json, pathlib, subprocess, tempfile, time
ROOT = pathlib.Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / 'docs/verification/evidence' / ('mac-' + datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'))
EVIDENCE.mkdir()
EXE = ROOT / 'builds/macos/unpacked/Energy Factory P0.app/Contents/MacOS/Energy Factory P0'
save_dir = pathlib.Path(tempfile.mkdtemp(prefix='energy-factory-p0-'))
result = {'started': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'headless': False,
          'executable_sha256': hashlib.sha256(EXE.read_bytes()).hexdigest(), 'runs': []}

def read_save():
    envelope = json.loads((save_dir / 'save.json').read_text())
    assert hashlib.sha256(envelope['payload'].encode()).hexdigest() == envelope['checksum']
    return json.loads(envelope['payload'])

def run(label, seconds, build=False, kill=False):
    args = [str(EXE), '--', f'--verification-dir={save_dir}', f'--verification-seconds={seconds}']
    if build:
        args.append('--verification-build')
    start = time.monotonic()
    with (EVIDENCE / f'{label}.log').open('w') as stream:
        p = subprocess.Popen(args, stdout=stream, stderr=subprocess.STDOUT)
        if kill:
            time.sleep(18)
            p.kill()
        p.wait(timeout=seconds + 30)
    snapshot = read_save()
    (EVIDENCE / f'{label}-save.json').write_text(json.dumps(snapshot, indent=2))
    result['runs'].append({'label': label, 'elapsed_wall_seconds': time.monotonic() - start,
                           'exit': p.returncode, 'state': snapshot['state'],
                           'anchor': snapshot['utc_anchor'], 'revision': snapshot['revision']})
    if not kill:
        assert p.returncode == 0
    return snapshot

try:
    a = run('mac-five-minute', 300, build=True)
    (EVIDENCE / 'mac-five-minute.png').write_bytes((save_dir / 'verification.png').read_bytes())
    assert a['state'] == {'ticks': 300, 'coins': 960, 'energy': 300, 'sold': 900, 'built': True}
    time.sleep(2)
    b = run('mac-reopen-sixty', 60)
    assert b['state']['ticks'] == 360 and b['state']['coins'] == 1140
    c = run('mac-force-close', 120, kill=True)
    assert c['state']['ticks'] == 375
    d = run('mac-force-recovery', 2)
    assert d['state']['ticks'] == 377 and d['state']['coins'] == 1191
    result['result'] = 'pass'
finally:
    result['finished'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    (EVIDENCE / 'mac-runtime.json').write_text(json.dumps(result, indent=2))
print(json.dumps(result))
