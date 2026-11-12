# FT-10 H + H-fix 统筹终验（限定收口：HelpUI/正文/锚表＋Esc 三层修复）

2026-10-22（Asia/Shanghai）。**结论：接受 H（HelpUI＋H01–H11/H14＋锚解析器）＋H-fix（Esc 三层 P1-①＋教程行 seen_help）限定收口。** P1=0；可称“帮助/确认/恢复卡栈的 Esc 只关可见最上层”；不关闭 FT-10/M2，不写 V10-08 或任何 V10 项通过，不宣称帮助/设置/TUT-03..06/08/12 档/首次玩家/物理 1920/Windows/性能完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| H 分支／HEAD | `feature/ft10-h-help` @ `4fd351f4`（`5d7ec0a3` → `b4f9bb3b` feat → `1267818f` test → `4fd351f4` docs） |
| H 产品 diff | 相对 `5d7ec0a3` 5 文件：`formal_main +321/−4`、新 `help_panel` 329 行/23,056B/SHA `0baf8eaf…6c9c`、`information_shell +9`、`layout_dialog +4`、`tutorial_panel +7/−4`；model/session/save/content/五 JSON/project.godot 0 diff；锚→HEAD 13 声明 src |
| H-fix 分支／HEAD | `feature/ft10-h-fix` @ `7f389e4e`（`4fd351f4` → `47f7cc51` feat → `2eff5284` test → `7f389e4e` docs） |
| H-fix 产品 diff | 相对 `4fd351f4` 2 文件：`formal_main +7/−4`、`tutorial_panel +5/−5`；`help_panel` 0 diff；model/session/save/content/五 JSON/project.godot 0 diff；锚 13 不变 |
| 测试 | H 新 `ft10_h_runner.gd` 833 行；H-fix 该 runner +179、`ft10_t1b_runner.gd` +25/−4；其它测试 0 diff |
| H 报告／交接 | `docs/verification/FT10-H-help.md` 22,059B/SHA `8c9e62b4…5ff0`；handoff 4,070B/SHA `0b5d189f…245b` |
| H-fix 报告／交接 | `docs/verification/FT10-H-fix.md` 12,121B/SHA `a69dce07…8f11`；handoff 3,946B/SHA `ee1ab476…bc8f` |
| H PM 首验 | `research/2026-10-22-FT10-h-review.md` 19,397B/SHA `b7958491…6b91`；P1=1、P2×4、P3×12；H 有条件接受 |
| H-fix PM 复核 | `research/2026-10-22-FT10-h-fix-review.md` 12,401B/SHA `199b4b44…a32d`；P1=0、P2×2（P2-3/P2-4 遗留）、P3×9；建议接受 H-fix 限定 |
| H run | `run-20261021T220333Z-h`：51 结果/38 job **27,360/0**；h 610/0、hshot 93/0＋12 PNG；SHA 2,498/`d86868c2…1473` |
| H-fix run | `run-20261021T224727Z-hfix`：51 结果/38 job **27,140/0**；h 650/0、t1b 224/0、hshot 93/0＋12 PNG、ft07ui 19,589/0；SHA 2,503/`6473d56a…8b67` |
| 负控 | H 8/8、H-fix 5/5 被杀（含 P1-① 复现、P2-1 直接 seen）；`/tmp` 预跑，非受保护 run |
| 保护 | 两 run final PASS、input unchanged、默认根 metadata/OS 路径一致、HOME canary 前后通过、`declared_failures:null`、`superseded:null`；process gate H 104/H-fix 104 全 `games:[]` |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **HelpUI 只读/返回**：`open_help` 从地图/四页/设备动作/布局/确认/教程复看打开；按位置选主题；打开/浏览/定位不写 world/seq/t/币/RP/选择/场地/输入/现金/观察/教程选择；`return_to_source` 回原焦点，失效回本页标题/地图，不选邻机；已售设备行回设备页标题（H-return-sold）。[已验证]
2. **锚表**：固定映射；`region.field`、`ops flow/cash/risk`、`research.node`、`devices/{select,upgrade,repair,sell}`、`layout/{save,apply,confirm}` 成功/NOT_FOUND 分支；`settings/*`、`help/progress/Axx`、未知/未启用/设备不存在/跨场/筛选隐藏/非发电 repair 等 NOT_FOUND 不选邻近、不改焦点；deferred 最多 1 条、阻挡层关闭后重校验；`page/*` 既有键未改名；补 `page/operations/flow` 与 `layout/*` 键。[已验证]
3. **正文**：H01–H11/H14 标题/正文/来源注；关键事实与 technology/economy JSON、map_input/grid_basis 交叉核对；H12/H13 正文先行、`settings/*` 全 `SETTINGS_NOT_WIRED`、未实现 SettingsStore；无付费/强迫热坏；H14 内联已保存进度摘要（**不是** `help/progress/Axx`）。[已验证]
4. **seen_help**：打开/浏览/定位不写；只有帮助面板“标记已阅读”经 `submit("tutorial",["seen_help",id])` 一次保存；隔离；H14 已读不完成 TUT-08；TUT-06/08 未实现。[已验证]
5. **H-fix P1-①**：`_top_modal` 在 help 可见时返回 help/confirm/recovery 中 index 最大者；无 help 时仍 confirm > recovery；三层“确认→F1→恢复卡”Esc 依次关卡→关 help→关 confirm，焦点/选择/世界/保存代不变；MA/MB/MD/ME 负控被杀。[已验证]
6. **H-fix P2-1**：教程复看行只剩“阅读…”，确认只在帮助正文旁；T1b 断言迁移精确、严格度不降；T1a seen_help 语义/schema 未改；MC 负控被杀。[已验证]
7. **范围/声明**：H/H-fix 均 review，未写 V10/H/FT-10/M2 通过；H12/H13 设置、`help/progress`、ops flow 页内 Tab 未做；物理 1920/Windows/native/DPI/性能/24h 未测。[已验证]

## 三、P1／P2／P3

**P1：0。** H 的 P1-① 已由 H-fix 修复并经 PM 复核；无新增 P1。

**P2（记录，不阻断本片限定）：**

1. **P2-3 ops flow/cash/risk**：`ops.field/Fxx/flow` 为只读 Label、不在 Tab 环；cash/risk 映射既有可聚焦按钮；帮助定位是键盘路径。接受 H 限定锚语义；页内 Tab/焦点环归后续片，不宣称 V10-08 完整键盘。
2. **P2-4 `help/progress/Axx`**：仍 `ANCHOR_UNKNOWN`；H14 内联计数只是替代摘要，不是合同锚；V10-08/M2 前需收口（FT-06/帮助进度页或 H2 小片）。
3. **P2-1 已关闭**（教程行直接 seen 已移除）；**P2-2 已成立**（帮助单层/恢复卡解释以 P1 修复为前提，三层通过）。

**P3（记录，不阻断）：**

1. Hfix-top-index 用 `move_child` 构造绘制序，部分状态不可由按键到达；报告已注明。
2. 帮助在 history/扩建对话框/信息页内确认之上的组合未单测；当前用户路径不会让这些层在 help 后新开 [推断]。
3. 恢复卡用 host 夹具，未经真实离线 `take_recoveries` 触发 [推断]。
4. deferred 在帮助仍开时不执行；结果文案要求关帮助。
5. `layout/confirm` 成功分支用真实 ask＋夹具文本，未走完整报价/应用流程。
6. 教程行未读文案变长；1280×720@150 几何/截图通过、无裁切。
7. 信息页打开时 `_completion_notice` 未延后；H 已记，H-fix 未改。
8. H12/H13 settings、内容最终措辞、legacy 转 v1 后新 PID 卡再现、takeover 清 deferred、目标查找防御、1920/物理/Windows/性能等仍开放。
9. ft03 UI 基线 2 失败未复跑；ft07ui 检查数浮动，0 failures 为判据。
10. 本终验为统筹复核＋PM（DeepSeek）；未另起 Codex/第三方盲审（资源约束）；若按 FT-10 任务卡完整链，M2 前仍需独立复核。

## 四、接受范围

- **接受**：HelpUI（open/return、只读、锚表成功/NOT_FOUND 不选邻机、deferred、Esc 栈、焦点返回）；H01–H11/H14 正文/来源/关键事实；H12/H13 正文先行、settings NOT_FOUND；`seen_help` 显式提交；T1b-fix P2-1 面板 skip 文案；H-fix P1-①（help/confirm/recovery 栈 Esc 只关可见最上层）与 P2-1（教程行无直接 seen，只能正文→帮助内确认）；H/H-fix 受保护 run 与负控。
- **不接受为已完成/不关闭**：P2-3 ops flow 页内 Tab；P2-4 `help/progress/Axx`；H12/H13 SettingsStore/设置持久化；内容最终审；TUT-03..06/08；T2；S；12 档；首次玩家；V10-08 或任何 V10 通过；FT-10/M2；物理 1920/Windows/native/DPI/性能/24h。

## 五、下一步

1. **美术 A1/A2**：已交付 `research/art-delivery-20261022/`（A1 35+10、A2 两版、8 预览；seal 67/0 mismatch）；派 PM/美术非作者复核→统筹复核→用户目视选风格；不直接接产品。
2. **T2**：TUT-03..06/08 谓词/facts，随 FT-06 内容可达；移除 `NOT_WIRED`；H 已先于 T2。
3. **P2-3/P2-4 后续**：ops flow 页内 Tab（若产品要求，重跑 ft08 键盘）；`help/progress/Axx`（FT-06/帮助进度页，至少 A01–A06 只读定位）。
4. **S0/S**：设置类型判定探针与 U2 后设置片；补 H12/H13 settings 锚。
5. **12 档＋首次玩家**：最后；U1/U3 用户决策。
6. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
