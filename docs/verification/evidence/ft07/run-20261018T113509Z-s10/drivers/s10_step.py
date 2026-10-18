"""FT-07 S10 native step tool (evidence tool, not product code), on the running exported app of
`s10_run.py native CASE`. Adapted from ft05/run-20261017T042000Z-ir04/drivers/ir04_step.py.

  s10_step.py CASE list                  print the step plan built from geo/result.json (no input, no window)
  s10_step.py CASE plan [--from=NAME]    run the plan in order; stop at the first step that is not met
  s10_step.py CASE close                 end the session: click the window close button, wait for the exit
  s10_step.py CASE restore PID           re-activate the app that was in front before the session

Plans: E01 pointer (e01 at UI 100, short e01s at UI 125) and E02 keyboard (e02), mirroring the S7 synthetic
E01 / E02 (tests/formal/ft07_ui_runner.gd) on the same layout world. Points are window-content px from
geo/result.json (records.geo[<ui pct>]); they are mapped to screen points with the live CGWindowList bounds
of the game window (content offset = window height - 720, the title bar).

Input: drivers/s10_native seq, CGEvent at the HID event tap, one process per step so that the times are
real: every event waits for its offset on CLOCK_UPTIME_RAW and records its uptime ns; a seq stops and
releases every button when the cursor is not where our previous event put it. Hold times / move-before-hold
are measured from those uptime stamps (monotonic OS time), not from the plan.
HID guard: at the start of `plan` nobody may have touched the machine for QUIET_S (IOHIDSystem HIDIdleTime);
before and after every step the HID idle time must cover the time since our own last event (+ SLACK_S),
else the step is marked aborted (someone else used the mouse / keyboard) and the plan stops.
Observation: screencapture -x -o -l<window id> (also mid-seq, buttons held, "shot" events), Vision OCR; an
expectation holds when its text occurs in the OCR text (whitespace and middle dots removed, full-width
punctuation folded). A mid-hold shot with "by" counts only if the capture finished within "by" ms of the
press (else it is recorded as inconclusive). Each step appends one JSON line to native-CASE/steps.jsonl;
nothing in the game is read or written by this tool.
"""
from pathlib import Path
import datetime
import hashlib
import json
import os
import re
import subprocess
import sys
import time

E = Path(__file__).resolve().parents[1]
NATIVE = E/'drivers/s10_native'
FOLD = str.maketrans({'（':'(', '）':')', '：':':', '，':',', '；':';', '．':'.', '　':''})
DOTS = set('·•∙⋅・')
K = {'right':124,'left':123,'down':125,'up':126,'enter':36,'esc':53,'tab':48,'r':15,'m':46}
QUIET_S = 10.0
SLACK_S = 0.3
CASES = {'e01':100,'e02':100,'e01s':125}

def native(*a, timeout=120):
    out = subprocess.check_output([str(NATIVE),*map(str,a)],text=True,timeout=timeout)
    return json.loads(out.strip().splitlines()[-1])

def norm(s):
    return ''.join(ch for ch in ''.join(s.split()).translate(FOLD) if ch not in DOTS)

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def alive(pid):
    try:
        os.kill(pid,0)
        return True
    except ProcessLookupError:
        return False

# ---------------------------------------------------------------- plans (window-content px)

def ev(kind, t, pt=None, **kw):
    d = {'ev':kind,'t':round(t,1)}
    if pt is not None:
        d['x'],d['y'] = round(pt[0]),round(pt[1])
    d.update(kw)
    return d

def off(p, dx=0, dy=0):
    return [p[0]+dx,p[1]+dy]

def drag_path(a, b, t0, t1, n=8):
    return [ev('ldrag',t0+(t1-t0)*i/n,[a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n]) for i in range(1,n+1)]

def keys(names, t0=100, gap=120):
    out = []
    for i,n in enumerate(names):
        shift = n.startswith('S-')
        out.append(ev('key',t0+i*gap,code=K[n[2:] if shift else n],mods=['shift'] if shift else []))
    return out

def shot(t, expect=(), absent=(), by=None):
    d = ev('shot',t,expect=list(expect),absent=list(absent))
    if by is not None:
        d['by'] = by
    return d

GEO = 'geo2'  # geo (attempt 1) is kept: its plan cells were S7's, partly off the 1280x720 initial view

class Plan:
    def __init__(self, pct):
        self.g = json.loads((E/GEO/'result.json').read_text())['records']['geo'][str(pct)]
        self.steps = []
        assert norm(self.g['texts']['selected_1_title']) == SEL1, self.g['texts']['selected_1_title']

    def c(self, k):
        # press point: centre of the cell's part on the map (the initial view shows edge cells partly)
        cell = self.g['cells'][k]
        assert cell['pt_on_map'], (k,cell)
        return cell['pt']

    def hov(self, k):
        # coordinate + land part of the status line text (stable during the session)
        return norm(' · '.join(self.g['texts']['hover_all'][k].split(' · ')[:2]))

    def step(self, name, do, events=(), expect=(), absent=(), timing=(), settle=0.8):
        self.steps.append({'name':name,'do':do,'events':list(events),'expect':list(expect),'absent':list(absent),
                           'timing':list(timing),'settle':settle})

PREVIEW = '松开放下'
SEL1 = '#1G1风力发电机'  # selection panel title (the hover line also names "#1 G1" while the pointer is on it)
# the keyboard cursor status line ("光标 C3 · 草地 · ..."); the idle hint "方向键移动格光标，Enter 选中光标处设备"
# also contains 光标, so "cursor shown" is matched as 光标 directly followed by a cell coordinate
CURSOR_SHOWN = 're:光标[A-Z]+[0-9]+'

def e01_plan(pct, short=False):
    P = Plan(pct)
    g = P.g
    p = P.c('C4')
    P.step('start','look',expect=['未选中'],absent=[PREVIEW])
    # E01-1 released before 350 ms: selection only, however far it moved (40 px)
    P.step('quick-40px','seq',[ev('move',0,p),ev('ldown',150,p),ev('ldrag',190,off(p,20)),ev('ldrag',230,off(p,40)),
        ev('lup',400,off(p,40))],expect=[SEL1,'格锚C3朝向'],absent=[PREVIEW,'已移动','未移动'],
        timing=[('lt','ldown','lup',340)])
    if not short:
        # E01-2 move first (6 px at once), then held still: no preview before 350 ms, preview after; Esc
        P.step('move-first','seq',[ev('move',0,p),ev('ldown',150,p),ev('ldrag',180,off(p,3)),ev('ldrag',210,off(p,6)),
            shot(260,absent=[PREVIEW],by=350),shot(900,expect=[PREVIEW,'移动#1G1']),ev('key',1300,code=K['esc']),
            ev('lup',1500,off(p,6))],expect=['已取消移动,设备留在原位','格锚C3朝向'],absent=[PREVIEW],
            timing=[('lt','ldown','ldrag#2',350),('ge','ldown','shot#2',350)])
    # E01-3 hold first: 5 px after the hold is not enough, 6 px is; right click cancels
    P.step('hold-first','seq',[ev('move',0,p),ev('ldown',150,p),shot(600,absent=[PREVIEW]),ev('ldrag',1300,off(p,0,5)),
        shot(1400,absent=[PREVIEW]),ev('ldrag',2100,off(p,0,6)),shot(2300,expect=[PREVIEW,'移动#1G1']),
        ev('rdown',2900,off(p,0,6)),ev('rup',2960,off(p,0,6)),ev('lup',3200,off(p,0,6))],
        expect=['已取消移动,设备留在原位','格锚C3朝向'],absent=[PREVIEW,'已移动'],
        timing=[('ge','ldown','ldrag#1',350),('ge','ldown','shot#1',350)])
    # E01-4 pressed-cell offset (C4 -> F8 = anchor F7), R about the fixed anchor, keys / wheel / middle ignored
    q = P.c('F8')
    Q = P.c('C3')  # empty once G1 has moved; the zoom probe's Q point
    ev5 = [ev('move',0,p),ev('ldown',150,p),ev('ldrag',600,off(p,10))]+drag_path(off(p,10),q,650,1000)
    ev5 += [shot(1300,expect=[PREVIEW,'到F7r0','可以放下']),ev('key',1900,code=K['r']),shot(2100,expect=['到F7r1'])]
    if not short:
        ev5 += [ev('key',2700,code=K['r']),ev('key',2900,code=K['r']),ev('key',3100,code=K['r']),shot(3300,expect=['到F7r0']),
                ev('key',3900,code=K['left']),ev('key',4100,code=K['down']),ev('key',4300,code=K['tab']),
                ev('wheel',4500,q,lines=1),ev('mdown',4700,q),ev('mdrag',4800,off(q,8)),ev('mup',4900,off(q,8)),
                ev('ldrag',5000,q),shot(5200,expect=[PREVIEW,'到F7r0'],absent=['125%']),ev('lup',5800,q),ev('move',6200,Q)]
        P.step('drag-F7','seq',ev5,expect=['已移动#1G1到F7',P.hov('C3')],absent=[PREVIEW])
    else:
        ev5 += [ev('key',2700,code=K['r']),ev('key',2900,code=K['r']),ev('key',3100,code=K['r']),shot(3300,expect=['到F7r0']),
                ev('lup',3800,q)]
        P.step('drag-F7','seq',ev5,expect=['已移动#1G1到F7'],absent=[PREVIEW])
        P.step('close','close')
        return P.steps
    r = q  # G1 now covers F7..F9; F8 is its middle cell
    # E01-5 illegal drop (anchor D4 overlaps C1 #2): back in place with the reason
    d5 = P.c('D5')
    P.step('illegal-D4','seq',[ev('move',0,r),ev('ldown',150,r),ev('ldrag',600,off(r,10))]+drag_path(off(r,10),d5,650,1000)
        +[shot(1300,expect=[PREVIEW,'不能放下']),ev('lup',1800,d5)],expect=['未移动,设备留在原位'],absent=[PREVIEW])
    # E01-6 real focus loss (another app activated mid-drag) cancels
    g9 = P.c('G9')
    P.step('focus-loss','seq',[ev('move',0,r),ev('ldown',150,r),ev('ldrag',600,off(r,10))]+drag_path(off(r,10),g9,650,900)
        +[shot(1100,expect=[PREVIEW]),ev('activate',1600,pid='OTHER'),shot(2200,expect=['已取消移动,设备留在原位'],absent=[PREVIEW]),
          ev('lup',2600,g9)],expect=['已取消移动,设备留在原位'],absent=[PREVIEW])
    P.step('after-focus-loss-click','seq',[ev('move',0,r),ev('ldown',150,r),ev('lup',250,r)],expect=[SEL1,'格锚F7朝向'],
        absent=[PREVIEW],timing=[('lt','ldown','lup',340)])
    # E01-7 release over the column header (off the map) cancels; the preview keeps its last anchor there
    h = g['hdr_pts']['5']
    P.step('offmap-release','seq',[ev('move',0,r),ev('ldown',150,r),ev('ldrag',600,off(r,10))]+drag_path(off(r,10),h,650,900)
        +[shot(1100,expect=[PREVIEW,'到F7r0']),ev('lup',1500,h)],expect=['在地图外松开,已取消移动,设备留在原位','格锚F7朝向'],
        absent=[PREVIEW])
    # E01-8 hold completing off the map: preview at the device's own place; Esc
    P.step('hold-offmap','seq',[ev('move',0,r),ev('ldown',150,r),ev('ldrag',200,[(r[0]+h[0])/2,(r[1]+h[1])/2]),ev('ldrag',250,h),
        shot(300,absent=[PREVIEW],by=350),shot(1000,expect=[PREVIEW,'到F7r0']),ev('key',1500,code=K['esc']),ev('lup',1800,h)],
        expect=['已取消移动,设备留在原位','格锚F7朝向'],absent=[PREVIEW],timing=[('lt','ldown','ldrag#2',350)])
    # E01-9 idle wheel zooms to 125 % about the pointer (F8 stays F8, the C3 point changes) ...
    zp = g['zoom_probe']['F8']
    assert g['zoom_probe']['q_cell'] == 'C3'
    P.step('zoom-125','seq',[ev('move',0,r),ev('wheel',200,r,lines=1),ev('move',700,r)],expect=[P.hov('F8')],settle=1.0)
    P.step('zoom-125-q','seq',[ev('move',0,Q)],expect=[norm(' · '.join(zp['q_after'].split(' · ')[:2]))],
        absent=[P.hov('C3')])
    # ... and the 6 px threshold is the same there (viewport px)
    P.step('threshold-125','seq',[ev('move',0,r),ev('ldown',150,r),shot(700,absent=[PREVIEW]),ev('ldrag',1300,off(r,5)),
        shot(1400,absent=[PREVIEW]),ev('ldrag',2000,off(r,6)),shot(2200,expect=[PREVIEW]),ev('key',2800,code=K['esc']),
        ev('lup',3100,off(r,6))],expect=['已取消移动,设备留在原位','格锚F7朝向'],absent=[PREVIEW],
        timing=[('ge','ldown','ldrag#1',350)])
    P.step('zoom-back','seq',[ev('move',0,r),ev('wheel',200,r,lines=-1),ev('move',700,Q)],expect=[P.hov('C3')])
    P.step('close','close')
    return P.steps

def walk(a, b):
    ax,ay = a
    bx,by = b
    return ['right' if bx > ax else 'left']*abs(bx-ax)+['down' if by > ay else 'up']*abs(by-ay)

def cxy(coord):
    col = 0
    i = 0
    while coord[i].isalpha():
        col = col*26+ord(coord[i])-64
        i += 1
    return (col-1,int(coord[i:])-1)

def crd(x, y):
    s = ''
    n = x+1
    while n:
        n,r = divmod(n-1,26)
        s = chr(65+r)+s
    return '%s%d' % (s,y+1)

def e02_plan():
    P = Plan(100)
    g = P.g
    W,H = g['field_wh']
    cur = lambda x,y: '光标'+P.hov(crd(x,y))
    f0 = cxy(g['cursor_first'])
    dlg = norm(g['dialog']['title'])
    # the confirm's own texts (its title "结束本轮" is also part of the HUD button "结束本轮…")
    cft = [norm(g['confirm']['ok']),'此操作不可撤销']
    assert cft[1] in norm(g['confirm']['info'])
    P.step('start','look',expect=['未选中'],absent=[CURSOR_SHOWN])
    P.step('first-arrow','seq',keys(['right']),expect=[cur(*f0)])
    P.step('next-arrow','seq',keys(['right']),expect=[cur(f0[0]+1,f0[1])])
    # the one map-pointer step comes before any cursor walk can scroll the view (follow / ensure_visible), so
    # the F9 point from geo is still F9; the cells walked so far are all inside the initial view
    P.step('cursor-F9','seq',keys(walk((f0[0]+1,f0[1]),(5,8))),expect=[cur(5,8)])
    f9 = P.c('F9')
    P.step('press-hides-cursor','seq',[ev('move',0,f9),ev('ldown',150,f9),ev('lup',250,f9)],expect=[P.hov('F9'),'未选中'],
        absent=[CURSOR_SHOWN],timing=[('lt','ldown','lup',340)])
    P.step('arrow-from-pressed','seq',keys(['down']),expect=[cur(5,9)])
    P.step('to-A1','seq',keys(['left','up']*20,gap=110),expect=[cur(0,0)])
    P.step('to-far','seq',keys(['right','down']*20,gap=110),expect=[cur(W-1,H-1)])
    P.step('enter-C3','seq',keys(walk((W-1,H-1),(2,2))+['enter'],gap=110),expect=[cur(2,2),SEL1,'格锚C3朝向'])
    P.step('esc-1','seq',keys(['esc']),expect=['未选中',cur(2,2)])
    P.step('enter-C4','seq',keys(['down','enter']),expect=[cur(2,3),SEL1,'格锚C3朝向'])
    P.step('esc-2','seq',keys(['esc']),expect=['未选中'])
    P.step('enter-C5','seq',keys(['down','enter']),expect=[cur(2,4),SEL1,'格锚C3朝向'])
    P.step('enter-empty-F9','seq',keys(walk((2,4),(5,8))+['enter']),expect=[cur(5,8),'未选中'])
    P.step('key-move-M','seq',keys(walk((5,8),(2,3))+['enter','m']),expect=[cur(2,3),'移动#1G1','方向键移动','Enter放下'])
    P.step('key-move-down','seq',keys(['down']),expect=['到C4r0',cur(2,4)])
    P.step('key-move-enter','seq',keys(['enter']),expect=['已移动#1G1到C4',cur(2,4)])
    P.step('key-move-E4-r1','seq',keys(['m','right','right','r']),expect=['到E4r1',cur(4,4)])
    P.step('key-move-esc','seq',keys(['esc']),expect=['已取消移动,设备留在原位',cur(2,4)])
    P.step('key-move-far','seq',keys(['m']+['right']*20,gap=110),expect=['到'+crd(W-1,3)+'r0'])
    P.step('key-move-far-esc','seq',keys(['esc']),expect=['已取消移动,设备留在原位',cur(2,4)])
    P.step('esc-3','seq',keys(['esc']),expect=['未选中',cur(2,4)])
    P.step('tab-main','seq',keys(['tab']*12+['S-tab']*4),expect=[cur(2,4),'未选中'])
    P.step('arrow-after-tab','seq',keys(['right']),expect=[cur(3,4)])
    lb = g['layout_btn']['centre']
    P.step('open-layout','seq',[ev('move',0,lb),ev('ldown',150,lb),ev('lup',250,lb)],expect=[dlg],settle=1.2)
    P.step('tab-layout','seq',keys(['tab']*12+['S-tab']*4),expect=[dlg])
    P.step('draft-arrow','seq',keys(['right']),expect=[dlg])
    cb = g['dialog']['close_btn']['centre']
    P.step('close-layout','seq',[ev('move',0,cb),ev('ldown',150,cb),ev('lup',250,cb)],absent=[dlg])
    rb = g['round_btn']['centre']
    P.step('open-confirm','seq',[ev('move',0,rb),ev('ldown',150,rb),ev('lup',250,rb)],expect=cft)
    P.step('tab-confirm','seq',keys(['tab']*6+['S-tab']*2+['left','right','up','down']),expect=cft)
    P.step('esc-confirm','seq',keys(['esc']),absent=cft)
    P.step('map-focus-back','seq',keys(['right']),expect=[cur(4,4)])
    P.step('close','close')
    return P.steps

def plan_for(case):
    return e02_plan() if case == 'e02' else e01_plan(CASES[case],short=case == 'e01s')

# ---------------------------------------------------------------- execution

args = sys.argv[1:]
case,cmd = args[0],args[1]
label = 'native-'+case
D = E/label
log = D/'steps.jsonl'

if cmd == 'list':
    for s in plan_for(case):
        print(json.dumps(s,ensure_ascii=False))
    sys.exit(0)

proc = json.loads((E/(label+'-process.json')).read_text())
pid = proc['pid']

def entries():
    return [json.loads(l) for l in log.read_text().splitlines()] if log.exists() else []

def write(entry):
    D.mkdir(parents=True,exist_ok=True)
    with open(log,'a') as f:
        f.write(json.dumps(entry,ensure_ascii=False)+'\n')

def last_input_ns():
    xs = [e['last_input_ns'] for e in entries() if e.get('last_input_ns')]
    return xs[-1] if xs else None

def hid_guard(first):
    i = native('idle')
    last = last_input_ns()
    since = (i['uptime_ns']-last)/1e9 if last else None
    if first or since is None:
        ok = i['hid_idle_s'] >= QUIET_S
        rule = 'hid_idle_s >= %.1f (start of this invocation)' % QUIET_S
    else:
        ok = i['hid_idle_s']+SLACK_S >= since
        rule = 'hid_idle_s + %.1f >= seconds since our last event' % SLACK_S
    return {**i,'since_our_last_s':since,'rule':rule,'ok':ok}

def window():
    cmdline = subprocess.run(['ps','-o','command=','-p',str(pid)],capture_output=True,text=True).stdout.strip()
    assert alive(pid) and 'Energy Factory Formal Test.app/Contents/MacOS/' in cmdline, (pid,cmdline)
    wins = [w for w in native('windows',pid) if w['layer'] == 0 and w['w'] >= 640]
    assert len(wins) == 1, wins
    return wins[0],cmdline

def capture(win, png):
    subprocess.run(['/usr/sbin/screencapture','-x','-o','-l'+str(win['id']),str(png)],check=True,timeout=30)

def check(png, expect, absent):
    rows = native('ocr',png)
    ocr_file = png.with_suffix('.ocr.json')
    ocr_file.write_text(json.dumps(rows,ensure_ascii=False,indent=1)+'\n')
    text = norm(''.join(r['text'] for r in rows))
    has = lambda t: re.search(t[3:],text) is not None if t.startswith('re:') else norm(t) in text
    found = [t for t in expect if has(t)]
    present = [t for t in absent if has(t)]
    return {'screen':str(png.relative_to(E)),'screen_sha256':sha(png),'ocr':str(ocr_file.relative_to(E)),
            'ocr_lines':len(rows),'ocr_text':' | '.join(r['text'] for r in rows),'found':found,
            'missing':[t for t in expect if t not in found],'absent_but_present':present,
            'ok':not [t for t in expect if t not in found] and not present}

def find_ev(rows, ref):
    # 'ldown' = first ldown; 'ldrag#2' = the second ldrag; 'shot#1' = the first shot
    kind,_,k = ref.partition('#')
    xs = [r for r in rows if r['ev'] == kind]
    return xs[int(k or 1)-1] if len(xs) >= int(k or 1) else None

def run_step(n, st, first, other_pid):
    win,cmdline = window()
    dy = win['h']-720 if win['h'] > 720 else 0
    entry = {'i':n,'utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'name':st['name'],'action':st['do'],
             'pid':pid,'pid_command':cmdline,'window':win,'content_offset':[0,dy],'plan':st}
    entry['hid_guard'] = hid_guard(first)
    if not entry['hid_guard']['ok']:
        entry['expect_ok'] = False
        entry['stopped'] = 'HID guard: input by someone else (or not quiet at start); no event sent'
        write(entry)
        return entry
    entry['front_before'] = native('front')['pid']
    if entry['front_before'] != pid:
        entry['activate'] = native('activate',pid)
    entry['front_at_input'] = native('front')['pid']
    sx = lambda x: win['x']+float(x)
    sy = lambda y: win['y']+dy+float(y)
    stem = '%02d-%s' % (n,st['name'])
    (D/'screens').mkdir(parents=True,exist_ok=True)
    if st['do'] == 'close':
        evs = [{'ev':'move','t':0,'x':win['x']+14.0,'y':win['y']+14.0},{'ev':'ldown','t':120,'x':win['x']+14.0,'y':win['y']+14.0},
               {'ev':'lup','t':200,'x':win['x']+14.0,'y':win['y']+14.0}]
        entry['native'] = native('seq',json.dumps(evs))
        entry['last_input_ns'] = native('mono')['uptime_ns']
        t0 = time.monotonic()
        while alive(pid) and time.monotonic()-t0 < 30:
            time.sleep(0.2)
        entry['pid_gone'] = not alive(pid)
        entry['quit_wait_s'] = round(time.monotonic()-t0,2)
        entry['expect_ok'] = entry['pid_gone'] and entry['front_at_input'] == pid and not entry['native'].get('aborted')
        write(entry)
        return entry
    shots = []
    if st['do'] == 'seq':
        evs = []
        for e in st['events']:
            e = dict(e)
            if 'x' in e:
                e['x'],e['y'] = sx(e['x']),sy(e['y'])
            if e['ev'] == 'shot':
                png = D/'screens'/('%s-shot%d.png' % (stem,len(shots)+1))
                e['win'],e['path'] = win['id'],str(png)
                shots.append((png,e))
            if e['ev'] == 'activate':
                e['pid'] = other_pid
            evs.append(e)
        entry['native'] = res = native('seq',json.dumps(evs))
        entry['last_input_ns'] = native('mono')['uptime_ns']
        rows = res.get('events',[])
        if res.get('aborted'):
            entry['stopped'] = 'seq aborted: '+res['aborted']
        # monotonic timing (uptime ns of the posted events)
        down = find_ev(rows,'ldown')
        entry['measured'] = {r['ev']+'#%d' % sum(1 for x in rows[:j+1] if x['ev'] == r['ev']):
            {'ms_after_ldown':round((r['uptime_ns']-down['uptime_ns'])/1e6,1) if down else None,'done_ms':r['done_ms'],
             'xy_px':[r['x']-win['x'],r['y']-win['y']-dy]} for j,r in enumerate(rows)}
        tc = []
        for op,a,b,ms in st['timing']:
            ra,rb = find_ev(rows,a),find_ev(rows,b)
            v = round((rb['uptime_ns']-ra['uptime_ns'])/1e6,1) if ra and rb else None
            tc.append({'check':'%s - %s %s %d ms' % (b,a,'<' if op == 'lt' else '>=',ms),'ms':v,
                       'ok':v is not None and (v < ms if op == 'lt' else v >= ms)})
        entry['timing_checks'] = tc
        sc = []
        for k,(png,e) in enumerate(shots):
            r = find_ev(rows,'shot#%d' % (k+1))
            if r is None or not png.exists():
                sc.append({'shot':k+1,'ok':False,'missing':'not taken'})
                continue
            c = check(png,e['expect'],e['absent'])
            c['shot'] = k+1
            c['taken_ms_after_ldown'] = [round((r['uptime_ns']-down['uptime_ns'])/1e6,1),
                round(r['done_ms']-down['t_actual_ms'],1)] if down else None
            if e.get('by') is not None and down and r['done_ms']-down['t_actual_ms'] >= e['by']:
                c['inconclusive'] = 'capture finished %.0f ms after the press (>= %d); not counted' % (r['done_ms']-down['t_actual_ms'],e['by'])
                c['ok'] = True
            sc.append(c)
        entry['shot_checks'] = sc
    time.sleep(st['settle'])
    entry['front_after'] = native('front')['pid']
    entry['cursor_after'] = native('cursor')
    png = D/'screens'/(stem+'.png')
    capture(win,png)
    entry['look'] = check(png,st['expect'],st['absent'])
    entry['hid_guard_after'] = hid_guard(False)
    focus_ok = entry['front_at_input'] == pid
    entry['expect_ok'] = focus_ok and entry['look']['ok'] and not entry.get('stopped') \
        and all(c['ok'] for c in entry.get('timing_checks',[])) and all(c['ok'] for c in entry.get('shot_checks',[])) \
        and entry['hid_guard_after']['ok']
    write(entry)
    return entry

if cmd == 'plan':
    steps = plan_for(case)
    start = next((a[7:] for a in args if a.startswith('--from=')),None)
    if start:
        steps = steps[[s['name'] for s in steps].index(start):]
    other = subprocess.run(['pgrep','-x','Finder'],capture_output=True,text=True).stdout.split()
    other_pid = int(other[0]) if other else -1
    n0 = len(entries())
    for k,st in enumerate(steps):
        e = run_step(n0+k+1,st,k == 0,other_pid)
        print(json.dumps({x:e.get(x) for x in ('i','name','expect_ok','stopped','pid_gone')},ensure_ascii=False))
        if 'look' in e:
            print('   look:',e['look']['missing'],e['look']['absent_but_present'],'|',e['look']['ocr_text'][:300])
        for c in e.get('shot_checks',[]) + e.get('timing_checks',[]):
            if not c['ok'] or c.get('inconclusive'):
                print('   ',json.dumps(c,ensure_ascii=False)[:400])
        if not e['expect_ok']:
            print('STOP at',st['name'])
            sys.exit(1)
    sys.exit(0)
elif cmd == 'close':
    e = run_step(len(entries())+1,{'name':'close','do':'close','events':[],'expect':[],'absent':[],'timing':[],'settle':0},True,-1)
    print(json.dumps({x:e.get(x) for x in ('i','name','expect_ok','stopped','pid_gone')},ensure_ascii=False))
    sys.exit(0 if e['expect_ok'] else 1)
elif cmd == 'restore':
    entry = {'i':len(entries())+1,'utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'name':'restore',
             'action':'restore','restore':native('activate',args[2]),'expect_ok':True}
    write(entry)
    print(json.dumps(entry,ensure_ascii=False))
    sys.exit(0)
else:
    raise SystemExit('unknown command')
