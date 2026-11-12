# FT-10 12 档 UI 矩阵：统筹终验（限定）

2026-10-22（Asia/Shanghai）。统筹5 `term_c9964c12-8451-4b7b-beab-c11cdd9280e5`。本终验未参与执行；独立读取 test runner、受保护 run、manifest 与 PM 报告，并复算关键计数。结论：**接受 FT-10 12 档 UI 矩阵（test-only 限定），P1=0、P2=0；不关闭 FT-10/M2，不写 V10-01..10、首次玩家、设置持久化、save layer、Windows、物理 1920/系统 DPI、性能/M2 通过。**

## 一、身份与交付

| 项 | 值 |
| --- | --- |
| 分支 / 起点 | `feature/ft10-12slot` / `04db4176`（T2 P3＋H14 终验 HEAD） |
| 提交链 | `4f83a3c0` test（新增 `tests/formal/ft10_12slot_runner.gd` 576 行）→ `aa1b0570` docs（报告/交接/受保护 run） |
| 产品范围 | **0 diff**：src/content/五 JSON/model/session/save/project.godot/场景全无改动；仅新增 test＋docs |
| 受保护 run | `run-20261022T0942Z-12slot`；快照 `4f83a3c0`；base `04db4176`；产品基线 `c231d27f` |
| 报告 / 交接 | `P/docs/verification/FT10-12slot.md` 11,225B/SHA256 `b78bd3a4cb4b299b22a5ea328dd97e8241fc96654508ca091611909b76f55908`；`P/docs/handoff/handoff-ft10-12slot-20261022.md` 3,519B/SHA256 `49f253f7b03202207f0800cd427b7a722b2369e464ed283a742e2619478b5afe` |
| PM 首验 | `R/research/2026-10-22-FT10-12slot-review.md` 12,967B/SHA256 `0d1af1f205cc78483552b820e7fe0f1a4acc9658a5347c2a1d041c65b4b6b086`，acceptable (limited)，P1=0/P2=0 |

## 二、独立复核（判据）

1. **范围**：`git log 04db4176..HEAD` 仅 `4f83a3c0`/`aa1b0570`；`git diff --name-status` 为新增 2,951、0 修改/删除/重命名；产品路径 `git diff --name-only 04db4176..HEAD -- src content project.godot export_presets.cfg formal_main.tscn` 为空；tracked clean。
2. **12 档矩阵**：runner 常量 1280×720/1920×1080 × UI 100/125/150 × day/nigh；`matrix.json` 12 条与报告表一致；每档 settings/entry/tutorial/locate/help 5 张，`shots.json` 60 条，尺寸分布 30×1280×720＋30×1920×1080；60/60 SHA 与 manifest 一致。
3. **真实设置路径**：`apply_settings` 通过 `scale_buttons[pct].pressed.emit()`、`theme_buttons[theme].pressed.emit()` 走 `scale_requested/theme_requested`→`_on_settings_scale/_on_settings_theme`→`set_ui_scale/_apply_theme`；runner 无 `set_ui_scale`/`ui_scale=`/`art_theme=`/`default_font_size=` 直接赋值（grep 0 命中）。
4. **交互与几何**：每档 settings box 760×388/950×444/1140×510，clip 0；教程滚动 bottom/max 与报告一致；六定位 on-screen；帮助 H01–H14 逐篇（H01–H13 全等，H14 前缀＋本地进度标记）；模态仲裁（信息/布局/确认/恢复/帮助叠教程/设置）与 Esc 只关最上层；顶栏/状态栏 clipped/overflow/overlap 全 0；1280@150 四入口不压字。
5. **只读/NOFILE**：每档前后 world payload、seq、cash 事件数、observations publication_id、tutorial view 相等；保存树名字＋SHA256 不变；保存根/默认根无 settings/.cfg 名；settings 源 8 token＋formal_main 1 token 扫描 0 命中；world/seq 不变。
6. **受保护 run**：`final-integrity.pass=true`；63 结果精确集合（17 PASS compile＋46 PASS）；46 job 独立遍历 **34,462/0**；`ft10m` 3,001/0、`ft10mshot` 3,063/0；S 140/0、h 660/0、t2 218/0、art 210/0、ft07ui 19,844/0、m1 766/0；`declared_failures`/`superseded` null；`input_unchanged`、defaults/watched OS、HOME canary 通过。
7. **门禁/证据**：`*-process-gate.json` 实测 128 个（(63 结果＋prepare)×2），全部 clear/games 空；报告/PM 已纠正“122”为上一 run 口径，135 为 PNG 总数（60 新＋75 既有），不是 gate 数。`SHA256SUMS.json` **2,947 条目 / 140,749,802 文件字节 / 自身 SHA256 `4890300dbc543925c4ae19833f03f7a13046b4fe806a955b633bec0c9b63df8a`**，逐文件复算 **0 missing/0 mismatch/0 extra**；旧证据 `--diff-filter=MDR` 0 改；60 张新 PNG 尺寸/SHA 全对。
8. **边界**：报告/PM 均未声称 V10 通过、首次玩家、设置持久化/SettingsStore、save layer、Windows、物理 1920/系统 DPI、性能/24h、M2、FT-10 完成；12 档矩阵未被写成 V10 验收。

## 三、P1/P2/P3

**P1：0。P2：0。**

**P3（记录，不阻断）：**

1. `ft10m`/`ft10mshot` 的自写 summary `runner` 字段因继承 `ft10_s_runner.gd::_finish` 显示父 runner 路径；身份仍由顶层 result、argv runner SHA `2893b13f…`、快照锚定。
2. 报告“1280 与 1920 页面高度不同故底部值不同”并非全档成立：100% 两档均 375/829；125/150 才有差异。
3. 工作树 545 个 untracked（473 `.uid`＋72 source/inputs/home-canary/pycache/symlink 夹具）；tracked clean；run 的 source/inputs 未提交，prepare 复现依赖当前工作树，沿用既有约定。
4. H14 正文检查是前缀＋“本地进度（已保存）”标记，不是 H01–H13 的全等；H14 已由前一片限定终验覆盖。
5. 帮助 Esc 后焦点“还给来源”的逐档断言只到可见性；同 run 的 h 660/0、s 140/0 覆盖焦点回源，本片证据为间接。
6. `no_file_state` 对 cash 只比事件数、observations 只比 publication_id；不是事件全量深比较。
7. `check_no_settings_io` 是源码 token 扫描＋保存树/文件名断言，不是 syscall 级 open trace。
8. 开发期“3,001/108”夹具误判未保留失败 run/日志；未作为正式证据。
9. 60 张中 6 对 1280@125/150 的 tutorial/locate/help 图像素相同（模态遮住地图）；day/night 证据主要来自 settings/entry 与 `fm.view.art_theme` 断言。

## 四、接受范围与声明

**接受（限定）**：test-only 的 12 档矩阵 runner、60 张矩阵截图、12 档设置/教程/复看/定位/帮助/模态/焦点/状态栏几何与 NOFILE 断言；受保护 run 的 63 结果、46 job 34,462/0、final PASS、128 gate、2,947 项 manifest 0 偏差、旧证据 0 diff、产品 0 diff。

**不接受 / 不声明**：V10-01..10 通过、首次玩家、设置持久化/SettingsStore、save layer、Windows、物理 1920/系统 DPI、性能/24h、T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast、M2/FT-10 完成。12 档矩阵不等于 V10 验收；分支未 push/PR/merge，用户对当前 SHA 的批准与协调者合并仍必需。

**复核链说明**：非执行者 PM（OpenCode DeepSeek）首验；统筹5 独立复核终验；未另起 Codex 第三方盲审（资源约束），不冒充第三方盲审。

## 五、下一步

1. 首次玩家：U1/U3 仍待用户；物理 1920/Windows/native/DPI/性能/24h 未验。
2. save layer 补丁（S0 P2：`world_store.gd`/`blueprint_store.gd` 的 `file_exists` 判缺与 rename 对 FIFO/socket target 静默替换）。
3. FT-06 剩余：FT-04/05 lane（S1 产品另立、S2/S3 test-only、22 补跑）、全量 22/16/6/17/6、自然 F01/F02、A04–A06 保存故障专项、完整 V06。
4. M2 打包：新源 ZIP/PCK、成员/启动保护、PM/Codex/DeepSeek/统筹验收、用户试玩；FT-10 全量、FT-06 全量、美术裁定仍是前置。
5. 美术 v2：Astra 正按用户 18:00 反馈重做 F01–F06 随机暗窗＋菜单 A/B＋暖光锁定；完成后 PM 复核→用户目视→另立接入切片。

FT-10/M2 未关闭；本终验不改变旧 FAIL、旧证据与其它分支 head。
