# ART-MENU-ALL 22 类 B 菜单：PM 只读复核与接入 addendum

2026-10-22 19:24 CST。reactor-idle PM（OpenCode DeepSeek）。只读；未写产品/测试/证据、未跑 Godot。输入：派工、交付 README/manifest/SHA/index、5 类接入计划、N2/N3 统筹验收。PM 首验，不自我验收。

## 结论

**approved (limited)**：接受 22 类 B 研究候选，同意菜单接入从“5 类”改为“22 类全接”（仅覆盖原计划 §2 菜单部分；夜地貌/缩略图不变）。P1=0；P2=2；P3=3。未接产品、未关闭 M2。

## 复核值（独立复算）

| 项 | 实测 |
| --- | --- |
| 封存 | SHA256SUMS 191 项，`shasum -c` 0 不符/0 missing；191 个非 SHA 文件 = manifest 190 项 + manifest 自身；manifest `c9135229…1530`，SHA256SUMS `26eec843…53bd` |
| 数量 | 44 SVG / 132 PNG（32/48/64 各 44）/ 22 类；另 7 联系表、1 HTML |
| 旧 B | C1/S1/C3/G2/G3 的 10 SVG 与 night 包逐字节相同（10/10）；30 PNG 像素相同（30/30）但字节 0/30 相同 |
| 旧封存 | `art-delivery-20261022` 71/71、`...-night` 137/137 全 OK，清单无 extra/missing；A1/A2 与 N2/N3 0 改 |
| HTML | 321 引用/188 unique，坏链 0；44 SVG + 132 PNG 全在包内；无 http/CDN/外部字体；6 tab/28 页 |
| 映射 | 22 id/name/role 与正式 `buildings.json`（SHA `d074de16…572f`）完全一致；22/22 唯一日间几何、昼夜一致 |
| 32px | 132 PNG 均 RGBA、尺寸正确；alpha 无越界（outside=0）；C3/G3 贴边（旧 B 继承） |
| 标签 | 联系表与 HTML 均有名称/ID/role；22 类可读；未依赖图标单独识别 |

## 32px 与同 role 区分

- 22 类轮廓均不同，不是只靠颜色：G4/G5 单/双烟囱，S1/S3 单电池/快充，N1/N3 上/下箭头，C1/C2/C3 风扇/鳍片/塔，R1/R2/R3 瓶/显微镜/原子，U1/U2/U3 房/店面/厂房。
- 最弱 N1/N3（同变压器，只差箭头方向与色阶）；32px 可见箭头且有标签，暂不判失败。G4/G5、S1/S3 偏密但可辨。
- 最小返修（仅新 17 类）：N1/N3 箭头加粗/加高 1px，N3 加一道绕组线；G5 拉开双烟囱；S3 加快线。旧 5 重画会破坏字节复用。

## P1/P2/P3

- **P1：0。**
- **P2-1（口径）**：旧 5 类 30 PNG 像素 30/30 相同、字节 0/30 相同（编码差异）。交付只声明“10 SVG 逐字节”。若逐字节含预览 PNG，则该项 needs-fix；修复=复制旧 PNG，或注明“逐字节仅指 SVG，PNG 像素等价重编码”。
- **P2-2（接入）**：32px 人眼未签；210*s 宽加 32*s 图标会挤压文字/价格；1280@150 与 12 档未跑引擎。
- **P3**：C3 蒸汽顶边、G3 光伏左边贴画布（旧 B 继承，非回归）；归属/LICENSE 未定；浏览器/Godot/性能/审美未验。

## 22 类接入 addendum（覆盖原计划 §2 菜单部分）

基线（只读）：产品 `energy-factory-art-p2-r2` HEAD `d58ea99c`，branch `feature/ft07-save-special-node-guard`，tracked clean，546 个未跟踪路径（含 .uid/证据）；`menu_art.gd` 尚不存在，`build_menu.gd` 无图标，旧 `ft10_art_runner` 仍断言“src 不读菜单”。故 5→22 是首次接入前改计划，不是改已有五类代码。save-layer 已无 tracked 改动，仍须 save 负责人确认后从新 HEAD 起分支，不得在 dirty 树叠改。

| 文件 | 22 类增量 |
| --- | --- |
| `docs/formal-art/menu_b_import.py` | 新生成器。pin manifest `c9135229e731ea7eb505d292c62adb85605106b95c6f0f76f65eda8bf19d1530` 与 SHA256SUMS `26eec8439a036d959469fe3349a691282d7e53ab978c634755d2e12be54053bd`；只读 44 SVG；校验 22 id/name/role、32/viewBox、昼夜几何、alpha、无外部引用；逐字节复制；生成 44 `.import`（scale 2.0/mipmap）、`menu_art.gd`、`menu-b-import-record.json`。旧 5 的 30 PNG 不导入。 |
| `assets/formal/art-v005/menu-b/` | 44 张 `<K>-menu-B-32-<day|night>.svg`；A 的 10 张 100×100 保留不动；132 PNG/7 联系表仅研究区。 |
| `src/formal/ui/menu_art.gd` | 生成 `MAP["<kind>-<theme>"]` 44 项，指向 44 SVG；22 类无 fallback，缺项由导入 `--check` 失败。 |
| `src/formal/ui/build_menu.gd` | 加 MenuArt preload、`_art_theme`/`_ui_scale`、`set_art_theme`/`set_ui_scale`；`setup`/`refresh` 给全部 22 类设 icon；`b.text`/`b.tooltip_text` 逐字不变；`icon_max_width=roundi(32*s)`；按钮仍 `FOCUS_NONE`。主题先存字段，setup 后应用（boot 的 `_apply_theme` 早于 setup）。 |
| `src/formal/formal_main.gd` | `_apply_theme` 加 `menu.set_art_theme(t)`；`set_ui_scale` 加 `menu.set_ui_scale(s)`；菜单最小宽度 210→250*s（保证图标后文字区≥原 210*s）；`_refresh` 不变。 |
| `src/formal/ui/layout_dialog.gd` | `set_art_theme`/`set_ui_scale` 传给 `dmenu`；`open` 在 `dmenu.setup` 后应用主题；宽度同步 250*s；`dmenu.refresh` 不变。 |
| 登记/文档 | `menu-b-import-record.json` 44 项：source/dest SHA、manifest SHA、alpha、昼夜对、rights/replacement；README 记 22 类 B 与“旧 5 SVG 复用、30 PNG 像素等价”；新 run/报告/交接。 |

测试增量：

- `ft10_art_runner.gd`：ART-menu：A 10 保留、B 44/map 44、22 类 day/night icon、文字/价格/tooltip 逐字、32*s、FOCUS_NONE；负控缺 SVG/夜间指 day/改 text 均失败。
- `ft10_12slot_runner.gd`：12 slot 保留；加 1280@150/1920@150 菜单与草稿：22 图标、250*s、不裁/不越界，截图；12/12 语义不变。
- `ft03_ui_runner`/`ft07_ui_runner`：G1/C1 进入 BUILD、C1 草稿禁用/READY、图标不抢焦点、保存/应用流程不变。
- 静态：`menu_b_import.py --check` 44/0；`a1/v005/b04/field --check` 仍 0；旧封存 71/137 0。
- 旧 `case_art_menu`/`_scan_src` 会匹配 `menu-b`，必须拆为 A 只登记、B 仅由 menu_art/build_menu 读取。

风险：1280@150 菜单 375 px、草稿 side 405 px，地图余 500 px，需 12 档实测；100% 长名称/价格本就可能被 `clip_text` 裁，图标不得再减文字区；44 `.import`/UID 由 Godot 生成，不手改；纹理小，非性能结论。

边界：未接产品、未跑 Godot、未验审美/性能/浏览器、未关 M2；仅研究区。
