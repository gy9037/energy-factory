import json, os, glob, collections, sys

O = os.path.dirname(os.path.abspath(__file__))
groups = json.load(open(os.path.join(O, 'groups.json')))


def norm(p):
    return '/'.join(str(p).split('/')[-3:])


out = {'groups': [], 'totals': collections.Counter(), 'items': collections.defaultdict(list),
       'new_issues': [], 'wrap_issue_rows': 0, 'problems': []}
for g in [x for x in groups if os.path.exists(os.path.join(O, x['group'], 'exit.json'))]:
    G = os.path.join(O, g['group'])
    todo = json.load(open(os.path.join(G, 'todo.json')))
    want = {norm(r['path']): r for r in todo['rows']}
    ra = os.path.join(G, 'reassigned.json')
    if os.path.exists(ra):
        for x in json.load(open(ra))['rows']:
            want.pop(norm(x), None)
    gi = {'group': g['group'], 'session': open(os.path.join(G, 'session-requested.txt')).read().strip()}
    try:
        gi['exit'] = json.load(open(os.path.join(G, 'exit.json')))['exit_code']
    except Exception:
        gi['exit'] = None
    models, sids, tools, reads, writes, cost, sub = set(), set(), collections.Counter(), set(), [], 0.0, None
    runs = [os.path.join(G, 'claude-output.jsonl')] + sorted(glob.glob(os.path.join(G, 'cont*', 'claude-output.jsonl')))
    gi['runs'] = []
    for run in runs:
      rsess = open(os.path.join(os.path.dirname(run), 'session-requested.txt')).read().strip()
      rsids, rsub, rcost = set(), None, None
      for l in open(run, 'rb').read().split(b'\n'):
          try:
              d = json.loads(l)
          except Exception:
              continue
          if d.get('type') == 'assistant':
              models.add(d['message'].get('model'))
              sids.add(d.get('session_id')); rsids.add(d.get('session_id'))
              for c in d['message'].get('content', []):
                  if c.get('type') == 'tool_use':
                      tools[c['name']] += 1
                      fp = c['input'].get('file_path', '')
                      if c['name'] == 'Read' and fp.endswith('.png'):
                          reads.add(norm(fp))
                      if c['name'] in ('Write', 'Edit'):
                          writes.append(fp)
          if d.get('type') == 'result':
              rcost, rsub = d.get('total_cost_usd'), d.get('subtype')
      cost += rcost or 0; sub = rsub
      gi['runs'].append(dict(run=os.path.relpath(run, G), requested=rsess, sids=sorted(x for x in rsids if x), subtype=rsub, cost=rcost))
      if rsids and rsids != {rsess}:
        out['problems'].append((g['group'], 'session mismatch', run, sorted(x for x in rsids if x), rsess))
    gi.update(models=sorted(m for m in models if m), sids=sorted(s for s in sids if s), tools=dict(tools),
              cost=cost, subtype=sub)
    bad_w = [w for w in writes if not w.startswith(G + '/')]
    if bad_w:
        out['problems'].append((g['group'], 'writes outside', bad_w))
    if 'Bash' in tools:
        out['problems'].append((g['group'], 'used Bash', tools['Bash']))
    if '<synthetic>' in models:
        out['problems'].append((g['group'], 'synthetic (API error) entries'))
    got = {}
    for f in glob.glob(os.path.join(G, 'page-*.json')):
        pj = json.load(open(f))
        for r in pj.get('rows', []):
            got[norm(r.get('path', ''))] = (pj.get('page'), r)
    cnt = collections.Counter()
    for k, w in want.items():
        if k not in got:
            cnt['missing'] += 1
            out['problems'].append((g['group'], 'row missing', k))
            continue
        page, r = got[k]
        res = str(r.get('result', '')).upper()
        cnt[res] += 1
        v = r.get('viewed')
        if v is True:
            if k not in reads:
                out['problems'].append((g['group'], 'viewed=true but not Read', k))
        elif isinstance(v, str) and v.startswith('same-hash-as:'):
            src = norm(v.split(':', 1)[1])
            sh = {norm(x['path']): x['sha256'] for x in todo['rows']}
            if src not in reads:
                out['problems'].append((g['group'], 'same-hash source not Read', k, src))
            if sh.get(src) != w['sha256']:
                out['problems'].append((g['group'], 'same-hash claim but hash differs', k, src))
        elif res != 'NOT-VIEWED':
            out['problems'].append((g['group'], 'viewed flag odd', k, v))
        out['wrap_issue_rows'] += 1 if r.get('wrap_issues') else 0
    gi['counts'] = dict(cnt)
    out['totals'].update(cnt)
    try:
        f = json.load(open(os.path.join(G, 'findings.json')))
        gi['findings_keys'] = list(f.keys()) if isinstance(f, dict) else 'list'
        for key in ('a', 'items', 'batch10_items', 'a_items'):
            if isinstance(f, dict) and key in f:
                for it in f[key] if isinstance(f[key], list) else [{'item': kk, **(vv if isinstance(vv, dict) else {'verdict': vv})} for kk, vv in f[key].items()]:
                    out['items'][str(it.get('item') or it.get('id'))].append((g['group'], str(it.get('verdict') or it.get('result'))[:80]))
        for key in ('c', 'new_issues', 'new_differences', 'c_new_differences'):
            if isinstance(f, dict) and key in f:
                for it in f[key]:
                    out['new_issues'].append(dict(group=g['group'], **{k2: it.get(k2) for k2 in ('id', 'page', 'variant', 'severity', 'caused_by_batch10', 'desc', 'description', 'phenomenon')}))
    except Exception as e:
        out['problems'].append((g['group'], 'findings.json unreadable', str(e)))
    out['groups'].append(gi)

out['totals'] = dict(out['totals'])
json.dump(out, open(os.path.join(O, 'aggregate.json'), 'w'), ensure_ascii=False, indent=1)
print(json.dumps({'totals': out['totals'], 'problems': len(out['problems']), 'new_issues': len(out['new_issues'])}, ensure_ascii=False))
for p in out['problems'][:40]:
    print('P', p)
for g in out['groups']:
    print(g['group'], g['exit'], g['models'], g['subtype'], round(g['cost'] or 0, 2), g['counts'], g.get('findings_keys'))
