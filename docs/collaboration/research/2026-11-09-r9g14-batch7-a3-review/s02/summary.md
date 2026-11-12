# R9g14 第七批 A3 复验补查 s02 汇总

范围：REG-LOCKED、RES-DETAIL、RES-LOCKED、12SLOT-help、12SLOT-locate、SET-DAY、STATE-BANKRUPT，共 30 行截图、31 条第六批问题条目（12SLOT-help 1280@150 day 一行含 2 条，其中 1 条原文是“观察（非本批）”）。

本组**只补查第六批 95 条 font-issue 中分到 s02 的条目**在第七批截图（suite-r3r9g14b7-r2）上的状态，**不判页面 PASS/FAIL**。结果由统筹与第七批主复验合并核定；**不并入任何旧分账**（580、538、180、204、108、132、216、1147 等）；**发布门槛不受影响**。不代批准、不签门槛、不宣称视觉通过。

## 计数

| status | 条数 |
|---|---|
| resolved | 17 |
| not-resolved | 4 |
| changed | 10 |
| 合计 | 31 |

按页：REG-LOCKED 2 resolved / 2 changed；RES-DETAIL 2 resolved；RES-LOCKED 2 resolved；12SLOT-help 11 resolved；12SLOT-locate 4 not-resolved；SET-DAY 4 changed；STATE-BANKRUPT 4 changed。

## not-resolved（4）

- 12SLOT-locate 1280x720@150 day / night：字节与第六批相同（统筹口径已说明不在第七批范围），首行“F04 峡谷厂区…”上半仍被“教程”标题栏遮住。
- 12SLOT-locate 1920x1080@150 day / night：图有变化，但滚动区首行“F02 河湾工厂：未启用；需 T2-00（未研究），启用费 2000 金币”仍只剩下半截字形。这两张图不在“字节未变”的范围内，但问题仍在。

## changed（10）——原问题消失，同一位置出现新现象

- REG-LOCKED 1920x1080@150 day / night（C2-R9g14B6-g13-02）：孤立“。”消失，改为“…也不会把其他场地的设备搬过 / 来。”，拆开“搬过来”，次行孤字“来。”。
- SET-DAY 1280@100、1920@100（C2-R9g14B6-r05-01）及 1280@125、1920@125（C2-R9g14B6-r05-02）：页脚改为“…默认：界面 100%、主题自动 / （经营时间）。”，孤立“。”和“经营时 / 间”拆词都已消失，但第一行行尾留出约 4–6 字宽的空白。空白宽度靠像素目测估算（推断），未做文本测量。
- STATE-BANKRUPT 1920x1080@125、@150，day / night：行首“；”或“）；”已消失，但改为“（本轮救助已使 / 用）；设备与场地保持可查看。”，拆开“已使用”。

## 其他观察（不计入上述条目）

- REG-LOCKED 1280@125：“地形与建设空间”首行下半被卡片滚动视口底边裁去，已对照第六批，同位置同样被裁，为既有现象。“110”整体移到下一行，但下一行在视口外，属推断。
- 12SLOT-help 1280@150：H14 第一段“成就和教 / 程只记录…”拆开“教程”，已对照第六批，为既有现象，第六批未记为问题。建议统筹与主复验留意。
- 12SLOT-help 多数变体断在“导览已阅，不 / 代表…”，否定词与动词之间断开，属词边界，推断可接受，仅记录。
- RES-DETAIL 与 RES-LOCKED 第一行行尾有约 1–1.5 字余白，未达 2 字。

## 方法与限制

- 30 行的 path 均实际 Read。1280@150 night help 与 day 同 hash（依 todo.json 记载，本组未重算），记为 same-hash；该图的显示内容在读 day 图时已看到。
- before_path 只读了 2 张：REG-LOCKED 1280@125 day 和 12SLOT-help 1280@150 day，每页不超过 2 张。
- 未使用 Bash、引擎、GUI 或网络；只在 s02 目录新建文件。
- 产物：acceptance.json、page-REG-LOCKED.json、page-RES-DETAIL.json、page-RES-LOCKED.json、page-12SLOT-help.json、page-12SLOT-locate.json、page-SET-DAY.json、page-STATE-BANKRUPT.json、findings.json、summary.md。无 commit/PR。
