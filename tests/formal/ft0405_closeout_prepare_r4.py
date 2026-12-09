"""Derive the r4 protected run from the r3 driver (authorized V03 incremental fix). Never edits r3 or
earlier evidence; only reads it. New fixed-input.json/overlay.json bind the current 5-file SHA set
(only tests/formal/ft05_v03_runner.gd actually changed since r3; product stays limited to the existing
operating_step.gd forecast_key change). Mirrors r3's own prepare/protect split
(ft0405_closeout_protect_r3.py): no full-tree old-evidence rehash (398k+ files, impractical
interactively) -- old-evidence protection is an mtime-based proxy, declared as a limitation.

`combine` (added post-PM-first-review, docs/tools-only follow-up; see
R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md P2-2): rebuilds carried-results.json and
combined-final-summary.json purely from the committed r3 and r4 run directories plus the current
working-tree runner files. Read-only against both run directories; writes to an output directory given
on the command line (never the committed run dir, so it never overwrites already-committed evidence).
Reproduces the PINNED JOBS/PARSES/RUNNERS membership of the r4 driver (drivers/ft0405_run.py, which is
byte-identical to r3's copy except the three textual changes prepare() already documents) rather than
re-deriving it from scratch, since that membership is the lane's pinned scope, not something to infer."""
from pathlib import Path
import hashlib, json, subprocess, sys

P = Path('.').resolve()
E = P/'docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4'
R3 = P/'docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3'
CHANGED = ['src/formal/model/operating_step.gd', 'tests/formal/ft05_runner.gd',
           'tests/formal/ft05_v03_runner.gd', 'tests/formal/ft05_v09_runner.gd',
           'tests/formal/ft05_s1_job_runner.gd']

# Pinned FT-04/05 job/parse membership, mirrored from drivers/ft0405_run.py (r3 and r4 share this table
# verbatim; only the 3 assertions/watchdog lines prepare() patches differ between the two drivers).
FIX10 = ['a', 'afford', 'blate', 'bmid', 'c', 'd', 'dense', 'dusk', 'replica', 'solar']
JOBS = {
    'ft04m': 'tests/formal/ft04_model_runner.gd', 'ft04s': 'tests/formal/ft04_session_runner.gd',
    'ft05': 'tests/formal/ft05_runner.gd', 'ft05s1s': 'tests/formal/ft05_s1_session_runner.gd',
    's1ui': 'tests/formal/ft05_s1_ui_runner.gd', 's1v05': 'tests/formal/ft05_s1_job_runner.gd',
    's1discard': 'tests/formal/ft05_s1_job_runner.gd', 's2guards': 'tests/formal/ft05_s2_runner.gd',
    's2v05': 'tests/formal/ft05_s2_runner.gd', 'v03load': 'tests/formal/ft05_v03_runner.gd',
    'v03reopen': 'tests/formal/ft05_v03_runner.gd', 'v03reject': 'tests/formal/ft05_v03_runner.gd',
    'v03demo': 'tests/formal/ft05_v03_runner.gd', 'v09reala': 'tests/formal/ft05_v09_runner.gd',
    'v09realdense30': 'tests/formal/ft05_v09_runner.gd', 'v09realdense60': 'tests/formal/ft05_v09_runner.gd',
    'v09pump': 'tests/formal/ft05_v09_runner.gd'}
for fx in FIX10:
    JOBS['s1v09'+fx] = 'tests/formal/ft05_s1_job_runner.gd'
    JOBS['s2v09'+fx] = 'tests/formal/ft05_s2_runner.gd'
    JOBS['v09m'+fx] = 'tests/formal/ft05_v09_runner.gd'
PARSES = {'parse-'+k: r for k, r in {
    'ft04m': 'tests/formal/ft04_model_runner.gd', 'ft05': 'tests/formal/ft05_runner.gd',
    'v03': 'tests/formal/ft05_v03_runner.gd', 'v09': 'tests/formal/ft05_v09_runner.gd',
    's1job': 'tests/formal/ft05_s1_job_runner.gd', 's2': 'tests/formal/ft05_s2_runner.gd',
    's1ui': 'tests/formal/ft05_s1_ui_runner.gd', 'ft04s': 'tests/formal/ft04_session_runner.gd',
    'ft05s1s': 'tests/formal/ft05_s1_session_runner.gd'}.items()}
# r4 re-ran these 7 jobs (V03 incremental fix) plus their 3 parses; everything else carries from r3.
R4_FRESH_JOBS = ['v03load', 'v03demo', 'v03reject', 'v03reopen', 's1v09afford', 'v09mafford', 'v09pump']
R4_FRESH_PARSES = ['parse-v03', 'parse-s1job', 'parse-v09']
R3_FAIL_JOB = 'v03load'  # excluded from carry; r4 reran it fresh instead

def sha(p):
    h = hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda: f.read(1048576), b''): h.update(b)
    return h.hexdigest()

def dump(name, data):
    (E/name).write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')

if sys.argv[1] == 'prepare':
    E.mkdir(exist_ok=False)
    (E/'drivers').mkdir()
    rows = json.loads((R3/'protected-before.json').read_text())
    dump('protected-before.json', {p: sha(P/p) for p in rows})
    dump('protected-reference.json', {'path': str(R3/'protected-before.json'), 'count': len(rows),
         'exceptions': ['src/formal/model/operating_step.gd'],
         'preexisting_differences': [p for p, h in rows.items() if sha(P/p) != h]})
    dump('overlay.json', {p: sha(P/p) for p in CHANGED})
    src = (R3/'drivers/ft0405_run.py').read_text()
    # New watchdog deadline for r4's own 3h window (phase start 2026-10-27 22:15 Asia/Shanghai).
    src = src.replace("datetime.datetime.fromisoformat('2026-10-27T22:20:00+08:00').timestamp()",
                       "datetime.datetime.fromisoformat('2026-10-28T01:10:00+08:00').timestamp()")
    # r2/r3 carried the one authorized product fix (operating_step.gd forecast_key) as an uncommitted
    # working-tree overlay on top of an unchanged committed BASE/head. By r4 that fix is already part of
    # committed HEAD (f62fd71d), so the two assertions below are updated to match reality instead of
    # loosening them: BASE..head now legitimately differs by exactly that one authorized file, and the
    # working tree (which only carries the authorized tests/formal/ft05_v03_runner.gd edit, outside
    # PRODUCT) has zero further uncommitted PRODUCT diff vs head. No other product file is touched.
    old_base_assert = "    assert base_diff == [], ('committed product must equal accepted UI base; explicit hashed overlay follows', base_diff)\n"
    new_base_assert = ("    assert base_diff == ['src/formal/model/operating_step.gd'], "
        "('committed product must equal accepted UI base plus the one authorized, already-committed fix', base_diff)\n")
    assert old_base_assert in src, 'r3 driver text changed unexpectedly (base_diff assertion)'
    src = src.replace(old_base_assert, new_base_assert)
    old_state_assert = "    assert st['diff_vs_source'] == ['src/formal/model/operating_step.gd'] and not st['untracked_non_uid'], st\n"
    new_state_assert = "    assert st['diff_vs_source'] == [] and not st['untracked_non_uid'], st\n"
    assert old_state_assert in src, 'r3 driver text changed unexpectedly (diff_vs_source assertion)'
    src = src.replace(old_state_assert, new_state_assert)
    (E/'drivers/ft0405_run.py').write_text(src)
    print(E, flush=True)
    subprocess.run([sys.executable, str(E/'drivers/ft0405_run.py'), 'prepare', 'HEAD'], cwd=P, check=True)
elif sys.argv[1] == 'protect':
    rc = subprocess.run(['find', 'docs/verification/evidence', '-type', 'f',
        '-newer', str(E/'fixed-input.json'),
        '-not', '-path', str(E.relative_to(P))+'/*',
        '-not', '-path', str(E.relative_to(P))+'-home-canary/*'],
        cwd=P, capture_output=True, text=True)
    newer = [l for l in rc.stdout.splitlines() if l]
    dump('old-evidence-mtime-check.json', {
        'method': 'find docs/verification/evidence -type f -newer <r4 fixed-input.json>, excluding the r4 '
                  'run dir and its HOME-canary sibling; full-tree rehash of 398k+ files remains impractically '
                  'slow for an interactive run (same declared limitation as r2/r3; see protect_r3.py docstring).',
        'reference_mtime_file': str(E/'fixed-input.json'),
        'files_modified_since_r4_started': newer,
        'count': len(newer),
        'clean': len(newer) == 0})
    protected = json.loads((E/'protected-before.json').read_text())
    result = {'old_evidence_mtime_clean': len(newer) == 0,
        'old_evidence_method': 'mtime scan only (see old-evidence-mtime-check.json); full rehash not run '
            '(398k+ files, times out interactively) -- declared limitation, carried from r2/r3.',
        'protected_count': len(protected),
        'protected_changed': [p for p, h in protected.items() if sha(P/p) != h],
        'authorized_product_slice': 'src/formal/model/operating_step.gd',
        'pass': len(newer) == 0 and not [p for p, h in protected.items() if sha(P/p) != h]}
    dump('protection-result.json', result)
    print(json.dumps(result, indent=2))
    assert result['pass'], result
    print('protection PASS')
elif sys.argv[1] == 'combine':
    # combine <r3-run-dir> <r4-run-dir> <out-dir>: recompute carried-results.json and
    # combined-final-summary.json from the two run directories + current working-tree runner SHAs.
    # Read-only against both run dirs; out-dir must not already exist (never overwrites committed evidence).
    r3_dir = Path(sys.argv[2]).resolve()
    r4_dir = Path(sys.argv[3]).resolve()
    out_dir = Path(sys.argv[4]).resolve()
    out_dir.mkdir(parents=True, exist_ok=False)

    def label(job):
        return job+('-03' if job == 's2v09dusk' else '-01')+'-result.json'

    all_job_labels = {label(j): r for j, r in JOBS.items()}
    all_parse_labels = {p+'-01-result.json': r for p, r in PARSES.items()}
    expected = set(all_job_labels) | set(all_parse_labels)

    r3_final = json.loads((r3_dir/'final-integrity-complete.json').read_text())
    r3_results = r3_final['results']
    fresh_labels = {label(j) for j in R4_FRESH_JOBS} | {p+'-01-result.json' for p in R4_FRESH_PARSES}
    fresh_labels.add(label(R3_FAIL_JOB))  # r3's FAIL slot is also not carried, even though r4 reruns it

    carried = {}
    for name, runner in sorted({**all_job_labels, **all_parse_labels}.items()):
        if name in fresh_labels:
            continue
        r3_result_path = r3_dir/name
        carried[name] = {
            'r3_result_path': str((r3_dir/name).relative_to(P)),
            'r3_result_sha256': sha(r3_result_path),
            'r3_status': r3_results[name],
            'runner': runner,
            'runner_sha256': sha(P/runner),
            'depends_on_ft05_v03_runner': False,
        }
    (out_dir/'carried-results.json').write_text(json.dumps(carried, ensure_ascii=False, indent=2)+'\n')

    fresh_status = {}
    for name in sorted(fresh_labels):
        fp = r4_dir/name
        if fp.exists():
            fresh_status[name] = json.loads(fp.read_text())['status']
    missing_from_combined = sorted(expected - set(carried) - set(fresh_status))
    unexpected_in_combined = sorted((set(carried) | set(fresh_status)) - expected)
    overlap = sorted(set(carried) & set(fresh_status))
    combined_status = {k: v['r3_status'] for k, v in carried.items()}
    combined_status.update(fresh_status)
    combined_status = dict(sorted(combined_status.items()))
    pass_count = sum(1 for v in combined_status.values() if v.startswith('PASS'))
    fail_count = sum(1 for v in combined_status.values() if not v.startswith('PASS'))
    summary = {
        'pass': (not missing_from_combined and not unexpected_in_combined and not overlap
                 and fail_count == 0 and len(combined_status) == len(expected)),
        'total_result_slots': len(combined_status),
        'expected_count': len(expected),
        'missing_from_combined': missing_from_combined,
        'unexpected_in_combined': unexpected_in_combined,
        'overlap_between_carried_and_fresh': overlap,
        'carried_count': len(carried),
        'fresh_r4_count': len(fresh_status),
        'pass_count': pass_count,
        'fail_count': fail_count,
        'combined_status': combined_status,
        'r3_v03load_fail_not_carried_forward': True,
        'provenance': {
            'carried_from': str((r3_dir/'final-integrity-complete.json').relative_to(P))
                + ' (46 of its 49 PASS entries; v03load-01 excluded as it FAILed in r3 and '
                  'parse-v03/parse-s1job/parse-v09/s1v09afford/v09mafford/v09pump were rerun fresh in r4)',
            'fresh_in_r4': sorted(fresh_status),
        },
    }
    (out_dir/'combined-final-summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2)+'\n')
    print(json.dumps({k: summary[k] for k in ('pass', 'carried_count', 'fresh_r4_count', 'pass_count', 'fail_count')}, indent=2))
    print('combine wrote', out_dir/'carried-results.json', 'and', out_dir/'combined-final-summary.json')
else:
    raise SystemExit('unknown subcommand')
