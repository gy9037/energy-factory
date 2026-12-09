import json, glob, os, collections
R = '/Users/guoyong/AI开发项目/Idea Lab/reactor-idle'
RS = R + '/research/'
O = os.path.dirname(os.path.abspath(__file__))
def norm(p): return '/'.join(str(p).split('/')[-3:])
key = lambda r: (r['page'], r['window'], r['scale'], r['theme'], r['path'].split('/')[-1])
b10 = json.load(open(RS + '2026-11-10-r9g14-claude-dev-batch10-design/screenshots.json'))
b9 = json.load(open(RS + '2026-11-10-r9g14-claude-dev-batch9-exp04/screenshots.json'))
b8 = json.load(open(RS + '2026-11-09-r9g14-claude-dev-batch8-wrap/screenshots.json'))
m9 = {key(r): r for r in b9}; m8 = {key(r): r for r in b8}
def revs(d):
    out = {}
    for f in glob.glob(RS + d + '/g*/page-*.json'):
        for r in json.load(open(f)).get('rows', []):
            out[norm(r['path'])] = r
    return out
rev9 = revs('2026-11-10-r9g14-batch9-a3-review'); rev8 = revs('2026-11-10-r9g14-batch8-a3-review')
un = {norm(r['path']): r.get('batch7_review') for r in json.load(open(RS + '2026-11-10-r9g14-batch8-a3-review/unchanged.json'))['rows']}
K = ('result', 'diff', 'wrap_issues', 'new_issues')
def prev(r):
    p9 = norm(m9[key(r)]['path']); p8 = norm(m8[key(r)]['path'])
    if p9 in rev9: return {'source': 'batch9-review', **{k: rev9[p9].get(k) for k in K}}
    if p8 in rev8: return {'source': 'batch8-review（第九批字节未变，沿用）', **{k: rev8[p8].get(k) for k in K}}
    if p8 in un: return {'source': 'batch7-or-earlier（第八、九批字节未变，沿用）', 'batch7_review': un[p8]}
    return None
DP = RS + '2026-10-30-ui-design-pack/'
B12 = DP + 'pending-design-r9d8/batch-12-claude-revision/proposals/'
def design(p):
    for d in (DP + 'pages-r3/' + p, DP + 'pages-r3-income/' + p):
        if os.path.isdir(d):
            return d, sorted(x for x in os.listdir(d) if x.endswith('.png'))
    return None, []
def items(p):
    it = []
    if p in ('LAY-04', '12SLOT-draft', '12SLOT-draft-selected') or p.startswith('LAY-'):
        it.append('A1 差额表：标题句“差额表（当前预览…未应用）”不再出现在差额列表内；1280@150 差额列表首屏 2 整行、无半行；首条金额看不到属已知（R03）；其他组合不得比 before 少行或出现半行')
    if p.startswith(('FLOW-', 'SYS-', 'STATE-', 'A-', 'T-', 'BUILD-', 'EXP-', 'ZH-', 'LAY-', '12SLOT-', 'H0', 'SET-')):
        it.append('B1 卡片：滚动区首屏每张卡要么卡头（上边框+标题行）完整可见、要么整卡不可见；不得只露卡上边框；可见箭头所属那一排必须可见；被裁卡底部开口、不画假下边框')
    if p in ('12SLOT-tutorial', '12SLOT-locate', '12SLOT-entry', '12SLOT-help', '12SLOT-menu', '12SLOT-settings') or p.startswith('T-'):
        it.append('C1 教程浮窗（仅 1280@125/150）：浮窗在左导航与右栏之间的地图列内，不压右栏、地图工具条、顶栏、状态栏；字号不缩；正文可滚动且首屏无半行；地图标题不出现残边。1280@100 与 1920 三档应与第九批位置相同')
    if p == 'H02':
        it.append('D2 H02 文案为“列依次是 A–Z、AA–AJ”（原“列是 A–Z 和 AA–AJ”），无 §12 四条断行问题')
    it.append('整行规则不回退：滚动区首屏末行与到底时首行不得出现半行')
    it.append('断行 §12.2 四条；其他连带变化（文字消失、截断、布局跳动）；E2 未实现，不检查段末单字')
    return it
ch = [r for r in b10 if m9[key(r)]['sha256'] != r['sha256']]
bypage = collections.OrderedDict()
for r in ch: bypage.setdefault(r['page'], []).append(r)
groups, cur = [], []
for p, rows in bypage.items():
    if cur and sum(len(bypage[x]) for x in cur) + len(rows) > 20:
        groups.append(cur); cur = []
    cur.append(p)
if cur: groups.append(cur)
gl = []
for i, ps in enumerate(groups, 1):
    G = 'g%02d' % i
    os.makedirs(os.path.join(O, G), exist_ok=True)
    todo = {'source': 'research/2026-11-10-r9g14-claude-dev-batch10-design/screenshots.json（第十批 suite-r3r9g14b10-r2）对 research/2026-11-10-r9g14-claude-dev-batch9-exp04/screenshots.json（第九批 suite-r3r9g14b9）按位置 hash 不同', 'pages': [], 'rows': []}
    for p in ps:
        dd, df = design(p)
        pg = {'page': p, 'images': len(bypage[p]), 'batch10_items': items(p), 'design_dir': dd, 'design_files': df}
        if p in ('LAY-04', '12SLOT-draft', '12SLOT-draft-selected'):
            pg['candidate_dir'] = B12 + 'a'; pg['candidate_files'] = ['a1-keep64-LAY-01-1280-150-day-U3.png']
            pg['candidate_note'] = 'batch-12 方案 A1 示意（用户第 16 节已选 A1；示意列表内容为占位，不是真实数据）'
        if p in ('12SLOT-tutorial', '12SLOT-locate'):
            pg['candidate_dir'] = B12 + 'c'; pg['candidate_files'] = ['c1-A-01-1280-125-day-tutorial.png', 'c1-A-01-1280-150-day-tutorial.png']
            pg['candidate_note'] = 'batch-12 方案 C1 示意（用户第 16 节已选 C1）；示意可放区与产品实际右栏/状态栏位置不同，按产品实测节点判'
        todo['pages'].append(pg)
        for r in bypage[p]:
            o = m9[key(r)]
            todo['rows'].append({'page': p, 'window': r['window'], 'scale': r['scale'], 'theme': r['theme'], 'path': R + '/' + r['path'] if not r['path'].startswith('/') else r['path'], 'sha256': r['sha256'], 'before_path': o['path'], 'prev_review': prev(r)})
    json.dump(todo, open(os.path.join(O, G, 'todo.json'), 'w'), ensure_ascii=False, indent=1)
    gl.append({'group': G, 'pages': ps, 'images': len(todo['rows'])})
json.dump(gl, open(os.path.join(O, 'groups.json'), 'w'), ensure_ascii=False, indent=1)
for g in gl: print(g['group'], g['images'], ','.join(g['pages']))
print(sum(g['images'] for g in gl), len(gl))
