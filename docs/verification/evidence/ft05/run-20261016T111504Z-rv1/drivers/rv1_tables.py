"""Read-only summary of the R-V1 result.json files into tables.json and tables.md (no engine run)."""
from pathlib import Path
import json

E = Path(__file__).resolve().parents[1]
R = [1, 2, 3]
out = {'equiv': {}, 'dense': {}, 'block': {}, 'gates': []}
md = []

def load(p):
    return json.loads((E/p).read_text())

def ms(us):
    return round(us/1000, 1)

# gates: load average and clear flag of every process gate
for g in sorted(E.glob('*-process-gate.json')):
    j = json.loads(g.read_text())
    out['gates'].append({'gate': g.name, 'clear': j['clear'], 'loadavg': j.get('loadavg'), 'utc': j['utc']})

md.append('### equiv per-lane OperatingStep ms (driver timing, after the caller deep copy)\n')
md.append('| case | run | ref steps | new_cache steps | new_nocache steps | wrapper wall_s | load at start |')
md.append('|---|---|---|---|---|---:|---|')
for case in ['small', 'large-c', 'large-d']:
    for i in R:
        lab = 'equiv-%s-r%d' % (case, i)
        j = load(lab+'/result.json')
        w = load(lab+'-result.json')
        g = load(lab+'-process-gate.json')
        t = j['timing']
        row = {}
        for lane in ['ref', 'new_cache', 'new_nocache']:
            ks = [k for k in t if k.endswith('/'+lane)]
            row[lane] = {k: t[k] for k in ks}
        out['equiv'][lab] = {'timing': t, 'wall_s': w['wall_s'], 'loadavg': g['loadavg']}
        if case == 'small':
            cells = ['%.1f total' % sum(v['total_ms'] for v in row[l].values()) for l in ['ref', 'new_cache', 'new_nocache']]
        else:
            cells = [' + '.join('%.0f' % x for x in list(row[l].values())[0]['steps_ms']) for l in ['ref', 'new_cache', 'new_nocache']]
        md.append('| %s | r%d | %s | %s | %s | %.1f | %s |' % (case, i, *cells, w['wall_s'], g['loadavg']))

md.append('\n### dense model layer (K=45 samples per run; us; p50 / p90 / max)\n')
md.append('| item | r1 | r2 | r3 |')
md.append('|---|---|---|---|')
keys = ['plain_caller_dup_us', 'plain_step_us', 'plain_dup_plus_step_us', 'ref_caller_dup_us', 'ref_step_us',
        'ref_dup_plus_step_us', 'new_caller_dup_us', 'new_step_us', 'new_dup_plus_step_us', 'validate_us',
        'payload_text_us', 'envelope_bytes_us', 'commit_us']
dense = {i: load('rv1-dense-r%d/result.json' % i) for i in R}
for k in keys:
    md.append('| %s | %s |' % (k, ' | '.join('%d / %d / %d' % (dense[i]['timing']['model'][k]['p50'], dense[i]['timing']['model'][k]['p90'],
        dense[i]['timing']['model'][k]['max']) for i in R)))
out['dense']['model'] = {i: dense[i]['timing']['model'] for i in R}

md.append('\n### dense Session.frame / FormalMain._process (45 calls per run; us; p50 / p90 / max)\n')
md.append('| layer | part | item | r1 | r2 | r3 |')
md.append('|---|---|---|---|---|---|')
for layer in ['session', 'ui']:
    for part in ['no_save', 'save_point']:
        for k in ['call_us', 'operating_step_us', 'outside_operating_step_us', 'engine_frame_after_call_us']:
            if k not in dense[1]['timing'][layer][part]: continue
            cells = []
            for i in R:
                s = dense[i]['timing'][layer][part][k]
                cells.append('%d / %d / %d (n=%d)' % (s['p50'], s['p90'], s['max'], s['n']))
            md.append('| %s | %s | %s | %s |' % (layer, part, k, ' | '.join(cells)))
out['dense']['layers'] = {i: {L: dense[i]['timing'][L] for L in ['session', 'ui']} for i in R}
out['dense']['ui_idle_engine_frame_us'] = {i: dense[i]['timing']['ui_idle_engine_frame_us'] for i in R}
out['dense']['fixture'] = {k: v for k, v in dense[1]['fixture'].items() if k != 'validation_errors'}
out['dense']['ui_view'] = dense[1]['ui_view']

md.append('\n### block frames (one call each; ms)\n')
md.append('| case | run | layer | frame | t_after | reason | call | OperatingStep | outside | engine frame after | cand. ticks | forecast ticks | hits | saved |')
md.append('|---|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---|')
for case in ['block-c', 'block-d']:
    out['block'][case] = {}
    for i in R:
        j = load('rv1-%s-r%d/result.json' % (case, i))
        out['block'][case][i] = {'session_rows': j['session_rows'], 'ui_rows': j['ui_rows'],
            'components': j['timing']['components_on_block_result'], 'fixture': {k: v for k, v in j['fixture'].items() if k != 'validation_errors'}}
        for layer, rows in [('session', j['session_rows']), ('ui', j['ui_rows'])]:
            for r in rows:
                t = r['timing']
                md.append('| %s | r%d | %s | %d | %d | %s | %.1f | %.1f | %.1f | %s | %d | %d | %d | %s |' % (case, i, layer, r['i']+1, r['t_after'],
                    r['reason'], ms(t['call_us']), ms(t['operating_step_us']), ms(t['outside_operating_step_us']),
                    '%.1f' % ms(t['engine_frame_after_call_us']) if 'engine_frame_after_call_us' in t else '-',
                    r['candidate_ticks'], r['forecast_ticks'], r['cache_hits'], r['saved']))
md.append('\n### save-path components on the reopened block result (ms, 3 samples each)\n')
md.append('| case | run | caller_dup | validate | envelope_bytes | commit |')
md.append('|---|---|---|---|---|---|')
for case in ['block-c', 'block-d']:
    for i in R:
        c = out['block'][case][i]['components']
        md.append('| %s | r%d | %s |' % (case, i, ' | '.join(', '.join('%.1f' % ms(x) for x in c[k]) for k in ['caller_dup_us', 'validate_us', 'envelope_bytes_us', 'commit_us'])))

(E/'tables.json').write_text(json.dumps(out, ensure_ascii=False, indent=1)+'\n')
(E/'tables.md').write_text('\n'.join(md)+'\n')
print('\n'.join(md))
