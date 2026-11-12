"""REC independent integer/Decimal oracle. Does not import any product modules."""
from decimal import Decimal
import json
from pathlib import Path
import sys

content, destination = map(Path, sys.argv[1:])
economy = json.loads((content / 'economy-time.json').read_text())
buildings = json.loads((content / 'buildings.json').read_text())['buildings']
by_id = {b['id']: b for b in buildings}
generator, lab = by_id['G1'], by_id['R1']
power = int(Decimal(generator['parameters_L0']['power_E_s']) * 1000)
research = int(Decimal(lab['parameters_L0']['load_E_s']) * 1000)
rp_tick = int(research * Decimal(lab['parameters_L0']['efficiency_RP_E']) * 1000)
life = generator['maintenance']['life_running_s']
hour = economy['seconds_per_operating_hour']
offset, cycle = economy['initial_cycle_offset_s'], economy['cycle_s']
ticks = []
sale_total = rp_total = 0
for t in range(7202):
    phase_id, phase = next((i, p) for i, p in enumerate(economy['phases'])
        if p['start_hour'] * hour <= (offset + t) % cycle < p['end_hour'] * hour)
    price_mC = int(Decimal(phase['price_C_E']['resident']) * 1000)
    sale = (power - research) * price_mC if t < life else 0
    rp = rp_tick if t < life else 0
    sale_total += sale
    rp_total += rp
    ticks.append({'t': t, 'phase': phase_id, 'sale_uC': str(sale), 'rp_uRP': str(rp),
                  'sale_total_uC': str(sale_total), 'rp_total_uRP': str(rp_total)})
assert sale_total == 448200000 and rp_total == 360000000
destination.write_text(json.dumps({'scope': 'reference chain, research priority, no maintenance/aid; blank slots are exact zero',
    'initial_coins_uC': '2000000000', 'initial_rp_uRP': '0', 'generator_life_s': life,
    'ticks': ticks, 'cash_total_uC': str(sale_total), 'cash_total_uRP': str(rp_total)},
    ensure_ascii=False, indent=2) + '\n')
print('REC oracle: real first 600 producing ticks then zero; 448200000uC/360000000uRP; integer strings')
