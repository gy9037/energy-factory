"""FT09 art batch B: F02 v009 review-only mask proposal vs the FT-01 v1.0.0 contract mask (read only).
Adapted from ft09/run-20261017T085133Z-artA/drivers/artA_maskdiff.py (F01). Reads the research proposal
(never copied into the product, never runtime data) and the product's content/formal-f1-content-1.0.0/fields.json;
writes ../mask-diff.json beside this drivers/ directory.
Cell names: column letter A..T (x = 0..19) + row number 1..16 (y = 0..15), as the in-game headers.
Contract terrain: '^' rock, '~' river (both permanently unbuildable); '0' initial, '1'..'3' F02-E1..E3.
usage (from the worktree): python3 -B docs/verification/evidence/ft09/run-20261017T100308Z-artB/drivers/artB_maskdiff.py
"""
from pathlib import Path
import hashlib
import json

E = Path(__file__).resolve().parents[1]
WT = E.parents[4]
PROPOSAL = WT.parents[1]/'research/RI-P5-formal-art-draft/2026-10-16-ft09-b03-f02-grassy-relief-v009/overlays/F02-mask-proposal.json'
PROPOSAL_SHA = '89797591fe8d71688badd8cd29a5f478a6b8178c756d923cb17f84dca1fd34ad'
CONTENT = WT/'content/formal-f1-content-1.0.0/fields.json'
TERRAIN = {'^': 'rock', '~': 'river'}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def nm(x, y):
    return '%s%d' % (chr(65 + x), y + 1)


assert sha(PROPOSAL) == PROPOSAL_SHA, 'proposal differs from the batch-B reference'
mp = json.loads(PROPOSAL.read_text())
F = [f for f in json.loads(CONTENT.read_text())['fields'] if f['id'] == 'F02'][0]
cm, pm, rs = F['mask_rows'], mp['mask_rows'], mp['reasons']
W, H = F['width'], F['height']
assert [W, H] == mp['grid'] and len(cm) == H and len(pm) == H
assert set(''.join(cm)) <= set('0123') | set(TERRAIN)
zone_name = {'0': 'initial', **TERRAIN}
for e in F['expansions']:
    zone_name[e['zone']] = e['id']
classes = {'both': [], 'contract_only': [], 'art_only': [], 'neither': []}
grid = []
for y in range(H):
    row = ''
    for x in range(W):
        c = cm[y][x]
        cont = c not in TERRAIN
        cand = pm[y][x] == '.'
        k = 'both' if cont and cand else 'contract_only' if cont else 'art_only' if cand else 'neither'
        classes[k].append({'cell': nm(x, y), 'xy': [x, y], 'contract': zone_name[c], 'art_reasons': rs[y][x]})
        row += {'both': '=', 'contract_only': 'X', 'art_only': '+', 'neither': '#'}[k]
    grid.append(row)
removed = sorted(tuple(c) for c in mp['removed_clear'])
added = sorted(tuple(c) for c in mp['added_clear'])
assert sorted(tuple(c['xy']) for c in classes['contract_only']) == removed
assert sorted(tuple(c['xy']) for c in classes['art_only']) == added
contract_grid = [''.join('~' if ch == '~' else '^' if ch == '^' else '.' for ch in r) for r in cm]
summary = {}
for k, cells in classes.items():
    by = {}
    for c in cells:
        by[c['contract']] = by.get(c['contract'], 0) + 1
    reasons = {}
    for c in cells:
        for r in c['art_reasons']:
            reasons[r] = reasons.get(r, 0) + 1
    summary[k] = {'cells': len(cells), 'by_contract': by, 'art_reason_mentions': reasons}
river = [{'cell': nm(x, y), 'xy': [x, y], 'art': 'clear' if pm[y][x] == '.' else 'obstruction', 'art_reasons': rs[y][x]}
         for y in range(H) for x in range(W) if cm[y][x] == '~']
out = {
    'purpose': 'F02 v009 review-only mask proposal vs FT-01 v1.0.0 contract (not adopted; no game effect)',
    'proposal': str(PROPOSAL.relative_to(WT.parents[1])), 'proposal_sha256': PROPOSAL_SHA,
    'proposal_flags': {k: mp[k] for k in ('name', 'expansion_zones_costs', 'no_game_effect', 'overlay_visibility', 'derivation', 'legend')},
    'contract': str(CONTENT.relative_to(WT)), 'contract_sha256': sha(CONTENT), 'contract_name': F['name'],
    'contract_buildable': sum(1 for r in cm for c in r if c not in TERRAIN),
    'proposal_candidate_clear': sum(1 for r in pm for c in r if c == '.'),
    'proposal_reported': {k: mp[k] for k in ('current_contract_buildable', 'candidate_clear')},
    'initial_rect': F['initial_rect'], 'initial_rect_all_candidate_clear': mp['initial_rect_candidate_clear'],
    'legend': {'=': 'contract buildable (initial or expansion) and art clear',
               'X': 'contract buildable, art draws a ground obstruction',
               '+': 'contract rock or river, art draws clear ground',
               '#': 'contract rock or river, and art obstruction'},
    'grid_rows_1_to_16_cols_A_to_T': grid,
    'contract_terrain_rows': contract_grid,
    'summary': summary,
    'river_cells': river,
    'cells': classes,
}
assert out['contract_buildable'] == mp['current_contract_buildable'] and out['proposal_candidate_clear'] == mp['candidate_clear']
(E/'mask-diff.json').write_text(json.dumps(out, ensure_ascii=False, indent=1) + '\n')
for k, v in summary.items():
    print(k, v)
for r in grid:
    print(r)
for k in ('contract_only', 'art_only'):
    print(k, ' '.join('%s(%s:%s)' % (c['cell'], c['contract'], '+'.join(c['art_reasons'])) for c in classes[k]))
print('river', ' '.join('%s:%s' % (c['cell'], c['art']) for c in river))
