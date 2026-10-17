# FT09 美术接入批B：F02 v009 地表整图——接入者自测证据

运行目录：`run-20261017T100308Z-artB`。本目录是接入者自测，不是验收；观感是否接受由统筹核后呈现用户裁定。

**F02 现在玩家看不到。**产品主场景固定打开 F01（`formal_main.gd` 中 `var fid := "F01"`，无场地切换），新世界只启用 F01；F02 的启用归 FT-06。本目录所有 F02 画面都由测试驱动造出：夹具世界里把 F02 设为启用（`World.validate` 接受），开主场景前把 `fid` 设为 `"F02"`，未改产品代码。玩家要等 FT-06 才能看到本批画面。

## 1. 范围

- 接入：F02 v009 昼景整图（`assets/formal/fields/F02-v009/F02-whole-day.png`，2000×1200 RGB，SHA256 `f41553e1…5ad333`）在 F02 地图矩形内整张绘制，取代该场地的 B01 v004 逐格地表组件。方法、导入器、显示规则与批A相同；只在 `field_import.py` 的 `FIELDS` 里加了 F02，`src/formal/ui/field_art.gd` 由生成器重写（`WHOLE` 现有 F01、F02 两项）。`field_view.gd` 未改。登记见 `docs/formal-art/README.md` 批B节与 `docs/formal-art/fields-import-record.json`。
- 未接入：切片、整图 SVG、tile-index、占格叠层、候选 mask、夜景（未交付）。
- 合同未改：FT-01 v1.0.0 `fields.json`（F02 20×16 mask、28 格河道、82 格岩石、E1/E2/E3 分区与价格）与显示名“河湾工厂”。美术画面与合同的逐格差异见 `docs/formal-art/F02-v009-mask-diff.md` 与本目录 `mask-diff.json`。

## 2. 固定输入

| 项 | 值 |
| --- | --- |
| 基线提交 | `b4509185a14f9b1ed8d5543a5b1733873f0cbbda`（批A提交；两份快照均为该提交 `git archive`，断言与 HEAD 逐字节相同） |
| 快照选择 | `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal` |
| before | 基线原样（`source-before/`，不提交）。F01 已是批A整图，F02 仍是 B01 v004 逐格地表 |
| after | 基线 + 批B覆盖（`source-after/`，不提交）：`src/formal/ui/field_art.gd` `1ec56379…`（基线为 `97b14046…`）、PNG `f41553e1…`、PNG `.import` |
| PNG `.import` | `fixed-input.json` 记的是导入前模板 `cb7a386d…`；`import after` 后被引擎改写为 `89784616…30ba84`（uid `uid://b65deg3vu5pmd`，参数保留；见 `import-after-tree-diff.json` 的 `png_import`），并拷回工作树。快照清单在导入后生成，after 侧截图与回归都跑在 `89784616…` 上，提交的也是它 |
| SVG 纹理缓存 | 198/198 按源 MD5 绑定进两份快照（`import-cache-binding.json`），无脚本缓存 |
| 引擎 | Godot 4.7.2-stable（固定 `.tools` 副本，SHA256 `c7cccbf8…`），gl_compatibility，Apple M1 Max，Metal 4.1；扫屏时 vsync 关 |
| 驱动 | `drivers/artB_run.py`（`f4a20c8b…`）、`drivers/artB_shots.gd`（`ce3c9965…`）、`drivers/launch_guard.py`（`9c969b4d…`，取自 3dc7983）、`drivers/artB_maskdiff.py`（`427c851f…`）；各运行同一版本，本批无作废截图运行 |

## 3. 隔离与纪律

- 每次引擎运行都在 sandbox-exec 下：子进程不可读写 HOME（本目录与只读引擎除外）、不可写两个默认存档根、不可写快照（导入步骤只放开被导入的那份）。HOME 读写探针 `home-canary.json`：读、写都被拒。
- 导入步骤 `HOME=<本目录>/import-home-<side>`，编辑器设置与文档缓存落在本目录内（文件清单见 `import-*-tree-diff.json` 的 `home_files`）。
- 每次运行前后进程闸门（23 个 `*process-gate.json`）全部 clear，同一时刻只跑一个引擎，结束时 0 个引擎实例。
- 默认存档目录元数据比对（不读内容）：两次导入（tree-diff 的 `defaults_identical`）与 9 次截图/回归运行（`*-default-comparison.json`）前后全部一致。9 次截图/回归运行后，快照对导入后清单逐文件一致（`*-input-integrity.json`）。
- 批A与批B的 after 快照清单相比，除 `.uid` 与 `.godot` 外只差三个覆盖文件。

## 4. 运行清单（按时间顺序，UTC 2026-10-17）

| 标签 | 侧 | 内容 | 结果 | 检查/失败 | 耗时 s | 说明 |
| --- | --- | --- | --- | ---: | ---: | --- |
| prepare | — | 两份快照、缓存绑定、sandbox 配置、HOME 探针、默认目录基线 | 完成 | — | — | 不启动引擎；输出两行 git “path exists on disk but not in HEAD”，是对尚未入库的 F02 新文件的正常提示 |
| import-before | before | `--headless --import` | PASS | — | 9.6 | 只新增 18 个 `.uid`；新增批A F01 整图的 ctex（不在 SVG 绑定内） |
| import-after | after | `--headless --import` | PASS | — | 11.8 | 同样新增 18 个 `.uid`；唯一改动为 F02 PNG `.import`；新增 F01、F02 两张整图的 ctex（F02 `23d12547…`） |
| shots-before | before | 窗口截图 | PASS | 143/0 | 13.4 | 10:12:44 起 |
| shots-after | after | 窗口截图 + 对比 before | PASS | 467/0 | 12.9 | 含 `compare/` 12 张左右对比图 |
| reg-ft05 | after | `tests/formal/ft05_runner.gd` | PASS | 2629/0 | 123.1 | 耗时比批A（69.4）长，见下方负载说明 |
| reg-ft03m | after | `ft03_model_runner.gd` | PASS | 397/0 | 19.3 | stderr 仅声明的一行（t09 故意喂非 JSON 存档的解析错误，同 IR-03） |
| **reg-ft04m** | after | `ft04_model_runner.gd` | **NOT PASS（作废）** | 258/1 | 37.2 | 唯一失败 M-17“密集世界平均步长 ≤ 4 ms”：实测 5257.9 µs/步（bootstrap 356.0）。批A同项 1732.7 µs |
| reg-ft04s | after | `ft04_session_runner.gd` | PASS | 176/0 | 26.4 | 与上一行同一批顺序运行 |
| reg-m1 | after | `m1_runner.gd` | PASS | 754/0 | 8.8 | |
| reg-m1fb | after | `m1_feedback_runner.gd` | PASS | 71/0 | 3.9 | |
| **reg-ft04m-2** | after | `ft04_model_runner.gd`（重跑） | **PASS** | 258/0 | 19.6 | 10:28:51 起；M-17 实测 1733.5 µs/步（bootstrap 104.0），与批A一致 |

负载说明：reg-ft04m 失败后，接入者在终端用 `uptime` 读到 1/5/15 分钟负载 55/40/31（同机另有 next-server、opencode 等进程；该读数未存入本目录）。M-17 是 CPU 计时检查，本批没有改动模型代码（after 快照对基线只差三个美术/生成文件，见 §2），因此判为机器负载所致。等负载降到约 20 后重跑为 reg-ft04m-2，前后负载记在 `reg-ft04m-2-load-before.txt`（21.70 29.94 31.02）与 `reg-ft04m-2-load-after.txt`（21.83 29.45 30.82）。作废运行原样保留，不删改。本批其他运行的耗时也比批A长，同样不作性能结论。

截图走 SubViewport 通道（窗口模式引擎，不注入输入事件），不是系统级窗口截屏。

## 5. 观感对比（看这里）

两个夹具世界（都只在驱动里存在）：

- **开局世界**：ft05 的 `base()`（F01 上 8 台设备 #1–#8），加 F02 启用，并在 F02 初始地块（initial_rect [1,4,8,8]）放同样 8 台设备 #9–#16（布局整体平移 (-1,+2)）；另补研究 T1-01/T1-02/T2-00 和 100000 C，仅为造夹具。E1–E3 未购。
- **E 世界**：开局世界 + 按合同买下 F02-E1/E2/E3，再在合同可建、画面却是岩石/毡房/土丘的位置建 #17 G1（探针 L5 在其占格内）、#18 C1（E15）、#19 C1（Q5）、#20 C1（S9）。

`shots-after/compare/` 下每张图左为 before、右为 after，同一世界、同一视口、同一缩放：

| 文件 | 内容 |
| --- | --- |
| `fhd-d075-before-left-after-right.png` | 1920×1080，75%，昼，开局世界；对比图缩放 2/3 |
| `fhd-d075-build-before-left-after-right.png` | 同上，建造模式（显示可建/禁建标记） |
| `fhd-n075-before-left-after-right.png` | 同上，夜间主题 |
| `e-fhd-d075-before-left-after-right.png` | 1920×1080，75%，昼，E 世界；缩放 2/3 |
| `e-fhd-d075-build-before-left-after-right.png` | 同上，建造模式 |
| `e-fhd-n075-before-left-after-right.png` | 同上，夜间主题 |
| `d100-before-left-after-right.png` | 1280×720，100%，昼，开局世界；原尺寸 |
| `d100-build-before-left-after-right.png` | 同上，建造模式 |
| `d150-before-left-after-right.png` | 1280×720，150%，昼 |
| `n100-before-left-after-right.png` | 1280×720，100%，夜 |
| `e-d100-before-left-after-right.png` | 1280×720，100%，昼，E 世界 |
| `e-d100-build-before-left-after-right.png` | 同上，建造模式 |

单张截图在 `shots-before/screens/` 与 `shots-after/screens/`（各 27 张，同名一一对应；其中 4 张 `f01-*` 是 F01 对照）。对比图哈希记在 `shots-after/result.json` 的 `records.composites`。

1920×1080 75% 时 F02 地图为 1440×864，地图视口宽 1430：16 行全部可见，右侧约 82 px 在视口外（S 列约 1/7 被切，T 列整列不在开局视野内），平移可见。批A的 F01（1152 宽）在同一档可整张看到。

## 6. 数据（全部来自 `shots-before/result.json` 与 `shots-after/result.json`）

### 6.1 画面变化只在地图视口内，F01 不受影响

- F02 的 23 张截图逐张：地图视口外的像素前后**完全相同**；视口内 RMS 昼景 7.7–28.4（15 张）、夜景 72.2–85.2（8 张）。夜间照用昼景整图，比旧夜景地表亮得多，见 §7。
- 4 张 F01 对照截图（`f01-d100`、`f01-fhd-d075`、`f01-fhd-d075-build`、`f01-fhd-n075`）前后像素与 PNG 哈希都**完全相同**。

### 6.2 整图与格子对齐（1920×1080 75%）

把截图中某格裁出，与源 PNG 对应 100×75 格（三次插值缩放到绘制尺寸）比 RMS，以其右邻、下邻格为对照；S5 不完全在视野内，跳过：

| 格 | 本格 | 右邻 | 下邻 |
| --- | ---: | ---: | ---: |
| D15 | 8.29 | 22.49 | 12.24 |
| M14 | 7.76 | 11.67 | 12.85 |
| M4 | 6.76 | 7.34 | 12.19 |
| N5 | 6.64 | 18.52 | 15.65 |
| Q1 | 5.12 | 16.31 | 16.62 |
| R4 | 7.87 | 14.24 | 19.47 |

六格本格 RMS 都低于两个邻格。M4 与右邻只差 0.58（两格画面相近，对照区分力弱）；区分力最强的是 D15、Q1、N5。

### 6.3 合同行为不变

两份世界（开局、E）各 9 个探针格，before/after 的地块状态、C1 建造拒绝理由、空闲与建造模式悬停文字**逐字相同**：

- A9（合同岩石，画面草地）、L9（合同河道，画面草地）、M5（合同河道，画面岩石）：`terrain`，拒绝理由 `TERRAIN`，悬停“地形”/建造模式“地形（不可建）”。
- L5（E1，画面岩石）、E15（E1，画面毡房）、Q5（E2，画面毡房）、S9（E3，画面土丘）：开局为未购（`UNPURCHASED`，悬停“未购 F02-E1/E2/E3”）；E 世界中已购并分别有 #17 G1、#18 C1、#19 C1、#20 C1，悬停“草地 · #17 G1”等、建造模式“可建地 · #17 G1”等。
- B5（初始地块，#9 G1 占用）：`OCCUPIED`；I12（初始地块空地）：可建。

### 6.4 代价

整图纹理：CompressedTexture2D 2000×1200，RGBA8，10 级 mipmap，含 mipmap 9,599,691 字节；忽略缓存重载 18.8/20.8/20.1 ms。

| 场景 | 启动 ms 前→后 | 首帧 ms 前→后 | 首帧后纹理内存增量 MB 前→后 |
|---|---|---|---|
| base-1280 | 23.9 → 44.4 | 156.9 → 156.8 | 6.5 → 15.6 |
| base-1920 | 19.2 → 38.5 | 49.5 → 67.5 | 5.6 → 14.7 |
| e-1280 | 19.6 → 52.1 | 58.2 → 93.9 | 5.5 → 14.6 |
| e-1920 | 18.8 → 39.2 | 46.8 → 67.5 | 5.5 → 14.6 |
| f01-1280 | 35.6 → 34.9 | 65.4 → 64.5 | 10.9 → 10.9 |
| f01-1920 | 32.6 → 32.9 | 62.9 → 63.3 | 10.9 → 10.9 |

base-1280 是进程内第一个场景。F02 单帧截图时纹理内存约 +9 MB（d100 21.6→30.5 MB，fhd-d075 30.8→39.8 MB，n100 27.2→35.7 MB）；F01 截图不变（f01-d100 26.7→26.7 MB）。

平移扫屏（F02 开局世界；每档 140 帧，每帧平移 24 px，vsync 关）：

| 扫屏 | draw calls 均值 前→后 | 帧间隔 均值/p95/max ms 前 | 后 | 视口渲染 cpu+gpu 均值/max ms 前 | 后 |
|---|---|---|---|---|---|
| d075 | 478 → 253 | 6.49/15.29/68.9 | 3.20/4.59/34.1 | 2.06/37.3 | 1.27/42.3 |
| d075-build | 644 → 472 | 5.41/8.09/13.7 | 4.10/6.07/8.2 | 2.49/3.4 | 1.82/2.7 |
| d100 | 413 → 252 | 4.01/6.47/20.2 | 2.62/4.76/6.4 | 1.47/2.0 | 0.92/1.2 |
| d100-build | 544 → 423 | 4.61/7.36/9.7 | 4.05/6.74/11.9 | 2.03/2.5 | 1.66/2.3 |
| d125 | 355 → 247 | 3.37/5.62/7.9 | 2.69/4.72/6.9 | 1.29/1.7 | 0.95/1.4 |
| d125-build | 452 → 377 | 4.06/6.38/9.0 | 3.53/5.55/6.5 | 1.73/2.5 | 1.45/2.0 |
| d150 | 314 → 245 | 2.86/4.77/6.2 | 2.68/5.20/5.8 | 1.13/1.5 | 0.94/1.1 |
| d150-build | 390 → 341 | 3.45/5.33/6.5 | 3.44/5.34/13.1 | 1.44/1.8 | 1.34/1.6 |

8 档的 draw calls 均值在 after 侧都下降，帧间隔均值下降或持平（d150-build 3.45 对 3.44）。after 侧高于 before 的：帧间隔 p95 d150 5.20 对 4.77；单帧最大值 d100-build 11.9 对 9.7、d150-build 13.1 对 6.5；视口渲染最大值 d075 42.3 对 37.3。两侧第一档 d075 都有尖峰（帧间隔前 68.9／后 34.1）。扫屏时的机器负载未记录（§4 的高负载在其后被发现），单次测量，不作上界，也不与批A数值横比。

## 7. 如实披露

1. **玩家看不到 F02**：产品只打开 F01；本批 F02 画面全部经测试驱动启用并切换得到，产品代码未为此改动。F02 何时对玩家可见归 FT-06。
2. 夜间：v009 未交付夜景，夜间主题照用昼景整图，不加滤镜或自制夜景；建筑、状态图标、网格叠层仍按昼/夜变体绘制。见 `n100`、`fhd-n075`、`e-fhd-n075` 对比图。
3. **画面里没有河**：合同的 28 格河道在整图中画成草地或岩石（例 L9 草地、M5 岩石），建造模式显示红 ✗、悬停“地形（不可建）”，但看不出为什么不能建。
4. 占格不一致（候选 mask 未采纳，合同不变；详见 mask 差异说明）：
   - 79 格合同可购可建而画面是起伏（70）或聚落（9）：E1 18、E2 42，**E3 全部 19 格**。玩家可花钱买下并在毡房、土丘上建设备，悬停写“草地”。
   - 53 格合同是岩石（42）或河道（11）而画面为空地：不可建，悬停“地形（不可建）”。
   - 当前产品为 mask 差异说明中的方案 C 状态；A/B/C 由统筹/用户裁定，接入者不选。
5. 名称：美术包写“草原牧地”，产品仍为合同名“河湾工厂”。
6. 1920×1080 75% 开局视野看不到 T 列（§5）；F01 无此问题。
7. 代价：F02 场景启动变慢约 19–33 ms、首帧最多慢约 36 ms，纹理内存约 +9 MB（比批A的 F01 +5 MB 大，因整图 2000×1200）；数值见 §6.4。
8. reg-ft04m 首跑因机器负载失败（M-17 计时），作废保留；重跑 reg-ft04m-2 通过，见 §4。
9. 切片未导入（整图模式，二者不并用）；SVG/tile-index 只作来源，哈希登记。
10. 导入步骤在快照内生成的 `.uid` 不提交（惯例）。

## 8. 复现（从工作树根执行）

```sh
E=docs/verification/evidence/ft09/run-20261017T100308Z-artB
python3 -B $E/drivers/artB_run.py prepare
python3 -B $E/drivers/artB_run.py import before
python3 -B $E/drivers/artB_run.py import after
python3 -B $E/drivers/artB_run.py run shots-before before shots
python3 -B $E/drivers/artB_run.py run shots-after after shots "--compare=$(pwd)/$E/shots-before"
for k in ft05 ft03m ft04m ft04s m1 m1fb; do python3 -B $E/drivers/artB_run.py run reg-$k after $k; done
python3 -B $E/drivers/artB_run.py run reg-ft04m-2 after ft04m
python3 -B $E/drivers/artB_maskdiff.py
python3 -B docs/formal-art/field_import.py ../../research --check
```

M-17 是 CPU 计时检查；复现时机器应空闲（重跑时负载约 21）。

## 9. 提交范围

- 提交：本目录根文件、`drivers/`、`mask-diff.json`、两次导入与全部回归（含作废的 `reg-ft04m/`）的子目录、`shots-before/` 与 `shots-after/` 全部内容；另有 `../run-20261017T100308Z-artB-home-canary/own-marker.txt`（HOME 探针文件）。
- 不提交（本地保留）：
  - `source-before/`、`source-after/` 快照，可由 b450918 加 §2 覆盖文件复现；
  - `import-home-before/`、`import-home-after/` 编辑器设置与文档缓存（引擎生成，文件清单见 tree-diff）；
  - `reg-ft03m/scratch/links/` 下 10 个符号链接（K-18 链接拦截用例的夹具，指向本机绝对路径；同 IR-03，只提交其中的普通文件）；
  - `__pycache__`、`.uid`。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`。未提交的 import-home 文件的 sha256 见 `LOCAL-ONLY-SHA256SUMS`（快照目录不列）。
