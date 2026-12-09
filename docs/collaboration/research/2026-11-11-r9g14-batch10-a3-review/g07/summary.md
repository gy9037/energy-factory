# R9g14 第十批 A3 静态视觉复验 · g07 组汇总

执行：两段 Claude 会话（前序会话完成 A-10 至 BUILD-HOVER；续做会话完成 STATE-OFFLINE、T-07 和本汇总，回执 acceptance-cont.json）。只用 Read/Write，没有调用 Bash；没有提交（commit）或 PR。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| A-10 | 4 | 0 | 4 | 0 | 0 |
| A-INCOME-PENDING | 4 | 0 | 4 | 0 | 0 |
| BUILD-INVALID | 2 | 0 | 2 | 0 | 0 |
| BUILD-PLACE | 2 | 0 | 2 | 0 | 0 |
| BUILD-HOVER | 2 | 0 | 2 | 0 | 0 |
| STATE-OFFLINE | 4 | 0 | 4 | 0 | 0 |
| T-07 | 2 | 0 | 2 | 0 | 0 |
| **合计** | **20** | **0** | **20** | **0** | **0** |

全部 FAIL 都来自既有的页面级设计差异（横幅/引导条文案与结构、收入卡结构、缩放标签、状态栏主题段、离线报告浮卡缺失、地貌艺术等），这些差异在 before 或 prev_review 中已经存在。本组未见由第十批引起的文字消失、截断或布局跳动；读了 before 的 7 行（A-10 ×2、BUILD-INVALID ×2、BUILD-PLACE ×1、STATE-OFFLINE ×1、T-07 ×1，各读 1 张 before），与 before 目视均无可辨差异。

## 各项判定（仅限本组）

- A1：not-in-group（本组没有差额表）。
- B1：not-in-group（20 行右栏卡均完整，无被裁卡，可检查对象为零）。建造列表末卡被裁属“不在本批”，与 before 相同，未改善也未回退。
- C1：resolved（仅 1920 档：T-07 1920@150 night 已对照 before，位置不变；1920@100 day 按推断不变）。本组没有 1280@125/150 的 C1 主要对象，主改动不在本组验证。
- D2：not-in-group。
- 整行规则：resolved（右栏无半行，未回退）。
- 断行（§12 四条）：本组 wrap_issues 全部为空；汉字间断行（如“当前 / 售电”“请重 / 试保存”“发生热 / 损坏”）按 §12 不计。

## 新差异（均为既有，不是本批引起）

- C2-R9g14B10-G07-01（minor，caused_by_batch10：否）：BUILD-INVALID 1920@125 night，红色错误条左端图标被截，只剩残形；before 同样存在。
- C2-R9g14B10-G07-02（minor，caused_by_batch10：否）：BUILD-PLACE 1280@125 night，建造列表下沿露出下一张卡的上边框细条；属“不在本批”，before 相同。

prev_review 已知问题的逐条状态见 findings.json 的 prev_known：除 C2-R9g14B7-G10-02 和 SEP-TAIL 沿用“已不在”外，其余都还在；断行类按 §12 记为 not-counted。

## 说明

- 本组结果由统筹与其他组合并核定。
- 单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账。
- 所有发布门槛不受影响。本复验不代批准、不签门槛、不宣称视觉通过。
- sha256 均取自 todo.json，不是本人重算的。
