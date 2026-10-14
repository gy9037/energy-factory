# P5 视觉演示冻结记录（2026-10-14）

依据：
- 统筹【补充（用户战略转向）】：信息层批次做完并出新包后，demo 冻结；
- 统筹【F1 启动与你的会话安排】：收尾交付，并给出冻结所需元数据。

本文件只记录冻结对象和冻结时的状态，供正式版引用。它不是验收结论：冻结包 aa84450 已交 review，还没有经过 PM 复验和独立测试。

## 冻结对象
- 仓库：`https://github.com/gy9037/energy-factory.git`，分支 `feature/p5-visual-demo`。
- **冻结源码**：`aa8445074f7ba20f0dd9c42b14b3de0371353c80`，提交于 2026-10-14 12:52:03 +08:00，已推送。
  - 之后的提交只改 `docs/`：`git diff aa84450 HEAD -- . ':(exclude)docs'` 为空。
  - 证据提交：`29a274092e97e3d027b91d8fce2ed73d0926fa70`。本文件的提交见 `git log -- docs/verification/P5-FREEZE.md`。
- **分支状态**：
  - 没有 merge。在本文件提交之前，分支领先 `origin/main`（7e1c46b）34 个提交。
  - P4 分支头 `7efb25a` 是本分支的祖先，P5 在其上加了 18 个提交（同样计到本文件提交之前）。
- **没有打 tag**。是否打 tag 由统筹决定。

## 冻结包（只有 macOS）
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-aa84450.zip`
  - 65594939 字节，sha256 `5147b7cad1bb9df28237df145f5eb5327db8038c8b7fa62d99a988a87ce40360`。
- 解包：同目录 `p5-fixed-aa84450/Energy Factory P4.app`。
  - 可执行文件 187121136 字节，sha256 `6395904d76a4797cabc6b3ea33c2f066ace6376f4ee507c2061be4972d48d073`；
  - pck 407136 字节，sha256 `42bd8bed723a851995dabe00b7274a9430c4992f42af01978b64d1390a87138b`。
- 标识：
  - 应用名和窗口标题 “Energy Factory P4”；
  - bundle id `org.energylab.energyfactoryp0`；
  - user 目录名 `EnergyFactoryP4`（`project.godot` 中 `custom_user_dir_name`）。
- 构建：
  - 引擎 Godot 4.7.2.stable.official.ed1daf0bf，编辑器 sha256 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`；
  - 模板 `macos.zip`，sha256 `88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792`；
  - 预设 “macOS”，debug，ad-hoc 签名，未公证。
- 重建入口：`evidence/info1/run-20261014T0452Z/build/export.sh`。它在 `git archive aa84450` 的副本上导出，使用隔离 HOME。
  - 同源两次导出时，6 个 .scn 会有导出不确定性（r2pkg 已记录），所以重建出的 zip sha 不保证相同。
- **Windows**：P5 没有 Windows 包。`builds/windows/` 下只有 P1–P4 的产物。

## 已被取代的 P5 包（保留，没有改动）
2026-10-14 重新计算了 zip sha256，都与记录相同：

| 包 | zip sha256 | 记录位置 |
|---|---|---|
| f4e899a | `cfeaa06d90e3a54c1806e6a5a95f3d716fa58deea8be4d7429f904f0d807cefd` | evidence/e1/run-20261012T1056Z |
| 351e7fc | `9a1240d021638bdd8d1ce89af569be166c8bb7fe2698357d9c5d95c90a5fdc14` | evidence/e1/run-20261012T1543Z |
| f54e9fd | `2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5` | evidence/pfix/run-20261013T1142Z |
| 9b67fd8 | `5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5` | evidence/r2pkg/run-20261013T1835Z |
| 7d7278b | `8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732` | evidence/r2v2/run-20261013T1938Z |

## 存档与默认目录（供 FT-02 参考的事实）
- P5 沿用 P4 的存档格式（schema5 / energy-factory-p4，见 P5.md「边界」）。
- 对比 P4 分支头 7efb25a：P5 没有改 p1–p4 model、p3/p4 session、p3_store、save_store、simulation。
  - `project.godot` 只改了两处：`main_scene`（p4 → p5）和 viewport（1200×800 → 1280×720）。
  - 应用名和 user 目录名没有改。
- **共用默认目录**：不带 `--verification-dir` 运行时，P5 与 P4 共用 `~/Library/Application Support/EnergyFactoryP4`。
  - P5 的所有验证都在独立的 `/tmp` 目录中进行。
  - 该默认目录只用 stat 取过元数据，从没有读写内容。到 info1 轮提交前，元数据都与基线逐行相同（39 行）。这不是内容证明。

## 冻结时的验证状态
- 在冻结包的 pck 上做了无头运行（evidence/info1/run-20261014T0452Z/RUN-TABLE.txt）：

  | runner | 结果 |
  |---|---|
  | p5_info_runner | 35/0 |
  | INFO-OPS-ALERT | 5/0 |
  | INFO-GLYPHS | 4/0 |
  | ui | 38/0 |
  | d1 | 44/0 |
  | theme | 30/1 |

  - theme 的唯一失败是 D5 `override_not_persisted`：pck 内只有 .gdc，与 r2v2 相同；源码运行为 31/0。
- 冻结包上没有做的：
  - 有窗口的检查全部没做：E1-00/01/02、E1-05 完整驱动、E1-06/08、E1-CMP、R2V2-A6A7、R2B-A6A7；
  - 400 宽侧栏下的截图，以及 125 / 150% 截图；
  - 真实鼠标 / 键盘输入，即 M 项。
  - 上面的有窗口驱动在 7d7278b 包上（r2v2）都是 0 失败。信息层批次把侧栏改宽了 40 px，所以要在冻结包上重跑才算覆盖。
- 已知限制（P5.md「已知限制」）：
  - 早期有告警时，运营页要在侧栏内滚动，需要 / 可用为 507 / 387–450；
  - 设备页的一个组合需要 537 / 520。

## 不在冻结包内（转正式版）
- U-10 单体升级、U-01、U-02、U-05：按统筹补充转正式版，冻结包里没有做。

## 工作树中不属于冻结的内容
以下三项未跟踪，从不提交：
- `.tools`：符号链接，指向 `../energy-factory/.tools`，内含引擎和模板；
- `tests/existing_volume_probe.gd.uid`；
- `tests/online_volume_probe.gd.uid`。

## 核对方法
- 核包：对 zip、可执行文件、pck 执行 `shasum -a 256`，与上面的值比对。
- 核证据：在 `evidence/info1/run-20261014T0452Z/` 内执行 `shasum -a 256 -c INDEX-SHA256SUMS.txt`。
- 复跑：用 `evidence/info1/run-20261014T0452Z/drivers/info1.sh`，换新的 run-id 和证据目录。
