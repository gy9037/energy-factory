"""PUB-D: independent small integer expectations and an explicitly separate historical parity fixture."""
import hashlib
import json
from pathlib import Path
import sys

content, destination, historical = map(Path, sys.argv[1:])
buildings = json.loads((content / 'buildings.json').read_text())
fee = next(b['purchase_C'] for b in buildings['buildings'] if b['id'] == 'C1')
assert fee == 50
sale, rp = 18000 * 50, 6000 * 100
result = {'source': 'Python int / fixed C1 price / hand bootstrap energy and efficiency',
          'standard': {}, 'built': {}, 'sale_per_tick': str(sale), 'rp_per_tick': str(rp),
          'C1_cost_uC': str(fee * 10**6)}
for t in range(6):
    for name, expense in [('standard', 0), ('built', fee * 10**6)]:
        result[name][str(t)] = {'sale': str(t * sale), 'rp': str(t * rp),
                               'build': str(-expense) if expense else '0',
                               'coins': str(2 * 10**9 + t * sale - expense)}
# This comparison proves default DTO compatibility, not an independent financial oracle.
result['historical_parity'] = json.loads(historical.read_text())[0]['warm']['readers']['reader_a']
result['historical_sha256'] = hashlib.sha256(historical.read_bytes()).hexdigest()
destination.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
print('PUB-D independent integers plus separately labelled historical default DTO parity')
