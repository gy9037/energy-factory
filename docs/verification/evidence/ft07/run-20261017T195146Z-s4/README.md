# FT-07 S4：图纸存储、删除标记与链接守卫（B 组）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§7.2「信封及文件名」「保存/删除定序」及份额段；§8 的 blueprint_store 行和 world_store 行；§9 B01–B04；§11 L-05、L-06；§12 S4 行。
  - 统筹开工指令：按 S0..S10 开工，分批提交，每批包含实现、测试和证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** e39d4e151c1b544dfa793c7d2ec3f2641954ab43（S3 及其 README 补记），叠加本批 3 个文件，只有叠加 v1（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 图纸 runner `ft07b-v1` | **720/0 PASS**：夹具自检 1、B01 107、B02 64、B03 62、B04 486（其中链接矩阵 405） |
  | 受影响回归（同一快照） | ft07s 266/0、ft07 205/0（A01 参考用例 v1）、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、ft05 2629/0、m1 754/0、m1fb 71/0，均 PASS。**ft04m 首跑 258/1 FAIL**：M-17 计时项 4184.2 µs/步，超过 4 ms 上限，当时主机 1 分钟负载 37–50。结果原样保留；负载降到 20 以下后以 `reg-ft04m-v2` 重跑，258/0 PASS（§4.3） |
  | 反例对照：27 个故意改错的 blueprint_store.gd / world_store.gd | **27/27 被检出**（§3） |
  | 隔离与完整性 | 进程门禁记录共 78 份（prepare、cases 各 1 份，38 次引擎运行前后各 1 份），全部为零实例。38 次运行的默认根元数据前后相同，快照输入不变。HOME canary 的读、写都被拒绝 |
  | 产品代码 | 新增 `blueprint_store.gd`（651 行）。修改 `world_store.gd`（+33 / −15）：加 `BP_DIR`；链接扫描覆盖 blueprints；`_lock_is_mine` 改为静默解析。session / world / layout / codec / commands / UI 未改；UI 尚未调用图纸存储（S5 起） |
  | **待统筹裁定** | §1 出入第 1–16 条。其中采用记录仍未找到（第 16 条，同 S2 第 10 条、S3 第 11 条） |

## 1. 本批范围

**`src/formal/save/blueprint_store.gd`（新增）：§7.2 图纸协议和 §8 的四个接口。**

- **文件。** 都在世界的 SaveRoot 下：
  - `blueprints/<field>/<id>.<gen16>.json`：save 代；
  - `.deleted.json`：删除标记；
  - `.pending`：正在写，从不加载。

  id 是 32 位小写 hex，由 16 个随机字节生成（`Crypto.generate_random_bytes(16)`，测试可替换 `id_bytes`），不用玩家名称。gen 取 1…2^53−1，16 位零填充。不合这个形式的名称一律忽略，原样保留。
- **信封。** 形式为 `{payload, sha256}`，其中 payload 是 §7.2 十个键的排序 JSON 文本。整个信封不超过 256 KiB：读时先按文件长度判断，超限的不读入、不解析；写时超限直接拒绝。
- **名称 `check_name`。**
  1. 任何位置有 C0 / C1 控制字符（U+0000–001F、U+007F–009F）就拒绝。
  2. 去掉首尾的 Unicode 空白。
  3. 剩下的须为 1–40 个码点。

  存的是去掉空白后的名称。
- **items。** 用 S1b 的 `Layout.normalize_intent` 检查：四个字段、精确整数、已知 kind、rot 0–3、在 mask 内、不重叠。不检查购地和科技，所以未购地或缺科技的规划可以保存，apply 时由报价拒绝。
- **单个文件的分类（`classify`）。** 按以下次序判定，命中即停：

  | 次序 | 条件 | 判定 |
  |---|---|---|
  | 1 | 超过 256 KiB | unknown |
  | 2 | 不是严格 UTF-8 | invalid |
  | 3 | 信封 JSON 无法解析 | invalid |
  | 4 | 信封不是恰好两个文本键 `{payload, sha256}` | unknown |
  | 5 | sha 不符 | invalid |
  | 6 | payload 不是 JSON 对象 | invalid |
  | 7 | format 不是 `energy-factory-formal-f1-blueprint` | unknown |
  | 8 | schema 不是 ≥ 1 的整数 | unknown |
  | 8 | schema > 1 | future |
  | 9 | rules / content 缺失或不是文本 | invalid |
  | 9 | rules / content 与当前不同 | mismatch |
  | 10 | 数值字面量不是范围内整数（复用 Codec 的检查） | invalid |
  | 11 | 字段集不是那十个键 | invalid |
  | 12 | 身份字段类型错，或 payload 的 field / id / gen / op 与目录和文件名不一致 | invalid |
  | 13 | 删除标记的 name 不是 `""` 或 items 不是 `[]`；save 的名称不是 trim 后的合规形式，或 items 不通过 `normalize_intent` | invalid |

  其余为 valid。另外，在读取这一层：最终名是目录、已提交名的 gen 超过 2^53−1、文件无法打开，这三种都判为 unknown，内容不读。
- **ID 的状态（`_decide`）。** 已提交名按 gen 从高到低排列，同 gen 时 `.deleted.json` 在前。从最高的一个开始判定：

  | 最高的已提交名 | 本身的分类 | ID 状态 |
  |---|---|---|
  | `.deleted.json` | valid | deleted |
  | `.deleted.json` | 其他任何分类 | blocked（只读，不回退） |
  | `.json` | valid | valid |
  | `.json` | invalid | 加一条说明，继续看下一个较旧的名称 |
  | `.json` | future / mismatch / unknown | 同名状态，是只读屏障 |

  - 所有已提交名都是 invalid 时，ID 状态为 invalid（出入第 4 条）。
  - 只有 pending 的 ID 为 residue，不算图纸（第 6 条）。
  - 高水位取该 ID 所有可辨名称中的最大 gen，包括 pending、损坏的名称和同名目录；超范围的名称按 2^53−1 计。
- **接口。**
  - `list(field)` 返回 `{ok, error, entries, used, max}`。每个 entry 为 `{id, kind, gen, name, readonly, error, notes}`，按 id 排序。只读的项带原因；它的标签取 payload 中格式合规的名称。
  - `read(field, id)` 对应 §8 的 `load`。只对 valid 的 ID 返回 ok，items 是新副本。其余状态返回 kind 和原因。pending 从不读取。
  - `save(field, id_or_null, name, items)`：
    1. 依次检查场地、名称、items、写锁，然后扫描。
    2. id 为 null 时是新 ID：先检查份额，再取 ID，gen 为 1。
    3. 否则是已有 ID：只允许 valid 或 invalid 状态，gen 取高水位 + 1。高水位已到 2^53−1 时拒绝。
    4. 提交，再清理。返回 `{ok, committed, id, gen, name, cleanup_warning, error}`。
  - `delete(field, id)`：只允许 valid 或 invalid 状态。在高水位 + 1 上提交删除标记（op delete、name ""、items []），然后删除该 ID 的全部健康 save 代。标记保留，ID 不会复活。
- **提交（`_commit`），按 §7.2 定序。**
  1. 对 blueprints/、场地目录、目标名和 pending 名做链接检查。
  2. 目标名或 pending 名已存在（文件或目录）时拒绝，不覆盖。
  3. 复查写锁，写 pending，flush，检查写错误。
  4. 读回字节：须与写入的相同，sha 相同，且按本身份分类为 valid。
  5. 复查写锁和链接；目标已存在则拒绝。
  6. 改名。
  7. 只有最终名下恰好是本次的字节（sha 相同）才算提交成功，改名报错时也按此判定。

  失败时较旧的代都不动，pending 原样留下。
- **清理（`_clean`）。**
  - save 后保留最新 3 个健康代（含本次）；delete 后 save 代一个都不保留。
  - 每删一个文件前都复查写锁、重新分类为 valid、检查链接。
  - 损坏的、未知的、其他版本的文件和 pending 从不删除。
  - 有应删而没删掉的，返回「保存成功，旧版本清理未完成」或「已删除，清理待处理」。这不影响 committed。
- **份额。** 每个场地最多 32 个未删除的逻辑 ID，只读的 ID 也计入。只在创建新 ID 时检查。
- **新 ID。** 目录中出现过的任何 `<32 位 hex>.` 前缀都算已占用，包括已删除的 ID、散落的名称和残留。撞号就重取，最多 16 次。随机源返回的不是 16 字节的 PackedByteArray 时，直接报错。
- **写锁。** 用 WorldStore 的同一把 writer.lock。`_writer()` 要求以下三条同时成立：
  - `ws.locked`；
  - 锁目录和 owner.json 都不是链接；
  - owner.json 中的 token 是本进程的。

  不满足时，写入一律拒绝，读取照常。
- **链接。** 每次打开、写、改名、删除前，都用 WorldStore 的 `_guard` 检查 blueprints/、场地目录和文件本身。扫描时逐个检查场地目录中的每个条目（pending 也包括在内）。发现链接后沿用 FT-02 K-18：释放写锁，整个存档根只读，链接不跟随、不移动、不删除。
- **测试钩子。**
  - `fault`：write / readback / clean / rename（absent、done、other），与 WorldStore 已有的 fault 用法相同。
  - `id_bytes`：新 ID 的随机字节来源。

  游戏从不设置这两个钩子。

**`src/formal/save/world_store.gd`（+33 / −15）。**
- 新增 `BP_DIR = "blueprints"`。
- `_scan_links`（世界打开时调用）的覆盖范围：
  - 原有：`world-*`、quarantine/、writer.lock/。
  - 新增：blueprints/ 本身，它的条目（场地目录），以及每个普通场地目录中的条目。

  原有的逐目录扫描抽成 `_links_in`，行为不变。
- `_lock_is_mine`：先确认 owner.json 存在，再用 `JSON.new().parse` 解析，不再用 `JSON.parse_string`。原因见第 12 条。返回值不变。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. **接口名 `read`。** §8 写的是 `load(field,id)`，但 `load` 是 GDScript 的全局函数，所以方法名用 `read`，语义按 §8 的 load。S5 接入时用这个名字。
2. **名称 trim 的范围。** 检查单只写「trim 后 1–40 个码点」。
   - 控制字符在任何位置都直接拒绝，不先 trim，所以 `"名字\n"` 被拒，不会被去掉换行后保存。
   - trim 的集合是 Unicode White_Space 中非控制字符的 19 个码位，例如 U+0020、U+00A0、U+3000、U+2028。零宽空格（U+200B）不属于 White_Space，不去除。
   - 文件中的名称也必须已经是 trim 后的形式，否则该代判为 invalid。
3. **unknown（只读屏障）的范围。** §7.2 只写「未知格式 / 缺少可辨身份阻断该 ID 的写入」。实现按两类划分：
   - **判为 unknown：**
     - 文件超过 256 KiB。不读入，无法判断它是损坏还是更新的格式，所以不当损坏回退。
     - 信封能解析，但不是恰好 `{payload, sha256}`。
     - format 不是图纸格式，包括世界存档的 payload。
     - schema 缺失、不是整数或小于 1。
     - 文件无法打开。
     - 最终名是目录。
     - 已提交名的 gen 超过 2^53−1。
   - **判为 invalid（可回退）：**
     - 不是严格 UTF-8。
     - 信封 JSON 无法解析（视为截断）。
     - sha 不符。
     - payload 不是 JSON 对象。

   请特别确认两条：「超限文件判为 unknown」和「信封 JSON 解析失败判为 invalid」。
4. **全部损坏的 ID。** 检查单只写了「最新明确损坏可回退较旧有效代」。所有已提交代都是 invalid 时：
   - ID 状态记为 `invalid`，没有可加载的内容；
   - 在列表中显示、可写、占份额；
   - 可以在高水位之上保存新代，也可以删除；
   - 原件都保留。
5. **屏障只看最高的已提交名。**
   - 最新代 valid 时，其下较旧的 future / mismatch / unknown 代不阻断该 ID。
   - 这些旧代也不会被清理：清理只删除重新判定为 valid 的 save 代。

   这里是按 §7.2「加载取最高可用提交代」理解的。
6. **只有 pending 的残留。**
   - 只有 `.pending` 的 ID 不列出、不占份额，read 报「不存在」。
   - 它的代号计入高水位，前缀算已占用。
   - pending 从不加载，也从不删除。没有自动回收，这与 §7.2「不做自动回收」一致。
7. **份额的细节。**
   - 按 §7.2：已删除的不占；只读的（future / mismatch / unknown / blocked）占，并在列表中标明只读和原因。
   - 第 4 条的 invalid ID 占；第 6 条的残留不占。
   - 份额只在创建新 ID 时检查。满额时，已有 ID 的新代和删除仍然允许（B02-quota）。
8. **硬链接。** Godot 没有区分硬链接和普通文件的 API，`is_link` 只认符号链接。实现能保证的是：
   - 从不写入已存在的名称（pending 或目标已存在就拒绝），所以不会经硬链接写入。
   - 读时按普通文件判断字节。硬链接指向别的代的字节时，身份不符，判为 invalid。
   - 清理只解除本目录中的那个名称；外部文件的其他名称和字节不变。
   - 硬链接不会使存档根只读，符号链接会。

   B04 只有 B04-hardlinks 这几个代表例。请裁定是否足够。
9. **图纸目录中的符号链接会使整个存档根只读。**
   - 运行中：图纸存储发现链接时，沿用 K-18：释放写锁，世界也不再保存。
   - 重开时：世界打开的 `_scan_links` 覆盖到场地目录中的条目，所以仍为只读并指出该链接。
   - 扫描只到这一层。场地目录中的同名目录只判为 unknown，不进入。

   §8 要求链接扫描覆盖 blueprints，但没有写发现图纸链接时世界是否也只读。请确认。
10. **复查锁和链接是「先检查、后操作」。**
    - 写 pending 前、改名前、每次清理删除前，都重新核对写锁和链接。
    - 检查和操作之间仍有时间窗口，这一点与 WorldStore 相同。
    - B04-links-race 只覆盖扫描之后、提交之前（在取 ID 的回调中）种下的链接。它不能证明没有竞态。
11. **只返回中文错误文本，没有原因码。** 四个接口的 error 都是中文句子，reasons.gd 没有新码；§8 没有规定图纸存储的码。S5 若需要码，请指示。
12. **`_lock_is_mine` 改为静默解析。**
    - 原来用 `JSON.parse_string` 读 owner.json。锁被接管后，owner.json 可能缺失或内容已变，这时引擎会打一行 JSON 解析错误，驱动会把它判为未声明的 stderr。
    - 改为先确认文件存在，再用 `JSON.new().parse` 解析。缺失、损坏、token 不同时仍返回 false，结果不变。
    - FT-03 / 04 / 05 / M1 回归都已通过。
13. **测试钩子在产品代码中。** `fault` 和 `id_bytes` 与 WorldStore 已有的 `fault` 用法相同，游戏从不设置。
14. **reg-ft04m 的计时项（§4.3）。**
    - M-17 是 FT-04 原有的计时检查，在高负载下失败。本批没有改 FT-04 代码，也没有改这项检查。
    - v2 在较低负载下通过，但 3361.2 µs 距 4 ms 上限只有约 16% 余量。
    - 请裁定：以后的证据中，这一项是否需要固定的负载门槛，或另行标注。
15. **受影响回归在 S4 又跑了一次。**
    - 本批改了 world_store.gd，所有存档路径都经过它。所以在同一快照上，把 FT-07 S3（ft07s、ft07）和 FT-03 / 04 / 05 / M1 的 runner 各跑了一次。
    - S9 仍按检查单，在最终版本上做一次。
16. **采用记录（同 S2 第 10 条、S3 第 11 条，仍未解决）。**
    - S4 的解锁条件是「P-1 及 L-05/06 协议采用、共用单写锁」（§12）。
    - `git grep` 只在检查单 §2 的 P-1 行和 §12 中找到这些词，没有找到采用记录。
    - 本批依据「按 S0..S10 开工」的指令和 v0.2 基线实现。请统筹确认，并决定记录是否需要补写、由谁补写。

**不在本批：**
- S5 起的 UI 接入，包括：
  - 图纸列表、保存 / 另存 / 删除对话；
  - 只读说明；
  - cleanup_warning 文案；
  - 「清理失败不允许重试成第二份」的 UI 约束。
- S8 中的「新轮保留图纸」。
- F04 的图纸 I/O 耗时。本批没有测量。

## 2. runner `tests/formal/ft07_store_runner.gd`（新增，1264 行，720 项）

**参数。** `++ --scratch=<绝对路径> --out=<绝对路径>`。每个用例在 scratch 下有自己的 SaveRoot。符号链接、硬链接和链接目标都在 scratch 内部（用 `/bin/ln` 建立）。runner 只写 scratch 和 `--out`，不碰默认存档根。

**ID 来源。** 默认是计数器（第 k 个 ID 为 `hid(k)`），个别用例会替换。

**世界。** 每个用例先用 WorldStore 写入一个日志为 `[]` 的世界，再取写锁，然后用同一把锁建立 BlueprintStore。多数组最后核对两项：
- 「world files untouched by blueprint I/O」：图纸 I/O 没有碰世界文件；
- 「the seeded [] world still opens unchanged」：这个 `[]` 世界仍按原样打开（B03 的旧档兼容）。

**输出。** 每项结果为 `{case, name, ok, detail}`。

| 组 | 项数 | 内容 |
|---|---|---|
| B-00 | 1 | 夹具布局合法 |
| B01 名称 / items / 规划 / 文件 / 大小 / 名称形式 | 107 | **名称 27。** 1 个码点、40 个码点（含 40 个增补平面字符）可以保存；文件名是 `<id>.<gen16>.json`，不是名称。17 种被拒：41 个汉字 / emoji / ASCII、空串、全空格、全角空格加空格，含 \t、\n、\r、U+001F、U+007F、U+0080、U+0085、U+009F，数字、null、数组。被拒时不写盘、不取 ID。首尾的 Unicode 空白去掉后为 40 个码点；读回的是 trim 后的形式；内部空格保留；像路径的名称只是标签。**items 17。** 项中多一个经济键、缺键；x 为小数、整数值浮点或文本；kind 不是文本；项不是对象；items 不是数组；rot 为 4 或 −1；未知 kind；场外；地形；重叠。这些都被拒；未知场地的 save / list / read / delete 也被拒；都不写盘。**规划 9。** 含未购地 F01-E2 和缺科技 T2-00 的规划可以保存，读回规范化的 items；报价标出 UNPURCHASED / TECH_MISSING；apply 带这两个理由拒绝，世界不变。**文件 38。** 手工构造的规范信封为 valid。sha 不符、截断、非 UTF-8、过长编码、payload 不是 JSON、payload 是数组：invalid。信封多一个键、信封是数组、其他格式（世界 payload）、schema 缺失 / "1" / 0 / 1.5：unknown。payload 多一个经济键、缺 name、缺 rules、rules 为数字、x 写成 3.0、gen 写成 1.0、x 超过 2^53−1；文件中 rot 5、重叠、地形、场外、项中有经济键；文件中名称为 " a"、41 个码点、""、"a\t"；payload 的 id / gen / op / field 与文件名不一致、field 未知、id 大写、gen 0：都是 invalid。**大小 6。** 恰好 262144 字节的有效信封可以加载；262145 字节为 unknown，不解析；超大的垃圾文件为 unknown，不当作损坏；classify 先判大小。**名称形式 10。** readme.txt、大写 ID、gen 不足 16 位、`.bak`、`.JSON`、缺点号这些名称都被忽略，原样保留；列表中每个种下的 ID 各一项 |
| B02 ID / 份额 / 故障 / 回退 | 64 | **ID 10。** 新 ID 取自随机源，gen 1；同一 ID 存为下一代；read 给出最新代；另存为新 ID，gen 1，允许同名；保留最新 3 个健康代；不论多少代都只算 2 个逻辑 ID；列表项（valid、gen 5、名称、可写）；read 返回新副本。**份额 15。** 存满 32 个 ID，used 32；第 33 个被拒，不写盘，且在取 ID 之前就检查。满额时已有 ID 的新代和删除仍然可以。删除释放一份（used 31，标记列为 deleted），之后新 ID 又能放下，used 回到 32。只有 pending 的残留不列出、不计入；只读 ID 列出并计入，再次满额；全部损坏的 ID 列为 invalid（可写）并计入；另一个场地有自己的 32 份。**故障 27。** write、readback、rename absent 三种故障下：都未提交并说明原因；所有已提交文件不变；旧的最新代仍可加载。write 故障留下半个 pending，readback 故障留下一个完整的 pending；rename absent 的错误指出目标不存在。改名报错，且最终名下是一份有效的旧文件（另一代的字节）：不算成功；该文件按身份判为损坏，回退到第 3 代。改名报错，但本次字节确实在最终名下：算已提交，第 8 代可以加载。清理故障：已提交，带清理警告；留下 4 个健康代和那个损坏代；下次保存时正常清理；损坏的第 7 代从不删除，字节不变；pending 从不加载、不删除。改名报错，且最终名下是外来文件：不成功；该文件成为 unknown 屏障（只读、不回退），save / delete 被拒，不写盘。**回退 12。** 最新代损坏时回退到第 2 代并附说明，列表显示回退的代和说明；下次保存写在损坏代之上（第 4 代），不覆盖它；损坏的第 3 代逐字节保留；清理保留 3 个健康代和损坏代。全部代都损坏：状态 invalid，没有可加载的内容，列为 invalid 且可写，新代写在其上；4 个损坏的原件都保留 |
| B03 版本 / 绑定 / 目标 / 高水位 / 撞号 | 62 | **版本 28。** 缺 rules：判为损坏，回退到第 2 代，仍可写（写在其上），种下的文件逐字节保留。future schema 2（items 形状未知）、其他 rules、其他 content、无 schema、其他格式这 5 种，每种都核对：屏障，不回退，显示标签；列为只读并带原因；save / delete 被拒；不写也不删；原文件逐字节保留。**绑定 3。** 第 2 代的字节放在第 3 代名下、另一个 ID 的字节放在第 4 代名下：判为损坏，回退到第 2 代；下一代是第 5 代；这些不一致的副本保留。**目标 3。** 最终名或 pending 已存在：拒绝，不覆盖；高水位越过散落的最终名和 pending，取 gen 11。**高水位 15。** 第 7 代的 pending 计入，下一代为 8；带 pending 名的目录也计入，为 13。最后一代 2^53−1 可以写、可以加载。代号用尽后 save / delete 带原因被拒，不写盘；另存为新 ID 仍然可以。超范围的 pending 名：高水位到上限，被拒；该 ID 仍可加载第 1 代。超范围的已提交名：unknown 屏障，不读取，save 被拒。最终名是目录：unknown 屏障，save 被拒。**撞号 13。** 已删除的 ID 只剩它的标记。与活 ID、已删除 ID、散落名称、残留撞号时都重取；16 次都撞则带原因拒绝，不写盘。随机源返回 []、15 字节、null 或文本：拒绝，不写盘 |
| B04 删除 / 故障 / 清理 / 阻断 / 只读 / 链接 / 竞态 / 硬链接 | 486 | **删除 9。** 在高一代提交标记，op delete、name ""、items []；健康的 save 代被删，标记保留；read 为 deleted，没有内容；列为 deleted 且只读，释放份额；不复活：save / delete 被拒，不写盘；重启后仍为 deleted，仍被拒；另一个 ID 不受影响。**故障 13。** write、readback、rename absent：都未删除并说明原因，已提交文件不变，仍可加载。改名报错但标记确实在其名下：已删除，之后读为 deleted。改名报错且标记名下是 save 文件：未删除；这个无法确认的标记阻断该 ID，不回退到第 1 代。**清理 5。** 标记已提交、清理失败：算已删除，带警告；旧 save 代留在标记旁边，但不复活；重启后仍为 deleted，save 被拒；重开时不自动清理。**阻断 7。** 最新标记损坏：blocked，不加载健康的第 2 代；列为 blocked 且只读；save / delete 被拒，不写也不删；future schema 的标记同样阻断。**只读 11。** 第二个 store 因锁被占为只读，仍可列表和读取；save / 另存 / delete 被拒，不写盘。第二个 store 接管后持锁；失去锁的旧 store save / delete 被拒，不写盘；新持有者可以写；持有者释放锁（没有 owner.json）后，旧 store 仍被拒。**链接 405 = 9 个位置 × 5 个操作 × 9 项。** 位置：blueprints 目录、场地目录、旧最终名、最新最终名、下一个最终名（指向文件 / 指向目录 / 悬空）、pending、删除标记名。操作：list、read、save、另存、delete。每一格都核对：符号链接已种下；操作被拒并指出该链接；写锁被释放；之后只读，另存被拒；没有取 ID；链接保留，不跟随、不移动、不删除；链接目标不变；世界文件不变；世界重新打开为只读并指出该链接。**竞态 16。** 在取 ID 的回调中（扫描之后、提交之前），把 pending 名或最终名种成符号链接。每种都核对：不保存，并指出该链接；写锁被释放；另一个名称从未写入；链接保留；链接目标不变；世界文件不变；世界重开为只读。**硬链接 20。** 第 2 代换成指向外部文件的硬链接，第 3 代的 pending 和第 5 代的最终名也种成硬链接。按普通名称读：第 5 代损坏，回退到第 2 代；下一代在所有硬链接名之上（第 6 代），仍可写；没有经硬链接写入任何内容。之后存第 7、8 代，清理只解除第 1、2 代的名称，损坏的第 5 代和硬链接 pending 保留；外部文件的名称和字节不变，旧代的另一个名称仍持有原字节。提交时 pending 或目标是硬链接（由取 ID 的回调种下）：按已存在的名称拒绝，不经它写入，store 仍可写 |

## 3. 反例对照（`mutant <name>`）

**做法与 S3 相同。**
- 每个反例只对当前叠加的 blueprint_store.gd 或 world_store.gd 做一处文本替换。
- 替换锚点在文件中只出现一次。新增的 `anchors` 模式在任何引擎运行前一次核对了全部 27 个锚点；每个反例运行时，在创建任何目录之前再核对一次。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，替换的原文和新文记录在 `mutant-*-mutation.json`。
- 默认运行图纸 runner（ft07b）。
- 通过条件：runner 退出 1，failures > 0，没有解析错误或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果均为 unchanged。

所有反例都只在叠加 v1 上用驱动 `c9a612b11666…` 跑过一次，没有重跑。

| 反例 | 文件 | 改动 | 失败项 / 检查项 | 代表性失败项 |
|---|---|---|---|---|
| b1-no-size-cap | bp | 去掉 classify 中的大小判定 | 1 / 720 | classify 先判大小。读文件路径会先按长度拒绝，所以只有直接调用 classify 的这一项失败 |
| b2-name-41 | bp | `NAME_MAX` 改为 41 | 6 / 720 | 41 个汉字 / emoji / a 应被拒 |
| b3-no-front-trim | bp | 不去首部空白 | 3 / 720 | trim 后为 40 个码点；读回为 trim 后的形式；文件中名称 " a" 应为 invalid |
| b4-gen-unbound | bp | 不核对 payload 的 gen 与文件名 | 6 / 720 | payload 的 gen 不同应为 invalid；该文件应按身份判损坏并回退到第 3 代 |
| b5-future-skipped | bp | future 改判为 invalid | 5 / 720 | future 屏障不回退并显示标签；列为只读；只读 ID 计入份额 |
| b6-mismatch-skipped | bp | mismatch 改判为 invalid | 8 / 720 | 其他 rules 是屏障；列为只读；save / delete 应被拒 |
| b7-barriers-writable | bp | future / mismatch / unknown 不算只读 | 20 / 720 | 屏障上的 save / delete 应被拒且不写盘；只读 ID 计入份额 |
| b8-mark-falls-back | bp | 只有有效的删除标记才决定 ID（坏标记被跳过） | 6 / 720 | 无法确认的标记应阻断，不回退到第 1 代；损坏的标记应为 blocked |
| b9-quota-counts-deleted | bp | 已删除的 ID 也占份额 | 6 / 720 | 删除后释放份额（used 31）；新 ID 又能放下 |
| b10-quota-counts-residue | bp | 只有 pending 的残留也占份额 | 3 / 720 | 残留不计入；计入只读 ID、全损 ID 之后的计数 |
| b11-quota-skips-readonly | bp | 只读 ID 不占份额 | 2 / 720 | 只读 ID 应列出并计入；随后应再次满额 |
| b12-quota-33 | bp | `>=` 改为 `>` | 8 / 720 | 第 33 个应被拒、不写盘，且在取 ID 之前检查 |
| b13-keep-4 | bp | `KEEP` 改为 4 | 7 / **721** | 应保留最新 3 个健康代；清理故障后应留下 4 个健康代 |
| b14-delete-keeps-gens | bp | 删除后按 KEEP 清理（留 2 个旧代） | 3 / 720 | 删除后该 ID 只应剩标记；健康的 save 代应被删 |
| b15-hw-skips-pending | bp | 高水位不计 pending | 31 / 720 | readback / rename absent 故障的结果和说明；write 留半个 pending、readback 留完整 pending |
| b16-over-range-ignored | bp | 超范围名称不抬高高水位 | 2 / 720 | 超范围 pending 名应使高水位到上限并被拒；该 ID 仍应加载第 1 代 |
| b17-taken-ignored | bp | 新 ID 不避开已占用的前缀 | 2 / 720 | 与活 ID / 已删除 ID / 散落名 / 残留撞号时应重取；16 次撞号应被拒 |
| b18-id-tries-17 | bp | `ID_TRIES` 改为 17 | 1 / 720 | 16 次撞号应被拒 |
| b19-pending-overwritten | bp | 去掉「目标或 pending 已存在」检查 | 4 / 720 | 已有的最终名 / pending 不应被覆盖；提交时的硬链接 pending 应按已存在拒绝 |
| b20-rename-trusted | bp | 最终名下有任何可读文件就算成功 | 3 / 720 | 改名报错且最终名下是有效旧文件 / 外来文件时不应算成功；标记名下是 save 时不应算已删除 |
| b21-no-lock-recheck | bp | `_writer` 不核对 owner.json 的 token | 4 / 720 | 失锁后 save / delete 应被拒且不写盘；新持有者应能写 |
| b22-scan-no-entry-guard | bp | 扫描时不逐项检查场地目录的条目 | 20 / 720 | pending 为链接时，list 应被拒并指出链接、释放写锁，之后只读 |
| b23-commit-no-name-guard | bp | 提交前不检查目标 / pending 是否为链接 | 4 / 720 | 提交时被换成符号链接的 pending / 目标：不应保存，应指出链接并释放写锁 |
| w1-open-misses-bp-dir | ws | 世界打开时不检查 blueprints 本身 | 5 / 720 | blueprints 目录是链接时，世界应只读打开并指出该链接 |
| w2-open-misses-field-dir | ws | 不扫描 blueprints 的条目 | 5 / 720 | 场地目录是链接时，同上 |
| w3-open-misses-field-entries | ws | 不扫描场地目录中的条目 | 37 / 720 | 旧最终名等为链接时，同上 |
| w4-lock-token-ignored | ws | `_lock_is_mine` 不比较 token | 3 / 720 | 失锁后 save / delete 应被拒且不写盘；新持有者应能写 |

（bp = blueprint_store.gd，ws = world_store.gd。）

**b13 跑了 721 项，结果原样保留，不是脚本错误。** B02-fallback 组对目录中剩下的每个原件各出一项。KEEP 为 4 时，第 1 代没有被清理，所以多出一项「corrupt original kept: …0001.json」。stderr 为空，其余各组都完整跑完。

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD e39d4e1 的已跟踪文件，范围是 `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`，共 479 个文件，清单见 `fixed-input.json`。
- 只叠加下面 3 个文件。其余 74 个 `src/formal` / `tests/formal` / `content` 文件逐字节等于 HEAD（准备时断言）。
- 工作树里还有未提交的美术改动 `field_view.gd`，快照中用的是它的 HEAD 版本。
- 叠加副本在 `drivers/under-test-v1/`。只有 v1 这一版，没有 reoverlay。

| 文件 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|
| `src/formal/save/blueprint_store.gd` | 新文件 | `ffc0ecb987d220fc…` |
| `src/formal/save/world_store.gd` | `d97cbbdb…` | `c1ac80432d588784…` |
| `tests/formal/ft07_store_runner.gd` | 新文件 | `a5e3985433e4d07e…` |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。

### 4.2 结果

所有 38 个标签都用同一份驱动 `c9a612b1…`（§4.4）。

| 标签 | runner | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-ft07b | ft07_store_runner `--check-only` | PASS | — | 1.5 |
| ft07b-v1 | ft07_store_runner | PASS | 720 / 0 | 4.7 |
| 27 个反例 | ft07_store_runner | 全部 DETECTED | 见 §3 | — |
| reg-ft07s | ft07_session_runner | PASS | 266 / 0 | 3.5 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`，sha `e50308151c488107…`，与 S3 相同） | PASS | 205 / 0 | 7.1 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 36.5 |
| reg-ft04m | ft04_model_runner | **FAIL; STOP**（保留） | 258 / 1 | 59.1 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 45.7 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 173.0 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 5.5 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 2.0 |
| reg-ft04m-v2 | ft04_model_runner | PASS | 258 / 0 | 26.4 |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`。它来自 t09 故意喂入的非 JSON 存档，与 S3 和 ft05/run-20261017T033948Z-ir03 的声明相同。驱动只对 ft03m 放行这一行。
- 其余 37 个标签的 stderr 都为空。
- 8 个回归标签由同一个批处理脚本依次启动。reg-ft04m 判为 STOP 后，后面的 ft03m / ft05 / m1 / m1fb 仍照常运行；它们互不依赖，判定各自独立。

### 4.3 reg-ft04m 首跑失败与 `-v2` 重跑

**失败的是一项计时检查，当时主机负载很高。不是 S4 代码的问题。**

- **失败项。** M-17「dense world mean step ≤ 4 ms (FT-02 §12.2 candidate; economy part only)」，实测 4184.2 µs/步（bootstrap 182.5 µs/步）。
  - 同组的「dense world (6 fields, 174 devices) 500 steps ok」通过，其余 257 项全部通过，stderr 为空。
  - S3 同一 runner 的同一项是 1782.8 µs/步。
- **主机负载。** 1 分钟负载在运行前为 36.92，运行后为 50.33（见 `reg-ft04m-process-gate.json`、`after-reg-ft04m-process-gate.json`）。CPU 前几位是几个 opencode 进程（各 75–150%）、next-server、fseventsd。S3 运行时负载约 14–17。用时 59.1 s，S3 是 16.0 s。
- **与本批代码无关。** 从 `tests/formal/ft04_model_runner.gd` 出发，沿 `res://…gd` 引用求出的脚本闭包中，不含本批叠加的 3 个文件中的任何一个。
- **保留。** 首跑的目录和全部记录原样保留，没有覆盖。
- **重跑。**
  - 每 30 s 读一次 `vm.loadavg`，1 分钟负载降到 20 以下后，以新标签 `reg-ft04m-v2` 重跑。
  - 结果 258/0 PASS。M-17 为 3361.2 µs/步（bootstrap 180.0），用时 26.4 s。门禁记录的 1 分钟负载：前 18.28，后 19.44。
  - 驱动、快照和参数都没有改。
- **余量。** v2 距 4 ms 上限只有约 16%。这项检查对主机负载敏感，见出入第 14 条。

### 4.4 驱动版本

- `drivers/ft07_run.py` 只有一版：`c9a612b116666957061b7b3e5a221e9bc82ff99606a9802927a19cd1163086ab`。
  - 写于 prepare 之前（19:51:46 UTC），之后没有修改。
  - 38 个 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
- 它由 S3 的驱动 `f3afda38…` 改来，差别如下：
  - runner 表加了 `ft07b`。它只接收 `--scratch` 和 `--out`，不接收 `--screens`。
  - `OVERLAYS` 换成本批的 3 个文件。
  - `MUTANTS` 换成本批的 27 个，每个反例指定自己的目标文件。反例默认运行 ft07b。
  - prepare 一开始就按 `*.svg.import` 和 `*.png.import` 绑定纹理缓存：200 项（SVG 198、PNG 2），都按 `.md5` 的 `source_md5` 与快照中的源文件核对。所以本批不需要 bindcache，`import-cache-binding.json` 的 `method` 文字也已改为与此一致。
  - 新增 `anchors` 模式：不启动引擎、不写文件，只核对每个反例的锚点在当前叠加中恰好出现一次。
  - 签发、运行、门禁、比较和判定的逻辑没有变化。
- `drivers/launch_guard.py` 的 sha 为 `9c969b4d…`，与 S3 相同，取自 3dc7983，未改。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`，规则说明见 `isolation.json`：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary。** 自有标记文件 `../run-20261017T195146Z-s4-home-canary/own-marker.txt`（内容为 `FT07 S4 self-owned HOME boundary canary`）。在沙箱内读、写都被拒绝，结果 `['r','w']`，见 `home-canary.json`。
- **进程门禁。** prepare、cases 各 1 份，38 次引擎运行前后各 1 份，共 78 份 `*-process-gate.json`，全部为 `clear: true`，没有其他 Godot 实例或游戏实例。门禁也记录了负载和占用 CPU 最多的进程，但不按负载拦截（§4.3）。
- **默认根。** 38 次运行前后，默认根的元数据（mode / size / mtime / inode / nlink）全部相同。只比元数据，不读内容。见 `*-default-comparison.json`。
- **输入完整性。** 38 次运行后，快照输入都与 `fixed-input.json` 一致，见 `*-input-integrity.json`。27 个反例的叠加副本都已还原并重新核对。
- **链接和硬链接。** 都只建在各标签的 `scratch/` 内。
- **未提交的内容：**
  - `source/` 快照（11 MB）；
  - 各标签下的 `scratch/` 存档（11721 个文件，含测试种下的链接）；
  - `screens/`（本批为空）；
  - `drivers/__pycache__`。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261017T195146Z-s4"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017），只供 reg-ft07 使用
python3 "$E/drivers/ft07_run.py" anchors            # 27 个锚点各出现一次；不启动引擎，不写文件
python3 "$E/drivers/ft07_run.py" parse ft07b
python3 "$E/drivers/ft07_run.py" run ft07b-v1 ft07b
python3 "$E/drivers/ft07_run.py" mutant b1-no-size-cap   # 同理：§3 表中其余 26 个
python3 "$E/drivers/ft07_run.py" run reg-ft07s ft07s
python3 "$E/drivers/ft07_run.py" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 "$E/drivers/ft07_run.py" run reg-ft04s ft04s     # 同理：ft04m、ft03m、ft05、m1、m1fb
python3 "$E/drivers/ft07_run.py" run reg-ft04m-v2 ft04m  # 等 1 分钟负载 < 20 后
```

- **本目录的实际次序：**
  1. prepare → cases → anchors → parse-ft07b → ft07b-v1；
  2. 27 个反例（b1…b23、w1…w4）；
  3. reg-ft07s → reg-ft07 → reg-ft04s → reg-ft04m（FAIL）→ reg-ft03m → reg-ft05 → reg-m1 → reg-m1fb；
  4. 等负载降下来 → reg-ft04m-v2。

  第一次引擎运行（parse）在 19:52:00 UTC，最后一次（reg-ft04m-v2）在 20:04:44 UTC。
- **驱动不覆盖已有结果。** 同名标签已存在时直接中止，所以复现要在新目录中进行，或换标签名。驱动按自己所在的位置确定运行目录。
- **快照的来源。** prepare 用 `git archive HEAD`。本目录的快照取自 e39d4e1。在本批提交之后的 HEAD 上重做时，快照里已经包含这 3 个文件，输入与本目录不同。要逐字节复现，需先检出 e39d4e1，再按 `fixed-input.json` 中的叠加 sha 放入 `drivers/under-test-v1/` 的 3 个副本。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本，sha256 `c7cccbf8…`。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、与 HEAD 相等的文件。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`prepare-process-gate.json`、`cases-v1-process-gate.json`、`after-*-process-gate.json`。
- 每个标签的记录：
  - `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`；
  - `<label>-stdout.txt`、`<label>-stderr.txt`；
  - 反例另有 `<label>-mutation.json`。
- `<label>/result.json`（runner 自身的输出，parse 标签没有）和 `<label>/save/godot.log`（38 个标签都有）。
- 驱动：
  - `drivers/ft07_run.py`、`drivers/launch_guard.py`；
  - `drivers/under-test-v1/`：3 个叠加副本；
  - `drivers/mutants/`：27 个反例文件。
- 同级目录中的 `../run-20261017T195146Z-s4-home-canary/own-marker.txt`。
