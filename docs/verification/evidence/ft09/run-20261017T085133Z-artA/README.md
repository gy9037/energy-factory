# FT09 美术接入批A：F01 v006 地表整图——接入者自测证据

运行目录：`run-20261017T085133Z-artA`。本目录是接入者自测，不是验收；观感是否接受由统筹核后呈现用户裁定。

## 1. 范围

- 接入：F01 v006 昼景整图（`assets/formal/fields/F01-v006/F01-whole-day.png`，SHA256 `e3e0abe2…af9f28`）在地图矩形内整张绘制，取代 B01 v004 逐格地表组件。登记见 `docs/formal-art/README.md` 批A节与 `docs/formal-art/fields-import-record.json`。
- 未接入：切片、SVG、tile-index、占格叠层、候选 mask、夜景（未交付）。
- 合同未改：FT-01 v1.0.0 `fields.json`（F01 mask、E1/E2 分区与价格）与显示名“平原试验站”。美术候选 mask 与合同的逐格差异见 `docs/formal-art/F01-v006-mask-diff.md` 与本目录 `mask-diff.json`。

## 2. 固定输入

| 项 | 值 |
| --- | --- |
| 基线提交 | `9427c9732bece2b361f64fef8ef558366811f46f`（两份快照均为该提交 `git archive`，断言与 HEAD 逐字节相同） |
| 快照选择 | `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal` |
| before | 基线原样（`source-before/`，不提交） |
| after | 基线 + 批A覆盖（`source-after/`，不提交）：`src/formal/ui/field_view.gd` `49062e8f…`、`src/formal/ui/field_art.gd` `97b14046…`、PNG `e3e0abe2…`、PNG `.import` |
| PNG `.import` | `fixed-input.json` 记的是导入前模板 `cb7a386d…`；`import after` 后被引擎改写为 `d74a1f07…`（`import-after-tree-diff.json` 的 `changed`/`png_import`），并拷回工作树。快照清单在导入后生成，after 侧截图与回归都跑在 `d74a1f07…` 上，提交的也是它 |
| SVG 纹理缓存 | 198/198 按源 MD5 绑定进两份快照（`import-cache-binding.json`），无脚本缓存 |
| 引擎 | Godot 4.7.2-stable（固定 `.tools` 副本，SHA256 `c7cccbf8…`），gl_compatibility，Apple M1 Max，Metal 4.1；扫屏时 vsync 关 |
| 驱动 | `drivers/artA_run.py`（`0900bed1…`，各运行同一版本）、`drivers/artA_shots.gd`（`7a78f82f…`，终版两次截图运行所用）、`drivers/launch_guard.py`（取自 3dc7983）、`drivers/artA_maskdiff.py` |

## 3. 隔离与纪律

- 每次引擎运行都在 sandbox-exec 下：子进程不可读写 HOME（本目录与只读引擎除外）、不可写两个默认存档根、不可写快照（导入步骤只放开被导入的那份）。HOME 读写探针 `home-canary.json`：读、写都被拒，探针文件前后哈希不变。
- 导入步骤 `HOME=<本目录>/import-home-<side>`，编辑器设置与文档缓存落在本目录内（文件清单见 `import-*-tree-diff.json` 的 `home_files`）。
- 每次运行前后进程闸门（27 个 `*process-gate.json`）全部 clear，同一时刻只跑一个引擎，结束时 0 个引擎实例。
- 默认存档目录元数据比对（不读内容）：两次导入与 11 次截图/回归运行前后全部一致。11 次截图/回归运行后，快照对导入后清单逐文件一致（`*-input-integrity.json`）。

## 4. 运行清单（按时间顺序）

| 标签 | 侧 | 内容 | 结果 | 检查/失败 | 耗时 s | 说明 |
| --- | --- | --- | --- | ---: | ---: | --- |
| prepare | — | 两份快照、缓存绑定、sandbox 配置、HOME 探针、默认目录基线 | 完成 | — | — | 不启动引擎 |
| import-before | before | `--headless --import` | PASS | — | 13.3 | 只新增 `.uid`，无其他改动 |
| import-after | after | `--headless --import` | PASS | — | 8.5 | 唯一改动为 PNG `.import`；新增该 PNG 的 ctex（`49ff0915…`）；默认目录一致 |
| shots-before | before | 窗口截图 | **NOT PASS（作废）** | 67/3 | 11.8 | 驱动 `8f985332…` 期望会话状态 `running`，产品实际为 `ready`（运行中）；属驱动期望写错，修正后重跑 |
| shots-before-2 | before | 窗口截图 | PASS（作废） | 67/0 | 8.5 | 驱动 `0f38a52d…`；缺 E1 世界 1920×1080 截图，由 before-3 取代 |
| shots-after | after | 窗口截图 + 对比 before-2 | PASS（作废） | 292/0 | 10.5 | 驱动 `0f38a52d…`；由 after-2 取代 |
| **shots-before-3** | before | 窗口截图 | **PASS** | 79/0 | 9.2 | 终版 |
| **shots-after-2** | after | 窗口截图 + 对比 before-3 | **PASS** | 338/0 | 10.2 | 终版，含 `compare/` 12 张左右对比图 |
| reg-ft05 | after | `tests/formal/ft05_runner.gd` | PASS | 2629/0 | 69.4 | |
| reg-ft03m | after | `ft03_model_runner.gd` | PASS | 397/0 | 14.6 | stderr 仅声明的一行（t09 故意喂非 JSON 存档的解析错误，同 IR-03） |
| reg-ft04m | after | `ft04_model_runner.gd` | PASS | 258/0 | 16.4 | |
| reg-ft04s | after | `ft04_session_runner.gd` | PASS | 176/0 | 10.7 | |
| reg-m1 | after | `m1_runner.gd` | PASS | 754/0 | 4.7 | |
| reg-m1fb | after | `m1_feedback_runner.gd` | PASS | 71/0 | 1.6 | |

作废运行原样保留结果，不删改。作废运行所用两个早期驱动版本未单独存档；与终版的差别仅为：会话状态期望改为 `ready`、“截图清单一致”改为比较排序后的键、变量改名 `seed`→`seed_dir`、新增 E1 世界 1920×1080 75% 三张截图（日/建造/夜）。

截图走 SubViewport 通道（窗口模式引擎，不注入输入事件），不是系统级窗口截屏。

## 5. 观感对比（看这里）

`shots-after-2/compare/` 下每张图左为 before、右为 after，同一世界、同一视口、同一缩放：

| 文件 | 内容 |
| --- | --- |
| `fhd-d075-before-left-after-right.png` | 1920×1080，75%，昼，开局世界（整张地图可见）；对比图缩放 2/3 |
| `fhd-d075-build-before-left-after-right.png` | 同上，建造模式（显示可建/禁建标记） |
| `fhd-n075-before-left-after-right.png` | 同上，夜间主题 |
| `e1-fhd-d075-before-left-after-right.png` | 1920×1080，75%，昼，已购 E1、K5 建 G1、E11 建 C1 的世界；缩放 2/3 |
| `e1-fhd-d075-build-before-left-after-right.png` | 同上，建造模式 |
| `e1-fhd-n075-before-left-after-right.png` | 同上，夜间主题 |
| `d100-before-left-after-right.png` | 1280×720，100%，昼，开局世界；原尺寸 |
| `d100-build-before-left-after-right.png` | 同上，建造模式 |
| `d150-before-left-after-right.png` | 1280×720，150%，昼 |
| `n100-before-left-after-right.png` | 1280×720，100%，夜 |
| `e1-d100-before-left-after-right.png` | 1280×720，100%，昼，E1 世界 |
| `e1-d100-build-before-left-after-right.png` | 同上，建造模式 |

单张截图在 `shots-before-3/screens/` 与 `shots-after-2/screens/`（各 23 张，同名一一对应）。对比图哈希记在 `shots-after-2/result.json` 的 `records.composites`。

## 6. 数据（全部来自 `shots-before-3/result.json` 与 `shots-after-2/result.json`）

### 6.1 画面变化只在地图视口内

23 张截图逐张：地图视口外的像素前后**完全相同**；视口内 RMS 昼景 9.0–24.1、夜景 58.3–84.1（夜间照用昼景整图，比旧夜景地表亮得多，见 §7）。

### 6.2 整图与格子对齐（1920×1080 75%）

把截图中某格裁出，与源 PNG 对应 100×75 格（缩放到绘制尺寸）比 RMS，以其右邻、下邻格为对照：

| 格 | 本格 | 右邻 | 下邻 |
| --- | ---: | ---: | ---: |
| A5 | 5.86 | 21.96 | 5.86 |
| A8 | 7.54 | 8.59 | 11.61 |
| D1 | 8.41 | 11.66 | 18.26 |
| F1 | 8.80 | 13.93 | 15.92 |
| O3 | 1.89 | 19.44 | 28.42 |
| P8 | 7.08 | 7.49 | 18.36 |

六格本格 RMS 都低于两个邻格。A5 与下邻 A6 只差 0.01（两格都是相近草地，对照区分力弱），A8、P8 的右邻差距也小；区分力最强的是 O3。

### 6.3 合同行为不变

两份世界（开局、E1）各 6 个探针格，before/after 的地块状态、建造拒绝理由、悬停文字**逐字相同**：

- A5、C11（合同岩石，画面为草地）：`terrain`，拒绝理由 `TERRAIN`，建造模式悬停“地形（不可建）”。
- K5（画面为河道）、E11（画面为聚落）：开局为未购 F01-E1；E1 世界中已购并分别建有 #9 G1、#10 C1，悬停“草地 · #9 G1”/“草地 · #10 C1”。
- C3（开局 #1 G1）、J10（开局空地）：可建。

### 6.4 代价

整图纹理：CompressedTexture2D 1600×900，RGBA8，10 级 mipmap，含 mipmap 5,759,568 字节；忽略缓存重载 26.0/16.1/17.2 ms。

| 场景 | 启动 ms 前→后 | 首帧 ms 前→后 | 首帧后纹理内存增量 MB 前→后 |
|---|---|---|---|
| base-1280 | 18.3 → 62.3 | 100.9 → 145.7 | 6.5 → 11.7 |
| base-1920 | 15.4 → 31.5 | 46.2 → 75.7 | 5.8 → 10.9 |
| e1-1280 | 16.2 → 31.6 | 53.2 → 76.7 | 5.5 → 10.7 |
| e1-1920 | 15.4 → 32.3 | 44.3 → 58.8 | 5.8 → 10.9 |

base-1280 是进程内第一个场景，包含整图首次加载。单帧截图时纹理内存约 +5.1 MB（如 d100 21.6→26.7 MB，fhd-d075 30.8→35.9 MB）。

平移扫屏（每档 140 帧，每帧平移 24 px，vsync 关）：

| 扫屏 | draw calls 均值 前→后 | 帧间隔 均值/p95/max ms 前 | 后 | 视口渲染 cpu+gpu 均值/max ms 前 | 后 |
|---|---|---|---|---|---|
| d075 | 469 → 235 | 4.50/6.99/49.9 | 3.55/5.54/43.6 | 1.80/29.4 | 1.13/28.8 |
| d075-build | 625 → 434 | 4.67/6.90/7.9 | 3.53/5.21/6.4 | 2.27/3.0 | 1.65/2.8 |
| d100 | 384 → 234 | 3.07/5.59/6.5 | 2.22/4.14/6.0 | 1.25/1.8 | 0.82/1.0 |
| d100-build | 502 → 390 | 3.97/6.37/8.6 | 3.46/5.55/13.8 | 1.80/2.2 | 1.47/2.4 |
| d125 | 339 → 226 | 2.78/5.05/6.6 | 2.22/4.22/5.5 | 1.14/1.6 | 0.81/1.1 |
| d125-build | 436 → 360 | 3.50/5.53/8.2 | 3.23/5.45/6.3 | 1.55/1.9 | 1.39/3.5 |
| d150 | 298 → 224 | 2.45/4.76/5.8 | 2.22/4.56/8.0 | 0.99/1.3 | 0.80/1.1 |
| d150-build | 374 → 328 | 3.03/4.93/8.4 | 2.74/5.11/6.5 | 1.31/1.7 | 1.20/3.2 |

8 档的 draw calls 均值与帧间隔均值在 after 侧都下降（不再逐格画地表组件）。单帧最大值：两侧第一档 d075 都有一帧 40+ ms 尖峰（前 49.9／后 43.6）；after 侧高于 before 的有帧间隔 d100-build 13.8 对 8.6、d150 8.0 对 5.8，视口渲染 d100-build 2.4 对 2.2、d125-build 3.5 对 1.9、d150-build 3.2 对 1.7。单次测量，不作上界。

## 7. 如实披露

1. 夜间：v006 未交付夜景，夜间主题照用昼景整图，不加滤镜或自制夜景；建筑、状态图标、网格叠层仍按昼/夜变体绘制。见 `n100`、`fhd-n075`、`e1-fhd-n075` 对比图。
2. 占格不一致：候选 mask 未采纳，合同不变。41 格合同可建而画面是河/林/聚落/起伏（可购买、可建造，设备压在河道等画面上，悬停写“草地”）；28 格合同岩石而画面是草地（建造模式显示红 ✗，悬停“地形（不可建）”）。当前产品为 mask 差异说明中的方案 C 状态；A/B/C 由统筹/用户裁定，接入者不选。
3. 名称：美术包写“田野小镇”，产品仍为合同名“平原试验站”。
4. 切片未导入（整图模式，二者不并用）；SVG/tile-index 只作来源，哈希登记。
5. 启动与首帧变慢、纹理内存约 +5 MB，数值见 §6.4。
6. 导入步骤在快照内生成的 `.uid` 不提交（惯例）；工作树内未新增 `field_art.gd.uid`。
7. 作废的三次截图运行见 §4，结果保留；其截图与对比图不入库（见 §8）。

## 8. 复现（从工作树根执行）

```sh
E=docs/verification/evidence/ft09/run-20261017T085133Z-artA
python3 -B $E/drivers/artA_run.py prepare
python3 -B $E/drivers/artA_run.py import before
python3 -B $E/drivers/artA_run.py import after
python3 -B $E/drivers/artA_run.py run shots-before-3 before shots
python3 -B $E/drivers/artA_run.py run shots-after-2 after shots "--compare=$(pwd)/$E/shots-before-3"
for k in ft05 ft03m ft04m ft04s m1 m1fb; do python3 -B $E/drivers/artA_run.py run reg-$k after $k; done
python3 -B $E/drivers/artA_maskdiff.py
python3 -B docs/formal-art/field_import.py ../../research --check
```

## 9. 提交范围

- 提交：本目录根文件、`drivers/`、`mask-diff.json`、两次导入与全部回归的子目录、终版 `shots-before-3/` 与 `shots-after-2/` 全部内容、三次作废截图运行的根文件与 `result.json`/`save/`/`scratch/`。
- 不提交（本地保留）：
  - `source-before/`、`source-after/` 快照，可由 9427c97 加 §2 覆盖文件复现；
  - `import-home-before/`、`import-home-after/` 编辑器设置与文档缓存（引擎生成，文件清单见 tree-diff）；
  - 三次作废截图运行的 `screens/`、`compare/` PNG（约 17 MB，内容由终版取代）；
  - `reg-ft03m/scratch/links/` 下 10 个符号链接（K-18 链接拦截用例的夹具，指向本机绝对路径；同 IR-03，只提交其中的普通文件）；
  - `__pycache__`、`.uid`。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`。未提交的作废 PNG 与 import-home 文件的 sha256 见 `LOCAL-ONLY-SHA256SUMS`（快照目录不列）。
