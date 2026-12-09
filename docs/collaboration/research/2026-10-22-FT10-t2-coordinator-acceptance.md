# FT-10 T2 + T2-fix 统筹终验（限定收口：TUT-03/04/05/06/08）

2026-10-22（Asia/Shanghai）。**结论：接受 T2＋T2-fix 限定收口。** TUT-03/04/05/06/08 的 facts/谓词、TUT-08 导览/定位、NOT_WIRED 移除、H14 文案收口均成立；P1=0，P2-1 关闭。**不关闭 FT-10/M2，不写 V10-01/02/08 或任何 V10 项通过，不宣称 Help/Settings/12 档/首次玩家/物理 1920/Windows/性能完成。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| T2 分支／HEAD | `feature/ft10-t2-tutorials` @ `8f6d314c`（`59946374` → `879fbd09` feat → `f7cb6859` test → `fba222ed` test → `8f6d314c` docs） |
| T2 产品 diff | 4 src +227/−12：`formal_main +43/−2`、`model/progress +149`、`ui/tutorial_panel +34/−9`、`ui/help_panel +1/−1`；无新增 src；content/五 JSON/project.godot/session/save 0 diff；锚 e6→HEAD 16 声明 src |
| T2 测试 | 新 `ft10_t2_runner.gd`；旧 t1a/t1b/h、ft04_session、ft05_s1_session 预期/参考变更（test-only） |
| T2 报告／交接 | `docs/verification/FT10-T2-tutorials.md` 17,954B/SHA `d15797ab…cc3cb`；handoff 3,906B/SHA `ca229c7e…6dd1` |
| T2 run | `run-20261022T024609Z-t2r2`：57 结果/42 job **27,742/0**；t2 197/0、t2shot 19/0＋4 PNG；SHA 2,695/`3b50987c…be0d360c`；116 process gate；run1 023425Z-t2 superseded |
| T2-fix 分支／HEAD | `feature/ft10-t2-fix` @ `3c67d44a`（`8f6d314c` → `2d358f78` 文案 → `09fa2822` test → `3c67d44a` docs） |
| T2-fix 产品 diff | 仅 `ui/help_panel.gd` H14 一句 +1/−1；tests h +4/t2 +3（只增）；其它 0 diff |
| T2-fix 报告／交接 | `docs/verification/FT10-T2-fix.md` 6,398B/SHA `daba8cd7…`；handoff 3,386B/SHA `64a69362…` |
| T2-fix run | `run-20261022T031756Z-t2fix`：57 结果/42 job **27,956/0**；h 652/0、t2 198/0、t2shot 19/0；SHA 2,695/`244e8f00…bda3d504`；116 gate；旧 t2r2 0 diff |
| PM T2 首验 | `research/2026-10-22-FT10-t2-review.md` 25,478B/SHA `be231ca0…a9b4`；P1=0、P2-1/P2-2/P2-3、P3 若干；建议接受 T2 限定 |
| PM T2-fix 确认 | `research/2026-10-22-FT10-t2-fix-pm-confirm.md` 6,245B/SHA `a1d1d3e7…5475`；P2-1 关闭、无新 P1/P2 |
| 负控 | T2 r2 11/12（M12 等价）；T2-fix 旧句负控 h 652/2、t2 198/1；两组均 0 脚本错误 |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **TUT-03**：`rp_seen` 只在真实 tick 报告 `rp_uRP>0` 且步后余额 ≥1 RP；`upgrade_seen` 只在成功 `upgrade` 候选、`T1-01` 在 before.researched、同 id 等级升到 ≥1；打开研究/设备页、旧 L1、无产出均不记。[已验证]
2. **TUT-04**：`land_marks` 只在成功 `buy_expansion` 候选记录新增 `[fid,eid]`（目录序、唯一、≤17）；`expanded_used` 只在 build/move/layout_apply 候选中“新出现或锚/朝向改变”的设备落入已标记包；购地本身/报价/纯打开/初始地/旧包不记；M12 等价接受。[已验证]
3. **TUT-05**：`auto_enabled` 只在成功 `auto_maint` 且 T2-01 已研究、某场 false→true；`stock_changed` 只在真实 tick 储能充放不等；同轮由 facts 清空保证；开关本身/无 T2-01/种子档/仅库存不记。[已验证]
4. **TUT-06**：`phase_mask` 只取真实报告 phase 0..5（缺失/越界不计）；`charge_seen`/`discharge_seen` 只取真实 field 报告；完成需 ≥2 phase＋充＋放＋H07/H08/H12 `seen_help`；打开帮助不算确认。[已验证]
5. **TUT-08**：`seen_help` 含 H14（帮助正文旁显式“标记已阅读”）；面板“导览已阅”，复看注明不代表全部解锁/已掌握、不发资源；22/16/6 真实计数、六场下一资格、六个定位；`_tutorial_locate` 关闭面板并按 help 锚表定位，不购买/不发放。[已验证]
6. **真实候选**：facts 只在 `Session._progress`/`Layout.apply` 的真实候选内写；UI/报价/页面/帮助/教程面板不调用 `advance_candidate`；M1/M2/M7 负控被杀。完成只经 `_complete`/K4f 保存后 delta；未存不弹、retry 一次、跨 PID 不重放。[已验证]
7. **T2-fix**：H14 文案逐字采用 PM 建议句；h/t2 新增独立字面量精确断言，原断言未动；旧句负控可抓；全量 run 27,956/0。[已验证]
8. **旧 runner 迁移**：t1a/h H14→H13 保持纯元数据原意；t1b 未接入提示改为断言不存在；ft04_session/ft05_s1_session 参考补一次真实进度调用；均 test-only、严格度不降、未掩盖回归。[已验证]
9. **产品边界**：content/五 JSON/schema/经济/session/save/project 0 diff；progress.gd 属 model 唯一改动；v004/美术/Help 其它正文 0 diff；旧证据 0 M/D；tracked clean。[已验证]

## 三、接受范围

- **接受**：TUT-03（真实产 RP/余额、T1-01＋真实升级）、TUT-04（真实购地＋真实 build/move/layout 新出现/移动）、TUT-05（T2-01＋真实开关＋同轮库存变化）、TUT-06（两 phase＋充放＋H07/H08/H12）、TUT-08（H14 确认）的 facts/谓词；TUT-08 导览面板/22/16/6/六场下一资格/六定位；T2 移除 NOT_WIRED；T2-fix H14 文案；run t2r2/t2fix、负控、旧证据 0 diff。
- **不接受为已完成/不关闭**：T1b P2-⑤ 键盘入口、T1b P3 入口卡 F01/legacy、H P2-3 ops flow 页内 Tab、H P2-4 `help/progress/Axx`、H12/H13 SettingsStore/设置、`help/progress`、12 档、首次玩家、物理 1920/Windows/native/DPI、性能/24h、M2/FT-10 整体、V10 任何通过。

## 四、P1／P2／P3

**P1：0。**

**P2：**
1. **P2-1 H14 文案：已关闭**（T2-fix 逐字采用；h/t2 精确断言；旧句负控可抓）。
2. **P2-2 早于 T2 已确认 H14 的存档下次真实候选完成 TUT-08：接受**；保存后 K4f 一次 toast，未存不弹；建议发布说明写“旧档已确认 H14 的，升级后首次真实经营步会把 TUT-08 标为导览已阅”，并补“仅 H14 seen→tick”测试（P3）。
3. **P2-3 五个旧 runner 预期/参考变更：接受**，test-only、严格度不降、无掩盖回归。

**P3（记录，不阻断）：**

1. `auto_enabled` 只认本轮开关事件（保守读法；旧开发档需关再开）。
2. `phase_mask` 每真实 tick 写入 tutorial 容器（尺寸不变、只位或；不进 forecast_key/经营缓存）；可选只在新位出现时写。
3. 恢复批里的 TUT-03..06 facts 未单测（入口同 TUT-01，推断成立）；M2 前补 fixture。
4. `layout_apply` 保存失败后 retry 未单测（命令路径已测）；建议补。
5. TUT-08 六个定位按钮在复看滚动区末尾，首屏未显示；建议补 on-screen/滚动断言或放到场地行旁。
6. 导览“下一扩建”未列前置包（如 E2 需先购 E1）；内容完整性小修。
7. H runner `H-seen` 标签过时（实际 H03/H13）；t2 runner 有一条恒真 `ok(true)`；run1 `superseded:null` 未机器标记；info page 打开时 `_completion_notice` 未延后；T2 前同轮旧状态迁移不补 facts；`_tut_t2` 可在 new_round/blueprint_save 候选完成 TUT-08（未专测）。
8. PM P2-1 建议句仍需内容审签字；`seen_help` 正文已由 H 片提供，TUT-06/08 真实阅读依赖 H，已满足。
9. **FT-06 复核 `progress.gd`**：按 Q3/派工要求，T2 新增 facts/完成/新轮清空/校验需 FT-06 独立复核意见；本 run 已 0 failures，但不替代。
10. 本终验为统筹＋PM（DeepSeek）；未另起 Codex/第三方盲审（资源约束）；M2 前仍需独立复核。

## 五、下一步

1. **角标加强（用户选②）**：T2 已释放产品源，派 `ART-P2-badge` 小片：加强超温角标描边/底色/背板，不改 v005 暖光/v004 冷光；1280/1920 夜景前后对比→PM→统筹，关闭 P2。
2. **S0/S 设置**：Godot 非普通节点类型判定探针（docs/探针）→U2 用户决策→设置片；补 H12/H13 settings 锚。
3. **12 档＋首次玩家**：最后；U1/U3 用户决策。
4. **T2 P3 test-only 小片**：恢复批 TUT-05/06、layout_apply 保存故障 retry、导览定位 on-screen、H 标签、t2 恒真断言；M2 前收口。
5. **FT-06 `progress.gd` 复核**与 Codex/独立复核按链安排；不 push/PR/merge，用户当前 SHA 批准与合并仍必需。
6. 不关闭 FT-10/M2。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
