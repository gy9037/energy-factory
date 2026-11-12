# FT-10 美术接入 PM 首验（A1 v005 35 组合＋A2 F01 夜地貌＋10 菜单登记）

日期：2026-10-22（CST 10:10 前后完成）。角色：PM 首验（非执行者）。本 session 模型：DeepSeek V4.1 Flash 1017；session ID 本会话不可见，记为未知。对象：`P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`，分支 `feature/ft10-art-integration` @ `59946374`，起点 `7f389e4e`。执行者报告 `P/docs/verification/FT10-art-integration.md`（19,098B／SHA `d1d9073c…9b14`）与交接 `P/docs/handoff/handoff-ft10-art-integration-20261022.md`（5,403B／SHA `68c969a1…d185`）。

标记：**[已验证]**＝本轮独立读取/复算/只读命令实测；**[推断]**＝读源推理；**[待验证]**＝须后续实测。PM 未运行引擎、未改产品/测试/证据/任务文件；只执行了 5 个导入器的 `--check`（只读，运行后 tracked clean，8 分钟内无文件 mtime 变化），并新增本报告。

## 结论

**PM 首验：P1=0，建议交统筹终验；在“接入限定”范围内可接受。** 不关闭 FT-10/M2，不自我验收，不合并、不 push，不写 M2／美术整体／物理 1920／Windows／性能通过。

- **P2（1 项，维持）**：NIGHT-LIGHT-vs-B04。记录充分，**不阻断本次接入**；但它是 M2／美术整体前必须由用户目视决定的一项（保留暖冷并存、改角标、或压低暖光，三选一另立切片）。
- **P3（记录，不阻断）**：`art_b04.gd` 注释过期；A1 组合 v004 轮廓“下沿 18px”经复核不是产品缺口（建议降为文档表述）；1280×720@150 布局放不下；菜单 32px；A2 对比度约减半；G3 r180 stub；缩略图不随主题；轮廓判定/表归属的维护性；轮廓像素级与调用点测试缺口；P2 亮度比上界的小口径偏差。
- **B04 轮廓连带修正**：**必要且可接受，未发现产品/几何风险**。理由见 §2.4；`art_b04.gd` 逐字节未变，`b04_import.py` 的 A1 门禁与“批C 行”判定成立。

| # | 重点裁决 | 结论 |
| --- | --- | --- |
| 1 | MAP 40／几何／字节／源 SHA／无 ns0 | 通过；独立复算与 `--check` 均 0 问题 |
| 2 | A2 F01 夜图／切换／其他场／无滤镜／昼图未改 | 通过 |
| 3 | 10 菜单登记／`build_menu` 0 diff／未接 UI | 通过（仅登记） |
| 4 | B04 轮廓连带修正（§2.4） | **必要且可接受**；无产品/几何风险；残余为 P3 维护性/测试缺口 |
| 5 | 旧导入器适配与 `--check` | 通过；5 条只读命令全 0 问题 |
| 6 | P2 NIGHT-LIGHT-vs-B04 | **记录充分，不阻断接入**；作为 M2／美术整体开放 P2 |
| 7 | P3 各件 | 记录，不阻断；详见 §2.7 |

## 1. 身份、边界与独立核对

| 项 | 核对 | 结果 |
| --- | --- | --- |
| HEAD／分支 | `git rev-parse HEAD`、`git branch --show-current` | `59946374ac495240ecfdad5767784c63c78b464a`；`feature/ft10-art-integration`；无 upstream（未 push）[已验证] |
| 提交序列 | `git log 7f389e4e..HEAD` | `9511cbff` feat → `af4f36a5` test → `ede1bdb1` test → `59946374` docs；与报告一致 [已验证] |
| 产品 diff | `git diff --numstat 7f389e4e..HEAD -- src` | `ui/art_v005.gd` +39/−4、`ui/field_art.gd` +4、`ui/field_view.gd` +23/−5；仅 3 个 src [已验证] |
| 新资源 | `git diff --name-status 7f389e4e..HEAD -- assets` | 92 个新增：45 SVG＋45 `.import`（35 建筑＋10 菜单）＋F01 夜图 PNG＋`.import`；0 修改/删除 [已验证] |
| 0 diff 集 | 逐路径 `git diff --name-only` | `content/`、`project.godot`、`src/formal/model`、`session`、`save`、`assets/formal/art-v004`、`art_v004.gd`、`build_menu.gd`、`art_b04.gd`、`art-b04`、F01 昼图、F02-v009、批C 5 张 `-v005-proposal.svg` 均为 0 [已验证] |
| 旧证据 | `git diff --diff-filter=MDR 7f389e4e..HEAD -- docs/verification/evidence` | 空；新增只在 4 个目录：`run-…011721Z-art`、`run-…013048Z-art2`、`art-mutations-…0129Z`、`art-mutations-…0141Z-r2` [已验证] |
| 锚 | `git diff --name-only e6bfa1bb..HEAD -- src/formal` | 16 个声明 src：`formal_main`、`model/layout`、`model/progress`、`model/single_sale`、`model/world`、`save/blueprint_store`、`save/codec`、`session/session`、`ui/art_v005`、`ui/field_art`、`ui/field_view`、`ui/help_panel`、`ui/information_shell`、`ui/layout_dialog`、`ui/reasons`、`ui/tutorial_panel`；本片只改其中 3 个 [已验证] |
| 工作树 | `git status --porcelain --untracked-files=no` | 空（tracked clean）；工作树另有未跟踪 `.gd.uid`，未入提交、非本片产品 diff [已验证] |
| 报告/记录哈希 | 复算 | 报告 19,098B/`d1d9073c`、交接 5,403B/`68c969a1`、`a1-import-record.json` 60,685B/`6457993b`、`art_v005.gd` 4,791B/`e6739de5`、`field_art.gd` 708B/`7d787bdc`、`field_view.gd` 34,973B/`5191a725`，均与报告一致 [已验证] |

### 1.1 受保护 run 2（判据）

`docs/verification/evidence/ft10/run-20261022T013048Z-art2`，快照 `ede1bdb1`（`source-identity.json` 的 `tests_commit_is_head=true`；`59946374` 相对 `ede1bdb1` 只加 docs/evidence，src/assets/content/tests 0 diff [已验证]）。

| 项 | 复核值 |
| --- | --- |
| final | `pass=true`；54 结果（14 `PASS (compile only)`＋40 `PASS`）；`changed_files=[]`；`declared_failures=null`；`superseded=null`；`home_canary_pass=true` [已验证] |
| 40 job | 合计 **27,457 checks／0 failures**（逐 `*-result.json` 求和）[已验证] |
| 新 job | `art` **129/0**；`artshot` **238/0** [已验证] |
| 截图 | 12 PNG（1280×720@100/150、1920×1080@150 × 昼/夜 × 世界 A/B）＋`shots.json`；尺寸逐张核对 [已验证] |
| 对比度/地表 | `shots.json` 18 条对比记录；三配置地表昼均色 `#bac79f`（亮度 0.538）、夜 `#506886`（0.133）[已验证] |
| 保护 | 相对 `c231d27f` 的 `P2_DELTA` 106 文件（14 个 P2 src，含前序 FT-10 文件；92 个本片 assets）；`product_diff_allowed` 精确集合；纹理缓存绑定 697 个；110 个 process gate 全部 `games:[]` [已验证] |
| SHA256SUMS | 2,578 文件；`SHA256SUMS.json` 422,106B／`eddf4a7e…455b6` [已验证] |
| 负载 | loadavg 23.82→28.73，只作功能结论；PM 不据此写性能结论 [已验证/限制] |

### 1.2 run 1 与负控

- run 1 `run-20261022T011721Z-art`：快照 `af4f36a5`，final PASS，54/54，27,463/0，SHA `a168193f…4455a`。`af4f36a5..ede1bdb1` 只改测试 3+/2−；run 1/run 2 的 `product_diff` 完全相同。**run 1 已由 run 2 取代**，报告与目录均明确；run 1 的 `final-integrity.json` 中 `superseded` 为 null（未机器标记），属证据元数据小缺口，不影响判据 [已验证]。
- 负控 r2 `art-mutations-20261022T0141Z-r2`：HEAD `ede1bdb1`，prerun art 129/0、shots 238/0；**7/7 被杀，7/7 `restored_to_head=true`，0 个脚本错误**。MA 2 失败、MB 1、MC headless 2＋shots 12、MD 3、ME 4（4 个 view 用例）、MF 2、MG 2 [已验证]。
- r1 `art-mutations-20261022T0129Z`：MA 靠 `script_error` 被杀（checks 94），已由 r2 取代；报告解释成立 [已验证]。

## 2. 重点裁决

### 2.1 MAP 40／几何／字节／源 SHA／无 ns0

**通过。** `art_v005.gd` 为 40 行（5 批C r0/昼＋35 A1），键集合正好是 C1/S1/C3/G2/G3 × 4 向 × 昼夜；每行几何 = 同向 `art_v004.gd` GEOM 的宽相同、高 +18、放置锚点与状态锚点相同。35 张 A1 产品副本与 `research/art-delivery-20261022/` 逐字节相等；35 条 `source_sha256` 与 `v005-import-record.json` 同类 r0/昼源一致；35 张均无 `ns0`、声明默认 SVG 命名空间；10 张菜单 100×100、逐字节、源 SHA 一致；所有 `.import` 为 `svg/scale=2.0`、`mipmap=true`。我独立复算了 40 行几何、35 张副本字节、35 条源 SHA、菜单字节与无 ns0；另执行 `a1_import.py ../../research --check` 得 `40 MAP rows (5 batch C r0/day + 35 A1), 10 menus, 0 problems` [已验证]。

一个口径说明：`v005-import-record.json` 的 `missing_combinations` 是 `{count:35, policy, …}` 的批C 历史摘要，不是逐组合清单；README/报告用“35 个显式回退”表述，按 count 理解即可，不影响本片结论 [已验证/文档口径]。

### 2.2 A2 F01 夜图、夜主题切换、其他场仍昼图、无滤镜、F01 昼图未改

**通过。** 夜图 `F01-whole-night.png` SHA `beb46003…a1cd76`、1600×900，与交付 `SHA256SUMS`/manifest A2 “A recommended”输出逐字节相等；manifest 的 `day_png_sha256` = 产品 F01 昼图 `e3e0abe2…af9f28`；昼图 0 diff。`field_art.gd` 只新增 `WHOLE_NIGHT = {"F01": …}`；`field_view._whole_for` 在 `art_theme=="night"` 且该场有夜图时取夜图，否则昼图，否则 null（逐格 v004）；`set_art_theme` 在主题变化时重新取 `_whole` 并 `queue_redraw()`；`setup()` 也走 `_whole_for`。测试 ART-night 覆盖 `--theme=night` 启动、昼/夜双向切换、重绘信号、同绘制矩形、F02 夜主题仍昼图、无整图场 null、宿主主题固定；截图 ART-shot 覆盖 6 个昼夜配置，夜地表比昼暗（<0.6×）且更蓝。代码 diff 无滤镜/`modulate`/shader 新增；`field_thumbnail.gd` 0 diff（见 P3）。**其他 5 场没有伪造夜图，符合“不伪造、不加滤镜”的派工边界** [已验证]。

### 2.3 10 菜单资产登记、build_menu 0 diff、未接 UI

**通过。** `assets/formal/art-v005/menu/` 恰好 10 张（5 类 × 昼/夜），100×100、逐字节、源 SHA = 批C 同类 r0/昼源；`a1-import-record.json` 的 `menus` 逐项登记；`build_menu.gd` 0 diff；`src/` 下无 `.gd/.tscn` 引用 `art-v005/menu`、`-menu-day`、`-menu-night`（独立 grep 与 ART-menu 测试一致）；引擎仍会为它们生成导入缓存，但运行时不读取。**仅登记，不接 UI，符合用户选择与派工** [已验证]。

### 2.4 B04 轮廓连带修正：必要性、正确性与风险

**结论：必要、正确、可接受；未发现产品/几何风险。** 这是本片最值得复核的偏差，逐层说明：

1. **原问题成立。** `_ground_outline` 原先用 `sprite_rect(kind,x,y,rot)` 作为轮廓绘制矩形。A1 把 35 个组合的建筑画布从 v004 的 `h` 换成 `h+18`，`sprite_rect` 随之变高；若继续把 v004 轮廓纹理（画布高 `h`）画进 `h+18` 的矩形，纹理会纵向拉伸 18/h：C1/S1 117→135 为 **15.4%**、G2/C3 192→210 为 **9.4%**、C3/G3 r90/r270 267→285 为 **6.7%**。轮廓的 footprint 矩形（如 C1 的 `M12 30 h100 … v75`）会整体下移/拉伸，和真实占格错位；这是真实的几何/观感问题 [已验证/推断：按 viewBox 与绘制矩形计算]。
2. **修法正确。** `_outline_rect` 对“MAP 有 v005 行且轮廓不是 `-v005-proposal.svg`”的组合，取 `sprite_rect` 的左上（v005 与 v004 共用放置锚点，左上相同），把尺寸改回 `Art.GEOM[kind][rot]` 的 v004 画布；这样 v004 轮廓纹理按 1:1 绘制，footprint 与 v005 建筑共用同一左上/锚点。批C r0/昼仍用 v005 轮廓 + sprite rect；所有 v004 组合不变。`_ground_outline` 的调用点已改为 `_outline_rect`（全文件仅此一处）[已验证]。
3. **B04 导入器适配必要。** `b04_import.py` 原先用“key 是否在 art_v005 MAP”决定轮廓族；MAP 扩到 40 后，A1 的 35 行没有 v005 轮廓，`--check` 会要求 v005 profile 并失败。现改为 `v005c`（仅 `-v005-proposal.svg` 的批C 5 行）决定 v005 轮廓族，A1 行走 v004 profile，并新增门禁“A1 画布 = v004 画布 +18、放置/状态锚点相同”。35 行 A1 的 v004 轮廓在包内本来就存在且此前已导入，所以文件数不变（446 imported / 493 not imported / superseded 10 均不变）；`b04-import-record.json` 的 70 行（35 组合 × selected/hover）标为“art_v005 A1 (v004 outline at its v004 canvas, same top-left)”，5 组合 × 2 仍为 `art_v005`，其余 272 为 `art_v004` [已验证]。
4. **`art_b04.gd` 逐字节未变**（`git show 7f389e4e:… | cmp -` 通过）。这保留了 B04 冻结生成表；代价是文件头“same sprite rect”注释对 35 组合不再精确（P3）。
5. **“下沿 18px”不是轮廓缺口。** 我抽查了 C1/G2/G3/S1 的 v004 与批C v005 轮廓 SVG：它们都是**占格矩形**（路径为轴向 `h/v` 线段，按 footprint 单元重复），不是建筑剪影。v005 画布多出的 18px 是占格以下的建筑画面，本来就不在“地面轮廓”范围内；`_outline_rect` 用 v004 画布 1:1 绘制，与一张“同 footprint、更高画布”的 v005 轮廓在屏幕像素上等价。**因此报告 §7/P3 的“未覆盖下沿 18px、属观感层面”表述偏保守/不准确，建议降为文档表述项，不需要产品修改。** 若未来要做“建筑剪影轮廓”，那是另一项新美术，不在本片范围 [已验证/推断：基于 SVG path 与 viewBox 复算，未做像素级选中态截图]。
6. **残余风险（不阻断）**：`_outline_rect` 用文件名后缀 `-v005-proposal.svg` 作为“轮廓画布 = v005 画布”的代理；未来若新增 v005 轮廓但命名不同，会被误判为 v004 画布。建议改为从 `ArtB04` 记录/元数据判断。另有测试缺口：ART-view 直接核 `_outline_rect`，未变异 `_ground_outline` 调用点，也未做像素级轮廓比对（报告已自述）。当前调用点只有一处，风险可控 [已验证/推断]。

**裁决：接受该连带修正。** 它不是“顺手改产品”，而是 MAP 扩到 40 后不修就会真实错位的必要适配；修法最小、可逆、与批C 既有 v005 轮廓像素等价，且 `art_b04.gd` 与 v004 资源未动。

### 2.5 旧导入器适配与 `--check`

**通过。** 我在 P 根执行了 5 条只读命令，结果与报告一致 [已验证]：

```
a1_import.py ../../research --check       -> 40 MAP rows (5 batch C r0/day + 35 A1), 10 menus, 0 problems
field_import.py ../../research --check    -> 2 field(s), 1 night, 0 problems
v005_import.py ../../research --check     -> 5 kind(s) x r0/day, 35 explicit v004 fallbacks (batch C history; table owned by a1_import.py), 0 problems
b04_import.py ../../research --check      -> 446 imported, 493 not imported (…superseded 10), 0 problems
v004_import.py ../../research/RI-P5-formal-art-draft --check -> 198 files, 22 kinds x 4 rotations, 0 problems
```

适配点成立：`v005_import.py` 以 `art_v005.gd` 第二行 `## GENERATED by docs/formal-art/a1_import.py` 判断表归属；A1 拥有时只要求批C 5 行原样存在、接受 A1 记录列出的文件，写模式不再改写表；`v005-import-record.json` 字节不变，保留为批C 历史。`field_import.py` 的 `NIGHT` 门禁核 manifest SHA、交付 `SHA256SUMS`、role “A recommended”、`day_png_sha256`、同尺寸；写入 `WHOLE_NIGHT` 与 `fields-import-record.json`。`b04_import.py` 见 §2.4。**注意**：`v005_import.py --check` 仍打印“35 explicit v004 fallbacks”，这是批C 历史计数，不是当前缺口；输出已带 `(batch C history; table owned by a1_import.py)` 说明，可接受，但未来可改文案以免误读（P3 维护性）。

### 2.6 P2 NIGHT-LIGHT-vs-B04：记录是否充分、是否阻断

**记录充分，不阻断本次接入；作为 M2／美术整体的开放 P2 保留。** 证据包含：颜色（角标主色 `#edbc75`；v005 窗/屏 `#f0b45a`、LED `#ffcf6e`；A2 房屋窗 `#ffd27a`、门 `#e2a04e`；v004 冷光 `#91b7ed`）；ΔE76（我独立按 sRGB→Lab 复算：11.6、13.5、10.6、14.4、74.1，与报告一致）；18 条实测对比（夜景 v005 G3 1.61–1.69、G2 1.56–1.69、v004 G1 1.24–1.37；昼 1.16–1.47；1280@150 G3 3.24/1.08 因角标被地图上缘夹住，报告已注明不具可比性）；角标外建筑像素近琥珀色占比（v005 G3 夜 0.54–0.55%、v004 G1 0.28–0.33%、昼 0）；以及“22px 带深色描边三角形 vs 4–6px 窗灯，形状/尺寸可分辨，但同色相下仅凭颜色无法区分”的目视判断和三条可选方向。

为什么不阻断：角标仍有形状、尺寸、深色描边和固定位置，v004 夜景原本也只有 1.24–1.37 的邻域对比；本片没有改变交互/几何，只新增暖光。为什么不忽略：暖琥珀与超温角标同色系，若用户在高密度夜景中觉得混淆，属于产品可读性问题，应在美术整体/M2 前决定。**建议**：用户看 1920@150 夜景截图与 1280@100 局部；若接受并存，P2 可关闭为“用户接受”；若不接受，另立切片（加强角标描边/底色，或压低 v005 窗/屏暖光面积，保留 LED），不改 v004 冻结资源。**小口径偏差**：报告写亮度对比 1.06–1.29；按 WCAG 相对亮度复算，A2 门色 `#e2a04e` 对 `#edbc75` 为 **1.32**，上界略窄。不影响结论，建议文档改为 1.06–1.32 或注明口径（P3-doc）。

### 2.7 P3 逐项

| P3 | 复核 | 是否阻断 | 建议 |
| --- | --- | --- | --- |
| `art_b04.gd` OVERLAY 注释“same sprite rect”对 35 组合不精确 | 确认；文件逐字节未变是刻意保持冻结生成表 | 否 | 保留 P3；若未来重生成 B04 表，顺带改注释；不为注释单独改产品 |
| A1 组合 v004 轮廓“下沿 18px 未覆盖” | **不是产品缺口**：轮廓是占格矩形，18px 是占格以下建筑画面；v004 画布 1:1 绘制与 v005 轮廓像素等价 | 否 | 建议从 P3 产品项降为文档表述项；无需产品修改。真正要跟踪的是后缀判定维护性（见下） |
| 1280×720@150 地图视图放不下整个测试布局 | 确认 `layout_fits_view:false`；视图 545×317，最小缩放 75% 下测试布局仍超出；F01 本身 16×12 格，75% 时地图 1152×648，更不可能整图显示；测试改为逐座居中并检查 0 裁切 | 否（本片） | 既有响应式布局限制，非美术引入；若该配置是正式支持矩阵，建议在 UI 切片评估 50% 缩放/重排，否则记录 |
| 菜单 32px 可读性 | 未接 UI，当前无玩家可见影响；C3/G3 细节在 32px 可能偏小 | 否 | 图标 UI 另立；接真实尺寸时复核，必要时 C3/G3 独立构图（需批准） |
| A2 夜景田块/道路对比度约减半 | 实测夜地表亮度 0.133 vs 昼 0.538；截图可见田块/道路层次变弱 | 否 | 交用户目视；可调去饱和/提亮田垄线，另立美术切片 |
| G3 r180 汇流线开放端点 | 沿用 A1-fix 复核的 P3；本片按封存交付逐字节导入 G3 6 张，未改动其几何 | 否 | 记录；若美术整体验收前统一修，另立 |
| 缩略图未随主题 | `field_thumbnail.gd` 0 diff，仍 `load(FieldArt.WHOLE[f])`；被 `information_shell.gd` 使用，夜景信息页缩略图仍昼图 | 否 | 另立小切片：thumbnail 接受 `art_theme` 或用 `WHOLE_NIGHT`；不在本片派工 |
| 轮廓判定后缀/`v005_import` 表归属靠头部行 | `_outline_rect` 用 `-v005-proposal.svg` 后缀；`v005_import.py` 用第二行 `A1_GENERATOR` 判定；未来命名/格式变化会误判 | 否 | 改为从 `a1-import-record`/`b04-import-record` 元数据判定；加一条负控 |
| 轮廓像素级/调用点测试缺口 | ART-view 核 `_outline_rect`，未变异 `_ground_outline` 调用点，未做选中态像素比对；报告已自述 | 否 | 记录为证据限制；若轮廓再改，补调用点变异或选中态截图 |
| P2 亮度比上界 1.29 vs 复算 1.32 | 见 §2.6 | 否 | 文档口径修正，不改产品 |

## 3. 接受范围（接入限定）

**接受（PM 首验层面，交统筹终验）**：

- A1：C1/S1/C3/G2/G3 的 35 个组合接入 `art_v005`，MAP 40；逐字节、源 SHA/几何/无 ns0 门禁通过；不再回退 v004。
- A2：F01 夜地貌方法 A 接入；夜主题切换、其他场仍昼图、无滤镜、F01 昼图未改。
- 菜单：10 张 100×100 昼/夜矢量登记；`build_menu.gd` 0 diff、未接 UI。
- B04 轮廓连带修正：`_outline_rect` + `b04_import.py` 适配；`art_b04.gd`/v004 资源未改；接受为必要偏差。
- 测试/证据：run 2 final PASS、27,457/0、art 129/0、artshot 238/0、12 PNG、18 条对比、110 gate 全空、697 纹理绑定；负控 r2 7/7。

**不接受为已完成/不覆盖**：

- M2、美术整体、物理 1920、Windows、性能（帧时/纹理内存）、发行权利审查。
- 其余 5 场夜地貌、菜单图标 UI（32px）、C3/G3 独立菜单构图、v004 冷光统一/暖光统一、A1 建筑剪影轮廓、缩略图主题化、1280@150 响应式重排。
- 任何“已合并/可发布”结论；本分支无 push/PR/merge，用户对当前 SHA 的批准与协调者合并仍必需。

**条件**：

1. 用户目视 P2 夜景角标与暖光，给出“接受并存/改角标/压低暖光”的决定；未决定前不关闭该 P2。
2. 统筹终验独立核对证据、范围与 B04 偏差；PM 本报告不替代终验。
3. 若做 P3 文档修正，只改 docs，不重跑产品；若改 `_outline_rect` 判定或 thumbnail 等产品代码，另立切片并重跑证据。
4. 发布前权利审查：作者归属待核、项目 LICENSE 未定，当前仅内部测试。

## 4. 下一步

1. **用户**：看 `run-20261022T013048Z-art2/artshot-01/screens/art-1920x1080-150-wA-night.png` 与 1280@100 夜景局部；对 P2 做选择。看 A2 夜景田块/道路对比度是否接受（P3）。
2. **统筹终验**：按规范复核 PM 首验、run 2、负控、B04 偏差与接受范围；决定是否要求 docs-only 修正（P3 轮廓表述、亮度比 1.32、`art_b04` 注释）。
3. **后续另立**（不在本片）：其余 5 场夜地貌；菜单图标 UI/32px；v004 暖冷统一（须批准）；缩略图主题；1280@150/高 DPI 布局；性能测量（帧时/纹理内存）；作者归属与许可。
4. **不关闭 FT-10/M2；不合并、不 push；不把本报告当作用户批准或最终验收。**

## 5. 独立性与限制

- PM 未参与实现，未运行 Godot 引擎；结论基于源码、导入记录、run 2 的受保护输出与负控，以及 5 条只读 `--check`。不是第三方盲审；统筹终验仍需独立进行。
- 未做选中/悬停轮廓的像素级截图比对；“轮廓是占格矩形、修法与 v005 轮廓像素等价”基于 SVG path/viewBox 与 `_outline_rect` 代码复算 [推断，未渲染验证]。
- 未测帧时间/纹理内存；1920×1080@150 只在离屏 SubViewport 中测试；高负载 run 只作功能结论。
- 12 张截图为目视抽样；未覆盖所有 40 组合的选中态、所有 UI 缩放组合、Windows。
- 工作树存在未跟踪 `.gd.uid`（引擎生成，未入提交）；不影响 tracked diff，但说明本地引擎运行留痕，建议后续清理/忽略规则由项目决定。
- 本报告只新增文件，未修改产品/测试/证据/任务文件。

## 附：关键证据路径

- 报告：`P/docs/verification/FT10-art-integration.md`
- 交接：`P/docs/handoff/handoff-ft10-art-integration-20261022.md`
- run 2：`P/docs/verification/evidence/ft10/run-20261022T013048Z-art2/`（`final-integrity.json`、`art-01-result.json`、`artshot-01-result.json`、`artshot-01/shots.json`、`artshot-01/screens/`）
- 负控 r2：`P/docs/verification/evidence/ft10/art-mutations-20261022T0141Z-r2/`
- A1 记录：`P/docs/formal-art/a1-import-record.json`；A2/fields：`P/docs/formal-art/fields-import-record.json`；B04：`P/docs/formal-art/b04-import-record.json`
- 生成器：`P/docs/formal-art/a1_import.py`、`field_import.py`、`v005_import.py`、`b04_import.py`
- 测试：`P/tests/formal/ft10_art_runner.gd`
- 派工/选择：`R/tasks/ART-INTEGRATION-dispatch.md`、`R/decisions/2026-10-22-art-a1-a2-user-choice.md`、`R/research/2026-10-22-art-a1-a2-coordinator-acceptance.md`
