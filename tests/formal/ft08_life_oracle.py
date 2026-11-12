"""LIFE integer/field-rule oracle; no product imports. Generate immutable fixture expectations."""
from pathlib import Path
import hashlib
import json
import sys

content, destination = map(Path, sys.argv[1:])
economy = json.loads((content / 'economy-time.json').read_text())
buildings = json.loads((content / 'buildings.json').read_text())['buildings']
by_id = {b['id']: b for b in buildings}
expected = {
    'scope': 'LIFE',
    'initial_coins_uC': str(economy['initial_coins_C'] * 1_000_000),
    'initial_research_uRP': str(economy['initial_research_RP'] * 1_000_000),
    'seq_max': 2**53 - 1,
    'recovering': {'target': 3601, 'committed_before_fault': 3600, 'pending_ticks': 1,
                   'new_online_n': 0, 'next_online_n': 1, 'field_ticks': {'F01': 3601, 'F02': 3601}},
    'round': {'round_delta': 1, 't_delta': 0,
              'kept': ['rp_uRP', 'researched', 'achievements', 'next_device_id', 'layout_txn_log'],
              'tutorial_history': ['v', 'completed', 'skipped', 'seen_help', 'guided', 'resume_id'],
              'tutorial_facts': 'reset to default_facts(field_order, new round)',
              'cleared': {'devices': [], 'first_aid_used': 0, 'bankrupt': 0, 'catchup': None},
              'field_rev_delta': 1, 'only_enabled': 'F01'},
    'bankrupt': {'real_ticks': 1, 'coins_uC': '0', 'aid_already_used': 1},
    'receipt_target': {'purchase_C': by_id['C1']['purchase_C']},
    'files': {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(content.glob('*.json'))},
    'unverified': ['READ full group', 'V021 full group', 'D3b', 'D4', 'native', 'Windows'],
}
assert expected['initial_coins_uC'] == '2000000000'
destination.write_text(json.dumps(expected, ensure_ascii=False, indent=2) + '\n')
print('LIFE oracle: exact fixed JSON initial accounts; lifecycle integer/field rules; no product imports')
