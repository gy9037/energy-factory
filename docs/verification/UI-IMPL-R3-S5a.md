# UI-IMPL-R3 S5a · 中文最终验收切片：逐页复核、候选与未闭合项

日期：2026-11-01。执行者：Claude Code / Opus 5.5（claude-opus-5-5），session `2812aedc-9ccc-4bb4-a441-8e55258208a6`。本切片**只做中文实现的复核与候选准备**：不改产品代码，不做英文/B。执行者不自验收；任务置 review。

## 1. 固定版本与边界

- 产品代码 SHA：`b4b58158`（S4 最终实现）。S5a 只加测试探针与 suite job（`b22504f9`）；`git diff b4b58158..b22504f9 -- src content` = 0 行。`git diff 8dad8678..b22504f9 -- src/formal/model src/formal/save src/formal/session content` = 0 行。
- 依据：最新报告（`UI-IMPL-R3-S1.md` §1–§13）、HANDOFF（11:31 版，验收行 4）、`review-s1c-design.md` / `review-s1c-opencode.md`，以及本轮新读到的设计复核 **`research/2026-10-30-ui-design-pack/design-chinese-s1-s3.md`（Codex，C-01…C-08、ZH-01…ZH-16）**。
- 开工 `df -h /System/Volumes/Data`：36 GiB 可用（≥ 20 GB），不需要清理；本轮没有因磁盘、网络或 API 中断。
- 工作树里约 16.7 万个已跟踪旧证据文件处于删除状态（S4 已报），本轮未动。

## 2. 候选包（按 page ID）

- suite：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/final-integrity.json` **FINAL True，source_unchanged true，head `b22504f9`，22 jobs / 0 failures**：spec 461 · a1 1028 · art 341 · matrix 3393 · ft03ui 205 · ft07ui 20726 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 965 · firstrun-shot 37 · r3s1 515 · r3s1-shot 10587 · r3s4-shot 18135 · **r3s5-zh 481**。
- 定向（隔离 /tmp 副本，同代码）：ft07ui 20751/0、pages 52/0、details 56/0、sale 319/0、help 660/0、art 341/0、ft03ui 205/0、notify 137/0、settings 143/0、tutorial 225/0、a1 1028/0、spec 461/0、firstrun 44/0、r3s1 515/0。
- **候选**：80 个 page ID、942 张（1280×720 / 1920×1080 × 100/125/150 × 昼/夜；SET-AUTO/SET-DAY 只有白天、SET-NIGHT 只有夜间，按页面定义）。
  - 每页一张 12 格总览：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/candidates/<PageID>.png`
  - 索引（每张文件、job、sha256、对应效果图）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/candidates/candidates-index.json`
  - 效果图 vs 实际（1280×720@100，SET-NIGHT 用夜间）80 张：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/compare/<PageID>-compare.png`
  - 原图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/jobs/r3s1-shot/screens/`（S1–S3）、`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/jobs/r3s4-shot/screens/`（S4）；清单 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/shots-manifest.json`（942/942 sha256 复核）
- 验收探针截图 38 张：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/jobs/r3s5-zh/screens/`（G1 四朝向 24、聚合徽章 2、T-06 短/长 12）。

## 3. 探针结果（对 design-chinese-s1-s3.md 的定点验证）

| 项 | 结果 | 证据 |
|---|---|---|
| ZH-05 / ZH-06 G1 四朝向与互遮挡 | 四朝向 × 1280@100/150、1920@100 × 昼/夜 共 24 组：选框都等于选中 G1 的 1×1 格；选中 G1 整台不淡化（底座/上部 1.0）；前排 G1 判为遮挡，上部 0.35、底座随“其他设备淡化”0.4。**仅布局/模型验证**；切线接缝、包围矩形判定是否过度淡化，需要看图人工判断（截图已给） | `ZH-G1-R*-*.png`，r3_records `G1-rotation` |
| **C-02 聚合徽章选中环** | **复现（needs-fix）**：两台热损坏 G1 在 30% 远景合并为一组 [1, 9]，选中 #1 后既画底座金框，又画聚合徽章外的选中圆环（`field_view.gd:1266–1267`） | `ZH-AGG-1280x720-100-{day,night}.png` |
| **C-03 初始视野裁 G1 顶部** | **复现**：G1 图高 231 px；1280x720@100：118 px · 1280x720@125：149 px · 1280x720@150：178 px · 1920x1080@100：0 px · 1920x1080@125：0 px · 1920x1080@150：7 px。1280 宽时塔顶有一半到四分之三在地图上沿之外 | r3_records `C-03` |
| C-05 / ZH-10 T-06 滚动条 | **通过**：1280x720-100 短:无 长:有(滚到 1699/1699) 再短:无 · 1280x720-125 短:无 长:有(滚到 2166/2166) 再短:无 · 1280x720-150 短:无 长:有(滚到 2634/2634) 再短:无 · 1920x1080-100 短:无 长:有(滚到 1339/1339) 再短:无 · 1920x1080-125 短:无 长:有(滚到 1806/1806) 再短:无 · 1920x1080-150 短:无 长:有(滚到 2274/2274) 再短:无；标题、返回、确认都在窗口内；默认焦点在“返回”。长正文为探针注入的超长原因行（不是真实目录名） | `ZH-T06-*-{short,long}.png` |
| C-01 归档失败文案 | 源码确认（未运行）：`formal_main.gd:2665` 对所有失败统一追加“旧档未动，仍在…”，与 `save_root.gd:146–149` 回滚失败分支（旧档在备份路径）矛盾；`:2834` “失败时恢复原目录”同样过度承诺 | 源码 |

## 4. 逐页差异清单（效果图 vs 实际，1280×720@100）

状态：✅ 结构与设计一致（差异仅为固定的产品美术/真实数值）；△ 有差异需判断；✗ 有缺陷。“地貌”= 设计用插画地形，产品保留已配准场地美术（TERRAIN blocked，S3）。

| Page | 状态 | 差异 |
|---|---|---|
| A-01 | △ | 地貌；G1 塔顶被地图上沿裁掉（C-03） |
| A-INCOME-PENDING | △ | 候选布景是演示 8 台、t=0、新手条带仍显示（设计无条带）；收入“— /秒”与设计一致 |
| A-02 / BUILD-PLACE | △ | 地貌；右栏多一个琥珀警告（“没有相邻散热设施…”，产品真实提示）；警告图标的竖条压住第二行文字（P3） |
| A-03 | △ | 地貌；C-03 |
| A-04 | ✅ | 收入卡为真实 1.20（设计示例为“待结算”） |
| A-05 / T-01 / STATE-EMPTY | △ | 新手条带按钮为已批准的临时“查看入门教程”（设计“开始操作引导”= GUIDE，未实现） |
| A-06 | ✅ | 缺“输电”节点红色、收入卡红色；另有新手条带（布景） |
| A-07 | △ | 600 秒离线 → 自动打开完整结果卡（D1 现行行为）；设计为非模态提示（T-07 待决定） |
| A-08 / STATE-READONLY / STATE-STALE-LOCK | ✅ | 只读条文案较长 |
| A-09 / STATE-BLOCKED | ✅ | — |
| A-10 / STATE-HALT | ✅ | 收入卡真实数值 |
| A-11 / STATE-BANKRUPT | △ | **布景不代表设计状态**：只置破产标记，金币 980、发电机运行中、救助未使用；设计为 0 金币、寿命耗尽、救助已使用。界面结构一致，需补真实破产布景再看 |
| SET-AUTO / SET-DAY / SET-NIGHT | △ | 选中项是描边，设计为金色填充（P3） |
| T-06 | ✅ | 备份目录名为测试临时目录名；C-05 通过；C-01 文案待修 |
| T-07 / STATE-OFFLINE | △ | STATE-OFFLINE 同时出现成就完成卡，教程编号在窄卡里被拆成“TU / T-01”（P3） |
| T-08 | △ | 标题“残留锁 · 接管确认”比正文更肯定（设计复核建议“存档占用 · 接管确认”） |
| EXP-01/02/04 | △ | 左图为逻辑轮廓（S3 有意：插画与逻辑格未配准）；EXP-01 多一个“确认购买（不可用）” |
| EXP-03 | ✅ | 地貌；角标“扩建开放 · 105 格” |
| BUILD-INVALID | ✅ | 红框 + “该格已占用” + 确认不可用 |
| BUILD-MOVE | ✅ | ✓ 范围与设计一致；新手条带（布景） |
| BUILD-HOVER | △ | 设计在悬停时右栏显示设备卡；产品悬停不选中，右栏保持概览（行为差异，需决定） |
| BUILD-REMOTE | ✅ | 汇总角标位置一致 |
| BUILD-LOCKED | ✅ | — |
| REG-LIST | △ | F03–F06 没有整幅场地图，缩略图是逐格拼的岩石/水块，观感明显差于设计（依赖地貌美术） |
| REG-DETAIL | △ | 地形说明由掩码推出（F01 只有“岩峡崖壁”），设计文案“湖岸草甸 · 连绵林丘”不在 content 里 |
| REG-LOCKED | △ | 场地卡按钮是暗色“启用…”，设计为金色“查看条件”（P3） |
| OPS-LIST / OPS-LOCKED | ✅ | 标题“运营”（设计“运营 · 列表”是状态名）；多“下一时段、商业/工业电价、日照”行 |
| OPS-DETAIL | △ | 滚动后主要是明细流水（很长）；设计未要求 |
| OPS-ALERT | ✅ | — |
| RES-LIST / RES-ALERT | ✅ | 第 5 行 T5 半露（可滚动） |
| RES-DETAIL / RES-LOCKED | ✅ | 多“‹ 全部科技”和全部未满足原因 |
| DEV-LIST | **✗** | 未选设备时右侧只有“完整详情”，其中“稳”缺字形显示为方框（见 N-01）；设计为默认选中第一台 |
| DEV-DETAIL / DEV-LOCKED | △ | 动作有 6 个，分两行；设计 4 个一行 |
| DEV-ALERT | △ | 同上，主操作“热修…”落到第二行，1280@100 需滚动才完整 |
| DEV-EMPTY | ✅ | — |
| H01–H14 | ✅ | 页脚“定位：…”按真实锚点列出；锚点两行时左栏出现滚动条（P3） |
| SYS-PROGRESS | △ | 统计卡 + 原文本清单；设计为逐项行表 |
| SYS-PROGRESS-DONE | △ | 非模态完成卡（未改为对话框） |
| FLOW-END/UPGRADE/REPAIR/CANCEL-REPAIR/SELL/ACTIVATE/RECOVERY | ✅ | 正文为产品合同原文；正文和按钮里仍有 “C / RP” 单位（C-08） |
| LAY-01 | △ | 无预测卡（blocked）；草稿菜单仍为单行旧菜单 |
| LAY-02/04/07/08 | ✅ | — |

## 5. 未闭合项（中文，按严重度）

| # | 严重度 | 项 | 状态 / 证据 |
|---|---|---|---|
| C-01 | P1 | 归档失败文案与回滚失败结果矛盾 | needs-fix，源码确认 |
| C-04 | P1（验收） | G1 遮挡视觉闭环 | 布局/模型 24 组通过；切线和过度淡化需看图验收 |
| C-06 | P1 范围 | GUIDE-1–5 / T-02 未实现；六个 START-* 启动异常（中文设计已交）未接入 | 未实现 |
| C-07 | P1 范围 | 地貌生产分层、F02–F06、建造目录整页 | blocked |
| C-02 | P2 | 聚合徽章额外选中环 | **探针复现** |
| C-03 | P2 | 初始视野裁 G1 顶部（1280：118–178 px / 231） | **探针量化** |
| **N-01** | P2 | **“稳”字没有字形**（`information_text.gd:124`“按稳定ID选择”，DEV-LIST 未选设备时显示方框）。扫描源码与 content 的 783 个非 ASCII 字符，只缺这一个 | 新发现；建议换字（如“按编号选择”） |
| N-02 | P2 | DEV-DETAIL/ALERT 动作两行、主操作落第二行 | 新发现 |
| N-03 | P2 | A-11 / STATE-BANKRUPT 候选布景不是设计状态 | 布景缺口，需补 |
| C-08 | P2 | 确认正文、A-03 维修按钮（“热修…（120 C · 10 秒）”）等仍用 C / RP | 局部完成 |
| T-08 标题 | P3 | “残留锁 · 接管确认”→建议“存档占用 · 接管确认” | 待改 |
| N-04 | P3 | 设置选中样式、REG-LOCKED 卡按钮、警告图标压字、完成卡拆编号、帮助左栏滚动条 | 外观 |
| C-05 | — | T-06 滚动条 | **通过（可关闭，待验收者确认）** |
| S4 blocked | — | SYS-NOTICE(-EMPTY)、REG/RES/OPS-EMPTY、LAY-01 预测与草稿 ✓、FLOW-SAVE/SAVE-FAIL/RECOVERING、LAY-03/05/06/09/10/11 对话框形式、H11 新句 | 待决定（S4 §13.8） |
| 行为待决定 | — | T-07 自动弹卡（A-07）、BUILD-HOVER 悬停是否显示设备卡 | 待用户决定 |

## 6. 建议

先修 C-01、C-02、N-01、T-08 标题（都只改 UI 文案或绘制）；再补 A-11 破产布景重拍；然后由未参与实现的验收者看 `candidates/` 与 `compare/`，对 G1 遮挡（C-04）和 C-03 做视觉判断。英文/B 等用户看过中文候选后再开。
