# UI-IMPL-R3 R9g-4：A3a R9g-2 剩余 FAIL 修正

- 状态：review（执行交付，未独立验收）；R9g-3.done 已核实。实际执行者 Codex / GPT-6 fallback（本会话），非 Claude；用户指定本会话为唯一主要执行者。基线产品 b368754f3，文档head efedfa03d。
- 输入：`research/2026-10-30-ui-design-pack/a3a-r9g2.md`（156/156 FAIL、0 PASS；差异表 G2-*）、`a3a-r9g2.done`、R9g-2 报告 §29.4、R9d4 `r9-design-a3-response.md`、`decisions/2026-11-03-r9g2-cover-and-600font.md`
- 基线：R9g-3 最终产品 SHA；不改经济、content、占地、存档；不 push/PR/merge；不自我验收；600 保持 fallback，不改字体。

## 1. 必须修（设计已定值，不是新决策）

| 差异 ID | 问题 | 处理 |
|---|---|---|
| G2-LAYOUT | 时间块实宽 192 对 188；A-01/A-05 125/150 概况卡底被固定操作区截；A-05 150 教程按钮 44 对 36 | 按 R9d4 §1 修时间块宽、卡位与固定区边界；不缩字/隐藏 |
| G2-FONT-1920 | 主界面/结束/EXP/REG 1920 正文 14/16/18，要求 16/18/20 | 按 R9d4 §4 应用 1920 角色尺寸；LAY 紧凑字号不套用 |
| G2-BUILD | A-02 首卡/结束按钮落位、列表说明缺失、高缩放路径框截底 | 按 R9d4 §1 修首卡 y144/152/152、结束按钮、列表说明；不裁切 |
| G2-END | A-11/BANKRUPT 100 状态卡 208 对 202；高缩放横条 66/74 对 60；重开右推；1920 卡高 | 按 R9d4 §6 修横条 60、按钮 mapLeft+404、卡位/字号 |
| G2-EXP-PREVIEW | 真实生产预览右/下留灰（约 480×288 填 484×291 等） | 按 R9d4 §5 填满预览比例画布，不拉伸/不留灰 |
| G2-EXP-RESEARCH | EXP01 唯一金色研究主按钮 144/160/176，要求 240/264/288 | 按动作表改宽；保留主次样式 |
| G2-EXP-SHADOW | 规定外阴影未绘 | 按 R9d4 §4 surface.modal 加阴影；不是 needs-PM 豁免 |
| G2-MONEY-ICON | EXP 费用/余额、LAY-01 当前价格、LAY-02 报价金额仍用文字“金币” | 改用正式金币图标+数值；不改精度/取整 |
| G2-REG-STYLE | 区域金色按钮平涂 #E7B45A，要求 #EDBA70→#D59A4B 渐变 | 按 token 改渐变；按钮状态保留 |
| G2-LAY-ROWS | LAY-01 路径名称/状态未按 26+26 行框居中；125/150 左下 tabs/固定操作行偏上；150 卡高膨胀 | 按 R9d4 §3 修行框/固定操作行/卡高 |
| G2-LAY-FOOTER | LAY-01 1280@150 按钮行约 632、原因行 679–719，超出 708 | 固定 620–708，保留底部 12px 安全区 |
| G2-LAY02-STYLE | LAY-02 模态/主按钮平涂，未用渐变 | 按 R9d4 §4 改渐变 |
| G2-LAY02-COPY | 风险句仍“发电机 #1…之前 #2”；r0 语义 needs-PM | 设备编号中文化；r0 不猜，标 needs-PM |

## 2. 需测量/不自动扩范围

- A3 称 A-01/A-03 125/150 见灰带，但 `cover_1920_vte` 仅 F01 1920@100 记 30,514px。先输出实际 V/T/E 与截图；若确有露底，提交新测量给用户/PM，不自行套 COVER 批准、不纯色/拉伸/偷改 75%。
- 600 字重保持 fallback，A3 记 P2；不在本轮换字体。

## 3. 验证与交付

- targeted + 完整 suite；source_unchanged；0 契约 diff；覆盖 156 张 A3a 图 + 地形 12 图；关键差异逐项截图。
- 新品 `release/2026-11-03_ui_r9g4_candidate/`；报告 §31；写 `docs/verification/UI-IMPL-R3-R9g-4.done`。
- A3 最终验收必须锁 R9g-4 SHA；R9g-2/R9g-3 部分结论不沿用。

## 执行交付（2026-11-04，本会话）

- 实际模型 Codex / GPT-6 fallback，唯一主要执行者；未调用子代理，不冒充原分派中的 Claude。会话入口 term_566c9813，独立 session UUID 不可得。
- 最终产品 SHA `8a55224317a16254942b328dba9b38382a94f29a`；实现提交5b8c11726、31c99978c；最终提交仅修正FT07中文编号精确预期。保留此前WIP和全部失败诊断。
- 已实现 G2-LAYOUT/FONT/BUILD/END/EXP/MONEY/REG/LAY 已定值修正；完整suite 22 jobs/0 failures、source_unchanged=true，0契约diff。targeted camera567/0、A1 1026/0、art337/0；B04 214/3与基线相同，未关闭。
- 156页面图+153地形图已生成，309哈希无差异；156+12审查索引、24张F01/F02对照、15组关键差异及8张执行者目视抽查记录齐全。不是全量独立视觉验收。
- A-01/A-03 1920@125/150 V/T/E已输出，仍75%，不扩COVER。8条既有地形安全边距blocked、600 fallback P2、r0 needs-PM保留。Windows/英文/真人首玩/公证/用户视觉批准及独立A3待验。
- 候选包：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g4_candidate/`。固定最终SHA git archive导出；7/7哈希匹配，ad-hoc签名验证exit0；导出及release冒烟exit0、两窗口probe各23/0、昼夜walkthrough各49/0，最终日志无ERROR。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-S1.md` §31。
- 证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g4/`；完整suite同级`suite-r3r9g4c/`；导出`evidence/ui-layout/r3-r9g4-export/`。
- 完成标记路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-R9g-4.done`。标记只代表执行交付，不代表独立验收。
- 下一步由非主要执行者锁最终SHA独立读取源码/证据并复验A3，再由统筹终验。未push/PR/merge；无独立验收、未宣布Ready。

- 提交确认：证据cbc212f74822e2e03d2135054799e5bd953e5c29；完成标记29580c05a70624e87451ca5437ccb7b26d4239de；done已写入并核实存在。产品SHA仍8a55224317a16254942b328dba9b38382a94f29a，后续两次提交仅报告/证据/完成标记。
