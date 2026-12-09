# R9g7 Noto最小隔离Godot验证

状态：review；R9g6固定交付后已实际完成隔离实验，确认tight字重轴/行高/金额压力失败，交非参与者审查；未批准产品字体接入。唯一执行者沿用原term_566c9813-01ee-409c-8ac3-2c7a5a4106c4/session01a1a071-9775-7920-99bb-616047351bf3。统筹thread01a1a640-708b-7523-b70d-ee432f591134。不是第二主要实现线。

先完成R9g6修复及新固定源码/测试交付检查点；在其当前候选之外单独实验，不将字体混进未固定返修。A3持有GUI时不启动Godot，包括headless/import。实际接受需回写模型/session/时间/参与关系与读源证据；有序执行两个任务，不仅空等。

先读R/P规则、decisions/2026-11-03-r9g2-cover-and-600font.md、research/2026-10-30-ui-design-pack/r9d6-font-preflight.md、research/2026-11-04-r9d6-font-independent-review.md尤其§4，以及字体任务统筹终复核。候选准备经独立预审与统筹终复核通过，仅授权最小隔离实验，不改P现用fallback或全局Theme，不改release，不push/PR/merge/发布。

实验新目录research/2026-10-30-ui-design-pack/font-isolation-r9g7/，报告research/2026-10-30-ui-design-pack/r9g7-font-isolation.md。允许新建最小Godot项目、复制未改Noto原件与完整OFL（hash a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da），核现用4.7.2与模板hash，不安装系统字体/改二进制/子集化。

按独立报告§4完整有限范围：显式400/600真实轴与默认100负对照、embolden=0、字体glyph/实际资源；嵌套现有tight不丢wght；Label/Button/RichTextLabel/连续两行，13/14/16/18/20/24字号与适用21/24/26/28/32框，plain/tight的最小高、baseline、墨迹、advance及相邻重叠；72/104/168按钮与LAY320金额预算，保留超6.5压力负例，不冒充真实余额上限；隔离导出后实际核字体与许可入包、无系统依赖、400/600有效、PCK/缓存/加载成本。Windows只准备包，未实跑不记通过。

不可缩字/裁字/改行框/追加负行距掩盖问题，不改经济/content/占地/存档。真失败保留并交具体字符串/rect/原始度量给原设计/独立审查；同一执行者不自验。小实验通过仅为产品接入评估输入，后续全局接入还需新任务/固定SHA/产品全矩阵与独立验收。

交review并提供源码/输入字体/hash/argv/exit/原始结果及实际目视截图、完成/未做/阻塞。由未参与执行的审查者先审，再统筹终复核；字体发布门槛及用户最终批准保持开放。

## 实际接受 — 2026-11-04T22:14:49.196507+08:00

本人唯一产品执行者Codex gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3，参与R9g6实现，故不作为其独立审查者；本字体实验亦交非参与者审查。已读本任务、11-03决定、R9d6候选/独立报告§4及统筹终复核，实际输入hash a3041811…；不将研究通过当Godot通过。优先完成R9g6追加返修/固定SHA/full suite/新包交付检查点与Windows/perf，之后在font-isolation-r9g7新目录验证Noto真实400/600和默认100负对照、既有tight、多控件/多行/窄预算/隔离导出。未替换P字体、未运行实验，原fallback保持。

## 实际实验开始 2026-11-05T08:43:49.942074+08:00

R9g6已达到新固定源码及交付检查点。现同一执行者在font-isolation-r9g7独立目录运行原Noto/完整OFL实验，原件hash已核；产品fallback/release不改。实际命令python3 /private/tmp/r3s1/r9g7-run.py，逐作业PID/argv/exit写本目录。

## 本人实际执行交付 review — 2026-11-05T08:53:06.030821+08:00

实际model gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3。原实验08:43:49开始，全部子运行exit0；264原控件测量中93项嵌套tight轴丢失、96项plain最小高超框，不能把退出码0算字体通过。补充显式400/600的LAY原生渲染/PCK复验：压力金额总327超320达7px（预审6.5结果保留），六控件最小高27超26。原失败/原图未覆盖，默认100负对照未删；未修/替产品fallback。

报告绝对路径 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9g7-font-isolation.md；源码/输入hash/argv/PID/exit/raw/18张PNG/分析/Windows交叉导出在 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/font-isolation-r9g7，总入口review-verification.json、findings.json。18图hash已核；实际目视4张明确列在executor-visual-check.json，不冒充全图独立审查。原PCK plain400/600真实轴与字体/OFL字节核验通过；Windows仅交叉导出，未实跑。

产品固定源码/tests仍9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b，HEAD为R9g6文档提交f1e1ae231a6a34832267f75011767ae89e5b4b4c；候选15文件hash复核一致，无本轮产品commit/PR/push/merge/发布。未动经济/content/占地/存档/原字体二进制，未安装系统字体。GUI08:49:57本人明确释放，full ps无引擎、home无lock；仅静态交付，无待审批命令。

下一步由未参与者审查本报告真实失败并交原设计评估，真实400/600 tight修复及产品接入需新受控任务；不扩大本隔离实验、不自行验收关闭。COVER/字体发布/Windows等门槛仍开。
