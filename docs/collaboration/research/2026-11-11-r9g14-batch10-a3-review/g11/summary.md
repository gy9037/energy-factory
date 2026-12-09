# R9g14 第十批 A3 静态视觉复验 — g11 组（LAY-01）汇总

执行者：本组唯一执行者（新 Claude 会话，未参与 R9g14 实现、此前复验、R9d8 设计/审查或字体锁定）。只用 Read 与 O 下 Write/Edit，未调用 Bash，未运行引擎/GUI/网络。不代批准，不签门槛，不宣称视觉通过。

## 计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| LAY-01 | 12 | 0 | 12 | 0 | 0 |
| **组内合计** | 12 | 0 | 12 | 0 | 0 |

12 张均本人 Read（viewed=true）；无同 hash 重复。FAIL 原因：页面结构与效果图不一致（全屏覆盖式草稿、无三张数卡、右栏内容与“检查并应用…”位置不同等），与第八/九批复验一致，非本批引入。设计图读 mockup.png、mockup-1920-100-day.png；其余 10 张无同变体设计图。before 只读 1 张（1280@100 day）。

## 各项判定

- **A1：resolved**。12 张差额列表均无标题句“差额表（当前预览，实际经营继续；未应用）”。1280@150 day/night 首屏 2 整行、无半行（before 1 行标题句 + 约 1 行空白）；1280@100/125 首屏 2 整行数据（before 0 数据行）；1920@100/125/150 为 6/6/5 整行，均不少于 before、无半行。1280@150 第二行“金币”与“0”拆行，属 D10 §6-3 已列需设计决定/既有，记 minor。
- **B1：not-in-group**（本页无重点复核位置）。右栏供电路径卡 12 张均完整；建造列表末卡问题（1280@150 半卡、1280@125/1920@125 疑似只露顶边）与 prev 相同，属“不在本批”，B1 未见顺带改善。
- **C1、D2：not-in-group**。
- **整行规则：resolved（无回退）**。首屏末行无半行；到底状态本组无截图，未验证。

## prev_known

已不在：差额表 1280@150 1 行 + 空白（C2-R9g14B8-LAY01-DIFF-1LINE-GAP-1280-150）、1920@125/150 末行下约 1 行空白、标题句造成的“继 / 续”“未 / 应用”断行（原本也不计）。仍在：页面结构差异；C2-R9g14B7-LAY01-BUILD-LIST-HALF-CARD-1280-150；建造列表末卡露顶边（疑似）；标签与 ✓ 相邻/叠压（G11-03）；C2-R9g14B7-LAY01-NIGHT-TAG-CHECK-SHOWTHROUGH；C2-R9g14B6-G11-04；150% 标签字号。详见 findings.json。

## 新差异

1. C2-R9g14B10-LAY01-DIFF-NUM-UNIT-SPLIT-1280-150（1280@150 day/night）：差额首屏“出售回收 0 / 金币”数字与单位拆行。minor；已列需设计决定/既有；caused_by_batch10：推断（A1 使其进入首屏可见）。
2. C2-R9g14B10-LAY01-OVERLAY-STATUSBAR-SHOWTHROUGH-1280-125（1280@125 day/night）：覆盖层底部透出底层状态栏文字残影，prev 未记，未读 before 核对。minor；caused_by_batch10：否（推断）。

## 说明

- 本组结果由统筹与其他组合并核定；单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账。
- 所有发布门槛（32 项几何 FAIL、性能、原生、Windows、英文、真人首玩、公证等）不受影响。
- sha256 均取自 todo.json，未由本人重算。像素级判断（建造列表末卡细线、底部残影）为目视推断。
- 产物：acceptance.json、progress.md、notes-LAY-01.md、page-LAY-01.json、findings.json、summary.md（均在 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-11-r9g14-batch10-a3-review/g11/）。
