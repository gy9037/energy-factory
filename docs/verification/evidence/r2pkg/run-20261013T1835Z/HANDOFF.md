# 交接：P5 第二轮统一包（A1–A7），源 9b67fd8，run-20261013T1835Z

本文件是任务记录和交接，供产品角色验收和独立测试会话复验。它不是验收结论。锁定细节见同目录 LOCK.md。

## 对象
- 源：feature/p5-visual-demo @ `9b67fd841f072318f7866afb959be032028fd194`，导出时与 origin 一致。
- 包：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-9b67fd8.zip`
  - zip sha256 `5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5`，65586309 字节；
  - 已解包：同目录 `p5-fixed-9b67fd8/`；
  - 可执行文件 sha256 `99eddbf5154c949338a6e0b6be95e9bcfa4ed056b677f585799b5bcd24a3bed8`；
  - pck sha256 `dd4b7af17142bcafbc3dd0cf8a793b4e735baf1c5aa2b7e5d1049a83edde94de`；
  - Godot 4.7.2.stable.official.ed1daf0bf，debug，ad-hoc 签名，未公证。
- 证据根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/r2pkg/run-20261013T1835Z/`
  - 全部文件的 sha256 见 INDEX-SHA256SUMS.txt（在证据根内执行 `shasum -a 256 -c INDEX-SHA256SUMS.txt` 可核）。
- 旧对象未动：
  - f54e9fd 包 zip 重算仍为 `2ec4d1af…`；
  - evidence/e1、pfix、r2、r2b 下的文件都没有改。

## 已做
1. **出包**
   - 在 `git archive 9b67fd8` 的副本上导出，使用隔离 HOME。完整 argv 和日志在 build/。
   - 导出日志 0 个 error/warning。
2. **边界核对**（build/source-boundary.txt，以及 LOCK.md 中“pck 与 f54e9fd 包的差异”一节）
   - 自 f54e9fd 以来，docs/ 以外只改了 src/p5_main.gd、src/p5_view.gd、tests/p5_d1_runner.gd。
   - 以下各项 0 改动：资产、p1–p4 模型 / 规则、store、session、simulation、存档 schema、project.godot、导出预设。
   - pck 内容实际变化的只有 p5_main.gdc 和 p5_view.gdc。其余 8 项差异是导出不确定性（6 个 .scn），以及同条目不同顺序的缓存（2 项）。
   - 可执行文件去掉签名后与 f54e9fd 逐字节相同。
3. **16 次运行**（RUN-LOG.txt、RUN-TABLE.txt），沿用 pfix 的同组运行，另加 R2B-A6A7 矩阵：
   - 以 r2b 驱动或锁定驱动为准的运行全部通过，ui、d1 也通过。
   - 4 次 exit 1 都在预期内：
     - 3 次是锁定 v2 对照：E1-06 4 项、E1-08 3 项、E1-CMP 13 项。失败的检查名与 r2b 在 64b8219 上的结果逐项相同（COMPARE-r2b-check-names.txt）。
     - 1 次是 theme runner 的 D5（`override_not_persisted`，pck 内只有 .gdc）。
   - R-01 补例 expire233 在 100/125/150% 下均为 PASS。
4. **默认目录边界**
   - 导出前后、每次运行前后，`~/Library/Application Support/EnergyFactoryP4` 的元数据（名称|大小|mtime，含目录自身和子目录，39 行）都逐行相同。没有读取其内容。
   - 这只能证明元数据相同，不能证明内容相同。
   - E0 的措辞按 evidence/pfix/ADDENDUM-E0-2026-10-14.md。
5. **规格同步**
   - 改了 `research/RI-P5-A-spec-draft.md`：§3.1 详情顺序；§4 无自然冷却、残热和阈值；§5.1 场地合计和 SCALE1000；revision 改为“已保存 · HH:MM:SS”，加 tooltip“保存版本N”；§5.2 A6 结果卡。文末加了“2026-10-14 A1–A7 PM裁定同步”一节。
   - 所有改动都写在原行内，没有增删行，既有的行号引用仍然有效。文案已与 9b67fd8 的实际字符串核对。
   - 版本号仍为 v0.9。sha256 由 `eb91b65c…8b17` 变为 `5fa437a7874669fc773eb6df7477d8763a519b8430564d22f1ea3ce9d64ba29c`。
   - 记录见 SPEC-SYNC-aspec.txt。§2 的 token 没有改：只读复核 16 个 token，与 B tokens.json 0 不一致。B 生成器没有重跑。

## 未做（按边界或另派）
- 没有做真实鼠标 / 键盘输入：所有交互都是 T2 合成输入，或模板二进制无输入。M-01～M-05 归用户。
- 第二轮复测没有启动，由统筹另派。
- 没有做 O2 / O3 / C1 的验证。
- 没有重建 Windows 包。
- 以下项没有动：B7 / P2 改法、正式 A-02 多格 / 尺寸、美术资源。
- 需要人看的项：A5 在 150% 下的文字宽度、A6 结果卡的观感。驱动只给了测量值和截图。
- 以下文档仍引用旧的 A 规格 hash `eb91b65c`，属于当时的引用，本次没有改：
  - P5.md:4；
  - B 稿 theme-spec.md:10 和 resources.md:48，以及 tokens.json.aSpecSync。
  - 改 B 稿需要重跑生成器（会重写资产），或者手改生成记录。按“不动美术资源”的边界没有做。
- P5-E1.md:277 中“已保存 · 第 36 版”是 351e7fc 那一轮的历史观察，没有改。

## 需统筹 / PM 定的点
1. `research/2026-10-13-A1A5-pm-review.md:12` 写“E0默认目录mtime偏差仍以LOCK原记录为准”。但 pfix LOCK 中“三个子目录未变”一句已由 ADDENDUM-E0-2026-10-14 撤回，两处说法不一致。这是 PM 记录，我没有改。
2. 规格同步的归属不一致：A1A5 复核第 29 行写“PM后续同步，当前不改”，本次派工交给了我执行。规格改动请 PM 复核。
3. A4 确认框的文案，用的是按真实规则单步判断的分支措辞，没有逐字采用复核建议句，口径相同。已在规格中注明。
4. r2b 的观察，本包仍然存在，都不在 A1–A7 范围内，没有改：
   - 结算中忙碌卡的进度一直显示 0；
   - 结果卡弹出时，底栏残留“…已保存 revision 3”提示；
   - r2b_a6a7.gd 第 23 行注释过时。
   - 见 evidence/r2b/run-20261013T1535Z/README.md 的 Observations 一节。
5. r2 记录的已知限制，本包未变（evidence/r2/run-20261013T1426Z/README.md 的 Known limits 一节）：
   - 150% 页顶时，模式行在状态条下；
   - 紧凑模式行不显示扩建价格；
   - 一个超温分支只有 fixture 能触发。

## 复验入口
- 核包：`shasum -a 256` zip、可执行文件、pck，与上面的值比对。
- 驱动重跑：用 drivers/r2pkg.sh（用法见文件头）。
  - 它会拒绝复用 `/tmp/r2pkg-run-20261013T1835Z/<case>/<label>`，结果写回本证据根。
  - 独立复验应换新的 run-id 和证据目录，不要覆盖本目录。
- 人工启动：参数同 `research/2026-10-13-P5-M-test-launch-cheatsheet.md`，只把 APP 改为 `…/builds/macos/p5-fixed-9b67fd8/Energy Factory P4.app`。
  - 不带 `--verification-dir` 运行时，会与 P4 共用默认目录 EnergyFactoryP4（P5.md:12）。

## review 与提交状态
- 状态：已交 review。待产品角色验收，再由独立测试会话复验。实现者没有自行验收，也没有关闭任务。
- 提交：本证据目录（含本文件）提交到 feature/p5-visual-demo，提交 hash 见回报和 `git log -- docs/verification/evidence/r2pkg`。
  - 源码在本轮没有新提交，包的源就是 9b67fd8。
- `research/RI-P5-A-spec-draft.md` 不在 git 仓库内，规格同步没有 commit，以 SPEC-SYNC-aspec.txt 中的 hash 为准。
