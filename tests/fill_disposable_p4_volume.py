"""Fill only the explicitly named <=16MiB throwaway mounted image, never host disk."""
import errno,json,os,pathlib
p=pathlib.Path('/Volumes/EF-P4-Test')
assert os.path.ismount(p)
v=os.statvfs(p);assert v.f_blocks*v.f_frsize<=16*1024*1024
written=0
try:
 with (p/'bounded-test-filler').open('wb',buffering=0) as f:
  while written<16*1024*1024:
   written+=f.write(b'X'*4096)
  raise AssertionError('Volume did not fill within safety bound')
except OSError as ex:
 assert ex.errno==errno.ENOSPC
 print(json.dumps({'volume':str(p),'boundedBytes':16*1024*1024,'written':written,'errno':ex.errno,'hostDiskFilled':False}))
