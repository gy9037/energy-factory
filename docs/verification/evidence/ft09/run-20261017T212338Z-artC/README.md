# FT09 美术接入批C：v005 建筑增量（C1/S1/C3/G2/G3）——接入者自测证据

运行目录：`run-20261017T212338Z-artC`。本目录是接入者自测，不是验收；观感是否接受由统筹核后呈现用户裁定。执行者 claude-opus-5-5。

本批是从 ccd66a8（FT-07 S4）**干净重跑**的结果：先前的 `run-20261017T112305Z-artC` 只放了驱动、没有任何运行；`run-20261017T211020Z-artC` 因导入出全透明纹理而作废（§3）。两者都不提交，本地保留。

## 1. 范围

- 接入（方案 A，默认，待统筹裁定）：C1/S1/C3/G2/G3 五类建筑**只有 r0 朝向、昼间**改画 v005 源图；同五类的其余 35 个组合（r90/r180/r270 昼景与全部夜景）没有 v005 来源，**显式回退** v004，逐个列在 `shots-after/result.json` 的 `records.fallback_35` 与 `docs/formal-art/v005-import-record.json` 的 `missing_combinations`，不算“v005 已完成”。
- 产品改动：`src/formal/ui/field_view.gd`（`building_art`、`sprite_rect`、`status_rect` 改走 `building_geom()`：查 `ArtV005.MAP["<K>-r<rot>-<day|night>"]`，有则用 v005 纹理与几何，否则 v004）；生成文件 `src/formal/ui/art_v005.gd`（`MAP` 5 项）；`assets/formal/art-v005/buildings/` 下 5 张 SVG 与 5 个 `.import`；导入器 `docs/formal-art/v005_import.py` 与记录 `docs/formal-art/v005-import-record.json`。登记见 `docs/formal-art/README.md` 批C节。
- 冻结资源未改：`assets/formal/art-v004/` 与 `art_v004.gd` 不动（`v005_import.py --check` 核对回退用的 v004 文件）。
- 玩家可见：F01 是玩家场地，本批改动在产品主场景直接生效（F01 上昼间 r0 朝向的这五类建筑）。
- 未接入：包内预览 PNG（只作栅格比对参照，复制在 `reference/`）、`lod/` 32/48/64 PNG 与 size-check SVG（建造菜单无图标）、未交付的 r90/r180/r270 与夜景、10 个未交付的菜单衍生图。

## 2. 固定输入

| 项 | 值 |
| --- | --- |
| 基线提交 | `ccd66a8898ad4d69f79bfae7449cbe899f228fee`（FT-07 S4；两份快照均为该提交 `git archive`，断言与 HEAD 逐字节相同） |
| 快照选择 | `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal` |
| before | 基线原样（`source-before/`，不提交）：五类建筑全部 v004，无 `art_v005.gd` |
| after | 基线 + 批C覆盖（`source-after/`，不提交）：`field_view.gd` `180e1708…`（基线 `49062e8f…`）、`art_v005.gd` `dd17708f…`（新）、5 张规范化后的 SVG（§2.1）、5 个 `.import` 模板 `abe43ca5…` |
| SVG `.import` | `fixed-input.json` 记的是导入前模板；`import after` 后被引擎改写（svg/scale 2.0、mipmap 保留；见 `import-after-tree-diff.json` 的 `svg_imports`），拷回工作树。快照清单在导入后生成，after 侧截图与回归都跑在改写后的版本上，提交的也是它（§2.1） |
| SVG 纹理缓存 | 198 个既有 SVG 缓存按源 MD5 绑定进两份快照（`import-cache-binding.json`），无脚本缓存；新 v005 模板不绑定，由导入步骤生成 |
| 包内预览 | `reference/` 5 张 1× 画布 PNG，取自 ZIP `257144f3…` 的 `increments/v005-proposal/previews/`，哈希见 `reference-previews.json`；只作比对参照 |
| 引擎 | Godot 4.7.2-stable（固定 `.tools` 副本，SHA256 `c7cccbf8…`），gl_compatibility，Apple M1 Max，Metal 4.1；扫屏时 vsync 关 |
| 驱动 | `drivers/artC_run.py`（`4a3bb25b…`）、`drivers/artC_shots.gd`（`d903f63a…`）、`drivers/artC_ctex.py`（`103cde40…`，不启动引擎）、`drivers/launch_guard.py`（`9c969b4d…`，同批B）；本目录各运行用同一版本 |

### 2.1 SVG 写入副本：命名空间前缀规范化

交付的 v005 源 SVG 是 ElementTree 输出：绘图元素都写成 `<ns0:g xmlns:ns0="http://www.w3.org/2000/svg">` 及其 `<ns0:…>` 子元素。Godot 的 SVG 导入器（ThorVG）不解析命名空间前缀，丢掉这些元素，导入出全透明纹理（§3）。导入器写入产品目录的副本只做这一处变换：`<ns0:`→`<`、`</ns0:`→`</`，删除 `xmlns:ns0="http://www.w3.org/2000/svg"`，其余不变。门禁：`ns0` 是唯一前缀且只绑定 SVG 命名空间、没有带前缀的属性、根元素声明 SVG 默认命名空间、根标签不变、副本与源按命名空间解析后的 ElementTree 逐元素相等（标签、属性、text、tail）。记录同时登记源与写入副本的哈希：

| 类 | 画布 | 源 SHA256 / 字节（ZIP 内） | 写入副本 SHA256 / 字节 | 去前缀元素 / 删除声明 | 引擎写出的 `.import` | uid |
| --- | --- | --- | --- | ---: | --- | --- |
| C1 | 124×135 | `78ea82fe…` / 4370 | `840b7395…` / 4056 | 44 / 2 | `befa3563…` | `uid://bygpt2p1n5krx` |
| S1 | 124×135 | `ea03c2b9…` / 2825 | `50924e79…` / 2643 | 23 / 2 | `66f44e5e…` | `uid://mn1a3nbeqf60` |
| C3 | 324×210 | `a454555b…` / 9690 | `5d480037…` / 7825 | 73 / 39 | `6c7992b7…` | `uid://sundoslh555o` |
| G2 | 224×210 | `536c8c77…` / 5683 | `9eec34a0…` / 5397 | 46 / 2 | `b10bc747…` | `uid://ry8bwpy5l8ss` |
| G3 | 324×210 | `45059ccc…` / 10798 | `38d032c6…` / 10344 | 86 / 2 | `5b3e0e99…` | `uid://sgof5d7u1mv2` |

几何：五类 v005 的 viewBox 都是 `-12 -30 W H`，放置锚点 (12,30)、状态锚点 (20,37) 与 v004 相同；画布比 v004 **高 18 px，多出的部分在下方**（v004 足迹下沿以下 12 px，v005 为 30 px）。显示规则同 v004：精灵左上 = 足迹左上格 − 锚点 × 0.96 × 地图缩放。

## 3. 作废运行与断点

- `run-20261017T112305Z-artC`（本地保留，不提交）：较早一次开工只写了驱动（`artC_run.py` `4a3bb25b…`、`artC_shots.gd` `9662f84d…`），没有任何运行。
- `run-20261017T211020Z-artC`（**作废**，本地保留，不提交）：21:10:20Z 起，同一基线 ccd66a8，覆盖的 SVG 是未规范化的源文件（`78ea82fe…` 等，见 `void-run-20261017T211020Z/fixed-input.json`）。prepare、import-before、import-after 都通过（exit 0、无致命 stderr，`import-after-result.json`），但独立 ctex 解码（`artC_ctex.py`，dwebp 解 level 0）显示五张纹理 **alpha 全为 0**：ctex 只有 394–450 字节，C1 与 S1 的 ctex 逐字节相同（`3b5efce5…`），五张只有 3 种。原因即 §2.1 的 `ns0` 前缀。该运行未截图、未跑回归。
- 作废运行里的 5 个关键文件原样复制到本目录 `void-run-20261017T211020Z/`：`fixed-input.json`、`import-before-tree-diff.json`、`import-after-tree-diff.json`、`import-after-result.json`、`ctex-decode.json`。
- 处理：导入器加入 §2.1 的规范化与门禁；截图驱动的栅格检查加严（§7.1）；从 prepare 起全部重跑为本目录。
- 准备时另发现工作树有一个残留的 `tests/formal/__pycache__/`（未跟踪、Python 生成），它在快照选择内，prepare 因此拒绝；删除后重跑 prepare。

## 4. 隔离与纪律

- 每次引擎运行都在 sandbox-exec 下：子进程不可读写 HOME（本目录与只读引擎除外）、不可写两个默认存档根、不可写快照（导入步骤只放开被导入的那份）。HOME 读写探针 `home-canary.json`：读、写都被拒。配置文件哈希见 `isolation.json`。
- 导入步骤 `HOME=<本目录>/import-home-<side>`，编辑器设置与文档缓存落在本目录内（文件清单见 `import-*-tree-diff.json` 的 `home_files`）。
- 每次运行前后进程闸门（21 个 `*process-gate.json`）全部 clear，同一时刻只跑一个引擎，结束时 0 个引擎实例。
- 默认存档目录元数据比对（不读内容）：两次导入（tree-diff 的 `defaults_identical`）与 8 次截图/回归运行（`*-default-comparison.json`）前后全部一致。8 次截图/回归运行后，快照对导入后清单逐文件一致（`*-input-integrity.json`）。

## 5. 运行清单（按时间顺序，UTC 2026-10-17）

| 标签 | 侧 | 内容 | 起 | 结果 | 检查/失败 | 耗时 s | 说明 |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| prepare | — | 两份快照、缓存绑定、sandbox 配置、HOME 探针、默认目录基线 | 21:25:46 | 完成 | — | — | 不启动引擎；对 11 个尚未入库的新文件（`art_v005.gd`、5 SVG、5 `.import`）输出 git “fatal: path … not in ccd66a8” 提示（取基线哈希时），属正常 |
| import-before | before | `--headless --import` | 21:25:47 | PASS | — | 6.6 | 只新增 23 个 `.uid`；新增 F01、F02 整图 ctex（不在 SVG 绑定内） |
| import-after | after | `--headless --import` | 21:25:54 | PASS | — | 8.7 | 新增 24 个 `.uid`（多 `art_v005.gd.uid`）；唯一改动为 5 个 v005 `.import`；新增 5 张 v005 与 F01/F02 整图的 ctex 共 14 个缓存文件 |
| ctex 解码 | after | `artC_ctex.py`（不启动引擎） | — | 非空 | — | — | 结果 `ctex-decode-after.json`，见 §7.1 |
| shots-before | before | 窗口截图 | 21:26:22 | PASS | 980/0 | 10.7 | |
| shots-after | after | 窗口截图 + 对比 before | 21:26:41 | PASS | 2401/0 | 9.7 | 含 `compare/` 14 张左右对比图 |
| reg-ft05 | after | `tests/formal/ft05_runner.gd` | 21:28:30 | PASS | 2629/0 | 128.6 | |
| reg-ft03m | after | `ft03_model_runner.gd` | 21:30:39 | PASS | 397/0 | 33.2 | stderr 仅声明的 t09 解析错误（故意喂非 JSON 存档，同 IR-03/批B；行号随 S3/S4 代码变化） |
| reg-ft04m | after | `ft04_model_runner.gd` | 21:31:14 | PASS | 258/0 | 24.5 | M-17 实测 1775.2 µs/步（bootstrap 100.7），首跑通过；批B重跑为 1733.5 |
| reg-ft04s | after | `ft04_session_runner.gd` | 21:31:39 | PASS | 176/0 | 13.1 | |
| reg-m1 | after | `m1_runner.gd` | 21:31:52 | PASS | 754/0 | 3.8 | |
| reg-m1fb | after | `m1_feedback_runner.gd` | 21:31:56 | PASS | 71/0 | 1.7 | |

负载说明：接入者在终端用 `uptime` 读到开跑时 1 分钟负载约 21.4，回归期间最高约 37.1（同机另有其他会话进程；读数未存入本目录）。本目录无重跑、无作废运行（作废的是另一个目录，§3）。耗时与帧时间都是单次测量，不作性能结论。

截图走 SubViewport 通道（窗口模式引擎，不注入输入事件），不是系统级窗口截屏。

## 6. 观感对比（看这里）

夹具世界（都只在驱动里存在，`World.validate` 接受）：

- **开局世界**：ft05 的 `base()`（F01 上 8 台设备），其中 #2 C1 r0 在 D4。
- **朝向世界 r0/r90/r180/r270**：F01 初始地块上五类各一台，同一朝向；研究 T1-01…T4-00 与金币仅为造夹具。r0/r180 用宽布局（G3 C3、C3 G3、G2 C6、S1 F6、C1 H6），r90/r270 用高布局。G2/G3 设为暂停，以便画出状态图标。建造预览放在 D9；C3 r90 预览放在 G8；悬停格 D5（G3 v005 下沿条带之下、G2 上沿之上的空地）。

`shots-after/compare/` 下每张图左为 before、右为 after，同一世界、同一视口、同一缩放：

| 文件 | 内容 |
| --- | --- |
| `r0-d100-before-left-after-right.png` | 1280×720，100%，昼，r0 世界：五类全部换成 v005（主看这张） |
| `r0-d075-before-left-after-right.png` | 同上，75% |
| `r0-d150-before-left-after-right.png` | 同上，150% |
| `r0-fhd-d075-before-left-after-right.png` | 1920×1080，75%，昼，r0 世界；对比图缩放 2/3 |
| `r0-d100-hover-before-left-after-right.png` | 悬停 D5：画面在 G3 精灵下沿内，悬停仍为“D5 · 草地”（§7.3） |
| `r0-d100-build-C1/S1/C3/G2/G3-before-left-after-right.png` | 建造模式，D9 处该类 r0 预览（预览也换成 v005） |
| `r0-d100-build-C3-r90-before-left-after-right.png` | 建造模式，G8 处 C3 **r90** 预览：仍是 v004（回退），只有已建的 r0 设备变化 |
| `base-d100-before-left-after-right.png` | 开局世界 100% 昼：只有 #2 C1 变化 |
| `r0-n100-before-left-after-right.png` | r0 世界夜间：前后完全相同（夜景回退 v004） |
| `r90-d100-before-left-after-right.png` | r90 世界昼间：前后完全相同（r90 回退 v004） |

单张截图在 `shots-before/screens/` 与 `shots-after/screens/`（各 28 张，同名一一对应）。对比图哈希记在 `shots-after/result.json` 的 `records.composites`。

## 7. 数据（来自 `shots-*/result.json` 与 `ctex-decode-after.json`）

### 7.1 导入纹理是对的图，且非空

纹理为 2× 画布（svg/scale 2.0，带 mipmap；C1/S1 248×270，G2 448×420，C3/G3 648×420）。栅格检查：包内预览（1× 画布）与导入纹理都铺在 50% 灰上；纹理分别用 `Image.resize`（Lanczos）与 1× TextureRect 绘制（视图同款过滤）缩到 1×；在 viewBox 原点 (12,30) 及其分数的 11 个平移上比 RMS。本次加严：0,0 必须**严格**小于其余所有平移；不透明像素数（alpha ≥ 128）与预览相差 ≤ 10%；0,0 RMS 低于“空纹理”RMS 的一半。

| 类 | 不透明 px 纹理/预览 | 0,0 RMS Lanczos / 1×绘制 | 次优平移 RMS（Lanczos） | 空纹理 RMS | 顶部区域对照：v005 / v004 |
| --- | --- | --- | --- | ---: | --- |
| C1 | 2357 / 2358 | 1.23 / 0.84 | 18.68（-3,-8） | 15.0 | 1.33 / 17.95 |
| S1 | 1364 / 1364 | 1.05 / 0.94 | 10.05（12,0） | 8.76 | 1.13 / 13.43 |
| C3 | 10728 / 10852 | 1.08 / 0.92 | 12.82（3,8） | 11.1 | 1.13 / 7.32 |
| G2 | 11487 / 11509 | 1.90 / 0.84 | 12.00（12,0） | 17.2 | 1.98 / 21.00 |
| G3 | 22309 / 22376 | 2.01 / 0.83 | 15.02（12,0） | 20.0 | 2.11 / 22.90 |

“顶部区域对照”取预览中与 v004 画布等高的上部，分别与 v005、v004 纹理比，说明画出来的是 v005 而不是 v004。

旧驱动（作废运行所用 `56575a7f…`）只要求“最佳平移为 0,0”，比较用严格 `<` 且 0,0 排在首位：全透明纹理在所有平移上 RMS 相同，0,0 按顺序胜出，检查会**空过**。导入步骤的 PASS 也查不出空纹理。因此本批另加独立 ctex 解码（不经引擎）：

| 类 | ctex 字节 作废运行 → 本次 | level 0 不透明 px 作废 → 本次 | 对 4× 预览之比 本次 |
| --- | --- | --- | ---: |
| C1 | 394 → 9456 | 0 → 9212 | 0.977 |
| S1 | 394 → 6092 | 0 → 5380 | 0.986 |
| C3 | 450 → 32624 | 0 → 43485 | 1.002 |
| G2 | 414 → 15532 | 0 → 45386 | 0.986 |
| G3 | 450 → 27904 | 0 → 88117 | 0.985 |

本次五张 ctex 哈希各不相同（`aff88d0a…`、`370f73f0…`、`df51c526…`、`3b6521fc…`、`7d58c4a0…`）。

### 7.2 画面变化只在被换图的精灵内

28 张截图逐张比对：

- 15 张有变化（`base-d100` 与全部 r0 昼景/fhd 截图）：在“前后精灵矩形之并（外扩 2 px）”之外的像素**全部相同**。例 `r0-d100` 精灵内变化像素：G3 28351/65096、G2 13867/45320、C3 4897/65096、S1 3793/16616、C1 3615/16616。
- 13 张前后像素与 PNG 哈希**完全相同**：`base-n100`、`r0-n100`、`r0-fhd-n075`、`r0-n100-build-C1`，以及 r90/r180/r270 的 9 张。

40 个组合的取图表（`records.table`）：after 侧恰好 5 个 r0/昼为 v005，其余 35 个为 v004 文件与几何；before 侧 40 个全为 v004。

### 7.3 合同行为不变

5 个世界（开局 + 4 个朝向）× 144 格，before/after 逐项相同：占用、地块状态、空闲与建造模式悬停文字、五类 × 4 向放置拒绝理由（每世界 2880 条，哈希相同）、432 个固定视点的命中格。r0 世界可建格数：C1 192、S1 192、G2 92、C3 81、G3 62。

v005 下沿条带（精灵下沿上方 9 画布 px 处取点）命中的都是**下方一格**，不是设备本身（r0 世界）：

| 设备 | 条带点命中 | 悬停 |
| --- | --- | --- |
| #1 G3 r0 C3 | D5 | D5 · 草地 |
| #2 C3 r0 G3 | H5 | H5 · 草地 |
| #3 G2 r0 C6 | D8 | D8 · 草地 |
| #4 S1 r0 F6 | F7 | F7 · 草地 |
| #5 C1 r0 H6 | H7 | H7 · 草地 |

### 7.4 代价

| 场景 | 启动 ms 前→后 | 首帧 ms 前→后 | 首帧后纹理内存增量 MB 前→后 |
|---|---|---|---|
| base-1280 | 37.9 → 32.8 | 139.9 → 113.8 | 11.74 → 11.79 |
| r0-1280 | 29.0 → 31.1 | 53.7 → 61.5 | 10.29 → 9.27 |
| r0-1920 | 29.2 → 32.6 | 54.3 → 69.4 | 10.29 → 10.72 |
| r90-1280 | 29.4 → 32.8 | 51.2 → 56.7 | 10.18 → 10.18 |
| r180-1280 | 34.4 → 30.6 | 63.6 → 56.4 | 10.29 → 10.29 |
| r270-1280 | 30.1 → 32.2 | 56.0 → 58.3 | 10.18 → 10.18 |

base-1280 是进程内第一个场景。单帧截图的纹理内存：r0 截图约 +0.43 MB，r90–r270 截图不变。r90–r270 的画面与纹理都没变，其启动/首帧差值（−7.2 至 +5.5 ms）可视为本机测量噪声的量级。

平移扫屏（r0 世界，每帧平移 24 px，vsync 关）：

| 扫屏 | draw calls 均值（前后相同） | 帧间隔 均值/p95/max ms 前 | 后 | 视口渲染 cpu+gpu 均值/max ms 前 | 后 |
|---|---|---|---|---|---|
| r0-d075 | 201.8 | 3.33/6.40/72.6 | 2.42/4.25/5.9 | 0.85/2.0 | 0.84/2.7 |
| r0-d100 | 200.6 | 2.16/3.83/5.0 | 2.32/4.73/7.2 | 0.80/1.0 | 0.79/1.0 |
| r0-d125 | 193.4 | 2.06/3.83/5.1 | 2.13/4.30/6.5 | 0.75/0.9 | 0.75/0.9 |
| r0-d150 | 191.4 | 2.06/4.10/6.3 | 2.09/4.11/5.0 | 0.74/1.0 | 0.76/1.2 |

draw calls 前后相同（换图不增加绘制次数）。视口渲染均值前后相差 ≤ 0.02 ms；帧间隔有升有降（d075 before 有 72.6 ms 尖峰），在高负载下单次测量，不作结论。

## 8. 如实披露

1. **SVG 规范化需裁定**：写入产品的 5 张 SVG 不是交付源的逐字节拷贝，做了命名空间前缀规范化（§2.1，唯一变换，有逐元素等价门禁，源与副本哈希都登记）。不做则五张纹理全透明。请统筹裁定接受此变换，或由美术侧重新交付无前缀的 SVG（届时重导、改为逐字节相同）。
2. **方案 A 需裁定**：只有 r0/昼是 v005；其余 35 个组合回退 v004。同一建筑转向或入夜就换回 v004 画风（见 `r0-n100`、`r90-d100` 对比图与 `r0-d100-build-C3-r90` 中的预览）。不自制、不推导缺失变体。
3. **下沿更长、命中不跟画面**：v005 精灵比 v004 向下多 18 画布 px，在 100% 时伸进下方一格约 29 px（格高 72 px，约 40%；v004 约 12 px）。命中仍只按真实占格：点在建筑画面下沿，选中的是下方那格（如 D5 “草地”），不是建筑。合同不变（§7.3）。是否需要调整命中或画面由统筹/用户裁定。
4. 作废运行 `run-20261017T211020Z-artC` 与早先的空目录 `run-20261017T112305Z-artC` 本地保留、不提交；作废运行的关键文件已复制到 `void-run-20261017T211020Z/`（§3）。
5. 栅格检查曾可对空纹理空过（§7.1），本批已加严并补独立 ctex 解码；批A/B 用的是整图 PNG（非 SVG），不受 ThorVG 前缀问题影响。
6. prepare 前删除了工作树中未跟踪的 `tests/formal/__pycache__/`（§3）。
7. reg-ft03m 的 stderr 是测试故意制造的解析错误（§5）；运行时机器负载高（§5），耗时与帧时间不作结论。
8. 导入步骤在快照内生成的 `.uid` 不提交（惯例），工作树中的 `art_v005.gd.uid` 同样不提交。

## 9. 复现（从工作树根执行）

```sh
E=docs/verification/evidence/ft09/run-20261017T212338Z-artC
python3 -B docs/formal-art/v005_import.py ../../research --check
python3 -B $E/drivers/artC_run.py prepare
python3 -B $E/drivers/artC_run.py import before
python3 -B $E/drivers/artC_run.py import after
python3 -B $E/drivers/artC_ctex.py $E $E/ctex-decode-after.json
python3 -B $E/drivers/artC_run.py run shots-before before shots
python3 -B $E/drivers/artC_run.py run shots-after after shots "--compare=$(pwd)/$E/shots-before"
for k in ft05 ft03m ft04m ft04s m1 m1fb; do python3 -B $E/drivers/artC_run.py run reg-$k after $k; done
```

M-17 是 CPU 计时检查；复现时机器应尽量空闲。`artC_ctex.py` 需要 `dwebp`（本机 `/opt/homebrew/bin/dwebp`）。

## 10. 提交范围

- 提交：本目录根文件、`drivers/`、`reference/`、`void-run-20261017T211020Z/`、两次导入与全部回归的子目录、`shots-before/` 与 `shots-after/` 全部内容；另有 `../run-20261017T212338Z-artC-home-canary/own-marker.txt`（HOME 探针文件）。
- 不提交（本地保留）：
  - `source-before/`、`source-after/` 快照，可由 ccd66a8 加 §2 覆盖文件复现；
  - `import-home-before/`、`import-home-after/` 编辑器设置与文档缓存（引擎生成，文件清单见 tree-diff）；
  - `reg-ft03m/scratch/links/` 下 10 个符号链接（K-18 链接拦截用例的夹具，指向本机绝对路径；同批B，只提交其中的普通文件）；
  - `__pycache__`、`.uid`；
  - `run-20261017T211020Z-artC/`（作废）与 `run-20261017T112305Z-artC/`（只有驱动）。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`。未提交的 import-home 文件的 sha256 见 `LOCAL-ONLY-SHA256SUMS`（快照目录不列）。
