import json, glob, os, collections
R = '/Users/guoyong/AI开发项目/Idea Lab/reactor-idle'
RS = R + '/research/'
O = os.path.dirname(os.path.abspath(__file__))
def norm(p): return '/'.join(str(p).split('/')[-3:])
b9 = json.load(open(RS + '2026-11-10-r9g14-claude-dev-batch9-exp04/screenshots.json'))
b8 = json.load(open(RS + '2026-11-09-r9g14-claude-dev-batch8-wrap/screenshots.json'))
key = lambda r: (r['page'], r['window'], r['scale'], r['theme'], r['path'].split('/')[-1])
m8 = {key(r): r for r in b8}
rev8 = {}
for f in glob.glob(RS + '2026-11-10-r9g14-batch8-a3-review/g*/page-*.json'):
    pj = json.load(open(f))
    for r in pj.get('rows', []):
        rev8[norm(r['path'])] = {k: r.get(k) for k in ('result', 'diff', 'batch8_items', 'wrap_issues', 'new_issues')}
un = {norm(r['path']): r.get('batch7_review') for r in json.load(open(RS + '2026-11-10-r9g14-batch8-a3-review/unchanged.json'))['rows']}
DP = RS + '2026-10-30-ui-design-pack/'
def design(p):
    for d in (DP + 'pages-r3/' + p, DP + 'pages-r3-income/' + p):
        if os.path.isdir(d):
            return d, sorted(x for x in os.listdir(d) if x.endswith('.png'))
    return None, []
EXP_ITEMS = ['X2 1920 次要文字 14/16/18（1280 保持 12/14/16）', 'X5 红色原因行金额改金币图标+数值', 'X6 表格标签亮色 #deeaed 400', 'X1/X3/X4 不应变化（原因块保留、弹窗尺寸、状态行）']
SCROLL = {'12SLOT-draft', '12SLOT-draft-selected', 'LAY-01', 'LAY-02', 'LAY-04', 'LAY-07', 'LAY-08', 'FLOW-CANCEL-REPAIR', 'FLOW-END', 'FLOW-REPAIR', 'FLOW-REPAIR-DISABLED', 'FLOW-RECOVERY', 'FLOW-UPGRADE', 'ZH-AGG', 'ZH-G1BADGE-SELECTED-R0', 'H01', 'A1-selected', 'SYS-PROGRESS', 'SYS-PROGRESS-DONE', 'STATE-HALT', 'STATE-BANKRUPT', 'STATE-STALE-LOCK', 'STATE-OFFLINE', 'T-06', 'T-07', 'T-08'}
def items(p):
    it = []
    if p.startswith('EXP-'): it += EXP_ITEMS
    if p == 'FLOW-CANCEL-REPAIR': it.append('R1 1280@150 “维修进度 0% · 剩 10 秒”行应可见（第八批被整行隐藏）')
    if p == 'FIRSTRUN-tutorial': it.append('R2 教程浮窗不得只露地图标题/工具条残边（标题与工具条完整可见或完全遮住），不压右栏')
    if p in ('12SLOT-locate', '12SLOT-tutorial'): it.append('B2b 不回退：教程浮窗首行不被裁、1920@150 与 1280@100 不压右栏')
    it.append('整行规则不回退（R1 改为“墨迹带”判定，作用于所有整行滚动区）：滚动区首屏末行不得出现半行；原被隐藏的行重新出现属预期')
    it.append('断行 §12.2 四条；其他连带变化（文字消失、截断、布局跳动）')
    return it
ch = [r for r in b9 if m8[key(r)]['sha256'] != r['sha256']]
bypage = collections.OrderedDict()
for r in ch: bypage.setdefault(r['page'], []).append(r)
groups, cur = [], []
for p, rows in bypage.items():
    if cur and sum(len(bypage[x]) for x in cur) + len(rows) > 36:
        groups.append(cur); cur = []
    cur.append(p)
if cur: groups.append(cur)
gl = []
for i, ps in enumerate(groups, 1):
    G = 'g%02d' % i
    os.makedirs(os.path.join(O, G), exist_ok=True)
    todo = {'source': 'research/2026-11-10-r9g14-claude-dev-batch9-exp04/screenshots.json（第九批 suite-r3r9g14b9）对 research/2026-11-09-r9g14-claude-dev-batch8-wrap/screenshots.json（第八批 suite-r3r9g14b8-r2）按位置 hash 不同', 'pages': [], 'rows': []}
    for p in ps:
        dd, df = design(p)
        pg = {'page': p, 'images': len(bypage[p]), 'batch9_items': items(p), 'design_dir': dd, 'design_files': df}
        if p == 'EXP-04':
            pg['candidate_dir'] = RS + '2026-10-30-ui-design-pack/pending-design-r9d8/batch-11-claude-revision/exp04'
            pg['candidate_note'] = 'batch-11 候选（未批准接入，只作对照；金币图标、亮色标签、1920 次要字号来自用户第 13 节决定，候选与第 13 节冲突处以第 13 节为准：状态行保持正文+2 Medium、弹窗尺寸维持 R9d4 定值、红色原因行保留）'
            pg['candidate_files'] = ['candidate-1280-100-day.png', 'candidate-1920-100-day.png']
        todo['pages'].append(pg)
        for r in bypage[p]:
            o = m8[key(r)]; n = norm(o['path'])
            prev = {'source': 'batch8-review', **rev8[n]} if n in rev8 else ({'source': 'batch7-or-earlier (第八批字节未变，沿用)', 'batch7_review': un.get(n)} if n in un else None)
            todo['rows'].append({'page': p, 'window': r['window'], 'scale': r['scale'], 'theme': r['theme'], 'path': r['path'], 'sha256': r['sha256'], 'before_path': o['path'], 'prev_review': prev})
    json.dump(todo, open(os.path.join(O, G, 'todo.json'), 'w'), ensure_ascii=False, indent=1)
    gl.append({'group': G, 'pages': ps, 'images': len(todo['rows'])})
json.dump(gl, open(os.path.join(O, 'groups.json'), 'w'), ensure_ascii=False, indent=1)
for g in gl: print(g)
print(sum(g['images'] for g in gl))
