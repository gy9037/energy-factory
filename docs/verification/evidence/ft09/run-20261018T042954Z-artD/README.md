# FT09 美术接入批D：B04 v004 状态/动效层——接入者自测证据

运行目录：`run-20261018T042954Z-artD`。本目录是接入者自测，不是验收；观感是否接受由统筹核后呈现用户裁定。执行者 claude-opus-5-5，会话 `term_69db86ce-5450-4175-9ae7-400dc9a33cdb`。

顺序说明：统筹常驻授权（FT-07 S7→S10 连续执行，后续队列 a) 批D）下，批D 代码在 S6（`3874d88`）之后已在工作树内完成、未提交、自测通过。先把批D 单独提交，再从干净的工作树开 S7，使 S7 的快照与证据不混入批D 的未提交改动。本批以 `3874d88` 为基线，不含任何 S7 改动。

## 1. 范围

依据：运行选择 `research/FT09-art-baseline-20261016/runtime-selection.json`（`211edad7…0040d`，`policy_user_approved=true`）、批准记录 `approval-20261016T2025.json`、显示策略 `RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/DISPLAY-STRATEGY.md`。包内 `display-policy.json` / `DISPLAY-STRATEGY.md` 的文字仍写“PM proposal”，以批准记录为准（导入记录 `policy_status_note`）。

交付包 939 对资源（SVG + 预览），接入 446，未接入 493：

| 类 | 接入数 | 产品里的用法 |
| --- | ---: | --- |
| 通用状态角标 `common/` | 12 | 6 种 × 昼/夜：热损坏、超温、寿命耗尽、维修中、本设备已暂停、自动维护。地图上每座异常建筑**一个固定 22 px 角标**，取最严重的状态（热损坏 > 超温 > 寿命耗尽 > 维修中 > 本设备已暂停），其余状态记为“+N”；详情面板逐条列出 |
| 地面轮廓 `overlays/hover`、`overlays/selected` | 176 + 176 | 22 类 × 4 向 × 昼/夜。选中建筑与悬停的另一座建筑在**精灵下方**画地面轮廓；批C 的 5 个 v005 组合（C1/S1/C3/G2/G3 r0 昼）用对应的 `-v005-proposal` 轮廓 |
| 风机无转子机身 `wind-body/` | 8 | G1 4 向 × 昼/夜，机身与转子分开画 |
| 风机转子 `motion/wind` | 24 | 12 帧 × 昼/夜。只在“发电中”（状态正常、本设备开、无维修、场地未暂停）时按 12 fps 视觉时钟转；停转时保持各朝向的姿态偏移（r0/r90/r180/r270 = 0/3/6/9 帧）；`reduced_motion` 时冻结 |
| 储能流 `motion/storage` | 32 | 充/放 × 8 帧 × 昼/夜。只在 S1/S2/S3 详情面板，取模型最近一个已发布经营秒的真实净充放（8 fps）；净值 0 显示“充放电：停止（本秒无净充放）”，没有已发布秒显示“充放电：待下一经营秒” |
| 维修进度 `motion/repair` | 18 | 9 档 × 昼/夜。只在发电设备详情面板，档位由模型的 `repair.end_t` 算出，模型完成前不出满格；末秒显示“剩 0 秒（下一经营秒完成）” |

- 场地暂停不加逐设备角标，改在地图顶部画一条横幅“本场地已暂停发电”；自动维护是场地设置，不是设备状态，只在详情面板列“自动维护已开启（设置，不是正在维修）”。
- 产品改动：
  - `src/formal/ui/field_view.gd`：状态分组、角标、横幅、地面轮廓、转子、视觉时钟。
  - `src/formal/ui/selection_panel.gd`：状态行、行内帧动画、`reduced_motion`。
  - `src/formal/formal_main.gd`：组装详情面板状态行；切换主题时刷新面板；主视图 `live_motion=true`。
  - 生成文件 `src/formal/ui/art_b04.gd`。
  - 新测试 `tests/formal/ft09_b04_runner.gd`。
  - `assets/formal/art-b04/` 下 446 张 SVG 与 446 个 `.import`。
  - 导入器 `docs/formal-art/b04_import.py` 与记录 `docs/formal-art/b04-import-record.json`；登记见 `docs/formal-art/README.md` 批D节。
- 画法上的行为变化（不只是换图）：
  - 选中：原来是在建筑**之上**画 4 px 蓝色格线框，现在改为建筑**之下**的地面轮廓图，高建筑会盖住一部分。
  - 悬停在建筑上：原来是白色格框，现在改为悬停轮廓；空地和建造/移动模式下仍是白色格框。
  - 状态图标：原来是 v004 `states/` 图标，每座最多一个，没有“+N”；现在由 B04 角标代替。
- 冻结资源未改：`assets/formal/art-v004/`、`art_v004.gd`、`assets/formal/art-v005/`、`art_v005.gd` 都没动。`art-v004/states/*` 不再被画（由 B04 角标代替），文件保留。
- 玩家可见：F01 是玩家场地，本批在产品主场景直接生效。
- 未接入 493：

| 类 | 数 | 原因 |
| --- | ---: | --- |
| disabled | 2 | 产品没有“停用”机制 |
| focus | 181 | 产品还没有键盘设备焦点；S7 网格光标会引入焦点，届时在导入器 `OVERLAY_MODES` 加入 `focus` 重跑 |
| lifecycle | 300 | 按批准的显示策略，地图上每座建筑只用一个固定的通用角标 |
| superseded | 10 | 批C 的 5 个 v005 组合各自的 v004 hover/selected 轮廓，已改用 v005 轮廓 |

## 2. 固定输入

| 项 | 值 |
| --- | --- |
| 基线提交 | `3874d886f2c8a1c08044e81ede7b3cfba17d20b5`（FT-07 S6；两份快照均为该提交 `git archive`，断言与 HEAD 逐字节相同） |
| 快照选择 | `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal` |
| before | 基线原样（`source-before/`，不提交） |
| after | 基线 + 批D 覆盖（`source-after/`，不提交），共 897 个文件：代码 5 个，SVG 446 张，`.import` 446 个。代码 5 个是：`field_view.gd` `6a831de3…`（基线 `180e1708…`）、`selection_panel.gd` `4ce8254e…`（基线 `02988f55…`）、`formal_main.gd` `7f3590e9…`（基线 `505a1361…`）、`art_b04.gd` `f654a05d…`（新）、`ft09_b04_runner.gd` `840b196c…`（新） |
| `.import` | 工作树里的 446 个 `.import` 已经是引擎写出的版本（带 `path=` 缓存名，svg/scale 2.0、mipmap）。本次 `import after` 没有改动快照里的任何一个（`import-after-tree-diff.json` 的 `b04_imports`：446 个，导入未改，ctex 存在，参数保留），因此不需要拷回工作树 |
| SVG 纹理缓存 | 按源 MD5 绑定进两份快照（`import-cache-binding.json`）：before 203 个，after 649 个，多出的 446 个即 B04；after 中与 before 相同的部分逐个相同（`after_common_equals_before`） |
| 包内预览 | `reference/` 8 张 1× 画布 PNG，取自 ZIP 成员，并按 ZIP 内 `SHA256SUMS` 核对，哈希见 `reference-previews.json`；只作栅格比对的参照 |
| 引擎 | Godot 4.7.2-stable（固定 `.tools` 副本，SHA256 `c7cccbf8…`），gl_compatibility，Apple M1 Max，Metal 4.1；扫屏时 vsync 关 |
| 驱动 | `drivers/artD_run.py`（`3d993c3c…`）、`drivers/artD_shots.gd`（`b974bf86…`）、`drivers/launch_guard.py`（`9c969b4d…`，同批B/C，取自 `3dc7983`）；本目录各运行用同一版本 |
| 导入器与记录（不在快照选择内） | `b04_import.py` `6c749180…`、`b04-import-record.json` `25b8eea6…`；prepare 先跑 `--check`（不写文件），结果 `importer-check.json`：446 imported，493 not imported（disabled 2、focus 181、lifecycle 300、superseded 10），0 problems |

### 2.1 来源与哈希登记

| 项 | 值 |
| --- | --- |
| 交付 ZIP | `research/RI-P5-formal-art-draft/deliveries/FT09-B04-state-motion-v004.zip`，SHA256 `6d939cbe…3468` |
| 包目录 | `RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/`；`manifest.json` `89c4772e…`、`SHA256SUMS` `a06b0bb6…`、`asset-list.json` `bc18625d…`、`profiles.json` `26c0b93a…`、`motion-contract.json` `592dd306…`、`display-policy.json` `bef76bc3…`、`checks/rotorless-derivatives.json` `706ffc8e…` |
| 暂存 | 按白名单把 ZIP 成员解到临时目录，核对后删除 |
| 写入变换 | **无**：446 张都是源文件的逐字节拷贝。门禁要求拷贝的 SVG 里没有命名空间前缀，即批C 那类 `ns0:` 前缀（批C §2.1） |
| 逐文件 | 记录 `files`（446 项：源路径、SHA256、字节数、目标路径）；`not_imported` 逐 id 列出 493 项及原因 |
| 回退 | 删除 `assets/formal/art-b04/`、`src/formal/ui/art_b04.gd` 与记录，再还原 `field_view.gd`、`selection_panel.gd`、`formal_main.gd`；`art-v004/states/` 原样在，回到 v004 状态图标 |

## 3. 试跑与断点

- 正式运行前，用同一份快照在本机 `/tmp/ir04/artd_try/` 调试截图驱动（不在本目录，不提交）。各次结果：

| 试跑 | 侧 | 结果 | 说明 |
| --- | --- | --- | --- |
| a | after | 644/0 | 尚无前后比对 |
| b | before | 541/0 | |
| a2 | after，对比 b | 37 项失败 | 见下 |
| b2 | before 重跑 | 541/0 | 新增状态栏几何记录 |
| a3 | after，对比 b2 | 2 项失败 | crowd 角标顺序 |
| a4 | after，对比 b2 | 1868/0 | |

- a2 的 37 项失败分两类：
  - 2 项是 crowd 的“每个被标记设备的角标中心在地图内”。原因是驱动比较的角标列表没有排序，加 `visible_a.sort()` 修复；a3 剩下的 2 项也是这个。
  - 35 项都来自 fp 两张截图的地图视口高度：b 为 549，a2 为 550，相差 1 px。视口矩形、地图矩形、原点、各精灵矩形、面板矩形与掩码外像素因此连带不同。b2 补记了状态栏几何：fp 截图里 StatusBar 高 23（y 697），悬停截图里高 24（y 696）。重跑 before（b2）后，这 1 px 在 a3、a4 与本目录正式运行中都没有再出现。
- 调试中还修了驱动的几处问题：变量类型标注、设备 id 取整，以及角标只有中心在地图矩形内才计入（视口外的设备不要求有角标）。
- 驱动修好后，本目录从 prepare 起一次跑完。本目录没有重跑，也没有作废运行。
- prepare 取基线哈希时，对 894 个尚未入库的新文件输出 git “fatal: path … not in 3874d88” 提示（446 SVG + 446 `.import` + `art_b04.gd` + `ft09_b04_runner.gd`）。这是正常现象，同批C。

## 4. 隔离与纪律

- 每次引擎运行都在 sandbox-exec 下：
  - 子进程不可读写 HOME（本目录与只读引擎除外）。
  - 子进程不可写两个默认存档根，也不可写快照（导入步骤只放开被导入的那份）。
  - HOME 读写探针 `home-canary.json`：读、写都被拒。配置文件哈希见 `isolation.json`：`run-protection.sb` `fa6a7e0b…`、`import-before.sb` `e531a7cd…`、`import-after.sb` `e930f357…`。
- 导入步骤 `HOME=<本目录>/import-home-<side>`，编辑器设置与文档缓存落在本目录内（tree-diff 的 `home_files`）。
- 进程闸门：每次运行前后共 51 个 `*process-gate.json`，全部 clear。同一时刻只跑一个引擎，结束时 0 个引擎实例。
- 默认存档目录元数据比对（不读内容）：两次导入（tree-diff 的 `defaults_identical`）与 23 次截图/回归运行（`*-default-comparison.json`）前后全部一致。
- 23 次运行后，快照对导入后清单逐文件一致（`*-input-integrity.json`）。

## 5. 运行清单（按时间顺序，UTC 2026-10-18）

`-base` 后缀的回归跑在 before 快照（基线 3874d88）上，作同机对照；不带后缀的跑在 after 快照上。

| 标签 | 侧 | 内容 | 起 | 结果 | 检查/失败 | 耗时 s | 说明 |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| prepare | — | 导入器 `--check`、两份快照、缓存绑定、sandbox 配置、HOME 探针、默认目录基线、参照预览 | 04:50 | 完成 | — | — | 不启动引擎；见 §3 的 git 提示 |
| import-before | before | `--headless --import` | 04:50:52 | PASS | — | 9.6 | 只新增 26 个 `.uid`；新增 F01/F02 整图 ctex+md5 共 4 个（PNG，不在 SVG 绑定内）；无删除、无改动 |
| import-after | after | `--headless --import` | 04:51:03 | PASS | — | 6.3 | 新增 28 个 `.uid`（多 `art_b04.gd.uid`、`ft09_b04_runner.gd.uid`）；缓存新增同 before；446 个 B04 `.import` 未被改动 |
| shots-before | before | 窗口截图 | 04:52:09 | PASS | 541/0 | 6.4 | |
| shots-after | after | 窗口截图 + 对比 before | 04:52:16 | PASS | 1868/0 | 8.6 | 含 `compare/` 17 张左右对比图 |
| reg-ft09b04 | after | `tests/formal/ft09_b04_runner.gd`（新） | 04:52:34 | PASS | 210/0 | 2.7 | §7.4 |
| reg-ft07ui | after | `ft07_ui_runner.gd` | 04:52:37 | PASS | 394/0 | 9.8 | |
| reg-ft07s | after | `ft07_session_runner.gd` | 04:52:48 | PASS | 266/0 | 1.8 | |
| reg-ft07b | after | `ft07_store_runner.gd` | 04:52:50 | PASS | 720/0 | 4.4 | |
| reg-ft03ui | after | `ft03_ui_runner.gd` | 04:52:55 | PASS（只有声明的既有失败） | 199/1 | 3.0 | 失败项“FT-04 R2 UI catch-up done: ready, t=203, report notice”同 S5/S6：期望的通知文字早于 6a6f80c（M1）；`-base` 同样失败 |
| reg-ft05 | after | `ft05_runner.gd` | 04:52:59 | PASS | 2629/0 | 89.8 | |
| reg-ft03m | after | `ft03_model_runner.gd` | 04:54:29 | PASS | 397/0 | 14.3 | stderr 仅声明的 t09 解析错误（故意喂非 JSON 存档） |
| reg-ft04m | after | `ft04_model_runner.gd` | 04:54:44 | PASS | 258/0 | 18.7 | |
| reg-ft04s | after | `ft04_session_runner.gd` | 04:55:03 | PASS | 176/0 | 13.7 | |
| reg-m1 | after | `m1_runner.gd` | 04:55:17 | PASS | 754/0 | 4.2 | |
| reg-m1fb | after | `m1_feedback_runner.gd` | 04:55:22 | PASS | 71/0 | 2.0 | |
| reg-ft07ui-base | before | 同上 | 04:55:25 | PASS | 394/0 | 8.8 | |
| reg-ft07s-base | before | | 04:55:34 | PASS | 266/0 | 2.0 | |
| reg-ft07b-base | before | | 04:55:37 | PASS | 720/0 | 4.4 | |
| reg-ft03ui-base | before | | 04:55:42 | PASS（只有声明的既有失败） | 199/1 | 2.1 | 同一失败项 |
| reg-ft05-base | before | | 04:55:44 | PASS | 2629/0 | 99.4 | |
| reg-ft03m-base | before | | 04:57:24 | PASS | 397/0 | 22.4 | 同一声明的 stderr |
| reg-ft04m-base | before | | 04:57:47 | PASS | 258/0 | 22.7 | |
| reg-ft04s-base | before | | 04:58:10 | PASS | 176/0 | 12.6 | |
| reg-m1-base | before | | 04:58:23 | PASS | 754/0 | 5.5 | |
| reg-m1fb-base | before | | 04:58:29 | PASS | 71/0 | 1.7 | |

- 23 次运行：快照全部未改；没有声明外的 stderr；看门狗都没有触发。
- 本机负载未记录。耗时与帧时间都是单次测量，不作性能结论。
- 截图走 SubViewport 通道（窗口模式引擎，不注入输入事件），不是系统级窗口截屏。

## 6. 观感对比（看这里）

夹具世界（都只在驱动里存在，`World.validate` 接受）：

- **开局（base）**：ft05 的 `base()`，F01 上 8 台设备，#1 G1 r0 在 C3。
- **状态（st）**：开局链 + 额外设备，所有设备都在 F01。各设备状态：

| 设备 | 状态 |
| --- | --- |
| #9 S1 | 半满 |
| #10 G1 J3 | 热损坏 + 本设备关（超温） |
| #11 G1 C8 | 寿命耗尽且正在 5 秒维修 |
| #12 G1 J7 | 寿命耗尽 |
| #13 G1 G7 | 健康 |

  走 1 个经营秒，以便有已发布的充放电数据。
- **场地暂停（fp）**：状态世界再把 F01 场地暂停、开自动维护，再走 1 秒。
- **拥挤（crowd）**：16 台寿命耗尽的 G1（r90，两列 × 8 行），每第 3 台为热损坏。

`shots-after/compare/` 下每张图左为 before、右为 after，同一世界、同一视口、同一缩放：

| 文件（`<名>-before-left-after-right.png`） | 内容 |
| --- | --- |
| `st-d100` | 1280×720，100%，昼，状态世界：#10/#11/#12 各一个 B04 角标（#10 主角标“热损坏”带“+2”），G1 换成机身 + 转子（**主看这张**） |
| `st-d075` / `st-d150` | 同上，75% / 150%（150% 时 #10–#12 不在视口内） |
| `st-fhd-d075` | 1920×1080，75%；对比图缩放 2/3 |
| `st-n100` | 夜间：B04 夜间角标与转子 |
| `st-d100-sel10` | 选中 #10：地面选中轮廓 + 详情面板三行（热损坏 / 超温 / 本设备已暂停，各带角标图） |
| `st-n100-sel10` | 同上，夜间 |
| `st-d100-sel11` | 选中 #11：维修中 + 维修进度行（“维修进度 20% · 剩 4 秒”与进度图） |
| `st-d100-sel9` | 选中 #9 S1：储能流行（“放电 ↑ 12 E/s”与放电帧） |
| `st-d100-hover1` | 悬停 #1 G1（C4）：悬停地面轮廓，原来的白色格框不再画 |
| `st-d100-hover-empty` | 悬停空地 F9：仍是白色格框，无轮廓 |
| `fp-d100` | 场地暂停：地图顶部横幅“本场地已暂停发电”，不加逐设备角标 |
| `fp-d100-sel12` | 场地暂停 + 选中 #12：寿命耗尽 / 本场地已暂停发电（场地开关）/ 自动维护已开启（设置，不是正在维修） |
| `base-d100` | 开局世界：只有 #1 G1 变化（机身 + 转子第 0 帧，与 v004 整图几乎相同） |
| `base-d100-wind3` | 同上，转子第 3 帧：转子转动的样子 |
| `crowd-d075` / `crowd-d100` | 拥挤：16 个单独角标，热损坏的带“+1” |

单张截图在 `shots-before/screens/` 与 `shots-after/screens/`（各 17 张，同名一一对应）。对比图哈希记在 `shots-after/result.json` 的 `records.composites`。

## 7. 数据（来自 `shots-*/result.json` 与 `reg-ft09b04/`）

### 7.1 导入纹理是对的图，且非空

方法同批C（加严版）：
- 包内预览（1× 画布）与导入纹理都铺在 50% 灰上。
- 纹理分别用 `Image.resize`（Lanczos）与 1× TextureRect（LINEAR_WITH_MIPMAPS）缩到 1×，在 0,0、±2、±4 等平移上比 RMS。
- 通过条件：0,0 必须**严格**最优；不透明像素数与预览相差 ≤ 15%；0,0 RMS 低于“空纹理”RMS 的一半。

8 张参照全部通过：

| 资源 | 1× 画布 | 不透明 px 纹理/预览 | 0,0 RMS Lanczos / 1× 绘制 | 次优平移 RMS（Lanczos） | 空纹理 RMS |
| --- | --- | --- | --- | --- | ---: |
| common/badge-heat-broken-day | 32×32 | 956 / 956 | 4.67 / 1.23 | 63.61（0,2） | 79.3 |
| common/badge-paused-night | 32×32 | 956 / 956 | 3.81 / 0.81 | 44.71（0,2） | 63.9 |
| motion/repair-progress-day-03 | 64×16 | 748 / 802 | 3.73 / 1.63 | 28.96（2,0） | 75.6 |
| motion/storage-charge-day-00 | 44×100 | 3186 / 3258 | 1.64 / 0.81 | 24.93（0,2） | 85.3 |
| motion/wind-rotor-day-00 | 100×100 | 925 / 927 | 1.25 / 1.00 | 16.25（0,2） | 22.6 |
| overlays/g1-r0-day-selected | 124×321 | 3896 / 3896 | 1.56 / 0.96 | 19.54（0,2） | 22.0 |
| overlays/s1-r0-day-hover-v005-proposal | 124×135 | 1396 / 1396 | 0.97 / 1.02 | 12.28（2,0） | 14.2 |
| wind-body/g1-r0-day-rotorless | 124×321 | 2210 / 2212 | 0.68 / 0.87 | 6.10（0,2） | 9.6 |

另外 `reg-ft09b04` 逐个 `load` 全部 446 个运行时路径，都是宽度 > 0 的 Texture2D。运行时路径去重后恰好 446 个，等于导入数。

### 7.2 画面变化只在预期区域内

17 张截图逐张比对，都有变化（PNG 哈希都不同）。每张在“掩码之并”**之外**的变化像素都为 **0**。掩码包括：
- 前后精灵矩形；
- 新旧状态图标与角标框；
- 选中/悬停轮廓；
- 详情面板、横幅。

掩码内“必须变化”的区域都确实变化了。例 `st-d100`：

| 区域 | 变化 px / 区域 px |
| --- | --- |
| #10 角标（含“+2”） | 1194 / 2301 |
| #11、#12 角标 | 各 752 / 1521 |
| v004 状态图标原位 | 752–814 / 1156 |
| G1 精灵（机身+转子，各台） | 557–1734 / 36952–38812 |

`st-d100-sel10`：选中轮廓 5769 / 38812，面板 29071 / 139608。`fp-d100`：横幅 4920 / 5712。

转子对照（开局世界 #1 G1，区域 [239,36,120,309]）：机身 + 转子第 0 帧与 v004 整图相比 RMS 0.149，变化 590 px（抗锯齿量级）；第 3 帧 RMS 9.35。即停在第 0 帧时外观与 v004 基本一致，转动时才看得出变化。

### 7.3 合同行为不变

3 个世界（base / state / crowd）× 144 格，before/after **逐项相同**：
- 占用（模型/视图/主场景三方）；
- 地块状态；
- 空闲与建造模式的悬停文字；
- 放置拒绝理由，每世界 2304 条，哈希相同；
- 432 个固定视点的命中格。

角标不接收点击：after 侧每个角标中心点命中的格都属于该角标自己的设备（state 3 个、crowd 16 个）。

### 7.4 状态规则（`reg-ft09b04`，210/0）

`tests/formal/ft09_b04_runner.gd` 用受控时钟的 Session 夹具与真实主界面检查：
- **资源表**：
  - ROTOR 8 项、OVERLAY 176 项；
  - 运行时路径 446 个且都能加载；
  - 地面轮廓与无转子机身的画布 = 对应建筑画布（22 类 × 4 向 × 昼夜）。
- **`status_modes`**：9 个组合，覆盖：
  - 超温阈值边界（等于阈值不算）；
  - 热损坏 + 超温 + 暂停排序；
  - 维修中取代寿命耗尽。
- **等级滞回**：17 个 `level_for` 用例；真实缩放 75–150%（格宽 72–144 px）始终是明细级 0。
- **发电判定**：场地暂停、本设备关、寿命耗尽、热损坏、维修中都不算发电。
- **储能流行**：
  - 充电、放电、净值 0、无已发布秒四种文字与帧；
  - 非储能设备不出行；
  - 真实经营 6 秒中按模型的 `s_ch − s_dis` 逐秒对上；
  - 充、放两种都观察到。
- **维修进度**：
  - 逐秒档位等于模型推算、单调不减、完成前不满格；
  - 4 秒后“维修进度 80% · 剩 1 秒”；
  - 模型完成后行消失。
- **转子**：
  - 枢轴在 G1 精灵内；
  - 12 fps；
  - 停转保持姿态偏移；
  - `reduced_motion` 冻结；
  - 视觉时钟走 100 秒，模型载荷与 `t` 不变。
- **面板**：
  - #10 三行与图标；
  - 切主题不走 tick 就刷新为夜间图；
  - 健康设备与电网无状态行；
  - 场地暂停 + 自动维护的三行；
  - 场地暂停时不转、不加逐设备角标，横幅在地图矩形内；
  - 同样的行复用节点；
  - 面板帧动画 8 fps，`reduced_motion` 时停在第 0 帧。
- **拥挤**：
  - 真实缩放下每台一个角标；
  - 强制紧凑级（level 1）时相邻分组为“N座”。紧凑级只能由测试强制，见 §8。

### 7.5 代价

| 场景 | 已加载 B04 纹理 | 启动 ms 前→后 | 首帧 ms 前→后 | 首帧后纹理内存增量 MB 前→后 |
|---|---:|---|---|---|
| base-1280 | 2 | 36.4 → 39.2 | 121.1 → 112.8 | 11.24 → 11.44 |
| crowd-1280 | 4 | 42.1 → 30.7 | 67.2 → 48.8 | 6.96 → 7.17 |
| state-1280 | 5 | 38.3 → 33.3 | 84.7 → 69.9 | 10.84 → 10.71 |
| state-1920 | 5 | 32.3 → 30.4 | 64.2 → 59.9 | 10.84 → 10.99 |

base-1280 是进程内第一个场景。纹理内存增量前后相差 −0.13 至 +0.21 MB。

平移扫屏（每帧平移 24 px，140 帧，vsync 关）：

| 扫屏 | draw calls 均值 前→后 | 帧间隔 均值/p95/max ms 前 | 后 | 视口渲染 cpu+gpu 均值/max ms 前 | 后 |
|---|---|---|---|---|---|
| crowd-d075 | 232.8 → 264.6 | 2.74/5.03/6.06 | 3.15/5.59/6.10 | 0.91/1.29 | 0.96/1.22 |
| st-d075 | 253.2 → 262.8 | 2.81/5.41/6.14 | 2.88/5.42/11.55 | 0.95/1.30 | 0.95/1.58 |
| st-d150 | 243.4 → 248.9 | 2.40/4.32/5.79 | 2.51/4.65/5.59 | 0.89/1.23 | 0.93/1.46 |
| st-fhd-d075 | 285.0 → 295.0 | 3.35/5.67/9.14 | 3.23/5.14/6.17 | 1.07/2.82 | 1.05/2.97 |

- draw calls 增加，crowd（16 台 G1）最多，+31.8。可能的来源是每台 G1 由一张整图变为机身 + 转子两张，以及“+N”文字片；未逐项拆分。
- 视口渲染均值前后相差 ≤ 0.05 ms。st-d075 after 有一帧 11.55 ms 帧间隔尖峰，属单次测量，不作结论。

## 8. 如实披露与待裁定

1. **紧凑/总览级到不了**：显示策略的三级（明细 / 紧凑分组“N座” / 总览）已按格宽实现，带滞回。但产品缩放 75–150% 时格宽为 72–144 px，始终是明细级，紧凑级只能由测试强制（§7.4）。请裁定：保留为休眠路径，或删去。
2. **focus 181 张推迟到 S7**：S7 引入键盘网格光标后才有设备焦点。届时把 `focus` 加进导入器 `OVERLAY_MODES` 重跑，作为 S7 内单独一小批提交，还是另开美术小批？请裁定。
3. **`reduced_motion` 没有玩家设置入口**：地图转子与面板动画都尊重该标志，但产品里目前没有设置能打开它（只有测试驱动设）。加设置项属于新 UI，待裁定。
4. **画法行为变化**：选中框由“建筑之上 4 px 蓝框”改为“建筑之下地面轮廓”，高建筑会盖住部分轮廓；悬停在建筑上不再画白色格框（§1）。请确认观感。
5. lifecycle 300 张按批准策略不用；disabled 2 张无对应机制；superseded 10 张由 v005 轮廓代替（§1）。
6. 转子只对现有三格 G1 几何（FT-01 v3 占格）；若以后 G1 改为一格，需要新美术与枢轴。
7. `art-v004/states/*` 冻结保留，不再被画。批C 的方案 A（35 组合回退 v004）不变，仍待裁定。
8. 代价：draw calls 最多 +31.8（crowd），一次 11.55 ms 帧间隔尖峰（§7.5）。
9. 试跑里出现过一次 1 px 地图视口高度差（§3），正式运行未再出现。原因未定位，可能与状态栏高度在 23/24 px 之间变化有关；这不是批D 改动引入的，b 与 b2 都是 before 侧。
10. reg-ft03ui 的 1 项失败是 S5/S6 已声明的既有失败，前后两侧相同；reg-ft03m 的 stderr 是测试故意制造的解析错误（§5）。
11. 不提交：
    - 114 个符号链接：`reg-ft07b*/scratch/` 下各 47 个（蓝图链接拦截夹具），`reg-ft03m*/scratch/links/` 下各 10 个（K-18 夹具）。它们都指向本机绝对路径，只提交其中的普通文件；以往证据同样 0 个链接入库。
    - 快照内导入生成的 `.uid`，以及工作树中的 `art_b04.gd.uid`、`ft09_b04_runner.gd.uid`。

## 9. 复现（从工作树根执行）

```sh
E=docs/verification/evidence/ft09/run-20261018T042954Z-artD
python3 -B docs/formal-art/b04_import.py ../../research --check
python3 -B $E/drivers/artD_run.py prepare
python3 -B $E/drivers/artD_run.py import before
python3 -B $E/drivers/artD_run.py import after
python3 -B $E/drivers/artD_run.py run shots-before before shots
python3 -B $E/drivers/artD_run.py run shots-after after shots "--compare=$(pwd)/$E/shots-before"
for k in ft09b04 ft07ui ft07s ft07b ft03ui ft05 ft03m ft04m ft04s m1 m1fb; do python3 -B $E/drivers/artD_run.py run reg-$k after $k; done
for k in ft07ui ft07s ft07b ft03ui ft05 ft03m ft04m ft04s m1 m1fb; do python3 -B $E/drivers/artD_run.py run reg-$k-base before $k; done
```

- prepare 以 `git archive HEAD` 作 before 快照，并要求工作树在快照选择内相对 HEAD 只多出本批覆盖文件（`.uid` 除外）、没有 `__pycache__`。
- 因此本批提交后复现，须先检出 `3874d88`，再把本批的 897 个覆盖文件以未提交状态放回工作树（哈希见 `fixed-input.json` 的 `after_files`）。
- `--check` 与 prepare 只读研究区。

## 10. 提交范围

- 提交：
  - 本目录根文件、`drivers/`（不含 `__pycache__`）、`reference/`；
  - 两次导入与全部截图/回归的子目录（不含符号链接）；
  - `../run-20261018T042954Z-artD-home-canary/own-marker.txt`（HOME 探针文件）。
- 不提交（本地保留）：
  - `source-before/`、`source-after/` 快照，可由 3874d88 加 §2 覆盖文件复现；
  - `import-home-before/`、`import-home-after/`，即引擎生成的编辑器设置与文档缓存；
  - 114 个符号链接（§8 第 11 项）；
  - `__pycache__`、`.uid`。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`，不含它自身。未提交的 import-home 文件的 sha256 见 `LOCAL-ONLY-SHA256SUMS`；快照目录不列。
