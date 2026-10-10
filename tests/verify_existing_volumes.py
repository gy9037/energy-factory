import datetime,errno,hashlib,json,os,pathlib,shutil,subprocess,time,sys
r=pathlib.Path(__file__).resolve().parents[1]
e=r/'docs/verification/evidence/p4'/datetime.datetime.now(datetime.timezone.utc).strftime('existing-volume-%Y%m%dT%H%M%SZ');e.mkdir()
mount=pathlib.Path('/Volumes/EF-Closeout');engine=r/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
records=[]
online='--online' in sys.argv
def command(args):
 p=subprocess.run(args,capture_output=True,text=True);assert p.returncode==0,p.stderr
 with (e/'volume-commands.log').open('a') as f:f.write(str(args)+'\n'+p.stdout+p.stderr)
 return p.stdout
def hashes(folder):return {n:hashlib.sha256((folder/n).read_bytes()).hexdigest() for n in ['save.json','backup.json']}
for version in ['p3','p4']:
 for fault in ['readonly','enospc']:
  label=version+'-'+fault;image=e/(label+'.dmg');folder=mount/version;control=e/label
  command(['hdiutil','create','-size','16m','-fs','HFS+','-volname','EF-Closeout','-type','UDIF',str(image)])
  command(['hdiutil','attach','-nobrowse',str(image)])
  p=None
  try:
   folder.mkdir()
   src=r/('docs/verification/evidence/p3/mac-20261009T030032Z/reopen-envelope.json' if version=='p3' else 'docs/verification/evidence/p4/natural-20261009T042223Z/run-1-envelope.json')
   for name in ['save.json','backup.json']:shutil.copyfile(src,folder/name)
   before=hashes(folder)
   if not online and fault=='readonly':
    command(['hdiutil','detach',str(mount)]);command(['hdiutil','attach','-readonly','-nobrowse',str(image)])
   elif not online:
    v=os.statvfs(mount);assert os.path.ismount(mount) and v.f_blocks*v.f_frsize<=16*1024*1024
    try:
     with (mount/'filler').open('wb',buffering=0) as f:
      for _ in range(4097):f.write(b'X'*4096)
     raise AssertionError('Safety bound reached')
    except OSError as ex:assert ex.errno==errno.ENOSPC
   with (e/(label+'.log')).open('w') as log:
    probe='tests/online_volume_probe.gd' if online else 'tests/existing_volume_probe.gd'
    p=subprocess.Popen([str(engine),'--headless','--path',str(r),'--script',probe,'--',f'--version={version}',f'--volume-dir={folder}',f'--control={control}'],stdout=log,stderr=subprocess.STDOUT)
    if online:
     deadline=time.monotonic()+30
     while not pathlib.Path(str(control)+'.ready').exists():
      assert p.poll() is None and time.monotonic()<deadline;time.sleep(.1)
     before=hashes(folder)
     if fault=='readonly':
      command(['hdiutil','detach',str(mount)]);command(['hdiutil','attach','-readonly','-nobrowse',str(image)])
     else:
      v=os.statvfs(mount);assert os.path.ismount(mount) and v.f_blocks*v.f_frsize<=16*1024*1024
      try:
       with (mount/'filler').open('wb',buffering=0) as f:
        for _ in range(4097):f.write(b'X'*4096)
       raise AssertionError('Safety bound reached')
      except OSError as ex:assert ex.errno==errno.ENOSPC
     pathlib.Path(str(control)+'.fault').touch()
    deadline=time.monotonic()+30
    while not pathlib.Path(str(control)+'.failed').exists():
     assert p.poll() is None and time.monotonic()<deadline;time.sleep(.1)
    assert hashes(folder)==before
    if fault=='readonly':
     command(['hdiutil','detach',str(mount)]);command(['hdiutil','attach','-nobrowse',str(image)])
    else:(mount/'filler').unlink() # only self-created filler on disposable volume
    pathlib.Path(str(control)+'.retry').touch();p.wait(timeout=60);assert p.returncode==0
   for name in ['save.json','backup.json']:shutil.copyfile(folder/name,e/(label+'-'+name))
   # New real GUI process on fixed exported package verifies reload from repaired checkpoint.
   binary=r/('builds/macos/p3-fixed-633812f/Energy Factory P3.app/Contents/MacOS/Energy Factory P3' if version=='p3' else 'builds/macos/p4-fixed-5a64ad4/Energy Factory P4.app/Contents/MacOS/Energy Factory P4')
   with (e/(label+'-reopen.log')).open('w') as log:
    new=subprocess.Popen([str(binary),'--',f'--verification-dir={folder}','--verification-seconds=5'],stdout=log,stderr=subprocess.STDOUT);new.wait(timeout=120);assert new.returncode==0
   shutil.copyfile(folder/'save.json',e/(label+'-reopen.json'))
   records.append({'case':label,'onlineCommandFailure':online,'before':before,'unchangedOnFailure':True,'retryPID':p.pid,'reopenPID':new.pid,'binarySHA256':hashlib.sha256(binary.read_bytes()).hexdigest(),'status':'pass'})
  finally:
   if p and p.poll() is None:p.kill();p.wait()
   command(['hdiutil','detach',str(mount)])
   (e/'result.json').write_text(json.dumps(records,indent=2))
print(e)
