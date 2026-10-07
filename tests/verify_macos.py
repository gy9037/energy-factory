"""Runs an exported GUI process in a new test save directory, never a user save."""
import datetime, hashlib, json, pathlib, subprocess, tempfile, time
ROOT = pathlib.Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / 'docs/verification/evidence' / ('mac-' + datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'))
EVIDENCE.mkdir()
EXE = ROOT / 'builds/macos/unpacked/Energy Factory P0.app/Contents/MacOS/Energy Factory P0'
save_dir = pathlib.Path(tempfile.mkdtemp(prefix='energy-factory-p0-'))
result = {'started': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'headless': False,
          'executable_sha256': hashlib.sha256(EXE.read_bytes()).hexdigest(),
          'archive_sha256': hashlib.sha256((ROOT / 'builds/macos/EnergyFactory.zip').read_bytes()).hexdigest(),
          'game_source_commit': 'a8f4c2a59b7ec23e2bb53f2b631c6cfcea9525b4',
          'test_save_directory': str(save_dir), 'runs': []}
assert result['executable_sha256'] == '93ac5519181bf4c7a5d14199c6575c2708716644b14447b62e913317590b6eb5'
assert result['archive_sha256'] == '66c154eb7d7d17f96a476a3bfe6b4149da2ac89c48bf841426cfe3a004c18f4a'

def read_save():
    envelope = json.loads((save_dir / 'save.json').read_text())
    assert hashlib.sha256(envelope['payload'].encode()).hexdigest() == envelope['checksum']
    return json.loads(envelope['payload'])

def run(label, seconds, build=False, kill=False):
    args = [str(EXE), '--', f'--verification-dir={save_dir}', f'--verification-seconds={seconds}']
    if build:
        args.append('--verification-build')
    start = time.monotonic()
    utc_start = datetime.datetime.now(datetime.timezone.utc).isoformat()
    with (EVIDENCE / f'{label}.log').open('w') as stream:
        p = subprocess.Popen(args, stdout=stream, stderr=subprocess.STDOUT)
        try:
            if kill:
                time.sleep(18)
                p.kill()
            p.wait(timeout=seconds + 30)
        finally:
            if p.poll() is None:
                p.kill()
                p.wait(timeout=10)
    elapsed = time.monotonic() - start
    utc_end = datetime.datetime.now(datetime.timezone.utc).isoformat()
    snapshot = read_save()
    (EVIDENCE / f'{label}-envelope.json').write_bytes((save_dir / 'save.json').read_bytes())
    (EVIDENCE / f'{label}-save.json').write_text(json.dumps(snapshot, indent=2))
    result['runs'].append({'label': label, 'elapsed_wall_seconds': elapsed,
                           'utc_start': utc_start, 'utc_end': utc_end, 'pid': p.pid,
                           'exit': p.returncode, 'state': snapshot['state'],
                           'anchor': snapshot['utc_anchor'], 'revision': snapshot['revision']})
    if not kill:
        assert p.returncode == 0
        assert elapsed >= seconds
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
except Exception as exc:
    result['result'] = 'failed'
    result['error'] = str(exc)
    raise
finally:
    result['finished'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    (EVIDENCE / 'mac-runtime.json').write_text(json.dumps(result, indent=2))
print(json.dumps(result))
