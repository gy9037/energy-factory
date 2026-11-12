# R9g14 第七批 A3 复验补查组 s01 汇总

范围：12SLOT-draft、12SLOT-draft-selected、12SLOT-settings、T-07、H01、H08、H13、H14、LAY-01、REG-DETAIL；共 34 行截图、36 条第六批问题记录（LAY-01 1280@150 day/night 各 2 条）。
方法：只用 Read 看图，Write 写入本目录。读了 32 张不同的第七批截图；2 行与已读图 hash 相同，未重复读（H01 night、H08 night）。另读了 3 张第六批 before 图（12SLOT-draft 1920@100 day、LAY-01 1280@125/150 day）。本组没有 unchanged_since_batch6=true 的行。全部为目视判定，没有放大裁剪；涉及像素估计的地方都标了“约”。

**本组只补查第六批 95 条 font-issue 中属于本组的部分，不判页面 PASS/FAIL。结果由统筹与第七批主复验合并核定；不并入任何旧分账（580、538、180、204、108、132、216、1147 等）；发布门槛不受影响。本组不代批准、不签门槛、不宣称视觉通过。**

## 计数

| status | 条数 |
|---|---|
| resolved | 18 |
| not-resolved | 6 |
| changed | 12 |
| 合计 | 36 |

已解决（resolved）：12SLOT-draft C2-R9g14B6-001（2 条，Enter 已整词）、T-07 g07-01（8 条）、H08 g10-01（2 条）、H13 G11-01（2 条）、H14 G11-02（4 条）。

## not-resolved（6）

| id | 页 | 变体 | 现象 |
|---|---|---|---|
| C2-R9g14B6-002 | 12SLOT-draft | 1920@100 day、night | 差额表末行“…实际经营继 / 续”的“续”仍只露上沿，被按钮行裁去，与第六批目视无差别 |
| C2-R9g14B6-DRAFT-DIFF-CLIP | 12SLOT-draft-selected | 1920@150 day、night | 差额表末行“余额 980 金币 → 预计 980 金币”下半仍被详情/载入/删除按钮行遮挡 |
| C2-R9g14B6-G11-04 | LAY-01 | 1280@150 day、night | 中栏标题仍为短文案“✓可规划 · 应用时核对条件” |

说明：B2 声称“首屏末行完整或整行隐藏”。在本组的 12SLOT-draft / draft-selected 截图上，目视看不到这个效果。

## changed（12）

| id | 页 | 变体 | 新现象 |
|---|---|---|---|
| C2-R9g14B6-SET-WRAP | 12SLOT-settings | 1280@150、1920@150 × day/night（4 条） | “时间”已不拆开，但“（经营时间）。”整体移到第 2 行后，第 1 行末“主题自动”后面空出约 70px（约 4–5 字，目视），超过 2 字 |
| C2-R9g14B6-G09-01 | H01 | 1280@150 day、night（同 hash） | “接入站”已整词，但在同一断点改为拆开“客户”：“…最后再由客 / 户接入站（U）” |
| C2-R9g14B6-G11-03 | LAY-01 | 1280@125、1280@150 × day/night（4 条） | 标签右端稍宽，末字后有小间隙；但末字“1”旁边/上面出现一个圆形网格勾选标记轮廓，和末字相邻或叠在一起（第六批该处被标签盖住）。截图分辨率有限，属推断，需要放大确认 |
| C2-R9g14B6-REG-DETAIL-01 | REG-DETAIL | 1920@100 day、night | 句号不再单独在行首，但改成“…收费买它 / 们。”：“它们”被拆开，第 2 行只剩一个字加句号 |

## 处于边界、判为 resolved 的项（请主复验复核）

- T-07 1280@150、1920@125、1920@150（共 6 条）：现在断成“…用户缺失 · / 当前售电为 0”，第 1 行末挂着“·”，后面空出约 1.5–2 字（目视），正好在“≥2 字行尾空白”口径的边界上。
- H14（4 条）：“…导览已阅，不 / 代表…”，断在否定词和动词之间。按词边界不算拆词。

## 范围外观察（不计入计数，未核对第六批 before）

- 12SLOT-draft 1920@150 day/night：差额表末行“余额 980 金币 → 预计 980 金币”下半被按钮行遮挡。
- H01 1280@150：“弃 / 掉”“多 / 少”。H08 1280@125：“日 / 照”。H13 1920@150：“拖 / 动”“减 / 弱”。

## 产物

- acceptance.json
- page-12SLOT-draft.json、page-12SLOT-draft-selected.json、page-12SLOT-settings.json、page-T-07.json、page-H01.json、page-H08.json、page-H13.json、page-H14.json、page-LAY-01.json、page-REG-DETAIL.json
- findings.json
- summary.md

均在 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/s01/。无 commit、无 PR。没有修改本目录以外的任何文件，没有使用 Bash、引擎、GUI 或网络。
