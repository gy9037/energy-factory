"""FT-07 S8 wrapper (A03 only pending and a new round that keeps the blueprints: a real move / rotation
sets the per-field A03 pending flag and awards nothing, a buy-only layout or a blueprint save does not; a
committed new round, directly or by retry after a failed save, keeps every blueprint file byte for byte, the
list and the loads, the layout log and the per-field counters, and clears I (a confirmation issued before it
is unknown after); an old nonce replays its receipt without applying; the main-scene notice names what was
kept, the bankrupt status of the layout modal says the blueprints stay, the reopened modal starts from the new
round's layout and a loaded blueprint is not applied; the S5-S7 UI controls re-run; the FT-03 UI runner, the
FT-07 S1-S4 / FT-04 / FT-05 / M1 runners and the batch D B04 runner as regression), adapted from
ft07/run-20261018T061544Z-s7/drivers/ft07_run.py (same gates, isolation and evidence layout).
prepare: git archive HEAD (d703ee1, selection below), overlay the S8 working copies
(src/formal/ui/layout_dialog.gd, src/formal/formal_main.gd, tests/formal/ft07_ui_runner.gd and
tests/formal/ft07_session_runner.gd, all modified on top of HEAD; no new file) and five unchanged files
(src/formal/ui/map_input.gd, src/formal/ui/field_view.gd, src/formal/session/session.gd,
src/formal/model/commands.gd, src/formal/model/layout.gd), carried as overlays only so that the negative
controls have a base copy and asserted byte-equal to HEAD on every overlay; hash everything, texture cache
bound by source MD5, FT-02 launch guard from 3dc7983, sandbox profile, HOME read/write canary, default-dir
metadata baseline. Every other tracked file under src/formal, tests/formal and content is re-asserted
byte-equal to HEAD on every overlay.
cases: run the snapshot copy of the Python exact reference (sandboxed, python3 -I) on the snapshot content
dir and write a01-cases-vN.json (never overwritten) plus its metadata; only the ft07 model regression reads it.
reoverlay: re-bind the overlays after a STOP (every version kept under drivers/under-test-vN/).
parse <key> | run <label> <key> [args]: process gate (load average, top CPU) before/after, sandboxed real-path
engine via guard.run, 600 s watchdog, default-dir metadata compare (contents never read), snapshot integrity,
STOP on any engine error line not declared for that runner or on a failed check. One engine at a time.
The UI runners ft07ui / ft03ui, the store runner ft07b and the B04 runner ft09b04 get --scratch=<label>/scratch
--out=; the other session-level runners also --screens=; the model runner ft07 only --out=.
Declared pre-existing failure (KNOWN_FAIL): ft03ui fails exactly one check at HEAD (its R2 catch-up notice
text predates the M1 notice of 6a6f80c). For ft03ui a run passes only if the engine exits 1 and the failed
list is exactly the declared one; `base` shows the same list on the HEAD code.
base <label> <key> [args]: same gates and isolation as run, but each overlay file tracked at the snapshot
commit (all five) is put back to its snapshot-commit bytes for this run, then the current overlay copy is
restored before the integrity check.
mutant <name>[@tag] [key] [args]: negative control. Same gates and isolation as run, but one snapshot file
(per MUTANTS; the S5 controls l1-l10 / f1-f2, the S6 controls a1-a13 and the S7 controls e1-e8 / k1-k12
re-run on the S8 overlay, the S8 controls n1-n7 / t1-t3 new) is replaced by one textual replacement of its
current overlay (kept under drivers/mutants/); it passes only if the runner (MUTANT_RUNNER, else ft07ui; a key
on the command line wins) exits 1 with failures > 0 and no parse/script error. The anchor is checked before anything is created; the overlay copy is restored before the snapshot
integrity check.
"""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import io
import json
import os
import pwd
import re
import shutil
import subprocess
import sys
import tarfile
import time

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
PY = '/usr/bin/python3'
URUNNER = 'tests/formal/ft07_ui_runner.gd'
REF = 'tests/formal/ft07_a01_ref.py'
CONTENT = 'content/formal-f1-content-1.0.0'
RUNNERS = {'ft07ui':URUNNER,'ft03ui':'tests/formal/ft03_ui_runner.gd',
           'ft07b':'tests/formal/ft07_store_runner.gd','ft07s':'tests/formal/ft07_session_runner.gd',
           'ft07':'tests/formal/ft07_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft03m':'tests/formal/ft03_model_runner.gd','ft05':'tests/formal/ft05_runner.gd',
           'm1':'tests/formal/m1_runner.gd','m1fb':'tests/formal/m1_feedback_runner.gd',
           'ft09b04':'tests/formal/ft09_b04_runner.gd'}
MODEL_ONLY = {'ft07'}
SCRATCH_OUT = {'ft07ui','ft03ui','ft07b','ft09b04'}
# Declared exception (same as ft05/run-20261017T033948Z-ir03): ft03_model_runner t09 feeds a deliberately
# non-JSON save; the engine logs this one parse error. Only this line, only for ft03m.
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
ALLOWED_STDERR = {'ft03m':[FT03M_STDERR]}
# Declared pre-existing failure, unchanged since HEAD 2c525a4 (also without any S5 / S6 / S7 / S8 file): ft03_ui_runner.gd:840 expects
# the catch-up notice to begin with "离线补算 200 秒"; since 6a6f80c (M1) formal_main.gd writes
# "离线经营结果已保存：…". Only this check, only for ft03ui; the failed list must equal it exactly.
KNOWN_FAIL = {'ft03ui':['FT-04 R2 UI catch-up done: ready, t=203, report notice']}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
LD = 'src/formal/ui/layout_dialog.gd'
FM = 'src/formal/formal_main.gd'
MI = 'src/formal/ui/map_input.gd'
FV = 'src/formal/ui/field_view.gd'
SS = 'src/formal/session/session.gd'
CM = 'src/formal/model/commands.gd'
LY = 'src/formal/model/layout.gd'
SRUNNER = RUNNERS['ft07s']
NEW = []
# Unchanged at S8: carried as overlays only as the base copies of the negative controls; must equal HEAD.
UNCHANGED = [MI,FV,SS,CM,LY]
OVERLAYS = {rel:ROOT/rel for rel in [LD,FM,URUNNER,SRUNNER]+UNCHANGED}
HEAD_EQUAL = [p for p in subprocess.check_output(['git','ls-files','--','src/formal','tests/formal','content'],
              cwd=ROOT,text=True).splitlines() if p not in OVERLAYS]
WATCHDOG_S = 600
MODE = sys.argv[1]
# Negative controls: one textual replacement each on the current overlay of one file. Each must make the
# UI runner fail (exit 1, failures > 0, no parse error); the overlay copy is restored and re-hashed after.
MUTANTS = {
    # D01: the draft editable outside READY (HALTED / RECOVERING / READ_ONLY / BANKRUPT).
    'l1-edit-outside-ready': (LD,'return m != null and m.session.state == "ready"','return m != null'),
    # D01: a state that stops editing leaves an open draft build mode / confirmation running.
    'l2-build-kept-on-halt': (LD,'\tif not can_edit():\n\t\task.close()\n\t\t_stop_input()\n',''),
    # D01 / §6.2: Esc closes the modal (it may only close a confirmation or end a mode).
    'l3-esc-closes': (LD,'func key_input(ev: InputEventKey) -> bool:\n\tif ask.visible:\n',
                      'func key_input(ev: InputEventKey) -> bool:\n\tif ev.pressed and ev.keycode == KEY_ESCAPE and not ask.visible:\n\t\tclose_view()\n\t\treturn true\n\tif ask.visible:\n'),
    # D02 / L-07: the initial draft not normalised (world device order instead of the intent order).
    'l4-initial-not-normalised': (LD,'return Layout.normalize_intent(cat, fid, raw)["items"]','return raw'),
    # D02: loading over unsaved edits without a confirmation.
    'l5-load-no-confirm': (LD,'\tif dirty:\n\t\t_ask_id = e["id"]\n','\tif false:\n\t\t_ask_id = e["id"]\n'),
    # D02: a loaded draft still marked unsaved.
    'l6-load-keeps-dirty': (LD,'\titems = r["items"]\n\tdirty = false\n','\titems = r["items"]\n'),
    # D02: a failed save drops the unsaved mark.
    'l7-failed-save-clears-dirty': (LD,'\tif r["ok"]:\n\t\tdirty = false\n','\tdirty = false\n\tif r["ok"]:\n'),
    # D02: closing with unsaved edits saves them as a blueprint (a plain cancel must add none).
    'l8-close-autosaves': (LD,'\t_stop_input()\n\titems = []\n',
                           '\t_stop_input()\n\tif dirty:\n\t\tbp.save(fid, null, "自动保存", items)\n\titems = []\n'),
    # D02: a draft move not checked against the draft (an illegal drop accepted).
    'l9-move-unchecked': (LD,'\tvar why := _reasons(d["id"] - 1, it)\n\tif not why.is_empty():\n\t\treturn {"ok": false, "reasons": why}\n',''),
    # D02: a draft build not checked against the draft (a placement on an occupied cell accepted).
    'l10-build-unchecked': (LD,'\tvar why := _reasons(-1, it)\n\tif not why.is_empty():\n\t\tnotice = "草稿：不能放置 %s：%s" % [kind, Reasons.join(cat, why)]\n\t\t_refresh_side()\n\t\treturn\n',''),
    # D01: the host does not forward session changes; a save fault reaches the modal only when t moves.
    'f1-no-status-on-refresh': (FM,'\t# §6.2: state, save fault and alerts reach the modal on every session change, t moved or not.\n\tlayout_dlg.refresh_status()\n',''),
    # D02: keys the draft view does not take (Delete) are not routed to the modal but to the main map.
    'f2-keys-not-routed': (FM,'\tif layout_dlg.visible and not recovery_results.visible:\n\t\tif layout_dlg.key_input(ev):\n\t\t\tget_viewport().set_input_as_handled()\n\t\treturn\n',''),
    # ---- S6 (D03 / D04 / D05)
    # §6.2: a confirmation kept after COINS_SHORT runs by itself once income covers it.
    'a1-auto-apply-when-funded': (LD,'\tif World.field_rec(s.world, fid)["expansions_bought"] != _bought:\n\t\t_rebuild()\n',
        '\tif not held.is_empty() and not applying and s.layout_quote(fid, items).get("funding", {}).get("ok", false):\n\t\t_confirm_apply({"quote_key": held["qk"]})\n\t\treturn\n\tif World.field_rec(s.world, fid)["expansions_bought"] != _bought:\n\t\t_rebuild()\n'),
    # D04: closing the view forgets the transaction pending a save retry (no reopen text, no receipt).
    'a2-close-forgets-pending': (LD,'\t_drop_held()\n\t_stop_input()\n\titems = []\n','\t_drop_held()\n\tpending_nonce = ""\n\t_stop_input()\n\titems = []\n'),
    # §6.2: a draft edit keeps the confirmation kept after COINS_SHORT.
    'a3-edit-keeps-held': (LD,'func _edited() -> void:\n\tif not held.is_empty():\n','func _edited() -> void:\n\tif false:\n'),
    # D03: Confirm carries the live quote instead of the frozen summary (a world change applies unseen).
    'a4-confirm-live-quote': (LD,'\tvar shown := _shown\n','\tvar shown := quote\n'),
    # D03: the quote is made again on every refresh, not only on a world or draft change.
    'a5-quote-every-refresh': (LD,'\tif is_same(w, _q_world):\n\t\treturn\n',''),
    # D03: outside READY apply is closed without naming the next step.
    'a6-no-next-step': (LD,'\t\treturn NEXT_STEP.get(s.state, s.message)\n','\t\treturn "当前不能应用"\n'),
    # D04: a retry that commits the pending transaction shows no receipt.
    'a7-retry-no-receipt': (LD,'\tapply_msg.text = "重试成功：布局交易已应用并保存；回执见差额表上方"\n\tresult_lines = PackedStringArray([_receipt_text(e)])\n',
        '\tapply_msg.text = "重试成功：布局交易已应用并保存；回执见差额表上方"\n\tresult_lines = PackedStringArray()\n'),
    # §6.2: COINS_SHORT drops the confirmation instead of keeping it for a re-confirmation.
    'a8-short-drops-confirmation': (LD,'\t\t\theld = {"nonce": n, "qk": qk}\n','\t\t\ts.layout_drop_nonce(n)\n'),
    # §6.2: a re-confirmation of the same key issues a new nonce instead of using the kept one.
    'a9-reconfirm-new-nonce': (LD,'\tif not held.is_empty() and held["qk"] == qk and s.layout_issued.has(held["nonce"]):\n','\tif false:\n'),
    # §6.2: Back / Esc on the confirmation keeps the confirmation kept after COINS_SHORT.
    'a10-back-keeps-held': (LD,'\t\tif not held.is_empty():\n\t\t\t_drop_held()\n\t\t\tt += "；保留的确认已取消"\n',''),
    # D05: the empty apply message keeps its line in the fixed column.
    'a11-empty-msg-shown': (LD,'\tapply_msg.visible = apply_msg.text != ""\n','\tapply_msg.visible = true\n'),
    # D03: an applied transaction shows no receipt.
    'a12-no-receipt': (LD,'回执见差额表上方" % m.session.last_saved_seq\n\tresult_lines = PackedStringArray([_receipt_text(e)])\n',
        '回执见差额表上方" % m.session.last_saved_seq\n\tresult_lines = PackedStringArray()\n'),
    # D03: NEEDS_RECONFIRM without what changed.
    'a13-reconfirm-no-changes': (LD,'\t\tfor c in _changes(shown, newq):\n','\t\tfor c in []:\n'),
    # ---- S7 (E01 drag hardening / E02 keyboard grid cursor)
    # E01: a release off the map (header / outside the field) commits instead of returning the device.
    'e1-offmap-release-commits': (MI,'\t\t\tif c == NONE:\n\t\t\t\tcancel("在地图外松开，已取消移动，设备留在原位")\n\t\t\t\treturn\n',''),
    # E01: a hold completing off the map anchors at the raw (off-field) cell instead of the device's own place.
    'e2-hold-offmap-raw': (MI,'anchor = Vector2i(dev["x"], dev["y"]) if c == NONE else c - press_off','anchor = host.h_cell_raw(p) - press_off'),
    # E01 / R-05: the wheel zooms while a device is pressed or previewed.
    'e4-wheel-zooms-mid-drag': (MI,'\tif st == PRESS_DEVICE or st == MOVE_PREVIEW:\n\t\treturn false\n\treturn host.h_zoom(p, dir)','\treturn host.h_zoom(p, dir)'),
    # E01 / L-09: hold threshold 349 ms instead of 350 ms.
    'e5-hold-349ms': (MI,'const HOLD_MS := 350','const HOLD_MS := 349'),
    # E01 / L-09: drag threshold 5 px instead of 6 logical px.
    'e6-drag-5px': (MI,'const DRAG_PX := 6.0','const DRAG_PX := 5.0'),
    # E01: losing focus keeps a pointer drag running.
    'e7-focus-loss-keeps-drag': (MI,'\t\tPRESS_DEVICE:\n\t\t\tst = IDLE\n\t\tMOVE_PREVIEW, KEY_MOVE:\n\t\t\tcancel()\n\t\tPAN:\n\t\t\t_end_pan()\n','\t\tPRESS_DEVICE:\n\t\t\tst = IDLE\n\t\tKEY_MOVE:\n\t\t\tcancel()\n\t\tPAN:\n\t\t\t_end_pan()\n'),
    # E01: dragging over a header moves the preview to the raw cell under it.
    'e8-offmap-motion-raw': (MI,'\t\t\tif c == NONE:\n\t\t\t\treturn  # off the map (headers, outside the view or the field): the preview stays\n\t\t\tvar a: Vector2i = c - press_off\n','\t\t\tvar a: Vector2i = host.h_cell_raw(p) - press_off\n'),
    # E02: the cursor is not clamped to the field.
    'k1-cursor-unclamped': (MI,'cursor = host.h_cursor_clamp(cursor if cursor == NONE else cursor + dir)','cursor = host.h_cursor_clamp(cursor) if cursor == NONE else cursor + dir'),
    # E02: the first arrow moves from nowhere instead of placing the cursor at the view centre.
    'k2-first-arrow-moves': (MI,'cursor = host.h_cursor_clamp(cursor if cursor == NONE else cursor + dir)','cursor = host.h_cursor_clamp(cursor + dir)'),
    # E02: the placing anchor is not clamped to the field.
    'k3-anchor-unclamped': (MI,'\t\tvar a: Vector2i = host.h_cursor_clamp(anchor + dir)\n','\t\tvar a: Vector2i = anchor + dir\n'),
    # E02: Enter on the cursor does not select its occupant.
    'k4-enter-no-select': (MI,'\t\t\t\thost.h_select(host.h_occupant(cursor))\n',''),
    # E02: the view does not follow the cursor.
    'k5-no-follow': (FV,'\telif input != null and input.cursor != GridBasis.NONE:\n\t\tensure_visible([input.cursor])\n',''),
    # E02: a mouse press keeps the keyboard cursor drawn.
    'k6-press-keeps-cursor': (MI,'\tcursor_shown = false\n\tif space:','\tif space:'),
    # E02: arrows move the cursor without map focus.
    'k7-cursor-without-focus': (FM,'return session != null and not session.world.is_empty() and view.has_focus()','return session != null and not session.world.is_empty()'),
    # E02: Esc on a keyboard move leaves the cursor where it rode to.
    'k8-esc-keeps-ridden-cursor': (MI,'\t\tif st == KEY_MOVE:\n\t\t\tcursor = cursor_back\n',''),
    # E02: the cursor does not ride with the key-moved machine.
    'k9-cursor-not-riding': (MI,'\tcursor_rides = cursor != NONE and host.h_occupant(cursor) == sel\n','\tcursor_rides = false\n'),
    # E02: the status line keeps describing the pointer after keyboard use.
    'k10-status-not-kbd': (FM,'\tview.follow()\n\t_status_kbd = true\n','\tview.follow()\n'),
    # E02: a mouse press on the hovered cell leaves the status line on the keyboard cursor.
    'k11-press-keeps-status': (FM,'\tview.pointer_pressed.connect(func():\n\t\t_status_kbd = false\n\t\t_refresh_status())\n',''),
    # E02: the draft cursor is not reset when the layout modal opens.
    'k12-draft-cursor-kept': (LD,'\tdinput.cursor = GridBasis.NONE\n\tdinput.cursor_shown = false\n',''),
    # ---- S8 (A03 only pending; a new round keeps the blueprints, L and the per-field counters, clears I; texts)
    # §6.2 / line 263: a committed new round keeps the confirmations issued before it.
    'n1-new-round-keeps-issued': (SS,'\toperating.forecast_cache.clear()\n\tlayout_issued = {}\n\tif state != "readonly":\n\t\t_resume("新一轮',
        '\toperating.forecast_cache.clear()\n\tif state != "readonly":\n\t\t_resume("新一轮'),
    # §6.2 / line 263: a new round committed by retry keeps the confirmations issued before it.
    'n2-retry-keeps-issued': (SS,'\t\toperating.forecast_cache.clear()\n\t\tlayout_issued = {}\n','\t\toperating.forecast_cache.clear()\n'),
    # §6.2: a new round drops the layout log (the receipt window).
    'n3-new-round-clears-log': (CM,'\tc["catchup"] = null\n\tc["wall_consumed_ms"] = maxi(now_ms',
        '\tc["catchup"] = null\n\tc["layout_txn_log"] = []\n\tc["wall_consumed_ms"] = maxi(now_ms'),
    # FT-02 §10.6 / L-10: a new round resets the per-field achievement counters (A03 pending dropped).
    'n4-new-round-resets-ach': (CM,'\t\tf["auto_maint"] = false\n\t\tf["field_rev"] += 1\n',
        '\t\tf["auto_maint"] = false\n\t\tf["field_rev"] += 1\n\t\tf["ach"] = {"a03_pending": false, "a04_streak": 0, "a05_streak": 0}\n'),
    # FT-01 A03: any committed layout (a buy-only one too) sets A03 pending.
    'n5-a03-on-any-layout': (LY,'\tif not moved.is_empty():\n\t\tfr["ach"]["a03_pending"] = true\n','\tfr["ach"]["a03_pending"] = true\n'),
    # L-10: a real move awards A03 at once instead of only setting it pending.
    'n6-a03-awarded': (LY,'\t\tfr["ach"]["a03_pending"] = true\n','\t\tfr["ach"]["a03_pending"] = true\n\t\tc["achievements"]["A03"] = true\n'),
    # FT-01 / §8.1: a committed new round deletes the field's blueprints.
    'n7-new-round-drops-blueprints': (SS,'\tlayout_issued = {}\n\tif state != "readonly":\n\t\t_resume("新一轮',
        '\tlayout_issued = {}\n\tvar bpd: String = store.root.path_join("blueprints/F01")\n\tif DirAccess.dir_exists_absolute(bpd):\n\t\tfor f in DirAccess.get_files_at(bpd):\n\t\t\tDirAccess.remove_absolute(bpd.path_join(f))\n\tif state != "readonly":\n\t\t_resume("新一轮'),
    # §6.2: the main-scene notice of a confirmed new round does not say what was kept.
    't1-no-kept-notice': (FM,'\t\t\t\tnotice = "新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT\n',
        '\t\t\t\tnotice = "新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq]\n'),
    # FT-01 / §8.1: the new-round confirmation does not list the blueprints as kept.
    't2-confirm-no-blueprints': (FM,'、科研点 %d RP、成就、图纸"','、科研点 %d RP、成就"'),
    # D01 / §6.2: the bankrupt status of the layout modal does not say the blueprints stay.
    't3-bankrupt-no-blueprint-note': (LD,'关闭视图后可确认开始新一轮（已存图纸保留）"','关闭视图后可确认开始新一轮"'),
}
# Runner of each control unless one is given on the command line (all others: ft07ui).
MUTANT_RUNNER = {n:'ft07s' for n in ['n1-new-round-keeps-issued','n2-retry-keeps-issued','n3-new-round-clears-log',
    'n4-new-round-resets-ach','n5-a03-on-any-layout','n6-a03-awarded','n7-new-round-drops-blueprints']}

def put(name, obj):
    (E/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def metadata(paths):
    data = {}
    for name in paths:
        p = Path(name)
        data[name] = None if not p.exists() else {
            str(f.relative_to(p)):dict(mode=(s:=f.lstat()).st_mode,size=s.st_size,
                mtime_ns=s.st_mtime_ns,inode=s.st_ino,nlink=s.st_nlink)
            for f in [p]+sorted(p.rglob('*'))}
    return data

def gate(label):
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    games = [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]
    load = subprocess.check_output(['sysctl','-n','vm.loadavg'],text=True).strip()
    top = subprocess.check_output(['ps','-Ao','pid=,pcpu=,comm=','-r'],text=True).splitlines()[:8]
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST','loadavg':load,'top_cpu':[r.strip() for r in top]})
    assert not games, 'Game/editor instance active; no launch'

def overlay(version):
    rows = []
    vdir = E/('drivers/under-test-v%d' % version)
    vdir.mkdir(parents=True,exist_ok=False)
    for rel,src in OVERLAYS.items():
        before = sha(SNAP/rel) if (SNAP/rel).exists() else None
        (SNAP/rel).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(src,SNAP/rel)
        shutil.copyfile(src,vdir/Path(rel).name)
        tracked = subprocess.run(['git','ls-files','--error-unmatch',rel],cwd=ROOT,capture_output=True).returncode == 0
        rows.append({'path':rel,'from':str(src),'tracked_at_head':tracked,'new_file':rel in NEW,
                     'snapshot_before_sha256':before,'overlay_sha256':sha(SNAP/rel),
                     'copy':str((vdir/Path(rel).name).relative_to(E))})
    for rel in HEAD_EQUAL+UNCHANGED:
        assert (SNAP/rel).read_bytes() == subprocess.check_output(['git','show','HEAD:'+rel],cwd=ROOT), rel+' must stay the HEAD copy'
    return {'version':version,'utc':now(),'files':rows,'equal_to_head':HEAD_EQUAL,'unchanged_overlays':UNCHANGED}

# Texture caches copied into the snapshot .godot, each bound to its source by the .md5 source_md5 (SVG and
# the terrain / building PNG of art batches A/B/C and the B04 SVGs of batch D, all committed at HEAD).
CACHED = ['*.svg.import','*.png.import']
# Where a cache is taken from, in order: the worktree .godot (re-imported headless after batch C), then the
# engine-written imports of art batches B and C (same pinned engine, `--headless --import` on their after
# snapshots; B holds the F01 / F02 whole-day ctex, C the v005 building ctex, D the B04 v004 ctex).
CACHE_FROM = [ROOT/'.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261017T100308Z-artB/source-after/.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261017T212338Z-artC/source-after/.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261018T042954Z-artD/source-after/.godot/imported']

def bind(imp):
    m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',imp.read_text())
    assert m, imp
    src = imp.with_suffix('')
    src_md5 = hashlib.md5(src.read_bytes()).hexdigest()
    name = Path(m.group(1)).name
    for d in CACHE_FROM:
        cache,md5f = d/name,(d/name).with_suffix('.md5')
        rec = re.search(r'source_md5="([0-9a-f]+)"',md5f.read_text()) if cache.exists() and md5f.exists() else None
        if rec and rec.group(1) == src_md5:
            break
    else:
        raise AssertionError(('no cache matches source',src))
    imported = SNAP/'.godot/imported'
    shutil.copyfile(cache,imported/cache.name)
    shutil.copyfile(md5f,imported/md5f.name)
    return {'source':str(src.relative_to(SNAP)),'source_sha256':sha(src),'cache':m.group(1),'from':str(d),
        'cache_sha256':sha(imported/cache.name),'source_md5_matches':True}

if MODE == 'prepare':
    assert not SNAP.exists(), 'Do not overwrite fixed input'
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    archive = subprocess.check_output(['git','archive',head,'--']+FIXED,cwd=ROOT)
    SNAP.mkdir()
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = SNAP/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
    ov = overlay(1)
    files = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
             for f in sorted(SNAP.rglob('*')) if f.is_file()]
    imported = SNAP/'.godot/imported'
    imported.mkdir(parents=True)
    binding = [bind(imp) for pat in CACHED for imp in sorted(SNAP.rglob(pat))]
    put('import-cache-binding.json',{'method':'copy only the texture cache whose .md5 source_md5 equals the snapshot source; no script cache',
        'from':[str(d) for d in CACHE_FROM],'patterns':CACHED,'engine_sha256':sha(GODOT),'count':len(binding),'files':binding})
    guard_bytes = subprocess.check_output(['git','show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    host = {'model':subprocess.check_output(['sysctl','-n','hw.model'],text=True).strip(),
            'ncpu':subprocess.check_output(['sysctl','-n','hw.ncpu'],text=True).strip(),
            'os':subprocess.check_output(['sw_vers','-productVersion'],text=True).strip()}
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'reference_source':REF_SOURCE,
        'overlay':ov,'overlay_history':[ov],'files':files,'host':host,
        'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT)})

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
defaults = guard.default_protected(os.environ)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
PROFILE = E/'home-and-default-protection.sb'

if MODE == 'prepare':
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,APP])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    PROFILE.write_text(profile)
    put('isolation.json',{'HOME_identity_changed':False,
        'method':'sandbox-exec: deny child HOME reads/writes except this run dir and the read-only pinned engine app; deny writes to the snapshot except .godot and to both default save roots',
        'home_roots':home_roots,'read_exceptions':[str(E),str(APP)],'write_exception':str(E),
        'snapshot_write_exception':str(SNAP/'.godot'),'default_roots':defaults,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT07 S8 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(PROFILE),PY,'-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: HEAD snapshot + %d overlays + texture cache + HOME read/write canary; no engine launched' % len(OVERLAYS))
elif MODE == 'cases':
    n = 1
    while (E/('a01-cases-v%d.json' % n)).exists():
        n += 1
    name = 'a01-cases-v%d.json' % n
    seed = sys.argv[2] if len(sys.argv) > 2 else '20261017'
    argv = ['/usr/bin/sandbox-exec','-f',str(PROFILE),PY,'-I',str(SNAP/REF),str(SNAP/CONTENT),str(E/name),seed]
    gate('cases-v%d' % n)
    t0 = time.monotonic()
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=300)
    doc = json.loads((E/name).read_text()) if r.returncode == 0 else None
    put('a01-cases-v%d-meta.json' % n,{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,
        'wall_s':round(time.monotonic()-t0,3),'python':subprocess.check_output([PY,'--version'],text=True).strip(),
        'reference_sha256':sha(SNAP/REF),'buildings_json_sha256':sha(SNAP/CONTENT/'buildings.json'),
        'output':name,'output_sha256':sha(E/name) if doc else None,'counts':doc and doc['counts'],
        'reference_read_buildings_sha256':doc and doc['buildings_json_sha256']})
    assert r.returncode == 0 and doc['buildings_json_sha256'] == sha(SNAP/CONTENT/'buildings.json'), r.stderr
    print('cases', name, doc['counts'])
elif MODE == 'bindcache':
    # Add the caches of CACHED patterns that the snapshot .godot does not hold yet (no engine launched; the
    # snapshot manifest never covers .godot). Earlier bindings are kept; the additions are appended.
    doc = json.loads((E/'import-cache-binding.json').read_text())
    have = {b['source'] for b in doc['files']}
    added = [bind(imp) for pat in CACHED for imp in sorted(SNAP.rglob(pat))
             if str(imp.with_suffix('').relative_to(SNAP)) not in have]
    doc.setdefault('added_after_prepare',[]).append({'utc':now(),'patterns':CACHED,'count':len(added),'files':added})
    put('import-cache-binding.json',doc)
    print('bindcache added',[b['source'] for b in added])
elif MODE == 'reoverlay':
    manifest = json.loads((E/'fixed-input.json').read_text())
    ov = overlay(len(manifest['overlay_history'])+1)
    known = {m['path'] for m in manifest['files']}
    for m in manifest['files']:
        if m['path'] in OVERLAYS:
            m['sha256'] = sha(SNAP/m['path'])
            m['bytes'] = (SNAP/m['path']).stat().st_size
    assert all(rel in known for rel in OVERLAYS)
    manifest['overlay'] = ov
    manifest['overlay_history'].append(ov)
    put('fixed-input.json',manifest)
    print('reoverlay v%d' % ov['version'],[r['overlay_sha256'][:12] for r in ov['files']])
elif MODE == 'anchors':
    # No engine, nothing written: every mutation anchor occurs exactly once in the current overlay.
    counts = {name:(SNAP/target).read_text().count(old) for name,(target,old,new) in MUTANTS.items()}
    print(json.dumps(counts,indent=1))
    assert all(c == 1 for c in counts.values()), 'anchor count != 1'
elif MODE in ('parse','run','base','mutant'):
    mutant = None
    if MODE == 'parse':
        label,key,extra = 'parse-'+sys.argv[2]+''.join('-'+x for x in sys.argv[3:4]),sys.argv[2],[]
    elif MODE in ('run','base'):
        label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    else:
        # NAME[@TAG]: the tag only names the result (a rerun of one mutant on a later overlay), never the edit.
        mutant,_,tag = sys.argv[2].partition('@')
        rest = sys.argv[3:]
        key = rest.pop(0) if rest and rest[0] in RUNNERS else MUTANT_RUNNER.get(mutant,'ft07ui')
        label,extra = 'mutant-'+mutant+('-'+tag if tag else ''),rest
    runner = RUNNERS[key]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    manifest0 = json.loads((E/'fixed-input.json').read_text())
    ovfiles = manifest0['overlay']['files']
    # (snapshot path, current overlay copy) pairs put back after the run.
    restore = []
    if mutant:
        target,old,new = MUTANTS[mutant]
        cur_copy = E/ovfiles[[f['path'] for f in ovfiles].index(target)]['copy']
        src = (SNAP/target).read_text()
        assert src == cur_copy.read_text(), 'snapshot file must be the current overlay before mutating'
        assert src.count(old) == 1, ('mutation anchor must occur once',mutant)
        mfile = E/('drivers/mutants/%s-%s.gd' % (Path(target).stem,mutant+('-'+tag if tag else '')))
        assert not mfile.exists(), 'Preserve prior mutant copy; do not overwrite'
        restore = [(target,cur_copy)]
    elif MODE == 'base':
        base_rows = []
        for f in ovfiles:
            if f['tracked_at_head']:
                cur_copy = E/f['copy']
                assert (SNAP/f['path']).read_bytes() == cur_copy.read_bytes(), 'snapshot file must be the current overlay'
                restore.append((f['path'],cur_copy))
    (E/label).mkdir(exist_ok=False)
    gate(label)
    if mutant:
        (E/'drivers/mutants').mkdir(exist_ok=True)
        mfile.write_text(src.replace(old,new))
        shutil.copyfile(mfile,SNAP/target)
        put(label+'-mutation.json',{'mutant':mutant,'file':target,'runner':key,'base_copy':str(cur_copy.relative_to(E)),
            'base_sha256':sha(cur_copy),'mutant_copy':str(mfile.relative_to(E)),'mutant_sha256':sha(mfile),
            'old':old,'new':new})
    elif MODE == 'base':
        for rel,cur_copy in restore:
            head_bytes = subprocess.check_output(['git','show',manifest0['snapshot_commit']+':'+rel],cwd=ROOT)
            (SNAP/rel).write_bytes(head_bytes)
            base_rows.append({'path':rel,'snapshot_commit':manifest0['snapshot_commit'],
                'base_sha256':sha(SNAP/rel),'overlay_copy':str(cur_copy.relative_to(E)),'overlay_sha256':sha(cur_copy)})
        put(label+'-base.json',{'runner':key,'files':base_rows,
            'kept_new_files':[f['path'] for f in ovfiles if not f['tracked_at_head']]})
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    limit = 120 if MODE == 'parse' else WATCHDOG_S
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(PROFILE)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':limit,
            'runner':runner,'runner_sha256':sha(SNAP/runner),
            'overlay_sha256':{rel:sha(SNAP/rel) for rel in OVERLAYS},
            'head_equal_sha256':{rel:sha(SNAP/rel) for rel in HEAD_EQUAL},
            'wrapper_sha256':sha(Path(__file__).resolve())})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=SNAP,stdout=so,stderr=se,text=True)
            put(label+'-process.json',{'pid':p.pid,'start_utc':now()})
            try:
                p.wait(timeout=limit)
                timing['watchdog_fired'] = False
            except subprocess.TimeoutExpired:
                timing['watchdog_fired'] = True
                p.terminate()
                try:
                    p.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    p.kill()
                    p.wait(timeout=10)
            timing['wall_s'] = round(time.monotonic()-t0,3)
        put(label+'-exit.json',{'exit':p.returncode,'pid_ended':p.poll() is not None,'end_utc':now(),**timing})
        return p.returncode
    engine = ['--headless','--path',str(SNAP)]+(['--check-only'] if MODE == 'parse' else [])+['--script',runner]
    out = E/label
    if MODE == 'parse':
        game = []
    elif key in MODEL_ONLY:
        game = ['--out='+str(out/'result.json')]+extra
    elif key in SCRATCH_OUT:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json')]+extra
    else:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    for rel,cur_copy in restore:
        shutil.copyfile(cur_copy,SNAP/rel)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed,
        'restored_from':[str(c.relative_to(E)) for _,c in restore]})
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    allowed = ALLOWED_STDERR.get(key,[])
    unexpected = [l for l in errors if l not in allowed]
    declared = KNOWN_FAIL.get(key) if MODE in ('run','base') else None
    clean = status == 'SPAWNED' and not timing.get('watchdog_fired') and not unexpected
    engine_ok = clean and result[1] == (1 if (mutant or declared) else 0)
    ok = engine_ok and before == after and not changed
    summary = {'stderr_error_lines':errors,'stderr_allowed':allowed,'stderr_unexpected':unexpected}
    if MODE != 'parse':
        rf = out/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        summary.update({'checks':rec and rec['checks'],'failures':rec and rec['failures'],
            'failed':[str(r.get('id',r.get('case','')))+' '+r['name'] for r in rec['results'] if not r['ok']] if rec else None})
        if mutant:
            ok = ok and rec is not None and rec['failures'] > 0
            summary['detected'] = ok
        elif declared:
            summary['declared_failures'] = declared
            ok = ok and rec is not None and rec['checks'] > 0 and summary['failed'] == declared
        else:
            ok = ok and rec is not None and rec['failures'] == 0 and rec['checks'] > 0
    if mutant:
        verdict = 'DETECTED (mutant rejected)' if ok else 'NOT DETECTED; STOP'
    elif ok:
        verdict = 'PASS (declared pre-existing failure only)' if declared else 'PASS'
    else:
        verdict = 'INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'
    put(label+'-result.json',{'pass':ok,'status':verdict,'mode':MODE,
        'guard_status':status,'engine_ok':engine_ok,'defaults_identical':before==after,
        'input_unchanged':not changed,**summary,**timing})
    short = {k:summary.get(k) for k in ('checks','failures','stderr_unexpected')}
    short['failed'] = (summary.get('failed') or [])[:20]
    print(label,verdict,timing,short,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
