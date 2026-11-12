# FT-10 T2 P3 ＋ H14 收口片：统筹终验（限定）

2026-10-22（Asia/Shanghai）。统筹5 `term_c9964c12-8451-4b7b-beab-c11cdd9280e5`。本终验未参与执行；独立读取提交、源码、受保护 run、manifest 与 PM 报告，并复算关键计数。结论：**接受 H14 文案收口＋T2 P3 test-only 五项，P1=0、P2=0（补证后）；不关闭 FT-10/M2，不写 12 档/首次玩家/设置持久化/save layer/Windows/物理 1920/性能/M2 通过。**

## 一、身份与交付

| 项 | 值 |
| --- | --- |
| 分支 / 起点 | `feature/ft10-t2p3-h14` / `5a7cae57`（S 终验 HEAD） |
| 提交链 | `b6868763` feat（H14 一句）→ `e42dbef8` test（h/t2 断言＋P3 五项）→ `5bebcc79` docs → `04db4176` docs（补 manifest） |
| 产品范围 | 仅 `src/formal/ui/help_panel.gd` H14 一句；tests +125/−5（`ft10_h_runner.gd`、`ft10_t2_runner.gd`） |
| 零改动 | content、model、session、save、五 JSON、`project.godot`、场景、旧证据 tracked 0 改 |
| 报告 / 交接 | `P/docs/verification/FT10-T2P3-H14.md` 9,798B/SHA256 `a825bc95be65c5bc39cc2c888c0ee3c6dd33c1fd723f1951c069daf0e48857c0`；`P/docs/handoff/handoff-ft10-t2p3-h14-20261022.md` 5,052B/SHA256 `3321768c7f8776db31f2d16edf00383aa8b8d091edc68aceef60471ac4089568` |
| PM 首验 | `R/research/2026-10-22-FT10-t2p3-h14-review.md` 15,820B/SHA256 `97a9d1e9d78048c9573ded7640e852d05756c9f009b97f7cbec8d01648b63966`（needs-fix 仅 P2 manifest；实质通过） |
| PM 补证确认 | `R/research/2026-10-22-FT10-t2p3-h14-confirm.md` 2,360B/SHA256 `3cf3a24b6fd6b13a558633a5924ac956f53966736e30472cddaa5e826a1b7658`（P2 关闭、维持 acceptable limited） |

**docs 后改链**：`1a249a48` → `5bebcc79`（17:05 amend，仅报告 42→44 实跑 job、交接报告 SHA）；`5bebcc79` → `04db4176`（补 `SHA256SUMS.json`＋报告/交接各一段）。两次均 docs-only，`src/tests` 零漂移，快照 `e42dbef8` 未变。

## 二、独立复核（判据）

1. **H14**：`help_panel.gd:46` 旧句“已知限制：设置页尚未接入。”改为“已知限制：本版本设置仅本次会话有效，不保存；持久化尚未接入。”；`ft10_h_runner.gd:297`、`ft10_t2_runner.gd:945` 两处逐字断言同步，仍为整段列表相等，未放宽/删除；H14 其余正文与 H01–H13 0 改。负控 M1 回旧句时 h 660/1、t2 218/1，均命中 `H14 known-limits line, exact`。
2. **T2 P3 五项**（全部新增/修正，无“已覆盖”虚报）：
   - 恢复批 TUT-05/06：`case_recovery` 真实保存 `auto_maint` 开关→1000 经营秒离线→恢复批真实 `stock_changed`；TUT-06 两 phase＋充放＋H07/H08/H12；t2 +8 checks。
   - `layout_apply` 保存失败 retry：`write` 故障→SAVE_FAILED/HALTED/pending 冻结→10 次失败仍冻结→解除后一次应用、TUT-04 只一次、新 PID 不重放；t2 +6 checks；未暴露产品缺陷。
   - 导览定位 on-screen：1280@100/@150、1920@100/@150 六个定位按钮在滚动视口与窗口内且可点；真实按下 F06 后复看关闭、区域页打开、焦点正确；t2 +6、t2shot +12 checks。
   - H 标签：`H-seen`→`H-seen-H03-H13`，与用例实际确认的 H03/H13 一致，断言强度不变。
   - t2 恒真断言：原 `ok(..., true)` 替换为读取 `[stock_mE, discharge_seen]` 的 `eq(..., [0, false])`；M2 种子 10 mE 时 t2 218/1，证明可失败。
3. **受保护 run `run-20261022T0845Z-t2p3h14`**：`final-integrity.pass=true`；60 结果精确集合（44 PASS＋16 compile）；44 job 独立遍历合计 **28,231/0**；S 140/0、h 660/0、t2 218/0、t2shot 31/0、hshot 96/0、sshot 27/0、art 210/0、artshot 364/0；122 gate 全 `games: []`；`declared_failures`/`superseded` null；快照 `e42dbef8`、`tests_commit_is_head=true`；4 张 t2shot 尺寸/SHA 与 `shots.json` 一致；旧证据 `--diff-filter=MDR` 为空。
4. **manifest 补证**：`04db4176` 新增 run `SHA256SUMS.json`；**2,789 条目 / 114,588,635 文件字节 / 454,372B / 自身 SHA256 `ac3311a258167d3c90570675904f8428e471d959e28d9ba59d47ff65bf8a903a`**；逐文件复算 **0 missing / 0 mismatch / 0 extra**；排除 `source/`、`inputs/`、`.godot`、`__pycache__`、home-canary、57 个符号链接、1 个 pyc 及自身；报告/交接已记录实际值。PM 试算 2,824 项为近似参考，已按实际生成器结果更正，不采用试算值。
5. **负控**：3/3（M1 h、M1 t2、M2 t2），均为真实 FAIL，无 SCRIPT/PARSE Error；M1 只回旧句，M2 只改种子库存 10 mE。
6. **边界**：报告与 PM 均未声称 12 档、首次玩家、设置持久化、save layer、Windows、物理 1920、性能/24h、M2、FT-10 完成；未改谓词/facts/经济/五 JSON/schema/合同。

## 三、P1/P2/P3

**P1：0。P2：0（原 P2 manifest 已由 docs-only 补证关闭）。**

**P3（记录，不阻断）：**

1. TUT-05 的开关来自离线前已保存的真实命令；恢复批本身按合同拒收命令，故不是“批内开关”。
2. `layout_apply` retry 只覆盖 `write` 故障；readback/rename 未覆盖，`layout_pending` receipt 未逐字段比对。
3. 导览 on-screen 为离屏 SubViewport 几何＋真实按钮信号，不是物理显示器/系统 DPI/人工鼠标；截图未做审美审查。
4. `ft07ui`/`pubd` 计数随运行时长波动，报告已标推断；比较历史 run 按同组区间看。
5. `prepare.log` 未随本 run 保存；结论可由 `source/`、`import-cache-binding.json`、argv、canary 重建，建议以后随 run 保留。
6. 负控 `exit:1` 仅记在 `mutations.json`，无独立 exit 文件；失败日志/result 足够佐证。
7. H14 新句的语义已由 PM 确认；对外发布前的内容审签字仍按流程记录。

## 四、接受范围与声明

**接受（限定）**：H14 一句文案＋两处逐字断言同步；T2 P3 五项 test-only（恢复批 TUT-05/06、layout_apply 保存失败 retry、导览定位 on-screen、H 标签、t2 恒真断言替换）；受保护 run 的 final PASS、28,231/0、60 结果、122 gate、4 张截图、3/3 负控；run manifest 补证 2,789 项 0 偏差；docs-only 后改链与旧证据 0 改。

**不接受 / 不声明**：12 档、首次玩家、设置持久化、`SettingsStore`、V10-06/07、§7.3、save layer 补丁、T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast、Windows、物理 1920、系统 DPI、性能/24h、M2、FT-10 完成。H14 的发布门槛已关闭；分支未 push/PR/merge，用户对当前 SHA 的批准与协调者合并仍必需。

**复核链说明**：非执行者 PM（OpenCode DeepSeek）首验＋补证短复核；统筹5 独立复核终验；未另起 Codex 第三方盲审（资源约束），不冒充第三方盲审。

## 五、下一步

1. 12 档＋首次玩家（U1/U3 仍待用户；物理 1920/Windows/native/DPI/性能/24h 未验）。
2. save layer 补丁（S0 P2：`world_store.gd`/`blueprint_store.gd` 的 `file_exists` 判缺与 rename 对 FIFO/socket target 静默替换）。
3. FT-06 剩余：FT-04/05 lane（S1 产品另立、S2/S3 test-only、22 补跑）、全量 22/16/6/17/6、自然 F01/F02、A04–A06 保存故障专项、完整 V06。
4. M2 打包：新源 ZIP/PCK、成员/启动保护、PM/Codex/DeepSeek/统筹验收、用户试玩；FT-10 全量、FT-06 全量、美术裁定仍是前置。
5. 美术并行：ART-N2/N3（F02–F06 夜地貌＋缩略图＋菜单 32px＋分类对比 HTML，研究区，不写产品）；接入排上述产品片之后。

FT-10/M2 未关闭；本终验不改变旧 FAIL、旧证据与其它分支 head。
