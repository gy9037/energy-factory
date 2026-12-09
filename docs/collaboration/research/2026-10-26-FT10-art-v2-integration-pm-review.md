# FT10 art-v2 integration：非作者 PM 审查报告

日期：2026-10-26。结论：**needs-fix（验证缺陷）；视觉验收另行 blocked。** 本报告不构成最终验收，不关闭 FT10 或 M2。

## 1. 身份、来源与执行边界

主审为用户指派的非作者 PM：OpenCode，模型 `concertcalendar/gpt-6-astra`。主审未参与产品编写，未运行 Godot，未修改产品或证据，未执行 commit、PR、push 或 merge。主审 session ID 不可得；`term_709290...` 是终端路由标识，不能记作 session ID。支持性只读 standards/spec 审查任务：`ses_e88805fd4ffedA1OAeLhYyrM4S`、`ses_e88805f0effeAlcv23jiXBgYK8`。

本报告由记录子任务依据本轮主审实际工具核验结果整理，主审回读并核对定稿；文中“独立核验”均指主审已完成的核验，不表示记录者重新执行了检查。记录者不承担最终验收，不更新 tracker。原要求的 timebox 为 45–60 分钟；没有可报告的实测审查时长，不以该要求充当实际耗时或推算 session 身份。

结论口径：**已验证**指主审通过固定 diff、源码、日志、JSON 或重新计算哈希核实；**推断**明确限定于这些证据；**待验证/阻塞**不计为通过。作者报告中的 PASS 与本次 PM 结论分别保留。

## 2. 绝对路径别名与固定版本

以下别名均为绝对路径，全文 `别名/相对路径` 按此展开：

| 别名 | 绝对路径 |
| --- | --- |
| R | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle` |
| P | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| E | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ft10/run-20261026T0729Z-artv2` |
| M | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ft10/run-20261026T0729Z-artv2-mutations` |

M 为 E 的同级目录。审查材料覆盖 dispatch、作者报告、handoff、final-integrity、run.py、results/logs 与固定 Git diff。

| 项目 | 固定值 |
| --- | --- |
| 分支 | `feature/ft10-art-v2-integration` |
| 本次基线 | `30b63068c1cc7ec152763c37ced93abde3fa0b12` |
| 代码头 | `54e1a3fccfd36be05e26feac5ecd2da67377df70` |
| 审查时 HEAD | `a67eb8987e8137db346783411cec8b18749420c7` |
| 较早覆盖锚点 | `e6bfa1bb`（原记录短 SHA） |

基线至代码头共 6 个提交：`b0e5378d`、`0c1d829f`、`fe12ec92`、`11451350`、`44be722b`、`54e1a3fc`。其后 `46015ce5`、`4800581f`、`a67eb898` 为 docs-only；基线至审查时 HEAD 合计 9 个提交。代码头之后 `src/assets/tests/content/project.godot` 无变化。

已验证：tracked 文件无改动，但存在大量先前已有的未跟踪 `.uid`、evidence、scratch 文件；**不能称整个工作树 clean**。

## 3. 范围与冻结边界核对

固定基线至代码头的精确 diff 为 **112 文件：7 src + 91 assets + 5 tests + 8 docs + COPYRIGHT**。预期“4 tests”的口径已过时，实际涉及 `ft03_ui`、`ft06_k4f`、`ft10_12slot`、`ft10_art`、`ft10_s` 五个 runner。

- 七个 src：`formal_main`、`build_menu`、`field_art`、`field_thumbnail`、`information_shell`、`layout_dialog`、`menu_art`。
- 91 个 assets：44 SVG、44 import、F01 修改 PNG、F02 PNG 与其 import。
- 八个 docs：formal-art 下的 README、`a1-import-record`、`a1_import`、`field_import`、`fields-import-record`、`menu-b-import-record`、`menu_b_import`、`v005_import`。

相对较早锚点 `e6bfa1bb`，`src/formal` 实际涉及 21 个路径；本次基线 `30b63068...` 已有 18 个（原 16 个，加 `world_store/settings_panel`）。本切片向锚点覆盖新增 `build_menu/field_thumbnail/menu_art` 三个路径，dispatch 已授权，不能误判为范围蔓延。

已验证：冻结的 content/model/session/save、`project.godot`、`ft07_store_runner`、`field_view`、`art_v005` 均为零 diff。七个 src 的变化仅涉及 UI 美术/缩放，没有存档、经济、schema、contracts 或设置持久化修改。

源码读取支持：菜单/theme 共 **44 项映射、22 kinds**；图标尺寸 `32*s`，主界面/草稿菜单宽度 `250*s`；文本数据、tooltip、focus 行为保持不变；F01/F02 映射与缩略图 reload 不写入状态存档。这些是代码与导入层结论，不等于画面美观、可读性或玩家路径验收。

## 4. 已核实证据及其限度

### 4.1 源码、导入与文件完整性

- 基线至 HEAD 的 evidence diff 仅新增 **2,076 文件：E 2,042 + M 34**，既有 evidence 无修改或删除。
- `source` 快照 1,832 文件已独立对照固定 `54e1a3fc...` 的 `git ls-tree` blob 身份：缺失 0、差异 0。快照聚合 SHA-256 为 `41fba1cc192d751f0a51048c14c2cebab51406856c541c68b5ce7c50863ed307`，与 inputs 一致。
- 六组 import gate 日志全部 exit 0、无记录问题：field（2 field、2 night）、menu（44），以及 a1/v005/b04/v004。
- 原始 seal 三组 71/137/191 项均经独立重算，差异均为 0。
- 当前 `E/SHA256SUMS.json` 的 **163 项**独立重算全部一致。PNG 共 **102 张：12slot 84 张（每组 7 张）+ artplate 18 张**；其中 54 张为 1280×720，48 张为 1920×1080。尺寸与数量不证明实际画面正确。

### 4.2 十个 job 的结果与运行来源

| Job | 记录 checks | 记录 failures |
| --- | ---: | ---: |
| art | 275 | 0 |
| ft10m | 3,145 | 0 |
| ft03ui | 199 | 0 |
| ft07ui | 19,494 | 0 |
| h | 660 | 0 |
| s | 140 | 0 |
| t1b | 224 | 0 |
| k4f | 137 | 0 |
| artshot | 366 | 0 |
| ft10mshot | 3,231 | 0 |
| **合计** | **27,871** | **0** |

已验证：results 与 stdout 计数匹配；作者 final 记录为 PASS。八个 headless job 为复用结果，本次主审没有独立重跑；两个 windowed job 的最终 runner 记录显示 exit 0，stdout 完整。最终记录耗时为 artshot `66065 ms`、ft10mshot `287544 ms`，这不是 PM 审查耗时。

更早两次 `-15` 尝试仅有作者报告陈述，不在上述十个计数 job 内；主审没有亲自核实这些尝试的终止日志。八个 headless stdout **实际存在且与 results 匹配**；README 的“未重新生成”不等于“文件缺失”。但原运行 commit、测试哈希、命令与进程退出身份的绑定仍然不足，见 F2。

十份 stderr 的 SHA-256 相同：`997c0a5370f0edc2a372812713897b2edb87e736d3796aa3d97a20e0f3532729`。每份含 **42 条 ERROR、0 条 SCRIPT ERROR**，涉及旧 FT08 r2/r3/r4/r5/r6/r8/r9 GDExtension 条目加载。不能称“零引擎错误”；现有证据也不能据此判定为本次美术缺陷。后续新 run 应分类说明并隔离相关缓存。

`E/run.py` 使用 `--path ROOT`，并未以 source 快照作为实际独立运行目录；source 是审计副本。runner 隔离 HOME，不代表完整运行时隔离。

## 5. P1 / P2 / P3 发现

### P1：本次范围内未确认产品数据丢失或核心逻辑缺陷

这是受固定审查范围限制的结论，**不是全产品“P1 为零”的认证**。验证缺陷及视觉不可验收仍足以阻止本次通过。

### P2-F1：截图同步检查失效（必须修复）

位置：`P/tests/formal/ft06_k4f_runner.gd:147–168`。`var drawn = false` 与回调 `func(): drawn = true` 对标量按值捕获，外层 `drawn` 不随回调更新。全部 102 张截图 metadata 均记录 `false/300`，日志均走 fallback。

现有断言仅能确认 `save_png` 成功，没有确认截图来自已完成的新渲染帧。**这不证明图片必然错误，但使“已同步截图”的保证无效。** 执行者应改为共享引用状态或实例属性；超时应失败或明确标记未验证，不可继续宣称同步成功。修复后另建独立 run 与截图验证，保留旧证据。

### P2-F2：复用 headless 结果的运行来源链不足（必须修复）

位置：`E/run.py:95–103`。脚本接受任何 checks 为正且 failures 为零的 JSON，并赋予 exit 0，没有校验原 commit、测试哈希、argv 和真实进程退出记录。结果与日志内容可信度有支持，但不足以建立最终各 job 的完整来源链，不能称十个 job 都是固定 `54e1a3fc...` 上的新执行。

执行者应保留带原始 run 名称的 manifest 与 exit 身份，核对改动测试（包括 s、width 相关测试）和 fixture 版本；或执行一轮有明确时限的全新十 job 验证。八份 stdout 的存在不消除此缺陷。

### P2-F3：交付脚本无法复现当前封存过程（必须修复）

位置：`E/run.py:200,215–226`。脚本先将 final-integrity 纳入哈希，再改写该文件。实际交付 manifest 排除了 final-integrity，且 final 内的 exclusion list 并非此脚本输出。

当前 163 项哈希均有效，**没有发现证据损坏**；问题是 checked-in runner 与最终封存结果之间缺少可复现过程。执行者应新增版本化 driver、无循环依赖的 seal 方案及过程记录，保留现有证据，不原地覆盖旧 run。

### P2-F4：文本裁切保证不完整（验收待补证）

位置：`P/tests/formal/ft10_12slot_runner.gd:293–325`；`P/src/formal/ui/build_menu.gd:64`。当前测试检查 icon、行高、水平边界与 `min_width-icon >= 210*s`，未检查字形宽度、边距、滚动条和选中前缀；`clip_text = true` 为原有行为，未在本切片改变。

目前仅能保证文本数据未变，不能断言 1280×720、150% 下实际发生裁切，也不能断言无回归。应补可视证据与基线对照，或据补充证据明确有限验收范围；不要求借本次切片修完所有历史裁切问题。本项保持 P2 待验。

### 其他 P2 保留项与范围边界

- 22 个菜单符号在 32px 下尚无人类目视签认；主题缩略图、F01/F02、artshot/12slot 仍待有图像能力的非作者审阅者或用户确认。
- F03–F06 的 N2 按设计未集成，继续使用 v004 themed fallback；不能计作本次已经完成 N2。
- F02 未由本切片启用，玩家路径未获验收。
- 1920 物理窗口、系统 DPI、Windows 未验证；PNG 的 1920×1080 尺寸不能替代这些验证。
- 24h 运行性能、首次玩家体验、设置持久化及存档层未获得本次新增验收。

### P3：记录口径纠正

1. `P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md:13` 写 164 项，实际 manifest 为 **163 项**。
2. 作者报告写 session unknown，而 dispatch 记录执行者为 `ses_e9c7172a4ffek9NuLsmbLFJfRK`。若补记，应明确来源为协调者记录，未独立通过 CLI 核实；不得将其作为主审 session。
3. M7 应记为“预期 pin 改为全零后拒绝”，不能表述为“绕过/放松 manifest 检查后仍被发现”；M8 是映射表检查，不是夜间对比度验证。
4. 封存 A 类标题/研究 README 未改；产品 formal-art README 已更新并注明历史，不混淆两者。`P/COPYRIGHT.md:3–12` 为 All rights reserved、仅限内部使用，不授予发布许可。

### 双轴结论（重叠去重）

| 审查轴 | 主要发现 | 最严重缺口 |
| --- | --- | --- |
| Standards | F1、F2、F3，共 3 项 | 截图同步及证据运行/封存可追溯性不足 |
| Spec | F1、F4，共 2 项 | 同步截图、文本可视性及视觉验收未完成 |

F1 同时落在两轴，合计为 **4 个独立发现，不是 5 个**。不增加无证据的代码气味或重构要求。

## 6. 实际视觉范围：成功查看 0 张

**实际视觉输入为 0 张。** 主审尝试了下列五个文件；Read 虽提示 image read，但附件明确返回 `ERROR Cannot read image (this model does not support image input)`。文件读取提示不能计为成功看图。

| 尝试文件 | 结果 |
| --- | --- |
| `P/assets/formal/fields/F01-v006/F01-whole-night.png` | 图像输入不受支持，未看到画面 |
| `P/assets/formal/fields/F02-v009/F02-whole-night.png` | 同上 |
| `E/screens/ft10mshot/shots/1280x720-150-day-menu.png` | 同上 |
| `E/screens/ft10mshot/shots/1280x720-150-night-draft.png` | 同上 |
| `E/screens/artshot/shots/art-1280x720-100-wA-night.png` | 同上 |

因此无法评价外观、裁切、黑屏/发黑、文字可读性或美感；也不能根据哈希、PNG 尺寸、导入成功、映射表或无 SCRIPT ERROR 推导视觉通过。全部 F01/F02、22 种菜单符号的 32px 实际显示、主题缩略图、artshot 与 12slot 都需要有图像能力的非作者审阅者或用户继续确认。视觉验收保持 **blocked**，独立于 F1–F4 的 needs-fix。

## 7. Mutation 覆盖与未覆盖

已核实八项 mutation 的 JSON/日志，共 **8/8**；这里表示预期拒绝/失败行为被记录，不等于视觉通过。

| Mutation | 已核实结果 |
| --- | --- |
| M1：缺失 N4 SVG | 1 failure，另有 import 1 |
| M2：F01 day | 4 failures |
| M3：text | 2 failures |
| M4：focus | 2 failures |
| M5：thumbnail | 2 failures |
| M6：缺失 F02 | import 1 |
| M7：错误 manifest pin | 预期 pin 改为全零，检查拒绝 |
| M8：N4 night/day | 1 failure，映射表检查 |

M7 未绕过或放松 manifest 检查；作者报告的覆盖表述过强。M8 不提供对比度结论。没有记录文本宽度缩小 mutant 或 pin bypass mutant，不声称覆盖这两类情形。

## 8. 主审独立计算的 SHA-256

下表为主审提供的独立计算结果。记录者在本次落稿未重新运行哈希命令；哈希用于固定对象身份，不代表成功读取其视觉内容。

| 对象 | SHA-256 |
| --- | --- |
| `E/SHA256SUMS.json` | `7589dda132c305b24f5c6e1789e92c63c5e9c4e902fc3f4f2d5ec998710c447c` |
| `E/final-integrity.json` | `6ca6bb1f72ac373f81cfba2e6d6571e5ca4b7eb2059262a66f32edae55fad612` |
| `M/mutations.json` | `ce2d3e11ef90cc2bbf5fb80ffd49fbc7c35802a7a11380665cf721cc1b168166` |
| `P/docs/verification/FT10-art-v2-integration.md` | `fd52ec867777971c9c637f31ae7079ba8263ad81130039efcf345d7cda778abb` |
| `P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md` | `137b989a738a5b38dfcf29d21490d761f4dd6b2868685d21af1104970e9685a9` |
| `P/assets/formal/fields/F01-v006/F01-whole-night.png` | `1a45786655cb82cad595dc564c9a7e9e5cab30aa95934698f92e73c8458e9900` |
| `P/assets/formal/fields/F02-v009/F02-whole-night.png` | `bfa5e27c67ad21582e3df5eba3f6d28fe0dcffdef6ee3bca49ca282985137564` |
| `E/screens/ft10mshot/shots/1280x720-150-day-menu.png` | `33d6db087933d10a27ecfe1c60a8ac96df8ebe88279b22dae0883b8540d900a1` |
| `E/screens/ft10mshot/shots/1280x720-150-night-draft.png` | `663ecb4e70939eea8845b655af3be264099cb2fc5652c88b9c16869f9f895f73` |
| `E/screens/artshot/shots/art-1280x720-100-wA-night.png` | `eaa24ada07be508217607dbef40e2d65f8eb1067b4ae27939e8621d5efe85657` |

## 9. 下一步与验收顺序

1. **执行者修复验证链**：修复 F1 截图同步状态与超时处理；补齐 F2 原运行身份链，或执行全新有界十 job；按 F3 提供版本化、可复现且无循环依赖的封存过程。新建 run，不覆盖旧 evidence；分类处理 GDExtension 错误与缓存隔离。
2. **补足需求证据**：针对 F4 提供 1280×720、150% 文本/菜单的实际可视证据及基线对照，明确有限验收边界；修正 manifest 数量、session 来源和 mutation 覆盖口径。
3. **非作者视觉复审**：交由有图像能力的非作者审阅者或用户检查 F01/F02、22 个 32px 菜单符号、日夜菜单/草稿、主题缩略图及 artshot/12slot；逐项记录实际看过的图片和结论。物理窗口、DPI、Windows 等未测项继续明确保留。
4. **PM 再审后由统筹终验**：PM 核对修复、证据来源、封存可复现性和视觉签认；通过后交统筹最终复核。当前不关闭 FT10/M2，不宣布 Ready。

本次交付仅为 `R/research/2026-10-26-FT10-art-v2-integration-pm-review.md`。无产品/证据修改，无 Godot 运行，无 commit/PR/push/merge，无 tracker 更新。最终状态：**needs-fix；视觉验收 blocked；等待执行者补证及非作者视觉复审。**
