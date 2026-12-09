"""Independent Python integer expectations for CASH; no product code imports."""
import json
from pathlib import Path
import sys

content, destination = map(Path, sys.argv[1:])
buildings = json.loads((content / 'buildings.json').read_text())
pairs = [
    ('9223372036854775807', '1'), ('-9223372036854775808', '-1'),
    ('9223372036854775808', '-9223372036854775808'),
    ('9' * 64, '0'), ('9' * 64, '1'), ('-' + '9' * 64, '-1'),
    ('1' + '0' * 63, '-1'), ('-' + '1' + '0' * 63, '1'),
    ('900000', '-3000000'), ('10000000000000000000000', '-10000000000000000000000'),
]
adds = []
for a, b in pairs:
    result = str(int(a) + int(b))
    adds.append({'a': a, 'b': b, 'out': result if len(result.lstrip('-')) <= 64 else ''})
divides = []
for a in ['9223372036854775808', '-9223372036854775809', '9' * 64, '-1', '0']:
    for n in [1, 3, 60]:
        value = abs(int(a)) // n
        divides.append({'a': a, 'n': n, 'out': str(-value if a.startswith('-') and value else value)})
result = {'adapter': {'count': 10000, 'amount': '2000000000000000000',
    'gross': str(5000 * 2000000000000000000), 'negative_gross': str(-5000 * 2000000000000000000)},
    'add': adds, 'divide': divides,
    'pagination_ids': list(range(300, 44, -1)),
    'R1_fixed_purchase_C': next(b['purchase_C'] for b in buildings['buildings'] if b['id'] == 'R1')}
destination.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
print('CASH Python integer oracle generated; 10000 adapter packages / exact strings / 256 retained IDs')
