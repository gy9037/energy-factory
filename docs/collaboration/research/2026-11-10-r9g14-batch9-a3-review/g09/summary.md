# R9g14 第九批 A3 静态视觉复验 · g09 组汇总

范围：ZH-G1BADGE-SELECTED-R0（2 张）、ZH-T06-short（6 张），共 8 张，全部为第九批与第八批 hash 不同的图。8 张全部本人 Read（viewed=true），无 hash 相同照抄项，无 not-viewed。两页均无设计图（design_dir 为 null），按 A3 §1 不能判 PASS。sha256 取自 todo.json，未由本人重算。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| ZH-G1BADGE-SELECTED-R0 | 0 | 0 | 2 | 0 |
| ZH-T06-short | 0 | 0 | 6 | 0 |
| **合计** | **0** | **0** | **8** | **0** |

PARTIAL 原因：无设计图无法确认与效果图一致；另有既有差异仍在（见下）。PARTIAL 不是 PASS。

## 各项判定

- X1–X6、R1、R2、B2b：not-in-group（本组无扩建弹窗、FLOW-CANCEL-REPAIR、FIRSTRUN-tutorial、12SLOT 页）。
- 整行规则不回退：resolved（仅限本组）。ZH-G1BADGE 1280@100 day/night 右栏首屏末行“供电路径”标题完整，无半行；day 与第八批 before 目视无可辨差异。ZH-T06-short 无整行滚动区，not-applicable。
- 断行 §12.2：8 张无问题（wrap_issues 全空）。

## 已知旧差异

- 仍在：C2-R9g14B8-G18-01“供电路径”卡只露标题与上半边框（minor，已列需设计决定）。
- 仍在：C2-R9g14B7-G22-02 ZH-T06 底栏状态消息字号偏大、下沿贴/压框底（6 张）。
- 仍在：ZH-G1BADGE 警示框下约 40 px 空白；ZH-T06 1280@125/150 底栏左侧无主题文字（既有，交统筹判断）。
- 已不在：C2-R9g14B7-G22-01 芯片半行。

## 新差异

无。hash 变化推断（未验证）：ZH-T06 来自备份目录名时间戳（20261110-1309xx）；ZH-G1BADGE 目视无可辨差异，推断来自地图动画小块。

## 说明

- 本组结果由统筹与其他组合并核定。
- 单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437 的旧分账。
- 所有发布门槛不受影响。本复验不代批准、不签门槛、不宣称视觉通过。
- 工具：只用 Read 与 Write（仅写 g09 目录）；未调用 Bash、引擎、GUI、网络。before 只读 1 张（ZH-G1BADGE 1280@100 day）。
