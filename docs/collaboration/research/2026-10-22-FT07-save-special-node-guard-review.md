# FT-07/FT-02 save layer 非普通节点静态保护：PM 首验

2026-10-22（Asia/Shanghai）。**结论：needs-fix（P1＝1，新增 P1-1）；其余交付范围、实现主路径、测试与受保护 run 的声明基本一致。P1-1 是大小写不敏感 APFS 上的静态别名绕过：一个已存在的 `World-2.JSON`（普通文件／FIFO／socket）不会被 `member_kind` 的精确名字比较发现，随后 target 的 `rename` 仍可能替换它。修复并补最小测试前，不建议接受、合并或关闭 M2/FT-07。**

标记：`[已验证]`＝本轮读 Git／文件／源码／证据并复算；`[推断]`＝读源＋平台语义推理，未运行；`[待验证]`＝须后续实测。
本轮身份：**PM 首验（本会话 OpenCode／DeepSeek，模型 `ollama-cloud/deepseek-v4.1-flash`）**；未参与执行，不是 Codex 或第三方盲审；只读复核，未运行 Godot／引擎、未复跑探针、未改产品／测试／证据，只新增本报告。不是自我验收。

- `R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P = R/product/energy-factory-art-p2-r2`（只读）
- 派工：`R/tasks/FT07-save-special-node-guard-dispatch.md`
- 报告：`P/docs/verification/FT07-save-special-node-guard.md`（20,738B／`4d83af94…287a72`）
- 交接：`P/docs/handoff/handoff-ft07-save-special-node-guard-20261022.md`（3,888B／`5885f716…430232`）
- 对照：`R/research/2026-10-22-FT10-s0-coordinator-acceptance.md`

## 一、身份与交付核对

| 项 | 声明 | 本轮核对 | 判定 |
| --- | --- | --- | --- |
| 分支／HEAD | `feature/ft07-save-special-node-guard` @ `d58ea99c` | `git rev-parse --abbrev-ref HEAD`、`git rev-parse HEAD`＝`d58ea99c78399ec5b06ea9120fb33d98972b3381` | [已验证] |
| 起点 | `aa1b0570` | `git merge-base aa1b0570 HEAD`＝`aa1b0570d6bdfa86a29154961f3493b4c500bb85` | [已验证] |
| 提交链 | `b7d409da` fix → `467987d6` test → `d9e6a571` probe → `08a2cf14` probe → `153c9d0e` docs → `f457da3b`／`d58ea99c` docs 修正 | `git log --oneline aa1b0570..HEAD` 恰好 7 个提交；父链连续；`d58ea99c` 为 HEAD | [已验证] |
| 合并／远端 | 无 push／merge | `git log --merges aa1b0570..HEAD` 为空；分支无 upstream；本地未见 merge。未连接远端核对 PR／远端分支（只读本地） | [已验证·本地] |
| tracked clean | 是 | `git status --porcelain --untracked-files=no` 为空。工作树仍有大量未跟踪 `.uid`／旧 evidence 目录，以及本次 `run-…-home-canary/`；均不在 `aa1b0570..HEAD` diff，见 P3-4 | [已验证] |
| 改动范围 | 只 save 两文件＋tests＋docs／证据 | `git diff --name-status aa1b0570..HEAD` 共 4,626 文件：4,620 个 `docs/verification/evidence` 全 `A`；`src/formal/save/world_store.gd`、`blueprint_store.gd` 两个 `M`；`tests/formal/ft07_store_runner.gd` `M`＋`ft07_guard_fixtures.py` `A`；报告、交接 `A`。`grep -v docs/verification/evidence` 后仅这 6 个文件 | [已验证] |
| 产品／测试改动量 | `world_store.gd` +53/−3；`blueprint_store.gd` +15/−6；tests +265 | `git diff --numstat b7d409da^ b7d409da`＝`53 3`／`15 6`；`467987d6^`＝`22 0`（fixture）＋`243 0`（runner），合计 265 | [已验证] |
| 内容／经济／合同 | content／五 JSON／schema／合同／设置持久化／其他 src 0 改 | `aa1b0570..HEAD` 非 evidence 路径只有上述 6 个；`content/`、`project.godot`、`export_presets.cfg`、`formal_main.tscn`、`assets/` 根下 0 diff；设置持久化代码 0 diff | [已验证] |
| 旧证据 0 diff | 旧 run／旧截图／旧 SHA 无修改 | `git diff --name-status aa1b0570..HEAD -- docs/verification/evidence` 的 4,620 条全为 `A`，`awk '$1!="A"'` 为空；无 `M`／`D` | [已验证] |
| 报告／交接 | 20,738B／`4d83af94…287a72`；3,888B／`5885f716…430232` | `wc -c`、`shasum -a 256` 逐项一致；报告 217 行、交接 41 行 | [已验证] |
| 产品／测试文件 SHA | 报告 §11 的四个 SHA | `world_store.gd`＝`cd32b319…b70cd`；`blueprint_store.gd`＝`2a66798a…79dee`；runner＝`61dd36c6…19c47`；fixture＝`008df430…8f30bf`，均与报告一致 | [已验证] |
| 引擎 | 4.7.2.stable.official.ed1daf0bf，二进制 SHA `c7cccbf8…18ccf` | 实测 Godot 二进制 `shasum -a 256` 与报告一致（只读哈希，未启动） | [已验证] |
| 报告／交接模型 | OpenCode／DeepSeek，session ID 执行者侧不可见 | 模型一致；session ID 未记录，见 P3-1 | [已验证／记录缺口] |
| 全量 run | `run-20261022T1052Z-guard-full`，63 结果／34,503／0／final PASS | 逐项复算见 §五 | [已验证] |
| 探针／变异证据 | probe／mutation 目录，SHA256SUMS | 两份 `shasum -a 256 -c SHA256SUMS` 全部 OK；probe `results.json` `5731bb6c…d3f8e269`；mutation `mutation.diff` `d4385d5c…ec09`、`result.json` `c12bb13f…12de`，均与报告一致 | [已验证] |

**小结**：分支、提交链、范围、产品／测试改动量、旧证据不变、报告／交接 SHA、关键文件 SHA、引擎 SHA 均与声明一致；没有发现夹带产品改动或旧证据改写。[已验证]

## 二、实现逐项复核

### 2.1 `member_kind` 与 `_exists_error`

读 `P/src/formal/save/world_store.gd:55-93`：

- `member_kind(dir_path, name)` 用 `DirAccess.open(dir_path)`＋`list_dir_begin()`；`da == null` 或 `list_dir_begin() != OK` 返回 `unknown`（fail closed）。
- 枚举 `get_next()`，精确比较 `n == name`；命中后记录 `current_is_dir()`；`list_dir_end()`。
- 命中后：`da.is_link(full) or is_dir or DirAccess.dir_exists_absolute(full)` → `nonregular`；否则 `FileAccess.file_exists(full)` → `plain`／`nonregular`。
- 未命中：直接 `absent`（这是 P1-1 的关键，见 2.3）。
- `_exists_error` 把 `absent`／`plain`／`unknown`／其他分别映射为 `""`／`已存在，不覆盖`／`无法确认（目录不可读），不覆盖`／`已存在（非普通节点：FIFO/socket/目录/链接等），不覆盖`。

与本地 4.7.2 实测矩阵（`P/docs/verification/evidence/ft07/run-20261022T1048Z-guard-probe/out/results.json`）对照：

| 节点 | `FA.file_exists` | `DA.file_exists` | `DA.dir_exists_absolute` | `FA.get_size` | 父目录 `get_files`／`list_dir_begin` | `is_link` | 当前 `is_dir` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| regular／empty | T | T | F | 8／0 | T／OK | F | F |
| directory | F | F | T | -1（ERROR） | dirs／OK | F | T |
| FIFO／socket（stale／live） | **F** | **T** | F | -1（ERROR） | T／OK | F | F |
| link→FIFO／socket | F | T | F | -1（ERROR） | T／OK | **T** | F |
| dangling link | F | F | F | -1（ERROR） | T／OK | **T** | F |
| hardlink（普通 inode） | T | T | F | 15 | T／OK | F | F |
| absent | F | F | F | -1（ERROR） | F／OK | F | F |

结论：`member_kind` 使用的 `list_dir_begin/get_next/current_is_dir`、`is_link`、`dir_exists_absolute`、`FileAccess.file_exists` 都是本机 4.7.2 实测过的语义；`DirAccess.get_size` 在 ClassDB 中确实不存在（`dir_get_size_method` 为空），产品没有使用它。产品源码 `src/formal/` 中 `OS.execute`／`mkfifo`／`/usr/bin/stat`／Python 0 命中；这些只出现在 tests／probe。**这部分符合派工。** [已验证]

### 2.2 正常保存、已存在普通文件、pending 与代际

读 `world_store.gd:386-428` 与 `blueprint_store.gd:575-622`：

- 写 pending 前：world 用 `_exists_error(root, tname)` 与 `_exists_error(root, tname + ".pending")`；blueprint 用 `_exists_error(target)` 与 `_exists_error(pending)`。`absent` 才继续；`plain` 返回原有“已存在，不覆盖”文案；`nonregular` 返回非普通节点文案；`unknown` 返回无法确认。普通已存在文件路径与旧行为一致（测试断言字节不变、无 pending）。
- pending 写完、读回前：world 与 blueprint 都要求 `member_kind(...) == "plain"`，否则返回“pending 已不是普通文件”；这避免继续读回已被替换的 pending。
- rename 前：world 新增 `_exists_error(root, tname)`；blueprint 把旧的 `_exists` 改为 `_exists_error(target)`。普通目标已存在仍得到与旧文案相同的拒绝；非普通得到新文案。
- 错误进入既有失败通道：world 返回 `_cf`（`ok:false`），`session.gd:195/315/348/…` 把 `c["error"]` 映射为 `SAVE_FAILED`；blueprint `_commit` 返回字符串，调用方保持“图纸未保存”／只读路径。未新增错误码或依赖。
- 正常首次保存／正常代际：B05 的 `normal world save` 生成 `world-2.json`、无 pending；既有 world／blueprint 正常保存用例保留；全量 run PASS。**未见正常路径回归。** [已验证]

### 2.3 P1-1：大小写不敏感 APFS 上的静态别名绕过（新增阻断项）

这是本轮发现的真实缺陷，且不是 TOCTOU；它是静态判断本身漏掉了已存在的目录成员。

**平台事实** [已验证]：

- `diskutil info /`＝APFS；`mount` 中 `/` 为 `apfs`。
- 只读 Python 核对：`P/PROJECT.md` 存在；小写变体 `P/project.md` 也存在，`os.path.samefile(PROJECT.md, project.md)`＝True；`os.listdir` 返回真实名 `PROJECT.md`；`"PROJECT.md" == "project.md"`＝False。即该卷大小写不敏感、保留真实大小写，而字符串比较仍区分大小写。

**源码事实** [已验证·读源]：

- `world_store.gd:70` 只做 `if n == name` 精确比较；未命中在 `:75-76` 直接 `return "absent"`，尚未执行 `:77-80` 的 `is_link`／`dir_exists_absolute`／`file_exists` 路径检查。
- `blueprint_store.gd:236-237` 完全委托同一个 `WorldStore._exists_error`，因此两条保存路径同样受影响。
- 旧实现对普通文件用 `FileAccess.file_exists` 判存在：`aa1b0570:world_store.gd:352`、`aa1b0570:blueprint_store.gd:233-234`。该 API 走 `stat`；在本机大小写不敏感 APFS 上，`world-2.json` 的路径解析会命中 `World-2.JSON` 别名，因此旧代码对**普通文件**会拒绝 [推断·平台语义；未运行确认]；对 FIFO/socket，旧 API 仍为 false（原缺陷），旧代码也漏。新代码对三者都漏：普通文件是对“既有行为”的回归，FIFO/socket 则是本任务本应修好却仍漏的静态节点。

**后果** [推断·平台语义；受只读约束未做写入复现]：

1. 若 target 已存在一个大小写变体 `World-2.JSON`（普通文件或 FIFO/socket），`member_kind(root, "world-2.json")` 返回 `absent`；写 pending 前检查通过。
2. `FileAccess.open(pending, WRITE)` 写的是 lowercase pending；写后 pending 检查通过；rename 前 target 检查仍返回 `absent`。
3. `DirAccess.rename_absolute(pending, "world-2.json")` 走 `::rename`；在本机大小写不敏感 APFS 上，目标路径解析到既有 `World-2.JSON`，POSIX rename 会替换它。S0 已实测同一 `::rename` 对 FIFO/socket 目标静默替换；大小写变体只是同一路径解析下的另一个名字。
4. 对 pending 的大小写变体，预检查同样漏掉；`FileAccess.open(pending, WRITE)` 可能先截断既有普通 pending；随后写后检查因枚举仍是真实大小写而报“pending 已不是普通文件”，但原 pending 已受损。target 的风险更高。

这直接违反本任务“静态已存在 target/pending 不覆盖、不删除、不改名”的核心承诺；报告 §1／§10 的“P1=0”只对精确小写名成立。**本复核新增 P1-1，建议 needs-fix。** [已验证·代码/平台事实；推断·写入结果]

### 2.4 最小返修（不自行实施）

1. `member_kind` 在 `return "absent"` 前增加与 OS 路径解析一致的兜底：把 `da.is_link(full)`、`DirAccess.dir_exists_absolute(full)`、`DirAccess.file_exists(full)`、`FileAccess.file_exists(full)` 也作为存在性判据；只有全部为假才 `absent`。`DirAccess.file_exists` 对本机 FIFO/socket 为 true（probe 已测），`DirAccess.dir_exists_absolute` 覆盖目录，`is_link` 覆盖链接；大小写变体由 OS 路径解析捕获。也可用 `DirAccess.is_case_sensitive(dir_path)` 仅在大小写不敏感时做不区分大小写的成员比较，但路径兜底更小且不误伤大小写敏感卷。
2. 在 B05（test-only）增加大小写别名夹具：在 scratch 中创建 `World-2.JSON`／`World-2.JSON.pending`（普通文件与 FIFO 各一），断言 `commit`／`_commit` 拒绝、节点类型／字节不变、无 target 替换；仅在 `DirAccess.is_case_sensitive(root) == false` 时断言，大小写敏感卷跳过或按不同预期。blueprint 同理。
3. 修复后至少重跑 `ft07st` 与全量受保护 run；P1-1 关闭前不要把 P1=0 写回报告。

### 2.5 残余竞争（明确保留，不是本 P1）

报告 §8 与派工一致：check→open、check→rename、pending 写后替换、链接竞态、硬链接、Windows／设备／reparse／live socket 均未消除或未验证；本补丁只承诺“检查时已存在的静态节点”保守拒绝。**这部分是已声明的残余风险，列 P2，不与 P1-1 混同。** [已验证·文档/读源]

## 三、测试复核

`P/tests/formal/ft07_store_runner.gd:1301` 起为 B05；夹具 helper 为 `P/tests/formal/ft07_guard_fixtures.py`（socket 用 `/tmp` 短路径 bind 后 `os.replace`，关闭后为静态 socket）。

- **计数**：`ft07st-01/result.json` 总 806 checks／0 failures；按 case 计数：`B05-kind` 10、`B05-world` 39、`B05-blueprint` 37，合计 86；与报告一致。 [已验证]
- **真实节点与断言**：测试用 `/usr/bin/mkfifo` 创建 FIFO、Python 创建 socket；测试侧 `/usr/bin/stat -f "%HT|%l"` 断言类型；`snap()` 用 `FileAccess.get_file_as_bytes` 比较目录名字节，`wfiles()` 比较 `world-*` 字节。正常 world 保存、target FIFO/socket/目录/普通文件、pending FIFO、target 链接→FIFO/socket、blueprint target FIFO/socket/目录/普通文件、pending FIFO、链接等均有“拒绝＋节点类型/字节不变＋无 pending/target”断言。 [已验证]
- **变异负控**：`run-20261022T1050Z-guard-mutation` 为 806 checks／20 failures，保留失败 run；失败含 world target FIFO/socket、pending FIFO、target 目录；blueprint target FIFO/socket、pending FIFO、target 目录、scan barrier 等；证明整组移除保护时测试确实抓住旧行为。`mutation.diff` 恢复旧的 `FileAccess.file_exists`／`dir_exists` 判缺。 [已验证]
- **诚实标注**：blueprint target socket 的 `save` 路径未单独断言；报告 `:122` 明确写“同一 `_scan` unknown 屏障为同路径推断”，HEAD `d58ea99c` 正是该修正。`_scan` 读源（`blueprint_store.gd:286-330`）确实用 `da.get_files()` 枚举 socket，`_read_file` 的 `FileAccess.open` 对静态 socket 失败 → `unknown` → read-only；因此该推断合理，但直接证据缺失，列 P3-3。
- **测试缺口**：没有大小写别名用例（P1-1）；`member_kind: unreadable parent` 实际传入 `root.path_join("missing")`（不存在的父目录），不是 chmod 不可读目录，也没有覆盖 `list_dir_begin() != OK` 分支（P3-2）；未做“写后－rename 前植入”的确定性夹具，变异只整组移除，写后 pending／rename 前分支未单独负控（P2-2）。
- **产品无子进程**：`grep -rn "OS.execute|mkfifo|/usr/bin/stat|python3" src/formal/` 无命中；测试侧依赖仅 test-only。 [已验证]

## 四、受保护 run 与证据

`P/docs/verification/evidence/ft07/run-20261022T1052Z-guard-full/`：

- **结果集合**：`final-integrity.json` 的 `results`／`expected` 均 63 个，集合相等；`PASS` 46、`PASS (compile only)` 17；`declared_failures`／`superseded` 为 null；`pass:true`，gate 为“exact result set and exact statuses … 0 failures”。 [已验证]
- **检查数**：逐 job 读 `result.json`，46 个 runtime job 合计 **34,503 checks／0 failures**；`ft07st` 806／0；`ft07ui` 19,799／0；`ft10m` 3,001／0；`m1` 766／0；`ft07st-01-stderr.txt` 0 字节。 [已验证]
- **manifest**：`SHA256SUMS.json` 2,981 条目、字节合计 140,667,856、文件自身 SHA `990190a0e9b740511978b6ffeeaa7457afdc6ce1524a3d76119f80bbd32fb166`；逐文件重算 0 missing／0 mismatch；排除列表含 `source/`、`inputs/`、`.godot`、`__pycache__`、`../run-…-home-canary`、symlink、自身。 [已验证]
- **探针／变异 SHA**：probe `SHA256SUMS` 10/10 OK；mutation `SHA256SUMS` 7/7 OK；probe `results.json`、mutation `mutation.diff`／`result.json` 的 SHA 与报告 §2/§6.1/§11 一致。 [已验证]
- **旧证据**：4,620 个新增 `A`，0 个 `M`／`D`；`git diff d9e6a571..HEAD -- src tests content` 为空；证据 `source/src/formal/save/*.gd` 与 `source/tests/…/ft07_store_runner.gd` 的 SHA 与 `d9e6a571` blobs 一致；`source-identity.json` 记 `snapshot_commit:d9e6a571`、`tests_commit_is_head:true`。 [已验证]
- **canary**：`final-home-canary.json`／`home-canary.json` 均 `pass:true`、before/after SHA 相同；但标记文件位于**未跟踪**的 `run-20261022T1052Z-guard-full-home-canary/own-marker.txt`，且 manifest 排除该目录；全新检出无法从分支重算该标记（P3-4）。 [已验证]
- **时间／截图**：prepare gate `2026-10-22T10:50:33Z`、final gate `11:01:52Z`；t1bshot／t2shot／sshot／hshot／k4fshot／artshot／ft10mshot 截图目录在证据树中并由 run 记录。 [已验证·存在性]
- **报告／交接数字**：806／20、34,503／0、63、2,981／140,667,856、`990190a0…` 均与实物一致；未发现“旧 run 被改写”或“计数对不上”。 [已验证]

## 五、残余风险（保留）

1. **TOCTOU／no-replace 未消除**：check→open、check→rename、pending 写后检查→读回/rename 之间仍有窗口；竞争替换可再次阻塞或覆盖。报告 §8 明确保留，派工也允许。 [已验证·文档]
2. **写后 pending 检查与 rename 前检查没有确定性植入测试**：静态 pending 用例在写前就拒绝，没有在“写后－rename 前”替换 pending／target 的夹具；变异只整组移除。 [已验证]
3. **Windows／设备／reparse／live socket 未验**：当前矩阵是 macOS APFS 静态节点；Windows 命名管道、保留名、junction、设备节点、持续监听 socket 均未测。 [已验证·文档]
4. **硬链接**：无 nlink API；预存硬链接按普通已存在拒绝，竞态植入的硬链接不可区分。 [已验证·文档]
5. **大小写／Unicode 别名**：P1-1 是大小写变体；Unicode 规范化别名未测（当前生成名是 ASCII，但用户可改名／恢复文件）。 [推断／P3]
6. **`member_kind` 枚举中途错误**：`list_dir_begin` 失败被 fail-closed 捕获；但 `get_next()` 返回空无法区分“结束”与“枚举中途错误”，理论上可被当作 absent（P3-5，未观察到）。 [推断]
7. **性能**：每次保存枚举父目录；报告 P3 说未测，当前目录很小。 [已验证·文档]

## 六、P1／P2／P3

### P1（阻断，修复前不建议接受）

1. **P1-1 大小写不敏感 APFS 的静态别名绕过**（`world_store.gd:70/75-76`；blueprint 委托同一函数）：已存在 `World-2.JSON`（普通／FIFO／socket）或 `World-2.JSON.pending` 时，精确名字枚举返回 `absent`，target rename 仍可能替换该静态节点；旧 `FileAccess.file_exists` 对**普通文件**在本机会捕获（推断），属于既有保护回归；FIFO/socket 旧 API 本就漏，是本任务仍未修好的静态节点。最小返修见 §2.4；需补 B05 大小写夹具并重跑。 [已验证·代码/平台事实；推断·旧 API 命中与 rename 结果]

### P2（跟踪，不阻断本报告的其余接受项）

1. **P2-1 残余竞争**：TOCTOU／no-replace 未消除；报告 §8 已明确，不能在后续文档中写成完整修复。
2. **P2-2 写后 pending／rename 前分支无确定性负控**：静态目标用例在写前拒绝；变异为整组移除；建议加 test-only 注入点或夹具。
3. **P2-3 Windows／设备／reparse／live socket**：未测；发布前需另补。
4. **P2-4 大小写／Unicode 别名的测试覆盖**：P1-1 修复时一并补；若决定排除，需用户明确接受残余并写入报告。

### P3（记录／文档）

1. **P3-1 执行者 session ID 未记录**：模型已记，session ID 执行者侧不可见；追溯性略弱。
2. **P3-2 “不可读父目录”测试名不实**：`tests/formal/ft07_store_runner.gd:1320` 用 `root.path_join("missing")`（不存在），只覆盖 `DirAccess.open` 失败；未覆盖现有但不可读目录和 `list_dir_begin() != OK`。报告 `:47/:126` 的“不可读”应改为“缺失/不可打开”，或补 chmod 夹具。
3. **P3-3 blueprint socket `save` 路径为推断**：报告 `:122` 已如实标注；`_commit` socket 已测，`_scan` 直接证据缺；当前可按同路径推断接受，但不应当作“直接断言”。
4. **P3-4 HOME canary 标记未跟踪**：`run-…-home-canary/own-marker.txt` 不在提交／manifest；`final-home-canary.json` 仍给出 before/after SHA，但全新检出无法重算标记。建议提交标记或把标记哈希纳入 manifest。
5. **P3-5 `get_next()` 中途错误不可区分**：`list_dir_begin` 失败已 fail-closed；枚举中途错误理论上可能被当作 absent；目前无实测触发。
6. **P3-6 性能未测**：每次保存枚举父目录；报告 P3 已记，当前目录规模小。
7. **P3-7 报告 §10 的 P1=0**：仅对精确小写名成立，未覆盖 P1-1；修复后应改写，而不是保留“P1=0”作为最终结论。

## 七、结论与边界

- **结论：needs-fix。** P1-1 是静态保护范围内的真实漏判，且在本机目标平台（macOS APFS，大小写不敏感）上可导致已存在普通文件／FIFO／socket 被 rename 替换；在它修复并补最小大小写测试前，不建议接受补丁、合并或关闭 M2/FT-07。若用户明确把“大小写变体”排除并接受残余，应另写裁定，不能由 PM 默认降级。
- 其余交付：范围、产品／测试改动量、内容／经济／合同 0 改、旧证据 0 改、探针／变异／全量 run 的 63／34,503／0／final PASS、2,981 条 manifest 与 SHA、报告／交接字节与 SHA，均与声明一致；未发现证据造假或计数对不上。
- 本轮只读：未运行 Godot、未复跑探针、未改产品／测试／证据；只新增本报告。**不自我验收、不关闭 M2/FT-07、不 push/PR/merge。** PM 首验后仍需统筹终验、用户当前 SHA 批准与协调者合并；P1-1 修复后应重新走该链。
