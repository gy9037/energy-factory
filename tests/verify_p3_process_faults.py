"""Real self-owned GUI SIGKILL and held-file test on macOS; no permission changes."""
import datetime, hashlib, json, pathlib, subprocess, time
root=pathlib.Path(__file__).resolve().parents[1]
e=root/'docs/verification/evidence/p3'/datetime.datetime.now(datetime.timezone.utc).strftime('fault-%Y%m%dT%H%M%SZ')
e.mkdir(); save=e/'save'
exe=root/'builds/macos/p3/Energy Factory P3.app/Contents/MacOS/Energy Factory P3'
r={'binarySHA256':hashlib.sha256(exe.read_bytes()).hexdigest(),'runs':[]}
def launch(label,seconds):
    log=(e/(label+'.log')).open('w')
    p=subprocess.Popen([str(exe),'--',f'--verification-dir={save}',f'--verification-seconds={seconds}'],stdout=log,stderr=subprocess.STDOUT)
    return p,log
def snapshot(label):
    raw=(save/'save.json').read_bytes(); (e/(label+'.json')).write_bytes(raw)
    env=json.loads(raw);assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
    return json.loads(env['payload'])
try:
    p,log=launch('kill',120); started=time.monotonic()
    time.sleep(24)
    before=snapshot('before-kill');p.kill();p.wait(timeout=10);log.close()
    r['runs'].append({'phase':'actual-SIGKILL','pid':p.pid,'exit':p.returncode,'wall':time.monotonic()-started,'checkpoint':before})
    assert p.returncode==-9
    # Keep actual old inode open throughout replacement. POSIX permits rename;
    # this is not evidence of Windows sharing-denial behavior.
    with (save/'save.json').open('rb') as held:
        p,log=launch('held-file-reopen',10);p.wait(timeout=90);log.close()
        assert p.returncode==0
        after=snapshot('after-reopen')
        held.seek(0);assert json.loads(held.read())['checksum']==json.loads((e/'before-kill.json').read_text())['checksum']
    assert after['state']['game']['core']['ticks']>before['state']['game']['core']['ticks']
    assert after['report']['processed_seconds']<=15
    r['runs'].append({'phase':'held-file-reopen','pid':p.pid,'exit':p.returncode,'checkpoint':after})
    r['status']='pass';r['limitations']='Empty fixture; macOS held inode permits rename. Read-only/ENOSPC are separate injections, not actual filesystem faults.'
finally:
    (e/'result.json').write_text(json.dumps(r,indent=2));print(str(e))
