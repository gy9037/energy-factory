"""Close the stopped S1 attempt without rewriting prior run results."""
import json,hashlib,argparse
from pathlib import Path
from PIL import Image,ImageStat
P=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser();ap.add_argument('--run-root',type=Path,required=True);args=ap.parse_args()
RUN=args.run_root.resolve()
assert RUN.parent==P/'docs/verification/evidence/ui-remainder' and RUN.name!='run-20261026T124045Z'
assert not (RUN/'SHA256SUMS').exists(),'sealed root immutable'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(name,x):(RUN/name).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n')
record=json.loads((P/'docs/formal-art/ui-remainder-import-record.json').read_text())
used={'button-normal':'Theme/Button/normal','button-hover':'Theme/Button/hover','button-pressed':'Theme/Button/pressed,hover_pressed','button-disabled':'Theme/Button/disabled','button-focus':'Theme/Button/focus','resource-strip':'FM Root/TopBar,StatusBar','resource-chip':'FM top_coins/land/rp/tech/time/save Label normal','panel':'FM menu/panel, BM draft shared','dialog':'FM explicit overlays, IS confirmation','card':'IS region cards','card-inset':'IS OperationsFlow Label normal','selection':'BM selected, SP button groups, HP topics, IS navigation','notice-neutral':'FM notice_label','notice-info':'FM TutorialEntry','notice-warning':'FM ReadOnlyBar, SEL Warn','notice-error':'FM HaltBar, SEL Problems','notice-success':'FM CompletionToast','divider':'Theme/HSeparator'}
usage=[]
for a in record['assets']:
    k=a['id'].removeprefix('efui-')
    usage.append({'id':a['id'],'source_sha':a['source_sha256'],'product_sha':sha(P/a['destination'].removeprefix('res://')),'consumer':used.get(k),'status':'wired_candidate_blocked_layout' if k in used else ('probe_only_not_product_title' if k=='page-header' else 'import_only_S2_S3_pending'),'slices':a['nine_slice_ltrb'],'source_size':a['source_size']})
dump('asset-usage.json',usage)
screens=[]
for p in sorted(RUN.glob('*/jobs/*/screens/*.png')):
    im=Image.open(p).convert('RGB');colors=im.getcolors(im.width*im.height);std=max(ImageStat.Stat(im).stddev)
    screens.append({'file':str(p.relative_to(RUN)),'sha256':sha(p),'size':list(im.size),'unique_colors':len(colors),'std_max':std,'nonblank':len(colors)>32 and std>3,'visual_review':'NOT RUN: executor cannot read images'})
dump('screenshots.json',screens)
jobs=json.loads((RUN/'suite-final-03/final-integrity.json').read_text())['jobs']
dump('s1-summary.json',{'status':'review','reason':'B1/B2 fixed mechanically; non-author visual review pending','checks':sum(j.get('checks') or 0 for j in jobs),'failures':sum(j.get('failures') or 0 for j in jobs),'probe_checks':221,'probe_failures':0,'screenshots_all_attempts':len(screens),'all_images_nonblank':all(s['nonblank'] for s in screens),'asset_count':46,'wired_style_ids':len(used),'source_only_probe_id':'page-header','not_wired_icons':27,'checkpoint':'3d6d15be (blocked only); fixes uncommitted','no_pr':True})
# Seal audit-visible evidence and sources, excluding reproducible engine caches and scratch data.
files=[]
for p in RUN.rglob('*'):
    rel=p.relative_to(RUN)
    if p.is_file() and not set(rel.parts)&{'.godot','home','scratch','__pycache__'} and p.name!='SHA256SUMS':files.append(p)
(RUN/'SHA256SUMS').write_text(''.join(sha(p)+'  '+str(p.relative_to(RUN))+'\n' for p in sorted(files)))
print(json.dumps({'files':len(files),'seal_sha':sha(RUN/'SHA256SUMS'),'screenshots':len(screens),'checks':sum(j.get('checks') or 0 for j in jobs),'failures':sum(j.get('failures') or 0 for j in jobs)},ensure_ascii=False))
