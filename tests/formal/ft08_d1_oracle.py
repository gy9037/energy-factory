"""D1 independent oracle: fixed JSON + integer operating clock, no product imports."""
from decimal import Decimal
from pathlib import Path
import hashlib
import json
import sys

content, output = map(Path, sys.argv[1:])
path = content / 'economy-time.json'
payload = path.read_bytes()
assert hashlib.sha256(payload).hexdigest() == '03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5'
data = json.loads(payload)
phases = data['phases']
classes = ['resident', 'commercial', 'industrial']
titles = ['居民', '商业', '工业']


def market(t):
    offset = (data['initial_cycle_offset_s'] + t) % data['cycle_s']
    i = next(i for i, p in enumerate(phases)
             if p['start_hour'] * data['seconds_per_operating_hour'] <= offset
             < p['end_hour'] * data['seconds_per_operating_hour'])
    current, following = phases[i], phases[(i + 1) % len(phases)]
    remaining = current['end_hour'] * data['seconds_per_operating_hour'] - offset
    assert remaining > 0

    def prices(p):
        return [format(Decimal(p['price_C_E'][c]), '.3f') for c in classes]

    def price_line(title, p):
        return title + '：' + '；'.join(f'{name} {price} C/E' for name, price in zip(titles, prices(p))) + '。'

    def sun(p):
        value = p['sun_factor']
        return '0' + value if value.startswith('.') else value

    return dict(t=t, phase=i, current_name=current['name'], next_name=following['name'],
                current_prices=prices(current), next_prices=prices(following),
                price_mC=[int(Decimal(current['price_C_E'][c]) * 1000) for c in classes],
                current_sun=sun(current), next_sun=sun(following), remaining_s=remaining,
                lines=[f"当前时段：{current['name']}；下一确定时段：{following['name']}。",
                       price_line('当前固定价', current), price_line('下一固定价', following),
                       f"日照系数：当前 {sun(current)}；下一 {sun(following)}（不是昼夜主题或设备实际出力）。",
                       f'距下一时段还有 {remaining} 经营秒（按已发布经营时钟，非现实倒计时）。'])


boundaries = [180, 360, 540, 720, 1080, 1440]
points = []
for b in boundaries:
    for delta in [-1, 0, 1]:
        p = market(b + delta)
        p.update(boundary=b, delta=delta, history=market(b + delta - 1))
        points.append(p)
assert len(points) == 18
assert [market(t)['remaining_s'] for t in [1079, 1080, 1081]] == [1, 360, 359]
output.parent.mkdir(parents=True, exist_ok=True)
assert not output.exists(), 'Never overwrite a fixed oracle'
output.write_text(json.dumps(dict(economy_sha256=hashlib.sha256(payload).hexdigest(),
                                 method='Independent fixed JSON/Decimal/integer clock; no display getter',
                                 boundaries=boundaries, points=points, matrix=market(180)),
                            ensure_ascii=False, indent=2) + '\n')
print('D1 oracle: 18 points; midnight and next-day boundaries; exact fixed JSON')
