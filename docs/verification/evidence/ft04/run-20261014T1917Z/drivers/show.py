"""Compact view of a probes.gd result JSON. usage: python3 -B show.py <result.json>"""
import json
import sys

o = json.load(open(sys.argv[1]))
print('engine', o['engine'], 'catalog_ok', o['catalog_ok'], 'econ_ok', o['econ_ok'])
f3 = o['ft03']
for k in ['C0', 'C0_rep_coins_minus_2^63', 'normal_job_mid', 'normal_report_done']:
    print('FT03', k, json.dumps(f3[k], ensure_ascii=False))
for r in f3['money_matrix']:
    print('FT03 matrix %-11s %-12s %21s %s %s' % (r['record'], r['key'], r['value'], r['validate'], r['codec']))
f4 = o['ft04']
for k, v in f4.items():
    if k == 'boundary_world':
        print('FT04', k, json.dumps(v, ensure_ascii=False))
        continue
    if not isinstance(v, dict):
        print('FT04', k, v)
        continue
    keep = {x: v[x] for x in v if x not in ('validate_before', 'validate_after')}
    keep['validate_before_n'] = len(v['validate_before'])
    keep['validate_after'] = v['validate_after']
    print('FT04', k, json.dumps(keep, ensure_ascii=False))
