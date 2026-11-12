# UI-IMPL-R3 R9g-2：高缩放同屏 / EXP 模态 / 字号角色表

- 状态：review（Claude 执行完成，2026-11-03；产品 SHA `eefe8de3`；未自我验收；A3 须重新锁定该 SHA；600 字体来源 needs-PM；COVER-1920 needs-user）
- 前置：R9g done，产品 SHA `0d95d100391151f409a264049902e9369f72d50b`（review，部分范围）；A3 已判 R9c 86/86 FAIL；R9g 未完成项见报告 §28.3。
- 输入：`tasks/UI-IMPL-R3-R9g-A3-FIX.md`、`P/docs/verification/UI-IMPL-R3-S1.md` §28、`research/2026-10-30-ui-design-pack/r9-design-a3-response.md` §1/§4/§5、`a3a-partial-r9c.md`、`a3a-terrain-r9c.md`。
- 边界：不改经济、content、占地、存档；不 push/PR/merge；不自我验收；COVER-1920 未获用户批准前不得纯色/拉伸/偷改 75%。

## 1. 必须完成

| 编号 | 范围 | 要求 |
|---|---|---|
| R9g2-01 | §4 字号角色表 / 600 字重 | 按 R9d4 §4 建立正文 16/18、标题/卡/路径等角色尺寸；不整体乘 1.25/1.5，不缩字裁字。若 600 face 来源仍缺，记录 needs-PM 并使用既有合法 fallback，不能伪造粗体；其余布局按角色表实现 |
| R9g2-02 | P1-01 1280@125/150 同屏 | A-01/A-05/A-02/A-03/A-11 按 R9d4 §1 重排；收入/路径/概况/关键动作同屏；不能用滚动可达/隐藏必读项通过；同步更新 22 个 job 的断言 |
| R9g2-03 | P2-03 EXP 模态 | 按 R9d4 §5：六组合尺寸、大场景生产地貌预览、双列/表格、主次按钮；保留真实状态/文案；不得再用 820×440 + 192×144 逻辑格图 |
| R9g2-04 | A-01 通知位置 | 按 R9d4 §1.3，通知不得覆盖地图设备；不改通知数据契约 |
| R9g2-05 | 证据与包 | 跑 targeted + 完整 suite；A3a 144 张 + 地形 12 张截图；source_unchanged；经济/content/占地/存档 0 diff；从最终产品 SHA 出 `release/2026-11-03_ui_r9g2_candidate/`（app+ZIP+demo-save+README+KNOWN-ISSUES+SHA256SUMS）；跑冒烟/probe/walkthrough；报告 §29；写 `UI-IMPL-R3-R9g-2.done` |

## 2. COVER-1920（blocked 等用户）

- F01 75% 画布 1440×864 盖不住 1920@100 的 1478×920；R9g 未改。
- 设计建议限定“适配视口 · 实际%”例外，未获用户批准。R9g-2 不得自行实现，也不得纯色/拉伸/偷改 75%；输出每组合 V/T/E 测量，等决定后再做。
- 若用户批准，另开小片实现；若拒绝，交 v3.1 扩画布/净区重排决策。

## 3. 完成标准

- 1280@125/150 五页关键信息/动作同屏；EXP 六组合按设计；字号角色表落地；A-01 通知不遮设备。
- suite FINAL True、source_unchanged、0 契约 diff；截图哈希 0 不符；包 SHA/探针/走查记录。
- 仍为 review；A3 最终验收必须重新锁 R9g-2 SHA；地貌/G1 用户批准独立未闭合。

## 交接 R9g-2（Claude，2026-11-03）

- 状态：review，执行者没有自我验收。**A3 必须锁定产品 SHA `eefe8de3a53a08d3ef5720c0f93b6ceef2f095e6`**；其后的 `599785db` 只加证据。没有 push / PR / merge；契约路径相对 `c9dfde6b` 0 差异。
- 完成：
  - §4 字号按 14 / 16 / 18 缩放，高缩放角色字号定值；
  - P1-01 1280@125/150 五页同屏，卡位与 R9d4 §1 定值一致；
  - P2-03 EXP 六种尺寸，含生产地貌预览、表格和按状态区分的按钮；
  - A-01 通知不再盖在地图上，改为“通知”入口的未读点。曾试过停靠条（`90f4a943`），会挡住初始地块，已作废。
- 待决：
  - 600 字体来源（needs-PM；已去掉伪粗体，暂用常规字重回退）；
  - 1920 字号角色；
  - SYS-PROGRESS-DONE 卡片是否作废（设计确认）；
  - EXP 阴影；
  - A-11 横条 66 / 74 px；
  - COVER-1920（needs-user，V / T / E 已测量）。
- 验证：
  - suite-r3r9g2f FINAL True、source_unchanged，22 个 job 全部 0 失败；失败过和已作废的运行都保留了记录；
  - 定向测试 22 个 runner 中 21 个 0 失败（ft09_b04 的 3 个既有失败）；
  - 截图 144 + 12 张，sha 0 不符；
  - 打包：冒烟 exit 0，probe 1280 / 1920 均为 23/0，走查昼 / 夜均为 49/0，SHA256SUMS 7/7。
- 产物：
  - 包：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g2_candidate/`；
  - 报告：`…/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-S1.md` §29；
  - 完成标记：`…/docs/verification/UI-IMPL-R3-R9g-2.done`；
  - 证据：`…/docs/verification/evidence/ui-layout/r3s1/r9g2/`、`r3s1/suite-r3r9g2f/`、`r3-r9g2-export/`。
- 下一步：A3 按 `eefe8de3` 终验；PM 处理字体来源；用户决定 COVER-1920，并做视觉审核。
- 模型 / session：Claude Code / Opus 5.5（claude-opus-5-5），session 2812aedc-9ccc-4bb4-a441-8e55258208a6。
