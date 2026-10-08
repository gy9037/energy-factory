"""Targeted GUI close/reopen after test-only save fault injection change."""
import datetime, hashlib, json, pathlib, subprocess, tempfile, time
root = pathlib.Path(__file__).resolve().parents[1]
out = root / 'docs/verification/evidence' / ('mac-short-' + datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'))
out.mkdir()
exe = root / 'builds/macos/unpacked/Energy Factory P0.app/Contents/MacOS/Energy Factory P0'
save = pathlib.Path(tempfile.mkdtemp(prefix='energy-p0-short-'))
result = {'executableSHA256': hashlib.sha256(exe.read_bytes()).hexdigest(), 'headless': False, 'runs': []}
for name, seconds, build in [('first', 20, True), ('reopen', 3, False)]:
    args = [str(exe), '--', f'--verification-dir={save}', f'--verification-seconds={seconds}']
    if build:
        args.append('--verification-build')
    start = time.monotonic()
    with (out / f'{name}.log').open('w') as log:
        proc = subprocess.run(args, stdout=log, stderr=subprocess.STDOUT, timeout=seconds + 30)
    assert proc.returncode == 0
    envelope = json.loads((save / 'save.json').read_text())
    assert hashlib.sha256(envelope['payload'].encode()).hexdigest() == envelope['checksum']
    payload = json.loads(envelope['payload'])
    ticks = 20 if name == 'first' else 23
    assert payload['state']['ticks'] == ticks and payload['state']['coins'] == 60 + 3*ticks
    result['runs'].append({'name': name, 'wallSeconds': time.monotonic()-start, 'snapshot': payload})
    (out / f'{name}-save.json').write_text(json.dumps(payload, indent=2))
result['result'] = 'pass-short-only-not-five-minutes'
(out / 'result.json').write_text(json.dumps(result, indent=2))
print(json.dumps({'out': str(out), 'result': result['result'], 'runs': result['runs']}))
