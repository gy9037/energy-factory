"""Nonroot operator harness. It never invokes sudo/fs_usage, changes privileges or signs code.

prepare/check/launch/status/go/abort/analyze are explicit, separate steps. launch is
foreground; a human starts the printed exact sole-PID tracer in another terminal.
"""
import argparse
import datetime as dt
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import pwd
import re
import secrets
import shlex
import shutil
import signal
import subprocess as sp
import sys
import tarfile
import time

ROOT = Path(__file__).resolve().parents[3]
REL = 'tests/formal/read_io'
BASE = '88eb781128dbb8a40ae64426c79bc59883eee646'
GUARD_SHA = '9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330'
PRODUCT = ['src/formal', 'content', 'assets/formal', 'project.godot', 'formal_main.tscn', 'export_presets.cfg']
FIXED = ['project.godot', 'formal_main.tscn', 'src/formal', 'content', 'assets/formal', 'tests/formal']
TRACE_ARGS = ['/usr/bin/fs_usage', '-w', '-f', 'filesys', '-f', 'network', '-t', '60']
BOOT_WAIT_SECONDS = 1800
LAUNCH_WATCHDOG_SECONDS = 2000


def digest(path):
    h = hashlib.sha256()
    with Path(path).open('rb') as f:
        for chunk in iter(lambda: f.read(1048576), b''): h.update(chunk)
    return h.hexdigest()


def read(path):
    return json.loads(Path(path).read_text())


def write(path, value, *, ascii_only=False):
    """Exclusive output; ready is owned solely by Godot, never overwritten here."""
    with Path(path).open('x') as f: json.dump(value, f, ensure_ascii=ascii_only, indent=2); f.write('\n')


def signal_file(path, value):
    assert not path.exists(), 'Do not overwrite an old handshake'
    temp = path.with_suffix('.tmp')
    write(temp, value); temp.rename(path)


def git(*args, binary=False):
    return sp.check_output(['git', *args], cwd=ROOT, text=not binary)


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
    return module


def metadata(paths):
    # Contents of real default save directories are NEVER opened/read/hashed.
    result = {}
    for label in paths:
        p = Path(label)
        result[label] = None if not os.path.lexists(p) else {
            str(q.relative_to(p)): dict(mode=(s := q.lstat()).st_mode, size=s.st_size,
                                        mtime_ns=s.st_mtime_ns, inode=s.st_ino, nlink=s.st_nlink)
            for q in [p]+(sorted(p.rglob('*')) if p.is_dir() and not p.is_symlink() else [])}
    return result


def mutex():
    rows = sp.check_output(['ps', '-axo', 'pid=,command='], text=True).splitlines()
    return [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST', r)
            and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode(?:2-bin)?|.*?claude) ', r)]


def gate(run, label):
    rows = mutex(); write(run/(label+'-mutex.json'), dict(games=rows, clear=not rows))
    assert not rows, 'Mutual exclusion conflict: do not launch'


def original_guard(run):
    p = run/'launch_guard.py'
    assert digest(p) == GUARD_SHA
    return load_module('read_io_original_guard', p)


def prepare(run, source):
    assert os.geteuid() != 0, 'Run driver as normal user, never with sudo'
    assert not run.exists(), 'New directory required; preserve previous evidence'
    assert run.parent == (ROOT/'docs/verification/evidence/ft08').resolve()
    assert re.fullmatch(r'run-[0-9TZ]+-read-root-io(?:-[a-z0-9-]+)?', run.name)
    head = git('rev-parse', source+'^{commit}').strip()
    assert git('diff', '--name-only', BASE, head, '--', *PRODUCT).strip() == ''
    assert git('diff', '--name-only', head, '--', *PRODUCT).strip() == ''
    # Archive committed test source; no WIP overlay or ignored source/cache scripts.
    assert git('show', head+':'+REL+'/driver.py', binary=True) == Path(__file__).read_bytes()
    assert all(x.endswith('.uid') for x in git('ls-files', '--others', '--exclude-standard', '--', *PRODUCT).splitlines())
    run.mkdir(); gate(run, 'prepare')
    snapshot = run/'source'; snapshot.mkdir()
    archive = git('archive', head, '--', *FIXED, binary=True)
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for member in tar.getmembers():
            assert not member.issym() and not member.islnk() and '..' not in Path(member.name).parts
            target = snapshot/member.name
            if member.isdir(): target.mkdir(parents=True, exist_ok=True)
            elif member.isfile():
                target.parent.mkdir(parents=True, exist_ok=True); target.write_bytes(tar.extractfile(member).read())
    engine = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve(strict=True)
    imported = snapshot/'.godot/imported'; imported.mkdir(parents=True)
    caches = [ROOT/'.godot/imported'] + [ROOT/'docs/verification/evidence/ft09'/p/'source-after/.godot/imported'
              for p in ['run-20261017T100308Z-artB', 'run-20261017T212338Z-artC', 'run-20261018T042954Z-artD']]
    bindings = []
    for imp in sorted(snapshot.rglob('*.import')):
        if not imp.name.endswith(('.png.import', '.svg.import')): continue
        found = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"', imp.read_text()); assert found, imp
        source_asset = imp.with_suffix(''); name = Path(found[1]).name
        source_md5 = hashlib.md5(source_asset.read_bytes()).hexdigest()
        for folder in caches:
            cache, md5 = folder/name, (folder/name).with_suffix('.md5')
            m = re.search(r'source_md5="([0-9a-f]+)"', md5.read_text()) if md5.is_file() and cache.is_file() else None
            if m and m[1] == source_md5: break
        else: raise AssertionError('No cache matching fixed source: '+str(imp))
        shutil.copyfile(cache, imported/name); shutil.copyfile(md5, imported/md5.name)
        bindings.append(dict(source=str(source_asset.relative_to(snapshot)), source_sha256=digest(source_asset),
                             cache=found[1], cache_sha256=digest(imported/name), source_md5=source_md5))
    guard_file = ROOT/'docs/ft02/ft02_launch_guard.py'; assert digest(guard_file) == GUARD_SHA
    shutil.copyfile(guard_file, run/'launch_guard.py')
    guard = original_guard(run)
    # Dedicated HOME in the sandbox; original guard also protects the account's real HOME defaults.
    home = run/'home'; home.mkdir()
    env = dict(os.environ, HOME=str(home), FT08_IO_ROOT=str(run), FT08_IO_NONCE=secrets.token_hex(6))
    protected = guard.default_protected(env)
    # Godot ensures user:// exists even for --check-only. Create only our fresh,
    # empty isolated defaults before the unchanged deny rules and metadata baseline.
    # Never create or modify any default directory under the real account HOME.
    for name in (guard.OWN, guard.LEGACY):
        (home/'Library/Application Support'/name).mkdir(parents=True, exist_ok=True)
    # Relocate only this fresh HOME's shader cache; save roots keep their deny rules.
    # Metadata records the link, never traverses its runtime-only target.
    shader_cache = run/'engine-cache/shader_cache'; shader_cache.mkdir(parents=True)
    shader_link = home/'Library/Application Support'/guard.OWN/'shader_cache'
    shader_link.symlink_to(shader_cache, target_is_directory=True)
    real_home = pwd.getpwuid(os.getuid()).pw_dir
    watch = [real_home+'/Library/Saved Application State/org.energylab.energyfactory.formaltest.savedState',
             real_home+'/Library/Preferences/org.energylab.energyfactory.formaltest.plist']
    profile = '(version 1)\n(allow default)\n'
    for home_root in sorted({real_home, os.environ.get('HOME', real_home)}):
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root, ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p), ensure_ascii=False)+')) ' for p in [run, engine.parents[2]])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root, ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(run), ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(snapshot), ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(snapshot/'.godot'), ensure_ascii=False)+'))))\n'
    for p in protected: profile += '(deny file-write* (subpath '+json.dumps(p, ensure_ascii=False)+'))\n'
    (run/'game-sandbox.sb').write_text(profile)
    # Compile only our own source. Neither extension is loaded by prepare.
    native = run/'native'; native.mkdir()
    compiler = sp.check_output(['/usr/bin/clang', '--version'], text=True)
    cmd = ['/usr/bin/clang', '-std=c11', '-Wall', '-Wextra', '-Werror', '-dynamiclib', '-O0',
           str(snapshot/REL/'canary.c'), '-o', str(native/'pre.dylib')]
    built = sp.run(cmd, capture_output=True, text=True, timeout=30)
    write(run/'native-build.json', dict(argv=cmd, compiler=compiler, exit=built.returncode,
                                       stdout=built.stdout, stderr=built.stderr, executed_native_control=False))
    assert built.returncode == 0, 'Native control not built; stop, no rights/signing workaround'
    shutil.copyfile(native/'pre.dylib', native/'post.dylib')
    for label in ['pre', 'post']:
        (native/(label+'.gdextension')).write_text('[configuration]\nentry_symbol = "read_io_entry"\ncompatibility_minimum = "4.3"\nreloadable = false\n\n[libraries]\nmacos.debug = "'+str(native/(label+'.dylib'))+'"\nmacos.release = "'+str(native/(label+'.dylib'))+'"\n')
    # Bind only known first-shell local resources; no entire-directory/PCK allowance.
    resource_rel = ['assets/formal/fields/F01-v006/F01-whole-day.png', 'assets/formal/fields/F02-v009/F02-whole-day.png',
                    'assets/formal/art-v004/terrain/meadow-floor-day-v004.svg',
                    'assets/formal/art-v004/terrain/rock-outcrop-day-v004.svg',
                    'assets/formal/art-v004/terrain/grass-cluster-day-v004.svg']
    allowed = []
    for rel in resource_rel:
        assert (snapshot/rel).is_file(), rel
        allowed += [str(snapshot/rel), str(snapshot/(rel+'.import'))]
        row = next(x for x in bindings if x['source'] == rel)
        allowed += [str(snapshot/row['cache'])]
    files = {str(f.relative_to(snapshot)): digest(f) for f in snapshot.rglob('*') if f.is_file() and '.godot' not in f.relative_to(snapshot).parts}
    manifest = dict(schema='read-root-io-fixed-v1', source_commit=head, product_baseline=BASE, overlay=[],
                    nonce=env['FT08_IO_NONCE'], engine=str(engine), engine_sha256=digest(engine),
                    snapshot=str(snapshot), home=str(home), protected=protected, watch=watch,
                    guard_sha256=GUARD_SHA, sandbox_sha256=digest(run/'game-sandbox.sb'), files=files,
                    import_bindings=bindings, c_resource_paths=allowed, process_names=['Godot'],
                    native_files={f.name:digest(f) for f in native.iterdir()},
                    driver_sha256=digest(Path(__file__)),
                    shader_cache=dict(link=str(shader_link), target=str(shader_cache)),
                    mode='test-only; no root tracing executed by driver')
    write(run/'fixed-input.json', manifest)
    write(run/'prepare-default-metadata.json', metadata(protected+watch))
    # Read/write boundary positive test is outside the future trace/measurement.
    boundary = run.parent/(run.name+'-home-canary'); boundary.mkdir()
    canary = boundary/'own-marker.txt'; canary.write_text('self-owned HOME sandbox boundary\n')
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor m in ["r","w"]:\n try:\n  with p.open(m) as f: f.read() if m=="r" else f.write("bad")\n except PermissionError: denied.append(m)\nassert denied==["r","w"],denied\n'
    before = digest(canary)
    cp = sp.run(['/usr/bin/sandbox-exec','-f',str(run/'game-sandbox.sb'),'/usr/bin/python3','-I','-c',code,str(canary)], capture_output=True, text=True, timeout=15)
    write(run/'home-boundary.json', dict(exit=cp.returncode, stdout=cp.stdout, stderr=cp.stderr,
                                       unchanged=before==digest(canary), pass_=cp.returncode==0 and before==digest(canary)))
    assert cp.returncode == 0 and before == digest(canary)
    # Real sandbox probe: cache alias may write, a sibling in the isolated save
    # root may not. Never probe a real account default by attempting to write it.
    code = 'import pathlib,sys; cache,save=map(pathlib.Path,sys.argv[1:]); cache.write_text("cache-only probe\\n"); denied=False\ntry:\n save.write_text("must be denied")\nexcept PermissionError: denied=True\nassert denied,"isolated default save root writable"\n'
    cp = sp.run(['/usr/bin/sandbox-exec','-f',str(run/'game-sandbox.sb'),'/usr/bin/python3','-I','-c',code,
                 str(shader_link/'operator-cache-probe.bin'),str(shader_link.parent/'operator-save-denied.bin')],
                capture_output=True,text=True,timeout=15)
    write(run/'cache-boundary.json',dict(exit=cp.returncode,stdout=cp.stdout,stderr=cp.stderr,
          cache_relocated_to=str(shader_cache),isolated_save_write_denied=not (shader_link.parent/'operator-save-denied.bin').exists(),
          pass_=cp.returncode==0 and not (shader_link.parent/'operator-save-denied.bin').exists()))
    assert read(run/'cache-boundary.json')['pass_'], 'Cache relocation/save protection probe failed'
    print('Prepared fixed source', head, '\nNo Godot or root tracer started. Next: launch in terminal A.')


def target(run):
    ready, process = read(run/'ready.json'), read(run/'game-process.json')
    m = read(run/'fixed-input.json'); pid = process['pid']
    assert ready['pid'] == pid and ready['nonce'] == m['nonce']
    start = sp.check_output(['ps','-p',str(pid),'-o','lstart='], text=True).strip()
    command = sp.check_output(['ps','-ww','-p',str(pid),'-o','command='], text=True).strip()
    uid = int(sp.check_output(['ps','-p',str(pid),'-o','uid='], text=True).strip())
    assert uid == os.getuid() and start == process['lstart']
    assert command == ' '.join(process['argv']) and command.startswith(m['engine']+' ')
    assert '--io-root='+str(run) in process['argv']
    return ready, process, m


def tracer_for(pid):
    matches = []
    for line in sp.check_output(['ps','-ww','-axo','pid=,uid=,command='], text=True).splitlines():
        fields = line.strip().split(None,2)
        if len(fields) != 3 or fields[1] != '0': continue
        if fields[2].split(None,1)[0] not in ('fs_usage','/usr/bin/fs_usage'): continue
        args = shlex.split(fields[2])
        if args and args[0] in ('fs_usage','/usr/bin/fs_usage'):
            args[0] = '/usr/bin/fs_usage'
            if args == TRACE_ARGS+[str(pid)]: matches.append((int(fields[0]), args))
    assert len(matches) == 1, 'Exactly one live root tracer, exact filesys+network+60s+sole PID required'
    return matches[0]


def status(run):
    ready, process, m = target(run)
    command = 'sudo '+shlex.join(TRACE_ARGS+[str(process['pid'])])+' > '+shlex.quote(str(run/'trace.txt'))+' 2>&1'
    print('State:', ready['state'], '\nTarget PID:', process['pid'], '\nTerminal B (user only):\n'+command)


def go(run):
    ready, process, m = target(run); assert ready['state'] == 'WAIT_BOOT_GO'
    assert not (run/'go.json').exists() and (run/'trace.txt').is_file()
    tracer_pid, args = tracer_for(process['pid'])
    start = sp.check_output(['ps','-p',str(tracer_pid),'-o','lstart='], text=True).strip()
    time.sleep(1)  # NOT a measurement; root startup/attach grace, controls remain mandatory.
    assert tracer_for(process['pid'])[0] == tracer_pid
    ready2, process2, _ = target(run); assert ready2['state'] == 'WAIT_BOOT_GO' and process2 == process
    rec = dict(uid=0, argv=args, tracer_pid=tracer_pid, tracer_lstart=start, game_pid=process['pid'],
               nonce=m['nonce'], identity_verified=True, utc_offset_seconds=int(dt.datetime.now().astimezone().utcoffset().total_seconds()),
               wall_us=time.time_ns()//1000, game_process=process, trace_path=str(run/'trace.txt'))
    write(run/'tracer.json', rec)
    signal_file(run/'go.json', dict(pid=process['pid'], nonce=m['nonce']))
    print('GO sent; no root command executed here. Keep terminal A/B open; tracer ends at 60 seconds.')


def integrity(run, m):
    changed = [p for p,h in m['files'].items() if not (run/'source'/p).is_file() or digest(run/'source'/p) != h]
    if digest(run/'game-sandbox.sb') != m['sandbox_sha256']: changed.append('game-sandbox.sb')
    if digest(m['engine']) != m['engine_sha256']: changed.append('Godot binary')
    if digest(Path(__file__)) != m['driver_sha256']: changed.append('operator driver')
    for name,h in m['native_files'].items():
        if digest(run/'native'/name) != h: changed.append('native/'+name)
    cache=m.get('shader_cache')
    if cache and (not Path(cache['link']).is_symlink() or os.readlink(cache['link'])!=cache['target']
                  or Path(cache['target']).resolve()!=Path(cache['target']) or not Path(cache['target']).is_dir()):
        changed.append('shader cache relocation')
    return changed


def check(run):
    """Compile only, through the original guard. No runner body/native load/tracer."""
    m=read(run/'fixed-input.json'); guard=original_guard(run)
    assert not (run/'compile-result.json').exists() and not integrity(run,m)
    assert read(run/'cache-boundary.json')['pass_'], 'Cache/save protection gate must pass'
    gate(run,'compile'); before=metadata(m['protected']+m['watch'])
    env=dict(os.environ,HOME=m['home'])
    def spawn(argv):
        actual=['/usr/bin/sandbox-exec','-f',str(run/'game-sandbox.sb')]+argv
        write(run/'compile-argv.json',dict(argv=actual,check_only=True))
        result=sp.run(actual,cwd=run/'source',env=env,capture_output=True,text=True,timeout=60)
        (run/'compile-stdout.txt').write_text(result.stdout); (run/'compile-stderr.txt').write_text(result.stderr)
        return result.returncode
    state,result=guard.run(m['engine'],str(run/'compile/save'),m['protected'],
        ['--headless','--check-only','--path',str(run/'source'),'--script',REL+'/runner.gd'],spawn)
    after=metadata(m['protected']+m['watch']); errors=(run/'compile-stderr.txt').read_text() if (run/'compile-stderr.txt').exists() else ''
    okay=state=='SPAWNED' and result[1]==0 and before==after and not integrity(run,m) and not re.search(r'SCRIPT ERROR|Parse Error|ERROR:',errors)
    write(run/'compile-result.json',dict(pass_=okay,state=state,result=result,default_metadata_identical=before==after,
                                        before=before,after=after,check_only=True,native_loaded=False))
    assert okay, 'Compile/protection gate failed; preserve and stop before tracer'
    print('Compile-only PASS; no native control or root tracing executed')


def launch(run):
    m = read(run/'fixed-input.json'); guard = original_guard(run)
    assert not (run/'game-process.json').exists(), 'No rerun/overwrite'
    assert not integrity(run,m)
    assert read(run/'compile-result.json')['pass_'], 'Compile-only check must pass before launch'
    gate(run,'launch'); before=metadata(m['protected']+m['watch']); write(run/'launch-default-before.json',before)
    assert read(run/'home-boundary.json')['pass_']
    assert read(run/'cache-boundary.json')['pass_']
    env = dict(os.environ, HOME=m['home'], FT08_IO_ROOT=str(run), FT08_IO_NONCE=m['nonce'])
    env.pop('FT08_IO_CONTROL_RESULT',None)
    runtime=run/'runtime'; runtime.mkdir()
    def spawn(argv):
        actual=['/usr/bin/sandbox-exec','-f',str(run/'game-sandbox.sb')]+argv
        write(run/'launch-argv.json',dict(guard_argv=argv, actual_argv=actual, env_overrides={k:env[k] for k in ['HOME','FT08_IO_ROOT','FT08_IO_NONCE']}))
        with (run/'stdout.txt').open('x') as so, (run/'stderr.txt').open('x') as se:
            p=sp.Popen(actual,cwd=run/'source',env=env,stdout=so,stderr=se)
            try:
                time.sleep(.2)
                start=sp.check_output(['ps','-p',str(p.pid),'-o','lstart='],text=True).strip()
                write(run/'game-process.json',dict(pid=p.pid,lstart=start,argv=argv,nonce=m['nonce']))
                begun=time.monotonic(); go_seen=None; release=False; announced=False; reason='normal'
                while p.poll() is None:
                    time.sleep(.1)
                    if not announced and (run/'ready.json').exists():
                        try:
                            if read(run/'ready.json')['state']=='WAIT_BOOT_GO': status(run); announced=True
                        except json.JSONDecodeError: pass
                    if re.search(r'SCRIPT ERROR|Parse Error|ERROR:',(run/'stderr.txt').read_text(errors='replace')):
                        reason='engine error; abort'; break
                    if (run/'go.json').exists() and go_seen is None: go_seen=time.monotonic()
                    if (run/'tracer.json').exists() and not release:
                        t=read(run/'tracer.json'); live=sp.run(['ps','-p',str(t['tracer_pid']),'-o','lstart='],capture_output=True,text=True)
                        if live.returncode != 0 or live.stdout.strip()!=t['tracer_lstart']:
                            signal_file(run/'release.json',dict(nonce=m['nonce'])); release=True
                    if time.monotonic()-begun>LAUNCH_WATCHDOG_SECONDS:
                        reason='pre-go/total watchdog'; break
                    if go_seen and time.monotonic()-go_seen>30 and not (run/'markers.json').exists():
                        reason='30s measurement watchdog'; break
                if p.poll() is None:
                    p.terminate()
                    try: p.wait(timeout=5)
                    except sp.TimeoutExpired: p.kill(); p.wait(timeout=5)
                write(run/'game-exit.json',dict(exit=p.returncode,reason=reason,wall_s=round(time.monotonic()-begun,3)))
                return p.returncode
            finally:
                if p.poll() is None: p.terminate(); p.wait(timeout=5)
    try:
        state,result=guard.run(m['engine'],str(runtime/'save'),m['protected'],
            ['--path',str(run/'source'),'--script',REL+'/runner.gd','++','--io-root='+str(run)],spawn)
        write(run/'guard-result.json',dict(state=state,result=result))
    finally:
        after=metadata(m['protected']+m['watch'])
        write(run/'launch-default-after.json',after)
        write(run/'protection-result.json',dict(default_metadata_identical=before==after,contents_read=False,changed_input=integrity(run,m)))
    print('Launch ended. User stops a remaining tracer with Ctrl-C in terminal B or lets its 60s timeout finish. Preserve all files.')


def abort(run):
    _,p,_=target(run)  # Only our verified normal-user child; never a root tracer or other game.
    os.kill(p['pid'],signal.SIGTERM)
    write(run/'operator-abort.json',dict(pid=p['pid'],wall_us=time.time_ns()//1000))
    print('Own game SIGTERM sent. User alone stops root tracer in terminal B; partial evidence retained.')


def analyze(run):
    m=read(run/'fixed-input.json')
    assert not (run/'analysis.json').exists() and not (run/'final.json').exists()
    # No live tracer of the exact original PID; no analysis during capture.
    if (run/'game-process.json').exists():
        pid=read(run/'game-process.json')['pid']
        rows=sp.check_output(['ps','-ww','-axo','pid=,uid=,command='],text=True).splitlines()
        if any(re.search(r'\bfs_usage\b',row) and re.search(r'\b'+str(pid)+r'\b',row) for row in rows):
            raise AssertionError('Possible tracer still active; user verifies/stops it before analysis')
    required=['trace.txt','markers.json','tracer.json','protection-result.json','runtime/result.json','game-exit.json']
    missing=[name for name in required if not (run/name).is_file()]
    if missing:
        write(run/'analysis.json',dict(status='NOT RUN',missing_artifacts=missing,reason='No manufactured empty markers/trace'))
        write(run/'final.json',dict(status='NOT RUN',missing_artifacts=missing,source=m['source_commit'],acceptance='review only'))
        print('NOT RUN: missing artifacts',missing)
        return
    parser=load_module('read_io_parser',run/'source'/REL/'parser.py')
    result=parser.analyze((run/'trace.txt').read_bytes(),read(run/'markers.json'),read(run/'tracer.json'),m)
    write(run/'analysis.json',result,ascii_only=True)
    protected=read(run/'protection-result.json'); runtime=read(run/'runtime/result.json'); exit_=read(run/'game-exit.json')
    healthy=(runtime['failures']==0 and runtime['observer_final_gate']['ok'] and exit_['exit']==0
             and exit_['reason']=='normal' and protected['default_metadata_identical']
             and not protected['changed_input'] and not integrity(run,m) and not (run/'operator-abort.json').exists())
    status_=result['status'] if healthy or result['status']=='NOT RUN' else 'INCONCLUSIVE'
    write(run/'final.json',dict(status=status_,parser_status=result['status'],runtime_protection_healthy=healthy,
                               source=m['source_commit'],acceptance='review only; no self acceptance'))
    # Raw trace bytes hash independently from decoded parser text.
    write(run/'SHA256SUMS.json',{str(p.relative_to(run)):digest(p) for p in sorted(run.rglob('*'))
          if p.is_file() and not any(x in p.relative_to(run).parts for x in ('source','home')) and p.name!='SHA256SUMS.json'})
    print(status_, 'review required; no Stage D/READ/M2 acceptance')


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('command',choices=['prepare','check','launch','status','go','abort','analyze'])
    ap.add_argument('--run',required=True,type=Path); ap.add_argument('--source')
    a=ap.parse_args(); assert os.geteuid()!=0, 'Driver must never run as root'
    assert a.run.is_absolute() and str(a.run)==str(a.run.resolve()), 'Absolute real path only'
    if a.command=='prepare':
        assert a.source, '--source exact committed hash required'; prepare(a.run,a.source)
    else:
        globals()[a.command](a.run)


if __name__=='__main__': main()
