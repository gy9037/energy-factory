"""FT-07 S9 helper (not the driver): render the F04 runner outputs <label>/result.json as Markdown tables
(f04-tables.md). Every timing cell is p50 / max over the k samples, in ms; nothing is averaged.
Usage: python3 -B f04_tables.py LABEL [LABEL ...]   (labels in order, e.g. perf-headless perf-render pack-perf)
"""
from pathlib import Path
import hashlib
import json
import sys

E = Path(__file__).resolve().parents[1]

def ms(st):
    if not st.get('n'):
        return '—'
    return '%.1f / %.1f' % (st['p50']/1000.0, st['max']/1000.0)

def t(timing, key):
    return ms(timing[key]['stats'])

out = ['# F04 测量表（由 `drivers/f04_tables.py` 从各标签的 `result.json` 生成）', '',
       '- 每格为 k 次样本的 **p50 / max**，单位 ms；不取平均。',
       '- N全局 = 世界中全部设备数；N本场 = 被测场地的设备数（意图应用前）。',
       '- 留/移/买/卖 = 规范化意图中各类条目数；风险 = 结构化风险条数 / 受影响设备 ID 数。', '']
for label in sys.argv[1:]:
    p = E/label/'result.json'
    r = json.loads(p.read_text())
    out += ['## %s' % label, '',
            '- 文件 `%s/result.json`，sha256 `%s`' % (label, hashlib.sha256(p.read_bytes()).hexdigest()),
            '- 引擎 %s；显示 %s %s；k = %d；检查 %d / 失败 %d；max_fps %s，vsync %s，屏幕刷新 %s Hz' % (
                r['engine'], r['display_server'], r['video_adapter'] or '', r['k'], r['checks'], r['failures'],
                r['max_fps'], r['vsync_mode'], r['screen_refresh_rate']),
            '- 说明：%s' % r['ui_note'], '',
            '### 模型层（`Layout.quote` / `apply` 及其分段；全局复制、校验、编码、解码）', '',
            '- 报价 = 整个 `Layout.quote`。规范化 / 排序 / 匹配 / 问题 / 风险计算是报价各段的单独调用，同一意图，在报价之前逐段计时；'
            '排序 = 原始条目按 `Layout._item_less` 排序；qk 文档 = `key_doc` 规范化文本的 SHA-256。',
            '- apply = 纯 `Layout.apply`（返回候选世界）；深拷贝 = 原世界 `duplicate(true)`；校验 / 编码 / 解码作用于候选世界。', '',
            '| 夹具 | 场 | 意图 | N全局 | N本场 | 留/移/买/卖 | 风险 | 报价 | 规范化 | 排序 | 匹配 | 问题 | 风险计算 | qk 文档 | apply | 深拷贝 | 校验 | 编码 | 解码 | 信封 B |',
            '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
    for m in r['model']:
        tm = m['timing']
        out.append('| %s | %s | %s | %d | %d | %s | %s / %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %d |' % (
            m['fixture'], m['field'], m['intent'], m['n_global'], m['n_field'],
            '/'.join(str(m['ops'][o]) for o in ('keep','move','buy','sell')), m['risks'], m['risk_ids'],
            t(tm,'quote'), t(tm,'normalize'), t(tm,'sort'), t(tm,'match'), t(tm,'issues'), t(tm,'risks'),
            t(tm,'key_doc'), t(tm,'apply'), t(tm,'deep_copy'),
            t(tm,'validate'), t(tm,'envelope'), t(tm,'decode'), m['envelope_bytes']))
    out += ['', '### 存档层（`WorldStore.commit`，真实写盘到 scratch）', '',
            '| 夹具 | N全局 | 信封 B | 写入 B | ≤ 上限 | commit |', '|---|---|---|---|---|---|']
    for x in r['store']:
        out.append('| %s | %d | %d | %d | %s | %s |' % (x['fixture'], x['n_global'], x['envelope_bytes'],
            x['committed_bytes'], x['fits_max_bytes'], t(x['timing'],'commit')))
    out += ['', '### 会话层（`Session.layout_quote` / `layout_issue_nonce` / `layout_apply`，含保存）', '',
            '| 夹具 | 场 | N全局 | N本场 | 报价 | 签发 | 应用 | I 大小（条目 / 项 / JSON B） | replace_half 单次（报价 / 签发 / 应用） |',
            '|---|---|---|---|---|---|---|---|---|']
    for x in r['session']:
        tm = x.get('timing') or {}
        i0 = (x.get('I_after_issue') or [{}])[0]
        rh = (x.get('replace_half') or {}).get('timing') or {}
        out.append('| %s | %s | %d | %d | %s | %s | %s | %s / %s / %s | %s |' % (x['fixture'], x['field'], x['n_global'], x['n_field'],
            t(tm,'layout_quote') if tm else '—', t(tm,'layout_issue_nonce') if tm else '—', t(tm,'layout_apply') if tm else '—',
            i0.get('entries','—'), i0.get('items','—'), i0.get('bytes_json','—'),
            ' / '.join('%.1f' % (rh[k]/1000.0) for k in ('layout_quote_us','layout_issue_nonce_us','layout_apply_us')) if rh else '—'))
    out += ['', '### 界面层（formal_main + 布局弹框，SubViewport 1280×720，UI 100%）', '',
            '- 动作耗时 = 调用本身；帧 = 调用本身 + 随后一帧的间隔（该帧含 `_process` 与绘制）。',
            '- 帧间隔 = 全部主循环间隔：每个动作之后的一个，以及动作之间各 2 个空闲帧。',
            '- 超候选 = 帧间隔中超过 FT-02 候选 4 / 15 / 33 ms 的个数 / 帧间隔总数；候选未锁定，只计数，不是判据。',
            '', '| 夹具 | 场 | N本场 | 启动 | 打开弹框 | 重建差额表 | 点「应用」 | 确认应用 | 帧：启动 | 帧：打开 | 帧：重建 | 帧：应用 | 帧：确认 | 帧间隔 | 超候选 | 最大帧 |',
            '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
    for x in r.get('ui_cases', []):
        tm = x.get('timing')
        if not tm:
            out.append('| %s | %s | %d | 未播种 |' % (x['fixture'], x['field'], x['n_field']))
            continue
        ivs = tm['interval']['stats']
        out.append('| %s | %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s / %d | %.1f |' % (
            x['fixture'], x['field'], x['n_field'], t(tm,'boot'), t(tm,'open'), t(tm,'rebuild'), t(tm,'apply_btn'),
            t(tm,'confirm'), t(tm,'frame_boot'), t(tm,'frame_open'), t(tm,'frame_rebuild'), t(tm,'frame_apply_btn'),
            t(tm,'frame_confirm'), t(tm,'interval'), ' / '.join(str(v) for v in ivs['over_4ms_15ms_33ms']), ivs['n'],
            tm['max_frame_us']/1000.0))
    out.append('')
(E/'f04-tables.md').write_text('\n'.join(out)+'\n')
print('wrote f04-tables.md', len(out), 'lines')
