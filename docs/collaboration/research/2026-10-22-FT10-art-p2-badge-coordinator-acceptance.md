# FT-10 ART-P2-badge 统筹终验（限定：超温角标加强）

2026-10-22（Asia/Shanghai）。**结论：接受 ART-P2-badge 限定收口。** 只给 `overheat` 主角标加 26px 固定背板（22+2）＋1px 冷白边；其它角标、v005 暖光、v004 冷光、B04 冻结资源、经济/内容均未改；P1=0。**P2 NIGHT-LIGHT-vs-B04 在产品/证据层面满足用户②，关闭动作待用户 1x 目视确认；不宣称暖冷并存已消除。** 不关闭 FT-10/M2，不写美术整体/物理 1920/Windows/性能通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft10-art-p2-badge` @ `5d611f55`（`3c67d44a` → `62484322` feat → `046d51d0` test → `5d611f55` docs） |
| 产品 diff | 仅 `src/formal/ui/field_view.gd` +32/−0（overheat 26px 深色背板 2px＋1px 冷白边，画在角标之下）；tests `ft10_art_runner.gd` +197/−2；无 art_b04/v005 暖光/v004 冷光/其它角标/经济/五 JSON/schema/旧证据改动；锚 16 |
| 报告／交接 | `docs/verification/FT10-art-p2-badge.md` 11,845B/SHA `82006489…dc0e`；handoff 4,332B/SHA `e52df252…48a8` |
| PM 首验 | `research/2026-10-22-FT10-art-p2-badge-review.md` 26,755B/SHA `72fd28e9…7211`；P1=0、P2 建议关闭（待用户 1x）、P3×9 |
| 验收 run | `run-20261022T040246Z-artp2r2`：57 结果/42 job **27,901/0**；art **185/0**、artshot **358/0**；SHA 2,709/`9acc1df8…`；116 process gate `games:[]`；旧证据 0 diff |
| 中止 run | `run-20261022T035609Z-artp2`：h 652/0 后 process gate 命中 Orca `terminal send` 消息文本 `EF-P5-TEST`，误判中止；保留，非判据 |
| 负控 | M1–M5 全被杀（背板加所有角标/遮图标/22px/随缩放/heat-broken）；无背板对照 6 条背板断言失败 |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`） |

## 二、统筹独立抽核

1. **仅 overheat**：`badge_plate()` 只在 `g["mode"]=="overheat"` 返回 `badge.grow(2)`；其它四种模式空；headless 五模式、窗口带型、M1/M5 负控一致。[已验证]
2. **26px 固定/不遮图标**：22px 角标外扩 2px＝26px，固定屏幕尺寸，四档缩放/三尺寸×昼夜断言；背板先画、角标后画，图标最亮像素夜 ≥0.35/昼 ≥0.7；M2 只有像素层能抓。[已验证]
3. **不压别组/几何不变**：2px pad 等于分组碰撞边距；背板在本组矩形内、不与别组角标相交；重绘前后 world/`occ`/命中不变。[已验证]
4. **前后对比**：art2→run2 12 张像素差只在 overheat 背板与 G1 转子；无背板对照 18 张其它四模式 0 变化；边界对比度 edge/fill 4.4–12.9、edge/outside 1.55–4.17（夜）。[已验证]
5. **P2 判断**：用户已选②；实现只加边界线索，区域均值对比几乎不变；解决“同色相下边界不清”，不是消除暖冷并存；关闭需用户 1x 目视接受。[已验证数值；审美待用户]
6. **产品边界**：只有 field_view +32 与测试；B04 冻结资源、v005/v004 灯光、其它角标、经济/内容 0 diff；旧证据 0 diff。[已验证]

## 三、接受范围

- **接受**：只给 overheat 主角标加 26px 背板＋1px 冷白边；背板在角标下、图标可见、其它四模式 0 变化；2px pad 不越碰撞边距、不压别组；命中/占格/几何/世界/seq 不变；run2/负控/前后对比/旧证据。
- **不接受为已完成/不覆盖**：M2、美术整体、FT-10 完成、Windows、物理 1920、性能（帧时/纹理内存）、用户审美/1x 目视、pad 3/更粗亮边变体、合并 chip/选中态像素、其余 5 场、菜单 UI、12 档、首次玩家；不宣称暖冷并存消除。

## 四、P1／P2／P3

**P1：0。**

**P2：NIGHT-LIGHT-vs-B04——产品/证据满足用户②；关闭动作待用户 1x 目视确认。** 用户已选“加强超温角标”；本片实现一致，未夹带暖光/冷光/其它角标改动。若用户 1x 接受，P2 关闭记录为“用户接受②的缓解”；若仍嫌弱，保持 P2 打开，另立 pad 3（28px，需同步调分组边距/几何）或 1.5–2px 亮边切片；不在本分支直接改。

**P3（记录，不阻断）：**

1. 加强幅度克制：26px 中只有 1px 深色填充＋1px 冷白边；区域均值对比几乎不变；这是 22+2/碰撞边距约束下的实现，若用户嫌弱另立。
2. 合并组主模式 heat-broken 时无背板，即使组内有 overheat；符合“一组一个主角标”现规则，合并组合未像素测试。
3. 合并组带 chip 时背板右缘与 chip 有 1px 叠接；选中态 `draw_arc` 可能贴背板外缘；无该组合像素测试。
4. G1 转子帧随启动时序变，跨 run 像素 diff 必须剔除 `rotor_px`；本片已单列。
5. run1 process gate 被 Orca 消息文本 `EF-P5-TEST` 误判；run2 判据完整；建议工具切片只匹配真实游戏进程/排除 Orca 终端命令。
6. `artp2-dev…/README.md` 仍把已中止 run1 写成判据；报告“同 runner”措辞不精确；报告/dev README 把转子差 900/0 归属写反；`art-*` 的 other-mode 像素记录缺省（结论由 headless+plate-*+负控支持）。docs-only 修正，不影响本片结论。
7. 未做 Windows/物理 1920/帧时/纹理内存/选中态/合并 chip 像素/用户审美；不写通过。
8. 本终验为统筹＋PM（DeepSeek）；未另起 Codex/第三方盲审（资源约束）；发布前仍需独立复核。

## 五、下一步

1. **用户 1x 目视**：看 `run-20261022T040246Z-artp2r2/artshot-01/screens/art-1920x1080-150-wA-night.png`、`plate-1280x720-100-night.png`、`artp2r2-analysis/diff-*/cmp-*.png`；接受则关闭 P2，嫌弱则另立 pad 3/更粗亮边。
2. **docs-only P3 清理**（可选）：修正 artp2-dev README 判据行、报告“同 runner”措辞、转子 900/0 归属、other-mode 证据范围；不改产品、不重跑。
3. **S0/S 设置**：Godot 非普通节点类型判定探针→U2；补 H12/H13 settings 锚。
4. **12 档＋首次玩家**；T2 P3 test-only 小片；FT-06 `progress.gd` 复核与独立复核。
5. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为角标加强统筹终验；文件自身 SHA256 由交接记录与交付通知定位。
