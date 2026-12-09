# FT-10 ART-P2-badge r2 统筹终验（限定：28px 超温角标）

2026-10-22（Asia/Shanghai）。**结论：接受 ART-P2-badge r2 限定收口。** 只把 overheat 主角标从 22px 增到 28px（32px 背板＝28＋2×2、2px 冷白边），其它四模式仍 22px；分组/命中/几何/世界不变；P1=0。**P2 NIGHT-LIGHT-vs-B04 产品/证据满足用户②，关闭动作待用户 1x 目视 + 统筹终验；不宣称暖冷并存消除。** 不关闭 FT-10/M2，不写美术整体/物理 1920/Windows/性能通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft10-art-p2-badge-r2` @ `2da69b1d`（`5d611f55` → `f87b6067` feat → `7fb2ff97` test → `2da69b1d` docs） |
| 产品 diff | 仅 `src/formal/ui/field_view.gd` +28/−16（overheat 28px/32 plate/2px edge，其它 22；`_shape` 16px clamp、`badge_px`、`badge_plate`、`_plate_box`、选中环半径）；tests `ft10_art_runner` +122/−31、`ft09_b04_runner` +1/−1；无 art_b04/v005 暖光/v004 冷光/其它角标/经济/五 JSON/schema/旧证据改动；锚 16 |
| 报告／交接 | `docs/verification/FT10-art-p2-badge-r2.md` 16,689B/SHA `098543e9…40af2`；handoff 6,289B/SHA `19aa01bf…c69` |
| PM 首验 | `research/2026-10-22-FT10-art-p2-badge-r2-review.md` 29,644B/SHA `e435bdca…1417`；P1=0、P2 待用户 1x、P3×若干 |
| 验收 run | `run-20261022T053031Z-artp2b28`：57 结果/42 job **28,168/0**；final PASS；SHA256SUMS 2,710/SHA `59484a9c…`；116 process gate；75 PNG |
| 收尾 | 原 Claude 执行者 13:54 遇 429；docs 由 OpenCode DeepSeek `term_31b25cc1` 只读收尾（不重跑/不改产品）；产品/测试/受保护 run 仍 Claude Opus 5.5 |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`） |

## 二、统筹独立抽核

1. **只 overheat 28**：`badge_px(mode)` overheat 28、其它 `ArtB04.BADGE_PX=22`；`badge_plate` 仅 overheat 返回 `badge.grow(2)`（32px），其它空；headless 四档缩放、窗口六张 plate、R1/R2/R5 负控一致。[已验证]
2. **32=28+2×2/固定屏幕/图标在上**：2px 背板 pad 与 2px 冷白边；固定视图像素，不随地图缩放；先画背板后画 B04 角标，图标最亮像素通过；R5 负控抓住顺序反转。[已验证]
3. **分组/几何**：`_shape` overheat 组中心按 16px clamp（其它 11px），组矩形/标签/别组不重叠；地图四角/`+1` chip；重绘前后 world/occ/hit/seq 不变；选中环半径随 28px 调整。[已验证]
4. **1x/2× 对比**：18 张 pass；36 个超温背板每座 926–960 变化像素；24 个其它模式角标 0 变化；世界 B 仅转子帧单列；84 张 1x/2× 裁切；不再用 6× 作判断图。[已验证]
5. **P2**：用户 12:43 嫌 22px 不够/放大模糊；28px 是明确尺寸/边界增强，1x 夜景可见冷白 2px 环；内部仍暖琥珀，是“边界线索”缓解，不是消除暖冷并存；关闭需用户 1x 接受。[已验证数值；审美待用户]
6. **边界**：无 v005/v004/B04/经济/五 JSON/schema/旧证据改动；锚 16；run/旧证据 0 diff。[已验证]

## 三、接受范围

- **接受**：overheat 主角标 28px＋32px 背板＋2px 冷白边；其它四模式 22px；分组 clamp/不重叠/标签/地图边缘；命中/占格/几何/世界/seq 不变；1x/2× 对比；run/负控/旧证据。
- **不接受为已完成/不覆盖**：M2、美术整体、FT-10、Windows、物理 1920、性能（帧时/纹理内存）、用户审美/1x 目视、30/32px/矢量变体、选中态/chip 像素、合并 heat-broken 组、其余 5 场、菜单 UI、12 档、首次玩家；不宣称暖冷并存消除。

## 四、P1／P2／P3

**P1：0。**

**P2：NIGHT-LIGHT-vs-B04——产品/证据满足用户②（28px 增强）；关闭动作待用户 1x 目视 + 统筹终验；不宣称暖冷并存消除。** 若用户 1x 仍嫌小，另立 30/32px 或矢量切片（会动分组几何/碰撞边距），不在本分支夹带。

**P3（记录）：**
1. 选中态环（overheat 半径 17、宽 2）与 chip 左缘（plate.end+1=17）相切/可能压 1px；无“选中 overheat 组 + chip”像素测试；建议补截图/断言。
2. 右缘/+1 chip 未断言进地图；地图上缘背板可能被表头盖住（既有）。
3. 合并组主模式 heat-broken 时仍 22px、无背板；单模式测过，合并组合未测。
4. run gate 正则仍含 `EF-P5-TEST`，22px run1 曾误判 Orca 消息；r2 116 gate 全空；建议工具切片只匹配真实游戏/编辑器并排除 Orca 终端。
5. `tasks/ART-P2-badge-r2-dispatch.md` 工作目录仍写 formal-f1，实际 worktree 是 `energy-factory-art-p2-r2`；docs-only 修正。
6. 1x/2× 是机器裁切/像素计数，不等于用户“够不够大/清不清楚”的判断；P2 关闭由用户 1x 决定。
7. 22px 版报告/dev README 的 run1 判据/“同 runner”/转子 900/0 归属等 P3 仍沿；docs-only 清理。
8. 未做 Windows/物理 1920/帧时/纹理内存/所有 40 组合选中态；不写通过。
9. 本终验为统筹＋PM（DeepSeek）；未另起 Codex/第三方盲审；发布前仍需独立复核/权利审查。

## 五、下一步

1. **用户 1x 目视**：看 `run-20261022T053031Z-artp2b28/artshot-01/screens/` 的 1x/2× 裁切与整图；接受则关闭 P2（记录“用户接受②的缓解”），嫌小则另立 30/32px/矢量。
2. **S 设置会话片**（U2=A）：r2 已释放产品源，按 `tasks/FT10-S-session-settings-dispatch.md` 从 r2 验收 HEAD 新建；仅会话 UI、不写盘/不读设置文件；H12/H13 已实现项锚。
3. **12 档＋首次玩家**；save layer 补丁；T2 P3 test-only；FT-06 `progress.gd` 复核/独立复核。
4. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为 r2 角标终验；文件自身 SHA256 由交接记录定位。
