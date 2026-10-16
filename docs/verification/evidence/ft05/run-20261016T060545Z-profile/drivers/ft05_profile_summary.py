"""Read-only summary of this run's result files into cost-table.json (no engine launch)."""
from pathlib import Path
import json
import statistics as st

E = Path(__file__).resolve().parents[1]
RUNS = ['regular','regular-solar','a','a-v2','bmid-v2','blate-v2','c-v2','d-v2','replica-v2']

def q(a):
    if not a: return None
    s = sorted(a)
    return {'n':len(s),'min':s[0],'p50':st.median(s),'max':s[-1]}

def ms(x):
    return None if x is None else {k:(round(v/1000,1) if k != 'n' else v) for k,v in x.items()}

table = []
for run in RUNS:
    wrap = json.loads((E/(run+'-result.json')).read_text())
    d = json.loads((E/run/'result.json').read_text())
    argv = json.loads((E/(run+'-argv.json')).read_text())
    row = {'run':run,'wrapper_pass':wrap['pass'],'wrapper_status':wrap['status'],'driver_sha256':argv['driver_sha256'],
        'devices':d['devices'],'fields':d['enabled_fields'],'normal_expired':d['normal_expired_units'],'t':d['t'],
        'all_ok':d.get('all_ok'),'micro_ms':{k[:-7]:round(v/1000,2) for k,v in d['micro'].items() if k.endswith('_median')}}
    S = d['samples']
    if run.startswith('regular'):
        R = [r for r in S if r['kind'] == 'regular']
        old = [r['old_dup_plus_tick_us'] for r in R]
        new = [r['new_dup_plus_operating_step_us'] for r in R]
        row.update({'reason':sorted({r['reason'] for r in R}),'same_world_as_plain_tick':all(r['same_world_as_plain_tick'] for r in R),
            'old_dup_tick_ms':ms(q(old)),'new_dup_operating_step_ms':ms(q(new)),
            'delta_ms':ms(q([b-a for a,b in zip(old,new)])),
            'validate_ms':ms(q([r['validate_us'] for r in R])),'payload_text_ms':ms(q([r['payload_text_us'] for r in R]))})
    else:
        A = [r for r in S if r['kind'] == 'assess']
        cold = [r for r in A if r['label'].startswith('cold')]
        hot = [r for r in A if r['label'].startswith('hot')]
        steps = [r for r in S if r['kind'] == 'step']
        ps = d.get('probe_summary',{})
        row.update({'decision':cold[0]['answer'],'decisions_identical':d.get('decisions_identical_across_assess_samples'),
            'world_unchanged':all(r['world_unchanged'] for r in A),
            'q_probes':cold[0]['actual_q'],'first_eligible_k':ps.get('first_eligible_position'),
            'probe_ms':ms(q([p['us'] for p in d.get('probe_log',[])])),'probe_sum_ms':round(ps.get('probe_us_sum',0)/1000,1),
            'forecast':[{'ticks':f['ticks'],'ms':round(f['us']/1000,1),'sale':f['sale'],'hits':f['hits']} for f in d.get('forecast_log',[])],
            'profiled_overhead_ms':round(cold[0].get('instrumentation_overhead_us',0)/1000,1),
            'cold_assess_ms':ms(q([r['elapsed_us'] for r in cold])),'hot_assess_ms':ms(q([r['elapsed_us'] for r in hot])),
            'hot_cache_hits':[r['cache_hits'] for r in hot],
            'steps':[{'label':r['label'],'ms':round(r['elapsed_us']/1000,1),'reason':r['reason'],'first_aid':r['first_aid'],
                'q':r['actual_q'],'forecast_ticks':r['forecast_ticks'],'cache_hits':r['cache_hits']} for r in steps]})
    table.append(row)
(E/'cost-table.json').write_text(json.dumps(table,ensure_ascii=False,indent=2)+'\n')
for r in table:
    print(json.dumps(r,ensure_ascii=False))
