# FT-10 美术 v2 产品接入 统筹终验（限定）

2026-10-26（Asia/Shanghai）。**结论：接受 FT-10 美术 v2 产品接入限定收口。** F1 截图同步、F2 全新运行来源链、F3 可复现封存、F4=A 的 1280@150 文本/菜单/草稿/选中态/区域页缩略图均完成并通过 Codex 非作者复审；P1=0、P2=0。**不关闭 FT-10/M2，不表示 100% 历史裁切、F03–F06、F02 玩家启用、Windows/物理 1920/DPI/性能/24h/首次玩家/发行权利已通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft10-art-v2-integration`，自 base `30b63068` |
| 代码/测试 HEAD | `2dc634a85204d99d80ae1ec477486548a2af6bec` |
| 文档/证据 HEAD | `cb81ee87`（`765fd9d6` 改计数措辞、`cb81ee87` 指向 P2b）；当前 tracked clean |
| clean 十 job | `run-20261026T1042Z-artv2-fix`：28,434/0，final PASS，179/179 SHA，104 PNG；旧 run/mutations 保留 |
| P2 定向 run | `run-20261026T1143Z-artv2-fix-p2`：27,357/0，final PASS，171/171 SHA，116 PNG；M4 343/4 killed |
| P2b 定向 run | `run-20261026T1224Z-artv2-fix-p2b`：7,667/0，final PASS，163/163 SHA，128 PNG（124 运行＋4 source）；run/seal exit 0 |
| PM 首验 | `research/2026-10-26-FT10-art-v2-integration-pm-review.md`，needs-fix（F1–F4） |
| PM 复审 | `research/2026-10-26-FT10-art-v2-integration-pm-recheck.md` 35,300B/SHA `c9dd4167…9419`，needs-fix（P2-01/P2-02） |
| PM P2 复验 | `research/2026-10-26-FT10-art-v2-integration-pm-p2-recheck.md` 22,564B/SHA `06727ee9…1f26`，needs-fix（仅证据覆盖） |
| PM P2b 终复验 | `research/2026-10-26-FT10-art-v2-integration-pm-p2b-review.md` 19,425B/SHA `7c44fb16…5537`，**pass（仅 P2-01/P2-02 定点范围）**；主审实际看 16 张图 |
| 修复报告/交接 | `P/docs/verification/FT10-art-v2-integration-fix.md` 10,797B/SHA `b9f787de…baa7`；`handoff-...-fix-20261026.md` 4,742B/SHA `50c8f440…1a4b`；P2 报告 8,405B/SHA `75f64736…fbfb` |
| 外部动作 | 无 push/PR/merge；不关闭 FT-10/M2 |

## 二、统筹独立抽核

1. **P2b 最终件**：`final-integrity.pass=true`；4 job art 343／ft10m 3,309／artshot 528／ft10mshot 3,487，合计 **7,667/0**；start/end tracked 空；163/163 SHA 独立复算 0 缺/0 错；run/seal exit 0。[已验证]
2. **截图与选中态**：4 张 selected（1280/1920@150 day/night）记录 U3、menu_width=460、arrived/synced=true/waited=0；12 张 region（1280/1920@150 day/night top/mid/bottom）覆盖 F01–F06，含 F05 夜、F06 昼夜；同节点 ID、同 save、world/seq 不变。[已验证·PM 目视 16 图＋统筹抽核]
3. **F1/F2/F3**：clean 十 job 与 P2/P2b 均无复用（P2b 为 targeted 4 job，不冒充十 job）；F1 20/20＋84/84 截图 synced；F3 final 先写后 seal、seal 不改 final、process-exit 记录 run_exit=0/seal_returncode=0。[已验证]
4. **边界**：相对 `30b63068`，content/五 JSON/model/session/save/project.godot/field_view/art_v004/v005/B04/旧 run/旧 mutations 0 diff；P2b 仅 tests 变化；旧 clean/P2 run 与 mutations 未被覆盖。[已验证]
5. **视觉**：Codex 首验/复审/P2b 复验累计亲自打开 44＋10＋16 张图；本终验不重复声称全量目视，采用 PM 的限定视觉签认＋统筹抽样。[已验证·PM]

## 三、接受范围

- **接受**：F01 v2 夜图替换旧 A2；F02 新夜图；22 类菜单 B 32px 图标与 250*s/实测宽度；缩略图跟随主题；F1 截图同步；F2 全新有界运行来源链（clean/P2/P2b 分别固定）；F3 可复现封存；F4=A 的 1280@150 菜单/选择面板/状态栏/草稿/教程；P2-01 主菜单与草稿选中态（含 `▶ ` 前缀）；P2-02 区域页稳定态与六场昼夜缩略图；旧证据/旧 run 保全；P3 文档口径修正。
- **不接受为已完成/不覆盖**：100% 历史菜单长行裁切（保留）；F03–F06 夜整图未接、继续 v004 fallback；F02 玩家启用路径未验收；物理 1920/Windows/DPI/性能/24h/首次玩家/无障碍/正式发行权利；FT-10 全量、M2、Steam 宣传片；用户审美签字与当前 SHA 合并批准。

## 四、P1／P2／P3

**P1：0（本切片范围；不外推全产品）。**

**P2：0。** P2-01 主菜单/草稿选中前缀与 125/150 证据闭合；P2-02 稳定区域页六场昼夜缩略图闭合。

**P3（记录，不阻断本片）：**

1. 旧 Q/process-exit 的 note 与旧 driver 模板不同，生成/改写来源仍未解释；新 P2b process-exit 一致不能倒推旧文件来源。保留。
2. 18:49/18:56 两次 extension_list 中止的 jobs/logs 未另存；dirty clean 前尝试被覆盖未保留；报告已披露，不能声称全程无中断或完整保留失败尝试。
3. 100% 历史长行裁切、草稿透明背景叠字、32px 真人识别、F03–F06/F02 玩家路径、物理 1920/Windows/DPI/性能/24h/首次玩家/发行权利继续保留。
4. 1920 mid/bottom 在滚动上限处为重复视口，不是三种独立位置；region 1280 F03 缩略图未直接入镜，联合图组覆盖六场。
5. seal 返回码已传播到 process-exit；旧 run 的不可变封存保证不因本次通过而补证。

## 五、下一步

1. **UI 产品接入**：从当前 HEAD `cb81ee87`（代码/测试 `2dc634a8`）起 `feature/ui-remainder-integration`，按 `research/2026-10-26-ui-assets-integration-plan.md` 46,145B/SHA `3b5e6849…` 执行；派工 `tasks/UI-REMAINDER-INTEGRATION-dispatch.md` 由 pending-start 改为 ready。单一写者；不改经济/五 JSON/schema/save/设置持久化；12 槽、九宫格、焦点/模态、保存语义、无 settings 文件、旧证据 0 diff。
2. **FT-06/FT-04/05/首次玩家/M2**：按各自任务继续；本终验不自动关闭任何一项。
3. **用户当前 SHA 批准与合并**：仍需用户对各 PR/分支当前 SHA 批准；统筹不自行 push/merge。

本记录为美术 v2 接入限定终验；统筹未参与执行，PM 做了非作者技术/视觉复审；不冒充第三方盲审。文件自身 SHA256 由交接/任务记录定位。
