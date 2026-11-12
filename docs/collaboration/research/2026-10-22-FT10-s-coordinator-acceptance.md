# FT-10 S 会话级设置片：统筹终验（限定）

2026-10-22（Asia/Shanghai）。统筹5 `term_c9964c12-8451-4b7b-beab-c11cdd9280e5`。本终验未参与执行；独立读取源码、提交、受保护 run 与 PM 报告，并复算关键计数。结论：**接受 FT-10 S 的“会话级设置 UI”限定交付；P1=0。不关闭 FT-10/M2，不写 V10-06/V10-07、设置持久化、§7.3 或 M2 通过。H14 过时文案是合并/对用户发布前门槛，须在后续小片关闭。**

## 一、身份与交付

| 项 | 值 |
| --- | --- |
| 分支 / 起点 | `feature/ft10-s-session-settings` / `2da69b1d`（r2 验收 HEAD） |
| HEAD | `5a7cae57`（`4656101a` feat → `550271d1` test → `5a7cae57` docs） |
| 产品范围 | 3 src：`formal_main.gd` +186/−11、`ui/help_panel.gd` +11/−9、新 `ui/settings_panel.gd` 184 行 |
| 测试范围 | `tests/formal/ft10_s_runner.gd` 526 行（新）、`ft10_h_runner.gd` +27/−11 |
| 零改动 | `content`、`model`、`session`、`save`、`project.godot`、五 JSON、场景、旧证据 tracked 文件 0 修改 |
| 报告 / 交接 | `P/docs/verification/FT10-S-session-settings.md` 13,664B/SHA256 `888ca67c60b7a19770a7d84fb376d9ffcff226f35a6dca4e953714c90e2bd405`；`P/docs/handoff/handoff-ft10-s-20261022.md` 5,583B/SHA256 `180e83b54c4906293cc1e461d47989ec4ab6da4803c25097ebcbe0466b17971a` |
| PM 首验 | `R/research/2026-10-22-FT10-s-review.md` 19,366B/SHA256 `1e6a78be8081abc25475cc187ddbb6cb7529729729295c07401a7b3fef112f85`，acceptable (limited)，P1=0 |

**交付快照冲突已核对**：16:03 交接记 `7022fa62`、报告 13,612B/交接 5,539B；执行者 16:06 以同父 docs 提交改为 `5a7cae57`。`7022fa62..5a7cae57` 仅 4 个 docs 文件（+5/−3）：S 报告两处口径修正、交接一处措辞、H 报告 +2 行 S 后续说明，并在受保护 run 目录新增 0B `candidate.diff`；`git diff 7022fa62..5a7cae57 -- src tests` 为空。`candidate.diff` 已被 `SHA256SUMS.json` 收录（bytes 0 / `e3b0c442…b855`），语义为“无 overlay”，不损害证据完整性。**以磁盘 `5a7cae57` 为交付。**

## 二、独立复核（判据）

1. **范围**：`git diff --name-status 2da69b1d..HEAD -- src tests content project.godot formal_main.tscn export_presets.cfg` 仅上述 3 src + 2 tests；tracked clean（481 个未跟踪项为既有 `.gd.uid`、run 的 `inputs/`、`source/`，不属于产品改动）。
2. **不写盘 / 不读设置文件**：`settings_panel.gd`、`formal_main.gd`、`help_panel.gd` 全文无 `FileAccess`、`DirAccess`、`ConfigFile`、`ResourceSaver`、`FileDialog`、`user://`、`.cfg`、`settings-` 路径 token；无 `SettingsStore`。`settings_panel` 仅发 `scale_requested/theme_requested/defaults_requested/closed`，不改 world/命令/经营时钟；`set_ui_scale` 只改显示参数（`formal_main.gd:434-446`）；`_on_settings_*` 只改内存字段（`:1968-1999`）。当前默认用户目录无 `settings-*.cfg`。
3. **受保护 run `run-20261022T0752Z-s`**：`final-integrity.pass=true`；60 个结果精确集合（44 `PASS` + 16 `PASS (compile only)`）；44 个运行 job 独立遍历合计 **28,273 检查 / 0 失败**；本片 `s` 140/0、`sshot` 27/0；`h` 660/0、`t2` 198/0、`art` 210/0、`artshot` 364/0、`ft07ui` 19,779/0；`declared_failures`/`superseded` 均 null。
4. **门禁 / 哈希**：122 个 `*process-gate.json` 全部 `games: []`；`SHA256SUMS.json` 2,773 项逐文件重算 **0 不符、0 缺失**；manifest SHA256 `97c877d0ba09e0da4eabc21063e26b042ec1428ec9c5762f3c155dff3d9d0c78`；快照 `550271d1`、`tests_commit_is_head=true`；S 三张截图 1280×720@100、1280×720@150、1920×1080@150。
5. **旧证据**：`git diff --diff-filter=M 2da69b1d..HEAD -- docs/verification/evidence` 为空；旧 r2/T2/art/T1b run tracked 文件 0 修改。
6. **锚与交互**：`resolve_anchor` 对 `settings/ui_scale`、`settings/theme` 返回 `{ok:true,page:"settings"}`，其余 `display/motion/keys/save` 返回 `SETTINGS_NOT_WIRED`（`formal_main.gd:1792-1805`）；锚定位打开面板并聚焦；`_open_settings` 仅在有 world、无其它顶层模态、输入 IDLE 时打开（`:1954-1965`）；Esc/焦点/模态仲裁由既有 `_top_modal`/`_settings_returned` 承担。测试覆盖确认、扩建框、布局草稿、恢复卡、教程面板、信息页与 F1 帮助。
7. **边界**：报告未声称设置持久化、`SettingsStore`、V10-06/V10-07、§7.3、12 档主题、首次玩家、Windows、物理 1920、M2 或 FT-10 完成；与 U2=A 一致。

## 三、P1/P2/P3

**P1：0（本片范围）。**

**P2（跟踪 / 发布门槛）：**

1. **H14 过时文案**：`help_panel.gd:46` 仍写“已知限制：设置页尚未接入”，与 S 已接入矛盾；`ft10_h_runner.gd:297`、`ft10_t2_runner.gd:844` 有逐字断言。PM 裁定：不阻塞本片实现接受，但**合并/对用户发布前必须修正**；建议另立小片改为“本版本设置仅本次会话有效，持久化未接入”，同步 h/t2 两处精确断言并跑对应受保护 run。
2. **“无 settings 路径 open”证据强度**：只有源码 token 扫描、save-root 树 hash、默认根名字扫描；不是 syscall/open 追踪。M2 负控仅被静态 token 抓住；M1 前置默认根曾有 `settings-1.cfg` 残留，运行前后对照被污染。作为本片限定证据可接受；若验收口径要求运行时 open 证明，另立安全测试片，不在本片伪造。
3. **负控质量披露**：M1 6 个失败中 2 个来自默认根残留、4 个来自静态 token；M2 2 个失败全部为静态 token；M3/M4 为干净行为级抓取。报告与 PM 已区分，接受为限定证据。

**P3（记录）：**

1. 报告对 B04 主题同步、扩建框实际渲染、移动中拒绝的覆盖表述强于实际断言；B04 无 S runner 直接断言（代码路径存在）。
2. 记录同步：任务卡仍写 `@550271d1`；`formal_main` 行数笔误 +197 vs +186/−11；H 报告 +2 行未在 docs 清单点名。
3. 工作树 481 个未跟踪项；run 的 `source/`、`inputs/` 不在 manifest，run 目录非完全自包含；报告已说明排除范围。
4. UI 细节：面板打开不暂停；入口 `FOCUS_NONE`；1280@150 状态栏未单独锁不换行；状态文案双括号观感；真实重启与真实整点跳变未测。
5. `candidate.diff` 0B 已正确被 manifest 收录，无需修。

## 四、接受范围与声明

**接受（限定）**：FT-10 S 会话级设置 UI——地图状态栏入口/模态面板、UI 缩放 100/125/150、主题 auto/day/night（auto 按本地时钟）、恢复默认（本会话）、焦点/Esc/模态仲裁、H12/H13 已实现项锚、H14 以外正文更新；`U2=A` 的“仅本次会话、不写盘、不读设置文件”；受保护 run `run-20261022T0752Z-s` 的 28,273/0、final PASS、122 gate、2,773 SHA；`7022fa62→5a7cae57` 的 docs-only 后改与 0B `candidate.diff`。

**不接受 / 不声明**：设置持久化、`SettingsStore`、`settings-*.cfg`/pending/分代/损坏/future/跨 PID、V10-06/V10-07、§7.3、reduced_motion/窗口模式/快捷键查看、12 档主题、首次玩家、Windows、物理 1920、性能、M2、FT-10 完成。**H14 未修前，本分支不得合并或对用户发布。**

**复核链说明**：本片由非执行者 PM（OpenCode DeepSeek）首验，统筹5 独立复核终验；未另起 Codex 第三方盲审（资源约束），不冒充第三方盲审。用户对当前 SHA 的批准与协调者合并仍是必需；本分支未 push/PR/merge。

## 五、下一步

1. H14 过时文案小片（可与 T2 P3 合并）→ 同步 h/t2 断言 → 受保护 run → PM/统筹确认；这是合并/发布门槛。
2. 12 档＋首次玩家；U1/U3 仍待用户决定，物理 1920/Windows/native/DPI/性能/24h 未验。
3. save layer 补丁（S0 P2：`world_store.gd`/`blueprint_store.gd` 的 `file_exists` 判缺与 rename 对 FIFO/socket target 静默替换）。
4. FT-06 剩余：FT-04/05 lane（S1 产品另立、S2/S3 test-only、22 补跑）、全量 22/16/6/17/6、自然 F01/F02、A04–A06 保存故障专项、完整 V06。
5. M2 打包：新源 ZIP/PCK、成员/启动保护、PM/Codex/DeepSeek/统筹验收、用户试玩；FT-10 全量、FT-06 全量、美术裁定仍是前置。

FT-10/M2 未关闭；本终验不改变旧 FAIL、旧证据与其它分支 head。
