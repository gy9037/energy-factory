"""FT05-IR-04 native step tool (evidence tool, not product code). One invocation = one native step on the
running exported app of `ir04_run.py native CASE`:

  ir04_step.py CASE NAME ACTION [ARGS] [--expect=TEXT ...] [--absent=TEXT ...] [--settle=S]
  ACTION: look | click X Y | rclick X Y | move X Y | scroll X Y LINES | key CODE | sclick SX SY
          | cmdq | squit SX SY | close | restore PID
  (sclick / squit take absolute screen points, for the macOS menu bar; cmdq / squit / close end the session
  and wait for the process to exit)
  X Y are game window-content logical px (the 1280x720 layout recorded by pack-ui-2 V08_geometry);
  they are mapped to screen points with the live CGWindowList bounds of the game window.

Input goes through drivers/ir04_native (CGEvent at the HID event tap, the same path as a device), after
activating the game process (frontmost pid checked before and after). Observation: /usr/sbin/screencapture
-x -o -l<window id> of the game window, then Vision OCR (drivers/ir04_native ocr). An expectation holds when
its text occurs in the OCR text of the screenshot (whitespace removed, full-width punctuation folded). Each
step appends one JSON line to native-CASE/steps.jsonl; nothing in the game is read or written by this tool.
"""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import sys
import time

E = Path(__file__).resolve().parents[1]
NATIVE = E/'drivers/ir04_native'
FOLD = str.maketrans({'（':'(', '）':')', '：':':', '，':',', '・':'·', '•':'·', '∙':'·', '⋅':'·', '．':'.'})

def native(*a):
    out = subprocess.check_output([str(NATIVE),*map(str,a)],text=True,timeout=60)
    return json.loads(out.strip().splitlines()[-1])

def norm(s):
    return ''.join(s.split()).translate(FOLD)

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def alive(pid):
    try:
        os.kill(pid,0)
        return True
    except ProcessLookupError:
        return False

args = sys.argv[1:]
opts = [a for a in args if a.startswith('--')]
pos = [a for a in args if not a.startswith('--')]
case, name, action, rest = pos[0], pos[1], pos[2], pos[3:]
expect = [o[9:] for o in opts if o.startswith('--expect=')]
absent = [o[9:] for o in opts if o.startswith('--absent=')]
settle = float(next((o[9:] for o in opts if o.startswith('--settle=')),'0.8'))
label = 'native-'+case
D = E/label
log = D/'steps.jsonl'
n = len(log.read_text().splitlines())+1 if log.exists() else 1
pid = json.loads((E/(label+'-process.json')).read_text())['pid']
cmd = subprocess.run(['ps','-o','command=','-p',str(pid)],capture_output=True,text=True).stdout.strip()
entry = {'i':n,'utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'name':name,'action':action,
         'args':rest,'pid':pid,'pid_command':cmd,'expect':expect,'absent':absent,'settle_s':settle}

if action == 'restore':
    entry['restore'] = native('activate',rest[0])
    entry['expect_ok'] = True
    with open(log,'a') as f:
        f.write(json.dumps(entry,ensure_ascii=False)+'\n')
    print(json.dumps(entry,ensure_ascii=False))
    sys.exit(0)

assert alive(pid) and 'Energy Factory Formal Test.app/Contents/MacOS/' in cmd, (pid,cmd)
wins = [w for w in native('windows',pid) if w['layer'] == 0 and w['w'] >= 640]
assert len(wins) == 1, wins
win = wins[0]
dy = win['h']-720 if win['h'] > 720 else 0  # title bar (window bounds include it; content is 1280x720)
entry['window'] = win
entry['content_offset'] = [0,dy]
entry['front_before'] = native('front')['pid']
if entry['front_before'] != pid:
    entry['activate'] = native('activate',pid)
entry['front_at_input'] = native('front')['pid']

def g(x,y):
    return win['x']+float(x), win['y']+dy+float(y)

if action in ('click','rclick','move'):
    gx,gy = g(rest[0],rest[1])
    entry['screen_point'] = [gx,gy]
    entry['native'] = native(action,gx,gy)
elif action == 'scroll':
    gx,gy = g(rest[0],rest[1])
    entry['screen_point'] = [gx,gy]
    entry['native'] = native('scroll',gx,gy,rest[2])
elif action == 'key':
    entry['native'] = native('key',rest[0])
elif action == 'sclick':
    # absolute screen point (menu bar / open menu); observation = that screen region instead of the window
    entry['screen_point'] = [float(rest[0]),float(rest[1])]
    entry['native'] = native('click',rest[0],rest[1])
elif action in ('cmdq','squit','close'):
    # session end. cmdq = Cmd+Q chord; squit X Y = click an item of the open app menu at a screen point;
    # close = click the window's close button (title bar, 14 px from the window's top-left corner).
    if action == 'cmdq':
        entry['native'] = native('key',12,'cmd')
    elif action == 'squit':
        entry['screen_point'] = [float(rest[0]),float(rest[1])]
        entry['native'] = native('click',rest[0],rest[1])
    else:
        entry['screen_point'] = [win['x']+14.0,win['y']+14.0]
        entry['native'] = native('click',win['x']+14.0,win['y']+14.0)
    t0 = time.monotonic()
    while alive(pid) and time.monotonic()-t0 < 30:
        time.sleep(0.2)
    entry['pid_gone'] = not alive(pid)
    entry['quit_wait_s'] = round(time.monotonic()-t0,2)
    entry['expect_ok'] = entry['pid_gone'] and entry['front_at_input'] == pid
    with open(log,'a') as f:
        f.write(json.dumps(entry,ensure_ascii=False)+'\n')
    print(json.dumps(entry,ensure_ascii=False))
    sys.exit(0 if entry['expect_ok'] else 1)
elif action != 'look':
    raise SystemExit('unknown action')
time.sleep(settle)
entry['front_after'] = native('front')['pid']
entry['cursor_after'] = native('cursor')
(D/'screens').mkdir(parents=True,exist_ok=True)
png = D/'screens'/('%02d-%s.png' % (n,name))
if action == 'sclick':
    region = [max(0,int(float(rest[0]))-80),0,560,420]
    entry['capture_region'] = region
    subprocess.run(['/usr/sbin/screencapture','-x','-R'+','.join(map(str,region)),str(png)],check=True,timeout=30)
else:
    subprocess.run(['/usr/sbin/screencapture','-x','-o','-l'+str(win['id']),str(png)],check=True,timeout=30)
rows = native('ocr',png)
ocr_file = png.with_suffix('.ocr.json')
ocr_file.write_text(json.dumps(rows,ensure_ascii=False,indent=1)+'\n')
text = norm(''.join(r['text'] for r in rows))
found = [t for t in expect if norm(t) in text]
present = [t for t in absent if norm(t) in text]
entry.update({'screen':str(png.relative_to(E)),'screen_sha256':sha(png),'ocr':str(ocr_file.relative_to(E)),
              'ocr_lines':len(rows),'found':found,'missing':[t for t in expect if t not in found],
              'absent_but_present':present})
entry['expect_ok'] = entry['front_at_input'] == pid and not entry['missing'] and not present
with open(log,'a') as f:
    f.write(json.dumps(entry,ensure_ascii=False)+'\n')
print(json.dumps({k:entry[k] for k in ('i','name','action','screen_point','front_at_input','found','missing',
      'absent_but_present','expect_ok') if k in entry},ensure_ascii=False))
print(' | '.join(r['text'] for r in rows))
sys.exit(0 if entry['expect_ok'] else 1)
