# 交接：FT-10 美术 v2 产品接入

状态：**review，执行者未自我验收**。交接给 PM 首验 → 统筹终验；不 push/PR/merge，不关闭 FT-10/M2。

## 固定件

- 产品根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
- 分支：`feature/ft10-art-v2-integration`
- 起点：`30b63068`；代码/测试 HEAD：`54e1a3fc`；报告/证据 commit：`46015ce5`；分支 HEAD 见 git log
- 提交：`b0e5378d` feat → `0c1d829f` test → `fe12ec92` docs（README/COPYRIGHT）→ `11451350` test（S 250*s）→ `44be722b` test（1280@150 hot-cluster shots）→ `54e1a3fc` test（windowed shot 有界等待/600s watchdog）→ `46015ce5` docs（报告/交接/run/负控）；后续 docs 元数据修正以分支 HEAD 为准
- 执行者/模型：OpenCode / `ollama-cloud/deepseek-v4.1-flash`；session ID 未知；唯一执行者
- 报告：`docs/verification/FT10-art-v2-integration.md`
- 受保护 run：`docs/verification/evidence/ft10/run-20261026T0729Z-artv2/`（10 job，27,871/0，final PASS；164 条 SHA；102 PNG）
- 负控：`docs/verification/evidence/ft10/run-20261026T0729Z-artv2-mutations/`（8/8 killed）

## 已做

- F01 v2 夜图替换旧 A2；F02 新增 v2 夜图＋`.import`；`field_import.py` v2 N2 门禁（manifest/SUM/day source/尺寸/seed/0.45/逐窗 draw/on/点亮统计/F01 superseded）；`field_art.gd` 生成 F01/F02 `WHOLE_NIGHT`。
- 22 类菜单 B：44 SVG 导入、`menu_art.gd` 44 项、`build_menu.gd` 22 图标/32*s/FOCUS_NONE/文字价格 tooltip 不变、`formal_main` 250*s＋主题/scale 同步、`layout_dialog` dmenu 同步；旧 A 100×100 保留未读。
- 缩略图跟随主题：`field_thumbnail`/`information_shell`；F01/F02 整图昼夜、F03–F06 v004 组件昼夜；主题切换原地重载。
- 记录/文档/权利：field/menu 记录、README v2 段、`COPYRIGHT.md`、a1 rights 统一；a1/v005 `--check` 扫描修 extra。
- 测试：ft10_art 275/0、ft10_12slot 3,145/0、ft03_ui 199/0、ft07_ui 19,494/0、h 660/0、s 140/0、t1b 224/0、k4f 137/0；windowed artshot 366/0、ft10mshot 3,231/0；6 个导入器 0；旧封存 71/137/191 0；run 时冻结/旧证据 0 diff（docs commit 仅新增本 run/负控）。
- 负控 8/8 被杀；windowed 早先 `-15` 未计通过，修复后 exit 0。

## 未做/未验

- F03–F06 夜地貌/场地启用；12 研究缩略图；A 图标 UI；B 132 PNG；经济/五 JSON/schema/合同/save store/设置持久化。
- 真实用户 32px 目视、物理 1920/Windows/DPI、性能/内存/帧时、24h、首次玩家、云/发布、法律审查。
- 未重跑 FT-06/07/08 全 46-job 历史矩阵；本片只跑触及面与相邻消费者。
- headless 8 job 从紧邻同产品代码 run 复用（`run.py --reuse-headless`）；windowed 与导入/封存/冻结门禁为本 run 新跑。复用的 stdout 日志未重建，结果 JSON 在 `results/`。

## 下一步

1. PM（Codex）首验：读本报告、`final-integrity.json`、`artshot`/`ft10mshot` 结果与截图、`mutations.json`、导入器/记录/README/COPYRIGHT；重点核 22 类 icon 与文字/tooltip/FOCUS_NONE、250*s、F01/F02 夜图 SHA/seed、缩略图主题、F03–F06 未接、旧 A 未读。
2. 统筹终验：核冻结/旧证据 0 diff、受保护 run 的 PASS 语义、windowed 修复与负控；确认 P2/P3。
3. 用户对当前 SHA 批准；协调者合并；之后才考虑 Windows 集中验收与 F03–F06 另立切片。
