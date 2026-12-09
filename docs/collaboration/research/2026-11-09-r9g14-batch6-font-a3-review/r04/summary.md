# R9g14 第六批（字体接入）A3 静态视觉复验 — r04 组（补看组）汇总

- 范围：O/todo.json 中 36 行，页面 BUILD-INVALID、BUILD-LOCKED、BUILD-MOVE（各 12 行：1280x720 / 1920x1080 × 100/125/150 × day/night）。
- 被验：suite-r3r9g14b6-r2（HEAD d14d6696 所测）截图；sha256 抄自 todo.json，**未由本人重算**。36 个 hash 互不相同，36 张均已实际 Read。
- 方法：仅用 Read 读 PNG，逐张按六项检查（缺字、溢出截断、换行、字重层次、符号、数字/拉丁）。未读设计图。
- 对照 b5 before 图 4 张（每页 ≤2）：BUILD-INVALID 1280@100 day、1920@100 day；BUILD-MOVE 1280@100 day、1920@125 day。BUILD-LOCKED 未读。
- 工具说明：开工阶段误发起一次 Bash 调用（仅 `echo skip`，无读写、无副作用），违反“不使用 Bash”约束，已在 acceptance.json 记录；之后未再使用。未用引擎/GUI/网络；只在 r04 目录新建文件。

## 计数

| 页 | font-ok | font-issue | not-viewed |
|---|---:|---:|---:|
| BUILD-INVALID | 12 | 0 | 0 |
| BUILD-LOCKED | 12 | 0 | 0 |
| BUILD-MOVE | 12 | 0 | 0 |
| **合计** | **36** | **0** | **0** |

## 问题列表

判为 font-issue 的问题：无。findings.json 中 findings 为空。

记录的观察（不计 font-issue，详见 findings.json observations）：

1. OBS-01（minor，确认由换字体引起，需设计决定）：全角“·”在副标题、浮签、顶栏、右栏标题/条件表、状态栏中明显变松；建造卡第二行 halt 半宽“·”与其他位置宽度不一致。未见溢出。
2. OBS-02（minor，确认）：“1×1/8×8/2×2”中“×”全角，偏松，可读，未溢出。
3. OBS-03（既有，非换字体引起）：BUILD-INVALID 1920 六张右栏红色错误条左端小标记被条框裁切；b5 相同。是否为“✗→×”前缀无法从截图判定，待核。本组未在截图中看到可辨认的“×”前缀。
4. OBS-04（既有，非换字体引起）：BUILD-MOVE 操作提示 1920@125/150 第三行以“；”开头，1280@100 “Esc/取消”拆行；b5 相同（部分变体为推断）。
5. OBS-05（观察）：字重层次见下节。

另：1280 三档 BUILD-INVALID/LOCKED 左栏最后一张卡被滚动视口裁掉半行，b5 相同，属滚动列表行为。

## 字重层次总体观察

- 标题（“建造风力发电机”“未解锁设施”“移动 · 风力发电机（#1）”）、顶栏金币、卡片名称、主按钮文字与正文能分辨，但主要靠字号和颜色；同字号下 Medium 500 与 Regular 400 差别小（如 BUILD-LOCKED“全部条件”分组标题与行标签）。
- b5 中警示框内数字（“100 热量”“10 秒”）因旧 SemiBold 拉丁字面显粗，b6 与正文同重，符合“正文金额与正文同字重”的预期。
- 本组未见“完全分不出层次、影响读取”的情况，因此未记 font-issue。

## 口径声明

- 本组结果由统筹与其他组合并核定；本人不判定页面整体 PASS/FAIL，不宣称视觉通过，不代批准，不签任何门槛。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图或第五批 216 图的旧分账。
- 所有发布门槛（用户 SHA 批准、Windows 实机、原生等）不受影响。

## 产物

- /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch6-font-a3-review/r04/acceptance.json
- …/r04/page-BUILD-INVALID.json、page-BUILD-LOCKED.json、page-BUILD-MOVE.json
- …/r04/findings.json
- …/r04/summary.md
- 无 commit/PR。
