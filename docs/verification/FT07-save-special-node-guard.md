# FT-07/FT-02 save layer：非普通节点静态保护（报告）

状态：**review**。执行者不自我验收；未 push／PR／merge；不关闭 M2/FT-07；不写设置持久化或 V10 通过。
派工：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT07-save-special-node-guard-dispatch.md`。
执行者：OpenCode／DeepSeek（`ollama-cloud/deepseek-v4.1-flash`）；session ID 执行者侧不可见，记为未知；唯一执行者。
时间：初版 2026-10-22 18:35–19:05 CST（UTC 10:35–11:05）；P1-1 返修、重跑与文档 19:35–20:05 CST（UTC 11:35–12:05）。未触 3h/1.5h（派工 4h/2h）限制。

## 1. 结论

**P1=0（本任务范围；P1-1 已修复）。** 在 Godot 4.7.2 本机实测后，用纯 GDScript 的父目录成员枚举实现了最小静态保护：

- `world_store.gd` 的 `commit`：写 pending 前、pending 写完后、rename 前，目标/pending 若是已存在的目录成员（FIFO、socket、目录、链接、普通文件）即拒绝；不覆盖、不删除、不改名。
- `member_kind` 在精确名字枚举未命中时，不再直接返回 `absent`，而是先用 OS 路径解析兜底检查 `is_link`、`dir_exists_absolute`、`da.file_exists`、`FileAccess.file_exists`；只有全部为假才返回 `absent`。这关闭了 PM 首验 P1-1 的大小写不敏感卷别名绕过（`World-2.JSON`／`World-2.JSON.pending` 等）。
- `blueprint_store.gd` 的 `_commit`：同样的写前/写后/rename 前检查；`_scan` 原有的 unknown/read-only 屏障继续保留。`blueprint_store` 委托同一个 `member_kind`，修复同时覆盖 world 与 blueprint。
- 普通文件的正常 world/blueprint 保存行为不变；普通已存在文件仍按原错误“已存在，不覆盖”拒绝。
- 产品运行时**不调用**外部 `stat`、Python、`mkfifo` 或任何子进程；测试/证据才使用这些夹具命令。
- 竞争窗口保留：检查与 `open`／`rename` 之间仍有 TOCTOU；本补丁**不承诺**原子 no-replace，不消除 S0 已复现的竞争阻塞/替换风险。

## 2. 身份与固定件

| 项 | 值 |
| --- | --- |
| 产品根 `P` | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| 研究根 `R` | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle` |
| 分支／起点 | `feature/ft07-save-special-node-guard`，自 12 档终验 HEAD `aa1b0570` 新建 |
| 初版产品提交 | `b7d409da946b91bdd15b54ca32b6887ea7d2def1`（save guard） |
| 初版测试提交 | `467987d63013e85fdf747265f6ce2a13696a97eb`（B05 + fixture；265 insertions） |
| P1-1 返修提交 | `1c82d8fb23a5d47eabc4b972fdd0c4ee2a6a0d7f`（`member_kind` 路径兜底 + B05 大小写别名；产品/测试同一提交） |
| 探针证据提交 | `d9e6a5711ca04a61f61bb678c0656c6c7b753262`；`08a2cf14` 补录 `DirAccess.file_exists` |
| 受保护全量 run 源 | `1c82d8fb23a5d47eabc4b972fdd0c4ee2a6a0d7f`；产品/测试与当前分支除 docs 外 0 diff |
| 引擎 | Godot 4.7.2.stable.official.ed1daf0bf；二进制 SHA256 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf` |
| 主机 | macOS 15.7.4（Darwin 24.6.0／APFS），arm64 |
| PM 首验 | `R/research/2026-10-22-FT07-save-special-node-guard-review.md`（22,617B／SHA256 `1bf8101caf61a6870e67cb05c19b47ceb61f3e75d41d8c255817ac54494adf78`；P1-1、P3-2 来源） |
| 派工／依据 | 派工见上；S0 报告 `git show test/ft10-s0-type-probe:docs/verification/FT10-S0-file-type-probe.md`（15,324B／SHA256 `b3c095d2cecf8faffe33255d66dd735a0a8dba328fac3f37023c06cadbde8931`）；统筹 `R/research/2026-10-22-FT10-s0-coordinator-acceptance.md` |

说明：S0 报告不在 `aa1b0570` 的产品树中，实际存在于 `test/ft10-s0-type-probe`（报告提交 `35725d99`，交接 `be530dc7`）；本报告按该分支 blob 读取，不把 S0 的 docs 变更带入本分支。

## 3. S0 映射与本次复核

| S0 结论 | 本次处理 | 标记 |
| --- | --- | --- |
| 无 lstat／文件类型／nlink 公开 API | 未使用；ClassDB 方法枚举再次确认无 `DirAccess.get_size`，只有 `FileAccess.get_size(path)` | 已验证 |
| FIFO/socket：`FileAccess.file_exists=false`、`DirAccess` 侧可见、`get_size=-1` | 本机 4.7.2 复测一致；新增 `DirAccess.file_exists=true`、父目录 `get_files()`/`get_directories()` 可见、`list_dir_begin/get_next/current_is_dir` 可用 | 已验证 |
| 静态打开安全失败；竞争替换可永久阻塞 | 本任务不改变竞争结论；静态打开仍非产品路径，补丁只做存在性预检 | 已验证／保留 |
| `rename` 到 FIFO/socket/悬空链接目标会静默替换 | 用父目录成员判“已存在”后，静态目标/pending 不再进入 rename；竞争窗口仍可替换 | 已验证／残余 |
| 链接→FIFO/socket：`is_link=true` | 现有 `_guard` 已拒绝；本补丁保留并加测试 | 已验证 |
| 父目录链接的子路径 `is_link=false` | 现有逐段 `_guard`（root、blueprints/、field/）不变；本补丁不新增父目录链接逻辑 | 已验证／沿用 |
| `OS.execute("stat")` 可给类型但 7–10ms、平台相关、同样 TOCTOU | 仅用于测试/探针证据；产品运行时无子进程 | 已验证 |
| 现有 save layer 的 `file_exists` 判缺＋rename | 已替换为父目录成员判定；world 另加 rename 前目标检查 | 已修（静态范围） |
| PM P1-1 大小写不敏感卷别名 | `member_kind` 精确名枚举未命中后，仍用 `is_link`、`dir_exists_absolute`、`da.file_exists`、`FileAccess.file_exists` 走 OS 路径解析；全部为假才 `absent` | 已修（`1c82d8fb`） |
| S0 P2 #5 `is_link` fail-open 边角 | `member_kind` 对缺失/不可打开的父目录返回 `unknown`，调用方拒绝（fail closed）；`_guard` 的 root 打开失败仍 fail closed | 已验证／加固 |

## 4. Godot 4.7.2 实测矩阵

探针：`P/docs/verification/evidence/ft07/run-20261022T1048Z-guard-probe/`；1 个 Godot 进程、15 个夹具；夹具由 `harness.py` 创建，Godot 只读测量。原始结果 `out/results.json`（SHA256 `5731bb6cad87a322a62505608395b79425aa956fcec2ec430c10d809d3f8e269`）、stderr `out/stderr.txt`。

| 名称 | 实际类型（测试侧 stat） | FA.file_exists | DA.file_exists | DA.dir_exists_abs | FA.get_size | 父目录 get_files | is_link | list_dir_begin/get_next | 当前 is_dir |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| regular.cfg | Regular File | T | T | F | 8 | T | F | OK/T | F |
| empty.cfg | Regular File | T | T | F | 0 | T | F | OK/T | F |
| adir | Directory | F | F | T | -1（ERROR） | F（在 dirs） | F | OK/T | T |
| link_file | Symbolic Link | T | T | F | 8 | T | T | OK/T | F |
| link_dir | Symbolic Link | F | F | T | -1（ERROR） | F（在 dirs） | T | OK/T | T |
| link_dangling | Symbolic Link | F | F | F | -1（ERROR） | T | T | OK/T | F |
| hardlink.cfg | Regular File, nlink 2 | T | T | F | 15 | T | F | OK/T | F |
| fifo.cfg | Fifo File | **F** | **T** | F | **-1（ERROR）** | **T** | F | OK/T | F |
| sock_stale.cfg | Socket | **F** | **T** | F | **-1（ERROR）** | **T** | F | OK/T | F |
| sock_live.cfg | Socket | **F** | **T** | F | **-1（ERROR）** | **T** | F | OK/T | F |
| link_to_fifo | Symbolic Link | F | T | F | -1（ERROR） | T | T | OK/T | F |
| link_to_sock | Symbolic Link | F | T | F | -1（ERROR） | T | T | OK/T | F |
| plink | Symbolic Link→dir | F | F | T | -1（ERROR） | F（在 dirs） | T | OK/T | T |
| plink/inner.cfg | Regular File（经父链接） | T | T | F | 6 | T | **F** | OK/T | F |
| absent.cfg | 不存在 | F | F | F | -1（ERROR） | F | F | OK/F | F |

要点：

1. `DirAccess.get_size` 在本机 4.7.2 **不存在**（`ClassDB` 返回空）；`FileAccess.get_size(path)` 存在，但对目录/FIFO/socket/链接/不存在路径返回 -1，并在 stderr 打印 `ERROR: Failed to get size`。因此产品路径不用 `get_size` 做判定。
2. `FileAccess.file_exists` 对 FIFO/socket/链接→FIFO/socket 全部为 false；`DirAccess.file_exists` 对它们为 true；父目录 `get_files()`/`get_directories()` 与 `list_dir_begin/get_next` 也能看到它们。这是本补丁选择父目录成员枚举的依据。注意 4.7.2 的 `DirAccess.file_exists` 与 `is_case_sensitive` 都是**实例方法**（`da.file_exists(path)`／`da.is_case_sensitive(path)`），不能按静态方法调用；本次实现与测试均按实例调用。
3. `is_link` 对链接→FIFO/socket 为 true；对“父目录是链接”的子路径为 false（S0 同结论），所以既有逐段 `_guard` 不能省。
4. `OS.execute("/usr/bin/stat", ["-f", "%HT|%l", path])` 可区分 `Fifo File`／`Socket`／`Regular File`／`Directory`，但仅作测试夹具类型断言；单次子进程、平台语法不同、同样有 TOCTOU，未进入产品。

## 5. 最小实现

### 5.1 共用判定

`src/formal/save/world_store.gd` 新增：

- `static func member_kind(dir_path, name) -> String`：返回 `absent | plain | nonregular | unknown`。用 `DirAccess.open` + `list_dir_begin/get_next` 枚举父目录（`FileAccess.file_exists` 看不到 FIFO/socket）；精确名未命中时再用 OS 路径解析兜底：`da.is_link(full)`、`DirAccess.dir_exists_absolute(full)`、`da.file_exists(full)`、`FileAccess.file_exists(full)`。任一命中即按链接/目录→`nonregular`、普通文件→`plain`、其他非普通→`nonregular` 分类；只有全部为假才 `absent`。这覆盖大小写不敏感卷上真实名 `World-2.JSON` 而调用名 `world-2.json` 的别名。父目录缺失/不可打开或列表失败返回 `unknown`，调用方按拒绝处理（fail closed）。
- `static func _exists_error(dir_path, name) -> String`：`absent` 返回 `""`；`plain` 返回 `已存在，不覆盖`；`unknown` 返回 `无法确认（目录不可读），不覆盖`；`nonregular` 返回 `已存在（非普通节点：FIFO/socket/目录/链接等），不覆盖`。

`blueprint_store.gd` 的 `_exists_error(path)` 委托 `WorldStore._exists_error(path.get_base_dir(), path.get_file())`。

### 5.2 world `commit`

1. 写入 pending 前：`_exists_error(root, target_name)` 与 `_exists_error(root, pending_name)`；非空即返回失败（错误前缀 `目标或 pending`）。
2. pending 写完、读回前：`member_kind(root, pending_name) != "plain"` 即返回 `pending 已不是普通文件：未提交（pending 保留）`，避免对已被替换成 FIFO/socket 的 pending 继续读回。
3. rename 前：再查一次目标；已存在即返回 `目标<原因>（pending 保留）`。这是 world 原先缺少的 rename 前检查。
4. rename 后的原有校验、失败注入、cleanup、seq 递增逻辑不变。正常普通文件路径：目标/pending 均 absent → 行为与旧代码一致。

### 5.3 blueprint `_commit`

1. 写入 pending 前：目标、pending 均用 `_exists_error`；普通已存在仍返回 `目标或 pending 已存在，不覆盖`。
2. pending 写完、读回前：`WorldStore.member_kind(field_dir, pending_name) != "plain"` 即返回 `pending 已不是普通文件：未提交`。
3. rename 前：再查目标；普通已存在仍返回 `目标已存在，不覆盖`，非普通节点返回 `目标已存在（非普通节点...）`。
4. `_scan` 的 unknown/read-only 屏障不变：一个已存在的 FIFO/socket 作为某 ID 的最新提交名时，`save` 仍会在扫描阶段被“图纸只读”拦住；直接 `_commit` 的预检也独立成立。

### 5.4 边界

- 产品文件改动仅 `src/formal/save/world_store.gd`（累计 +60/−3；其中初版 +53/−3，P1-1 返修净 +7）与 `src/formal/save/blueprint_store.gd`（+15/−6）；测试累计 +402（runner +380、fixture +22；初版 265）。
- 未改 `codec.gd`、`save_root.gd`、经济模型、五 JSON、schema、合同文本、设置持久化。
- 未新增产品依赖；`OS.execute`／Python／`mkfifo`／`stat` 只出现在 `tests/formal/ft07_store_runner.gd` 与 `tests/formal/ft07_guard_fixtures.py`。

## 6. 测试与负控

B05 位于 `tests/formal/ft07_store_runner.gd`，共 **135 checks**（B05-kind 10、B05-case 3、B05-world 63、B05-blueprint 59；初版为 86，P1-1 返修新增 49）；夹具 helper 为 `tests/formal/ft07_guard_fixtures.py`（socket 用 `/tmp` 短路径 bind 后 `os.replace` 到长 scratch 路径，规避 macOS AF_UNIX 长度限制；创建后关闭，属静态 socket 节点）。测试侧用 `/usr/bin/stat` 断言节点类型；产品不使用。

覆盖：

- **正常保存**：world `commit` 成功生成 `world-2.json`、无 pending；既有的 world/blueprint 正常保存用例全部保留。
- **world target FIFO**：拒绝，FIFO 类型/内容不变，无 pending，无覆盖/删除，锁仍持有。
- **world pending FIFO**：拒绝，pending 仍为 FIFO，目标未写，目录字节集合不变。
- **world target socket**：拒绝，socket 类型不变，无 pending。
- **world target 目录**：拒绝，目录仍在。
- **world target 普通文件**：仍拒绝，错误含“已存在”，字节不变，无 pending。
- **world target 链接→FIFO／socket**：由既有 `_guard` 拒绝并命名链接；链接保留，外部节点不变，锁释放，root 只读。
- **blueprint target FIFO**：直接 `_commit` 拒绝，节点类型不变，无 pending，gen 1 保留；`save` 另由 `_scan` 的 read-only 屏障拒绝。**target socket** 的 `_commit` 已测；`save` 走同一 `_scan` unknown 屏障为同路径推断，未单独断言。
- **blueprint pending FIFO**：`_commit` 拒绝，pending 仍为 FIFO，目标未写。
- **blueprint target 目录／普通文件**：目录被拒；普通文件仍按“已存在”拒绝且字节不变。
- **blueprint target 链接→FIFO／socket**：`_commit` 的 `_guard` 拒绝并命名链接；链接保留，外部节点不变，锁释放。
- **member_kind 单元**：regular／dir／FIFO／socket／link→FIFO／link→socket／absent／缺失或不可打开父目录。
- **大小写别名（P1-1，仅在 `DirAccess.is_case_sensitive(root) == false` 时执行）**：`member_kind` 对 `World-2.JSON`／`World-2.JSON.pending` 返回 `plain`；world target/pending 的普通文件与 FIFO 别名均被拒绝，错误文案为“已存在”或“非普通节点”，别名节点类型/字节不变，不产生小写 target/pending；blueprint 的 `<id>.<gen>.JSON`／`.PENDING` 普通文件与 FIFO 别名同样拒绝，目标/待定名不写入、目录快照不变。大小写敏感卷跳过并记一条 skipped check。

开发期记录：初版第一次聚焦 run 为 806 checks／29 failures，原因是测试 helper 写成 `/bin/mkfifo`（本机实际 `/usr/bin/mkfifo`），导致 FIFO/socket 夹具未创建并级联；修正 helper 路径后同一 runner 为 **806/0**。该失败 run 未作为正式证据保留。

P1-1 返修后聚焦 run：`run-20261022T1141Z-guard-ci-st`，源 `1c82d8fb`，**855 checks／0 failures**，stderr 0B。新增别名用例在旧 `member_kind`（去掉路径兜底）上的负控为 **855/19 failures**，失败覆盖全部别名用例（含 target/pending 普通文件与 FIFO、blueprint 对应名）；负控证据见 `run-20261022T1158Z-guard-ci-mutation`。正式证据是下述受保护 run。

### 6.1 变异负控（保留失败 run）

证据：`P/docs/verification/evidence/ft07/run-20261022T1050Z-guard-mutation/`。

- 变异：删除 world/blueprint 的 `member_kind`/`_exists_error` 写前/写后/rename 前检查，恢复旧的 `FileAccess.file_exists`＋`DirAccess.dir_exists_absolute` 判定；产品/测试其余不变。
- 结果：**806 checks／20 failures**，退出码 1。失败包含 world target FIFO、world target socket、world pending FIFO、world target 目录；blueprint target FIFO、target socket、pending FIFO、target 目录；以及由这些状态级联的“节点类型不变/未写入”断言。
- 证明测试能抓住旧行为（尤其 world/blueprint target FIFO/socket 被 rename 静默替换，以及 blueprint `_commit` 直接覆盖）。
- `mutation.diff` 2,807B／SHA256 `d4385d5c0a0d0695a61c8289ee82b244806e2df098eab41c10f586f590efec09`；`result.json` 356,376B／SHA256 `c12bb13fe0f07c4a5be81e1157f88f8044deae5344bbe0443e1f07505e6f12de`；`run.json` 记录变异文件/runner/引擎 SHA。该证据是初版 runner（806/20），不含 P1-1 别名用例。

P1-1 别名负控：`P/docs/verification/evidence/ft07/run-20261022T1158Z-guard-ci-mutation/`，源 `1c82d8fb`，只把 `member_kind` 恢复为“精确名未命中即 absent”（去掉 OS 路径兜底），runner 与产品其余不变。

- 结果：**855 checks／19 failures**，退出码 1；失败覆盖 B05-case 的两个别名 `member_kind`、world target/pending 的普通文件与 FIFO 别名、blueprint target/pending 的普通文件与 FIFO 别名；旧代码实际替换/截断了别名节点。
- `mutation.diff` 846B／SHA256 `c898916ee0cc9c28d927bfb66db14510a90ea2485fa7e7a4b4a652505a53931e`；`result.json` 200,271B／SHA256 `509f0b87d4ea9dee107058cfb9330757a5b2849170c74fad95ab860f646484d0`；`run.json` 记录 mutant/fixed runner/引擎 SHA。

## 7. 全量回归与边界

受保护 run：`P/docs/verification/evidence/ft07/run-20261022T1145Z-guard-ci-full/`，源 `1c82d8fb23a5d47eabc4b972fdd0c4ee2a6a0d7f`；顺序 prepare → 17 parse → 24 headless → 6 LIFE → 16 windowed → final；同一时间一个引擎；UTC 11:42:33–11:52:55（63 job 墙钟合计 498.0s）。

- **final PASS**：63 个结果精确集合（17 `PASS (compile only)` ＋ 46 `PASS`）；`declared_failures`／`superseded` 均 null；输入未变、defaults／watched OS 路径与基线相同、HOME canary 通过。
- 46 个实跑 job **34,548 checks／0 failures**；本片 `ft07st` **855/0**（含 B05 135），相邻 `ft07ui` 19,819/0、`ft10m` 3,001/0、`m1` 766/0。
- 计数说明：只有 `ft07st` 的 +49 是本补丁预期变化；`ft07ui`（随机 key 区间）与 `pubd-*`（读者轮次）的检查数在既有 run 间本来就会波动（如 `ft07ui` 19,449–19,854、`pubd-s0` 113/117），所以 34,548 不应与旧 run 的 34,503 做逐 check 对等比较；两组均为 0 failures、状态集合相同。
- `SHA256SUMS.json`：**3,007 条目／140,034,930 文件字节／manifest SHA256 `a1fb34a6a5971956ebb7caf342da7aa5b450df95c983ff4289911d5df1ec15b5`**；逐文件重算 0 mismatch（排除 `source/`、`inputs/`、`.godot`、`__pycache__`、symlink 及自身）。
- 旧证据 0 diff：相对 `1c82d8fb`，本次返修只新增 `run-20261022T1141Z-guard-ci-st`、`run-20261022T1145Z-guard-ci-full`、`run-20261022T1158Z-guard-ci-mutation` 三个目录；旧 run／旧截图／旧 SHA 无 `M`／`D`。分支累计证据目录为六个（上述三个加初版 probe／mutation／full）。
- 产品 diff：`git diff --name-only aa1b0570..HEAD -- src/formal content project.godot export_presets.cfg formal_main.tscn` 仅 `src/formal/save/world_store.gd`、`src/formal/save/blueprint_store.gd`；`codec.gd`／`save_root.gd`／内容五 JSON／schema／合同／设置持久化 0 diff。
- `ft07st-01-stderr.txt` 为空；B05 的类型断言只来自测试侧 `/usr/bin/stat`，未进入产品 stderr。

## 8. 残余竞争（明确保留）

1. **check→open**：先列目录/判类型，再 `FileAccess.open(pending, WRITE)` 或 `open(target)` 读回，中间仍可被另一进程替换；替换成无写端 FIFO 时可永久阻塞主线程（S0 已复现 3/3）。
2. **check→rename**：预检目标不存在后、`rename_absolute` 前，目标仍可被替换成 FIFO/socket/悬空链接；POSIX rename 会覆盖它。本补丁只保证“检查时已存在的特殊节点”不被覆盖，不承诺 no-replace。
3. **pending 写后替换**：写完后 `member_kind == plain` 检查与后续 `get_file_as_bytes`/rename 之间仍有窗口；检查后的替换仍可能阻塞或替换。
4. **链接竞态**：`_guard`/`is_link` 与后续操作之间仍有窗口；S0 已记录 `is_link` 在 lstat 失败时可能 fail-open，本补丁的 `member_kind` 对列表失败 fail closed，但不能消除链接竞态。
5. **硬链接**：无 nlink API，识别不了“与外部共享 inode”的普通文件名；预存硬链接按普通已存在拒绝，竞态植入的硬链接仍不可区分。
6. **跨平台/设备**：Windows 命名管道、保留名、reparse point/junction，macOS/Linux 设备节点均未测；本补丁依赖 POSIX 目录成员枚举语义。

因此，本报告不声称“特殊节点已完全安全”或“save layer no-replace 已实现”；只声称静态已存在节点的保守拒绝，以及正常保存不变。

## 9. 未做／未验证

- 未做 Windows、设备节点、真实 live socket 持续监听下的保存（探针含 live socket 的 API 矩阵，B05 用静态 socket 节点）、导出模板、性能/24h。
- 未做完整 no-replace／TOCTOU 消除；未做竞争替换的负控（S0 已证竞争可阻塞/替换，本补丁不改变结论）。
- 未单独变异“只去掉 rename 前检查”或“只去掉写后 pending 检查”；初版负控是整组 guard 移除。P1-1 只做了“去掉 `member_kind` 路径兜底”的定向负控（855/19）。
- 未覆盖 Unicode 规范化别名、大小写敏感卷上的跨平台差异、Windows 设备/命名管道/reparse、live socket 持续监听；未测性能/24h。
- 未改设置持久化/SettingsStore/FT-11；未改经济/五 JSON/schema/合同；未跑首次玩家、Windows 集中验收、云/发布。
- 未自我验收；PM 复审、统筹终验、用户当前 SHA 批准与协调者合并仍必需。

## 10. P1／P2／P3

**P1：0（本任务范围；PM P1-1 已修复，待复审）。** P1-1 的大小写别名用例已入 B05，定向负控 855/19；修复后聚焦 855/0、全量 34,548/0/final PASS。P1=0 只对已覆盖的静态已存在节点（含 macOS APFS 大小写别名）成立，不代表 §8 的竞争窗口已消除。

**P2（跟踪，不阻断本报告）：**
1. 竞争窗口仍在（§8）；若未来要求 no-replace，需要 B3 原生 `open(O_NONBLOCK|O_NOFOLLOW)`＋`fstat`／`renamex_np`／Windows 等价实现，另立预算/合同。
2. rename 前检查目前由代码路径与静态目标用例间接覆盖，没有确定性的“写后-rename 前植入”测试夹具；如要逐行证明该分支，需要 test-only 注入点或更复杂的并发夹具。
3. Windows/设备/ live socket 未证；当前矩阵只覆盖 macOS APFS 静态节点。
4. 初版变异只做整组移除；逐检查点变异（写前/写后/rename 前）留后续。
5. Unicode 规范化别名未测（当前生成名是 ASCII，但用户可改名/恢复文件）；若要求覆盖，需另立夹具。

**P3（记录）：**
1. 测试侧 `/usr/bin/stat`、`/usr/bin/mkfifo`、`/usr/bin/python3` 是夹具依赖，不是产品依赖；产品只读 `DirAccess`/`FileAccess`。
2. 探针 `FileAccess.get_size` 对非普通/缺失路径会打印 engine ERROR（10 行）；这是诊断证据，也说明不应把它放进产品路径。
3. `member_kind` 每次保存会枚举一次父目录；目录很小（world 根、field 目录），未做性能测量。
4. B05 使用静态 socket（bind 后关闭、再 move 节点），不是持续监听的 live socket；类型判定与 live 相同（探针矩阵已含 live）；blueprint socket `save` 仍按 `_scan` 同路径推断（初版 P3-3）。
5. `ft07st` 检查数由 720 增至 806（+86），P1-1 后再增至 855（+49）；历史 run 比较应按同组区间看。
6. P3-2：`member_kind` 的“父目录不可读”测试实际传入不存在的 `root/missing`，只覆盖 `DirAccess.open` 失败；本报告与测试名已改为“缺失/不可打开父目录”，未补 chmod 夹具。
7. P3-4：`run-…-home-canary/own-marker.txt` 仍未跟踪、不在 manifest；全新检出无法重算该标记，只有本机 before/after SHA。
8. P3-5：`get_next()` 中途错误无法与“枚举结束”区分；理论上可被当作 absent，当前无实测触发。
9. P3-1：执行者 session ID 仍不可见；模型已记。

## 11. 产物、SHA 与复现

| 产物 | 路径／SHA |
| --- | --- |
| 产品世界存储 | `P/src/formal/save/world_store.gd`，SHA256 `9ded524a122be2811e51bbb7e6e4f6349c194c8ed55a867dd874c0e95292f5da` |
| 产品图纸存储 | `P/src/formal/save/blueprint_store.gd`，SHA256 `2a66798a0ecafe35387c565a21d4077cb02a87ef65e7f7cabe44dcc618e79dee` |
| 测试 runner | `P/tests/formal/ft07_store_runner.gd`，SHA256 `9a8f1ce400c4222c031c13c3ca27902482fcd38f16ed0bdd5cbed8835df599c9` |
| 测试 fixture | `P/tests/formal/ft07_guard_fixtures.py`，SHA256 `008df43096d53f2871e084d0f5ce9ba66c792456f5e8565969364988378f30bf` |
| 聚焦 run（返修后） | `P/docs/verification/evidence/ft07/run-20261022T1141Z-guard-ci-st/`（855/0；`result.json` SHA256 `ad68777a…f2a41e`，`run.json` `0887dece…211f67`） |
| 探针证据 | `P/docs/verification/evidence/ft07/run-20261022T1048Z-guard-probe/`（`out/results.json` SHA256 `5731bb6c…d3f8e269`） |
| 初版变异证据 | `P/docs/verification/evidence/ft07/run-20261022T1050Z-guard-mutation/`（806/20；`mutation.diff`、`result.json`、`run.json`） |
| P1-1 定向变异 | `P/docs/verification/evidence/ft07/run-20261022T1158Z-guard-ci-mutation/`（855/19；`mutation.diff` 846B／`c898916e…a53931e`，`result.json` 200,271B／`509f0b87…6484d0`） |
| 全量 run（返修后） | `P/docs/verification/evidence/ft07/run-20261022T1145Z-guard-ci-full/`（final PASS；`SHA256SUMS.json` 3,007/140,034,930，manifest `a1fb34a6…ec15b5`） |
| 报告 | 本文件 |
| 交接 | `P/docs/handoff/handoff-ft07-save-special-node-guard-20261022.md` |

复现：

```text
# 聚焦 store（含 B05，test-only）
HOME=<scratch home> <Godot 4.7.2 binary> --headless --path <P or snapshot> \
  --script tests/formal/ft07_store_runner.gd ++ --scratch=<abs dir> --out=<abs json>

# 全量受保护 run（按顺序；每个 job 一次引擎）
python3 P/docs/verification/evidence/ft07/run-20261022T1145Z-guard-ci-full/drivers/ft07_guard_run.py prepare <commit>
python3 .../ft07_guard_run.py <parse|job|life|windowed>
python3 .../ft07_guard_run.py final
```

## 12. 下一步

1. PM 复审 P1-1：读 `world_store.gd` 的 `member_kind`（精确名未命中后的四项路径兜底）、B05-case 与 B05 world/blueprint 别名断言、`run-20261022T1158Z-guard-ci-mutation` 的 855/19、`run-20261022T1141Z-guard-ci-st` 的 855/0、`run-20261022T1145Z-guard-ci-full` 的 `final-integrity.json` 与 `SHA256SUMS.json`。
2. 统筹终验；通过后再由用户批准当前 SHA（`1c82d8fb` + 本 docs 提交）与协调者合并。
3. 不关闭 M2/FT-07；不 push/PR/merge；Windows/设备/live socket/Unicode 别名/no-replace 仍按 §8/§9 保留。
