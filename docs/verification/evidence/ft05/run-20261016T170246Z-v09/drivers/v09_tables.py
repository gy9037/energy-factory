"""FT05 V09 tables: merge every PASS process of this run into per-fixture / per-path statistics.
Only processes whose wrapper <label>-result.json says pass are used; STOPped processes are listed but
not merged. Writes tables.json and tables.md in the run dir. Wall-clock values are microseconds (us)
unless the column says ms / s."""
from pathlib import Path
import json
import re

E = Path(__file__).resolve().parents[1]
CAND = [4000, 15000, 33000]
ORDER = ['dense', 'solar', 'afford', 'bmid', 'd', 'dusk', 'c', 'blate', 'a', 'replica']
PATH = {'dense': 'P0 selling (early return)', 'solar': 'P0 no normal sale candidate (early return)',
        'afford': 'P0 can_afford (early return, no probe)', 'bmid': 'P0/P5 source prune after q=87 probes',
        'd': 'P1 cold first sale at forecast tick 360 / P3 exact cached entry',
        'dusk': 'P1 cold first sale at forecast tick 720 (latest sun-driven) / P3 exact cached entry',
        'c': 'P2 cold full 1440 window, no sale',
        'blate': 'P5 late qualified candidate', 'a': 'P5 all 522 candidates unqualified',
        'replica': 'P5 522 candidates (G6 replica layout)'}


def stats(a):
    if not a:
        return {'n': 0}
    s = sorted(a)
    n = len(s)
    return {'n': n, 'min': s[0], 'p50': s[n // 2], 'p95': s[min(n - 1, int(n * 0.95))], 'max': s[-1],
            'mean': round(sum(s) / n, 1), 'over_4ms_15ms_33ms': [sum(1 for x in a if x > c) for c in CAND]}


def load(label):
    w = json.loads((E / (label + '-result.json')).read_text())
    r = json.loads((E / label / 'result.json').read_text()) if (E / label / 'result.json').exists() else None
    g = json.loads((E / (label + '-process-gate.json')).read_text())
    ga = E / ('after-' + label + '-process-gate.json')
    ga = json.loads(ga.read_text()) if ga.exists() else {}
    return w, r, g.get('loadavg'), ga.get('loadavg')


def ms(us):
    return '%.1f' % (us / 1000.0)


labels = sorted({p.name[:-len('-result.json')] for p in E.glob('*-result.json')})
procs = []
for l in labels:
    if l.startswith('parse-'):
        continue
    w, r, la, lb = load(l)
    procs.append({'label': l, 'pass': w['pass'], 'status': w['status'], 'wall_s': w.get('wall_s'),
                  'checks': w.get('checks'), 'failures': w.get('failures'), 'failed': w.get('failed'),
                  'loadavg_before': la, 'loadavg_after': lb, 'mode': r and r.get('mode'), 'fixture': r and r.get('fixture'),
                  'args': r and r.get('args')})

matrix = {}
for p in procs:
    if not p['pass'] or p['mode'] != 'matrix':
        continue
    r = json.loads((E / p['label'] / 'result.json').read_text())
    m = matrix.setdefault(p['fixture'], {'processes': [], 'rows': [], 'ref_us': [], 'fixture_info': r['fixture_info'],
                                         'reference': {k: v for k, v in r['reference'].items() if k != 'timing'}})
    m['processes'].append(p['label'])
    m['ref_us'].append(r['reference']['timing']['us'])
    for x in r['rows']:
        x = dict(x)
        x['process'] = p['label']
        m['rows'].append(x)

out = {'processes': procs, 'matrix': {}, 'pump': {}}
for f in ORDER:
    if f not in matrix:
        continue
    m = matrix[f]
    fi = m['fixture_info']
    d = {'path': PATH[f], 'processes': m['processes'], 'N_devices': fi['devices_N'], 'F_fields': fi['enabled_fields_F'],
         'normal_expired': fi['normal_expired'], 'world_hash': fi['world_hash'], 'key_input_bytes': fi['key_input_bytes'],
         'envelope_bytes': fi['envelope_bytes'], 'forecast_key_us': stats([u for p in m['processes'] for u in
             json.loads((E / p / 'result.json').read_text())['fixture_info']['timing']['forecast_key_us']]),
         'reference': m['reference'], 'reference_step_us': stats(m['ref_us']), 'kinds': {}}
    for kind in ['cold', 'warm', 'hot', 'miss', 'process_first']:
        rows = [x for x in m['rows'] if (x['process_first'] if kind == 'process_first' else x['kind'] == kind)]
        if not rows:
            continue
        ctr = sorted({json.dumps([x['reason'], x['q'], x['first_eligible'], x['candidate_ticks'], x['forecast_ticks'],
                                  x['cache_hits'], x['future_calls'], x['source_pruned'], x['first_aid'], x['aid_device']])
                      for x in rows})
        d['kinds'][kind] = {'n': len(rows), 'processes': len({x['process'] for x in rows}),
            'counters_[reason,q,first_eligible,candidate_ticks,forecast_ticks,cache_hits,future_calls,source_pruned,first_aid,aid_device]': [json.loads(c) for c in ctr],
            'cache_entries_after': sorted({x['cache_entries_after'] for x in rows}),
            'all_equal_reference': all(x['ok'] and x['world_equal_ref'] and x['report_equal_ref_except_reason']
                                       and x['reason_equal_ref_or_documented_early_exit'] for x in rows),
            **{k: stats([x['timing'][k] for x in rows]) for k in ['step_us', 'probe_us', 'future_us', 'rest_us', 'dup_us']}}
    out['matrix'][f] = d

for p in procs:
    if p['mode'] != 'pump':
        continue
    r = json.loads((E / p['label'] / 'result.json').read_text())
    tm = r.get('timing', {})
    rows = r.get('frames', [])
    ui = '--ui' in (p['args'] or [])
    per = tm.get('process_us') if ui else tm.get('call_us')
    commit = [per[i] for i, x in enumerate(rows) if x[3]] if per else []
    longest = max(range(len(per)), key=lambda i: per[i]) if per else None
    out['pump'][p['label']] = {'pass': p['pass'], 'fixture': p['fixture'], 'ui': ui, 'outcome': r.get('outcome'),
        'start_or_boot_us': tm.get('start_or_boot_us'),
        'frame_us_kind': 'FormalMain._process' if ui else 'Session.frame()',
        'frame_us': stats(per or []), 'frame_us_no_commit': stats([per[i] for i, x in enumerate(rows) if not x[3]] if per else []),
        'frame_us_commit': stats(commit),
        'main_loop_interval_us': stats(tm.get('intervals_us', [])) if ui else None,
        'ticks_per_frame': stats([x[2] for x in rows]),
        'longest_frame': None if longest is None else {'i': longest, 'us': per[longest], 'ticks': rows[longest][2],
            'committed': rows[longest][3], 'candidate_ticks': rows[longest][5], 'forecast_ticks': rows[longest][6],
            'cache_hits': rows[longest][7], 'reason': rows[longest][8]},
        'first_frames': [[x[0], per[i] if per else None] + x[2:] for i, x in enumerate(rows[:4])]}

(E / 'tables.json').write_text(json.dumps(out, ensure_ascii=False, indent=1) + '\n')

L = ['# FT05 V09 tables (generated by drivers/v09_tables.py; ms = wall clock, 4/15/33 ms are FT02 candidates, not locked)', '']
L.append('## Processes')
L.append('| label | status | wall s | checks/failures | loadavg before | loadavg after |')
L.append('|---|---|---|---|---|---|')
for p in procs:
    L.append('| %s | %s | %s | %s/%s | %s | %s |' % (p['label'], p['status'], p['wall_s'], p['checks'], p['failures'],
                                                  p['loadavg_before'], p['loadavg_after']))
L += ['', '## Matrix: one OperatingStep.step (core Tick + automatic + assess + aid) per sample', '',
      '| fixture | path | N/F/expired | kind | n (procs) | q / first eligible | candidate / forecast ticks / hits | step ms min / p50 / p95 / max | > 4 / 15 / 33 ms | probe ms p50 | forecast ms p50 | = reference |',
      '|---|---|---|---|---|---|---|---|---|---|---|---|']
for f, d in out['matrix'].items():
    for k, v in d['kinds'].items():
        c = v['counters_[reason,q,first_eligible,candidate_ticks,forecast_ticks,cache_hits,future_calls,source_pruned,first_aid,aid_device]']
        cs = '; '.join('%s/%s' % (x[1], x[2]) for x in c)
        ct = '; '.join('%s/%s/%s' % (x[3], x[4], x[5]) for x in c)
        s = v['step_us']
        L.append('| %s | %s | %d/%d/%d | %s | %d (%d) | %s | %s | %s / %s / %s / %s | %s | %s | %s | %s |' % (
            f, d['path'], d['N_devices'], d['F_fields'], d['normal_expired'], k, v['n'], v['processes'], cs, ct,
            ms(s['min']), ms(s['p50']), ms(s['p95']), ms(s['max']), '/'.join(map(str, s['over_4ms_15ms_33ms'])),
            ms(v['probe_us']['p50']), ms(v['future_us']['p50']), 'yes' if v['all_equal_reference'] else 'NO'))
L += ['', '| fixture | reference (no cache/no prune) step ms min / p50 / max (n) | reference reason / probed / first eligible / forecast ticks | entry key input bytes | forecast_key ms p50 / max | envelope bytes |',
      '|---|---|---|---|---|---|']
for f, d in out['matrix'].items():
    s = d['reference_step_us']
    rf = d['reference']
    k = d['forecast_key_us']
    L.append('| %s | %s / %s / %s (%d) | %s / %s / %s / %s | %d | %s / %s | %d |' % (
        f, ms(s['min']), ms(s['p50']), ms(s['max']), s['n'], rf['reason'], rf['candidates_probed'], rf['first_eligible'],
        rf['forecast_ticks'], d['key_input_bytes'], ms(k['p50']), ms(k['max']), d['envelope_bytes']))
L += ['', '## RECOVERING pump', '',
      '| label | frame = | outcome | frames | ticks/frame p50 / max | frame ms p50 / p95 / max | > 4 / 15 / 33 ms | commit frame ms max (n) | main-loop interval ms p50 / p95 / max | start/boot ms | longest frame |',
      '|---|---|---|---|---|---|---|---|---|---|---|']
for l, d in out['pump'].items():
    o = d['outcome'] or {}
    s = d['frame_us']
    c = d['frame_us_commit']
    iv = d['main_loop_interval_us']
    lf = d['longest_frame']
    L.append('| %s | %s | %s %s/%s ticks, seq %s | %s | %s / %s | %s / %s / %s | %s | %s (%d) | %s | %s | %s |' % (
        l, d['frame_us_kind'], o.get('state'), o.get('ticks_done'), o.get('credit_ticks'), o.get('seq'), o.get('frames'),
        d['ticks_per_frame'].get('p50'), d['ticks_per_frame'].get('max'),
        ms(s['p50']) if s['n'] else '-', ms(s['p95']) if s['n'] else '-', ms(s['max']) if s['n'] else '-',
        '/'.join(map(str, s.get('over_4ms_15ms_33ms', []))), ms(c['max']) if c['n'] else '-', c['n'],
        ('%s / %s / %s' % (ms(iv['p50']), ms(iv['p95']), ms(iv['max']))) if iv else '-',
        ms(d['start_or_boot_us']) if d['start_or_boot_us'] is not None else '-',
        '' if not lf else 'i=%d %s ms, %d ticks, commit=%s, ct=%d ft=%d hits=%d %s' % (lf['i'], ms(lf['us']), lf['ticks'],
            lf['committed'], lf['candidate_ticks'], lf['forecast_ticks'], lf['cache_hits'], lf['reason'])))
(E / 'tables.md').write_text('\n'.join(L) + '\n')
print('\n'.join(L))
