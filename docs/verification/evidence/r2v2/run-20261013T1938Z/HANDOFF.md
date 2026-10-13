# 交接：P5 v2 包（PM 验收 §4 两处定点返修），源 7d7278b，run-20261013T1938Z

本文件是任务记录和交接，供产品角色复验和独立测试会话复验，不是验收结论。锁定细节见同目录 LOCK.md。

## 对象
- 源：feature/p5-visual-demo @ `7d7278b148ee584c75526183936f1e6daa8fb58c`，已推送，导出时与 origin 一致。
- 包：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-7d7278b.zip`
  - zip sha256 `8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732`，65586435 字节；
  - 已解包到同目录 `p5-fixed-7d7278b/`；
  - 可执行文件 sha256 `d5edca04e5bd4cc07c0e2f3c65851805602b936d2d426be35f665fbc8002d4dd`；
  - pck sha256 `82f620a548f024f2ccb7dd848d1cc155159b6b4806bbd20a751dfe16d89d0a5b`；
  - Godot 4.7.2.stable.official.ed1daf0bf，debug，ad-hoc 签名，未公证。
- 证据根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/r2v2/run-20261013T1938Z/`
  - 全部文件的 sha256 见 INDEX-SHA256SUMS.txt。在证据根内执行 `shasum -a 256 -c INDEX-SHA256SUMS.txt` 可核。
- 旧对象未动，只做了只读校验（build/old-packages-check.txt）：
  - 9b67fd8 zip 仍为 `5d507838…`，p5-fixed-9b67fd8/ 的成员 manifest 与 r2pkg 记录逐项相同；
  - f54e9fd zip 仍为 `2ec4d1af…`；
  - evidence/e1、pfix、r2、r2b、r2pkg 下的文件都没有改。

## 已做
1. **两处返修**：只改了 `src/p5_main.gd`（+14/−5），提交为 7d7278b。
   - 返修1：忙碌卡的文本和 bar 每次 refresh（即每泵一次后）按当前 `settlement.processed/steps` 更新。
   - 返修2：最后一泵提交后的同一帧立即同步页脚。普通提示不再保留“正在结算 / 暂不可用 / revision”；保存失败和技术详情优先。
   - 没有改 pump、上限、时钟、存档、结算结果，也没有改 p3/p4 model、session、store。
2. **新驱动 drivers/r2v2_a6a7.gd**：r2b 矩阵驱动的新版本，保留原有 341 项，另加 238 项，共 579 项。
   - 返修1：每泵或每帧取样。检查从 0 开始、多批非 0、到完成，文本和 bar 与 job 一致，单调且 ≤ total；结果卡只在提交后出现。
   - 返修2：live 用例由产品自己的 `_process` 泵。按“最后结算帧 → 提交 → 结果首帧 / 下一帧 → 关闭”取页脚状态并截图。
     - 覆盖的分支：1 小时成功、写入失败、失败后真实点击“重试保存”再成功、启动 9 小时。
     - 缩放 100/125/150% 都覆盖。
3. **出包**：在 `git archive 7d7278b` 的副本上导出，使用隔离 HOME，导出日志 0 个 error/warning。
   - pck 与 9b67fd8 相比，内容实际变化的只有 `src/p5_main.gdc`。其余 8 项差异是 6 个 .scn 的导出不确定性，以及 2 个同条目不同顺序的缓存。
   - 可执行文件去掉签名后与 9b67fd8 逐字节相同。
4. **14 次运行**（RUN-LOG.txt、RUN-TABLE.txt）：新驱动，加上 r2pkg 同组运行（不含 3 个锁定 v2 对照）。
   - R2V2-A6A7 为 579/0。E1-08 v3、E1-CMP r2b 及其他驱动和 runner 全部通过。
   - 唯一的 exit 1 是 theme runner 的 D5（`override_not_persisted`），与此前相同。
   - 结果值不变：卡片行与 R-01 共 28 项，在 r2pkg、本轮 R2B、本轮 R2V2 三处逐字相同（COMPARE-9b67fd8.txt）。
   - 用未改的 r2b 驱动直接对照 PM 引用的字段：
     - 第 3 泵时的忙碌文本：9b67fd8 为 “已处理0 / 28800秒”；7d7278b 为 “已处理214/213/223 / 28800秒”，bar 与之相同。
     - `launch_9h.running.at_open.notice`：由 “正在结算离线，操作暂不可用；已保存 revision 3” 变为空。
5. **默认目录边界**：导出前后、每次运行前后，`~/Library/Application Support/EnergyFactoryP4` 的元数据都逐行相同（39 行）。没有读取其内容。这只能证明元数据相同。

## 未做（按边界或另派）
- 没有做真实鼠标 / 键盘输入：所有交互都是 T2 合成输入，或模板二进制无输入。M-01～M-05 归用户。
- 没有重复整轮 P1–P4。没有做 O2 / O3 / C1 的验证，没有重建 Windows 包，没有动美术资源。
- 第二轮复测使用 9b67fd8 包，不在本派单内，本轮没有碰它。

## 需 PM / 统筹看的点
1. **revision 的去向**：可见处只剩页脚和状态条的 tooltip“保存版本 N”。
   - p3 的 `session.message` 仍为“已保存 revision N”。按约束不改 p3，P5 普通状态下不显示它；驱动日志里有记录。
2. **保存失败时的可见 notice 为空**：失败信息由以下几处承担：
   - 页脚“尚未保存 · 经营已暂停”（tooltip 为原因和技术详情）；
   - 告警条“尚未保存：经营已暂停。旧档保留，请重试保存或导出最后确认快照。”；
   - 按钮“重试保存”。
   - 这是 9b67fd8 起的 A7 显示，E1-08 v3 检查名不变且全过，本轮没有改。
3. **重试分支的 last_busy 截图不存在**（E1SHOT err=-1）：重试 job 为 0 秒，开启 process 后第一帧就完成了，没有结算中的帧。其忙碌状态只有第 0 个样本。
4. **返修2所说的“可见持续时长”**：本轮只断言新包在结果首帧和下一帧 notice 为空，没有回头量化旧包的停留时长。
5. **需人看**：忙碌卡进度和结果卡在 150% 下的观感，驱动只给了测量值和截图，例如 `R2V2-A6A7/t2_a6a7_v2_run1/out/r2v2_a6_s150_live_1h_last_busy.png`、`…_first_done.png`、`…_live_fail_first_done.png`。

## 复验入口
- 核包：对 zip、可执行文件、pck 计算 `shasum -a 256`，与上面的值比对。
- 驱动重跑：用 drivers/r2v2.sh（用法见文件头），返修1/2以 `drivers/r2v2_a6a7.gd` 为准。
  - 它会拒绝复用 `/tmp/r2v2-run-20261013T1938Z/<case>/<label>`，结果写回本证据根。
  - 独立复验应换新的 run-id 和证据目录，不要覆盖本目录。
- 人工启动：参数同 `research/2026-10-13-P5-M-test-launch-cheatsheet.md`，只把 APP 改为 `…/builds/macos/p5-fixed-7d7278b/Energy Factory P4.app`。
  - 不带 `--verification-dir` 运行时，会与 P4 共用默认目录 EnergyFactoryP4（P5.md:12）。

## review 与提交状态
- 状态：已交 review。下一步是 PM 产品复验，再接独立 Codex 测试链。实现者没有自行验收，没有关闭任务，没有 merge。
- 提交：
  - 源码：7d7278b，已推送；
  - 本证据目录（含本文件）提交到 feature/p5-visual-demo，提交 hash 见回报和 `git log -- docs/verification/evidence/r2v2`。
