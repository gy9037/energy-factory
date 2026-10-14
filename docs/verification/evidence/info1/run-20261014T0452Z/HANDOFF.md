# 交接：P5 信息层批次包（用户试玩反馈 P1），源 aa84450，run-20261014T0452Z

本文件是任务记录和交接，供产品角色复验和独立测试会话复验，不是验收结论。锁定细节见同目录 LOCK.md。

## 对象
- 源：feature/p5-visual-demo @ `aa8445074f7ba20f0dd9c42b14b3de0371353c80`，已推送，导出时与 origin 一致。
- 包：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-aa84450.zip`
  - zip sha256 `5147b7cad1bb9df28237df145f5eb5327db8038c8b7fa62d99a988a87ce40360`，65594939 字节；
  - 已解包到同目录 `p5-fixed-aa84450/`；
  - 可执行文件 sha256 `6395904d76a4797cabc6b3ea33c2f066ace6376f4ee507c2061be4972d48d073`；
  - pck sha256 `42bd8bed723a851995dabe00b7274a9430c4992f42af01978b64d1390a87138b`；
  - Godot 4.7.2.stable.official.ed1daf0bf，debug，ad-hoc 签名，未公证。
- 证据根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/info1/run-20261014T0452Z/`
  - 全部文件的 sha256 见 INDEX-SHA256SUMS.txt。在证据根内执行 `shasum -a 256 -c INDEX-SHA256SUMS.txt` 可核。
- 旧对象未动，只做了只读校验（build/old-packages-check.txt）：
  - 7d7278b、9b67fd8、f54e9fd 三个 zip 的 sha256 与各自出包时的记录相同；
  - p5-fixed-7d7278b/ 的成员 manifest 与 r2v2 的 build/package-manifest.txt 逐行相同（8 个文件）；
  - p5-fixed-7d7278b/、p5-fixed-9b67fd8/ 下没有比本轮 pre-export-state.txt 更新的文件；
  - evidence/e1、pfix、r2、r2b、r2pkg、r2v2 下的文件都没有改。

## 已做
1. **信息层六项**（U-10、U-04、U-09、U-07、U-08、U-03），提交为 aa84450。
   - 只改了 `src/p5_main.gd`（+125/−17）和 `src/p5_view.gd`（+116）；新增 `tests/p5_info_runner.gd`；P5.md 增加「信息层批次」。
   - 经营规则、model、session、store、存档格式都没有改。各项改法见 LOCK.md「各项改法」和 P5.md。
   - U-10 按 PM 口径做同类升级的范围和原因说明。单体升级不在本批（统筹补充：转正式版）。
   - 侧栏宽 360 → 400，并去掉「选中设备」标题。
2. **出包**：在 `git archive aa84450` 的副本上导出，使用隔离 HOME，导出日志 0 个 error/warning。
   - pck 与 7d7278b 相比，内容实际变化的只有 `src/p5_main.gdc` 和 `src/p5_view.gdc`。
   - 其余 8 项差异：6 个 .scn 的导出不确定性，以及 2 个同条目不同顺序的缓存（build/pck-cache-diff.txt）。
   - 可执行文件去掉签名后与 7d7278b 逐字节相同。
3. **字符串表**：用锁定生成器重新生成，共 631 条。与 7d7278b 相比去掉 9 条、新增 91 条，新增英文 0 条（STRINGS-delta-7d7278b.txt）。
4. **6 次无头运行**（RUN-LOG.txt、RUN-TABLE.txt），都在包的 pck 上：
   - INFO p5_info_runner：35/0，PASS/FAIL 行与提交前源码运行逐字节相同；
   - INFO-OPS-ALERT（本轮新驱动）：5/0；
   - INFO-GLYPHS（本轮新驱动，E1-05 的无头部分）：4/0；
   - E1-10：ui 38/0、d1 44/0、theme 30/1。唯一失败为 D5（`override_not_persisted`），与此前相同。
5. **默认目录边界**：导出前后、每次运行前后，`~/Library/Application Support/EnergyFactoryP4` 的元数据都逐行相同（39 行）。没有读取其内容。这只能证明元数据相同。

## 未做（按边界或另派）
- **有窗口的检查全部没做**（用户可能在本机试玩，本轮只跑无头）：
  - E1-00、E1-01 p5_layout_runner、E1-02；
  - E1-05 完整驱动、E1-06、E1-08、E1-CMP；
  - R2V2-A6A7、R2B-A6A7；
  - 400 宽侧栏下的有窗口测量和截图；
  - 125 / 150% 截图。
- 没有真实鼠标 / 键盘输入：所有交互都是 T2 合成调用。M 项归用户。
- U-10 单体升级、U-01、U-02、U-05 转正式版，本批没有做。demo 冻结后不再追加改动。

## 需 PM / 统筹看的点
1. **有告警时运营页要滚动**（已知限制，已写入 P5.md）。
   - 早期前置条件最长（5 条）。实测侧栏需要 / 可用：无告警 486 / 520；1 条告警 507 / 450；2 条 507 / 429；3 条 507 / 387。
   - 研究按钮始终在可视区内；前置列表开头几行可见，其余要滚动。每条前置也写在对应禁用按钮的 tooltip 里。
   - 是否接受，请 PM 判断。
2. **设备页的一个组合要滚动**：选中等级 1 储能柜，同时预览建造储能柜时，需要 537 / 520。
   - 预览在顶部，未滚动时完整可见（`u04_preview_in_view_with_longest_selection`）。
3. **有窗口的复验要补**：侧栏变宽 40 px，地图区相应变窄，有窗口的布局和紧凑检查要重跑才能确认。
   - 这些驱动在 r2v2 都是 0 失败。
   - P5.md 中 501 / 520 等数值仍是 360 宽时的有窗口实测。
   - 需要等用户不在本机试玩时安排。
4. **D5**：theme runner 在 pck 运行中固定失败 1 项（pck 内只有 .gdc），与 r2v2 相同；源码运行为 31/0。
5. **前置列表 144 → 165 px**：有告警时变高，是滚动条出现后标签宽由 368 变 360，多折了一行，文字不变。
   - 这一点只在源码副本上用临时探针看过，不作证据。
6. **需人看**：六项的措辞和版面观感。本轮只有无头测量值，没有截图。

## 复验入口
- 核包：对 zip、可执行文件、pck 计算 `shasum -a 256`，与上面的值比对。
- 驱动重跑：用 drivers/info1.sh（用法见文件头）。
  - 它会拒绝复用 `/tmp/info1-run-20261014T0452Z/<case>/<label>`，以及本证据根下已有的 `<case>/<label>`，结果写回本证据根。
  - 独立复验应换新的 run-id 和证据目录，不要覆盖本目录。
  - 本批六项以 `tests/p5_info_runner.gd` 为准；告警下的运营页看 `drivers/info_ops_alert.gd`；字形看 `drivers/info_glyphs.gd`（需带 `--strings=<本目录>/drivers/static_strings_aa84450.json`）。
- 人工启动：参数同 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-13-P5-M-test-launch-cheatsheet.md`，只把 APP 改为 `…/builds/macos/p5-fixed-aa84450/Energy Factory P4.app`。
  - 不带 `--verification-dir` 运行时，会与 P4 共用默认目录 EnergyFactoryP4。

## review 与提交状态
- 状态：已交 review。实现者没有自行验收，没有关闭任务，没有 merge。
- 提交：
  - 源码：aa84450，已推送；
  - 本证据目录（含本文件）和 P5.md 的证据指向，提交到 feature/p5-visual-demo。提交 hash 见回报和 `git log -- docs/verification/evidence/info1`。
