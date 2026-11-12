# FT08-V021-READINESS：Codex PM 计划就绪复核

2026-10-20（Asia/Shanghai）。唯一任务：复核既有 V021-01 计划在当前产品源上的可实施性。**结论：ready；新增 P1/P2/P3＝0/0/2。** 两项 P3 是非阻塞文档说明，下面已给新任务包明确的读取口径；无需改原计划、合同、产品或判据才能进入测试实施。这里的 ready 仅表示计划具备实施条件，不表示 V021、READ、Stage D、FT-08 或 M2 验收通过。

状态：**本报告交 review，待统筹独立复核；不得自我验收。** 本会话没有制作测试、启动引擎/游戏/parser/runner、创建 run、执行 sudo/root/系统追踪，没有改产品、测试、五 JSON、公共 DTO、保存文件、旧报告或旧 FAIL；只新增本文件。没有 commit/PR/push/合并，没有向执行者派工。完成本任务后停止，不承接实施、D3b 或 D4。

## 固定身份、方法与恢复

R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。下文源码及 `docs/`、`tests/`、`content/` 相对 P；`research/`、`decisions/`、`tasks/` 相对 R。L 为当前固定文件的实际行号。

已读取根 README、onboarding/current-stage、唯一 Ready Idea、协作试点、需求地图、根和产品 AGENTS/PROJECT、FT-08 任务与统筹交接（`tasks/coordinator-session-handoff.md:327–329`）、会话政策、runbook，以及锁定规范 §3/7/18–21/23。两处 STANDARD 的 SHA256 均为 `6c561dc8f7d07399c3115d75b2c39aa5c198a440040135b8db674e171c7a07a3`。较早入口中的角色/阶段摘要与当前任务存在时间差，本次依据最新决定、固定 Git 和实际产物说明差异，不修改历史入口。

角色：Codex PM。系统标识 GPT-6 系列；精确后端模型/推理档及本地 session 无独立可核字段，不补造。统筹交接 L329 记录本任务外层 handle `term_cb3bd20c-57c7-4a89-933e-d7d1bdd62634`，只引用派工身份。此次亲读源码和材料、独立执行 Git 比较、文件 SHA256、归档 JSON 的 checks/failed 重数及整数/Decimal 配方核算；未调用执行者 oracle/audit，不把过去审查者的执行工作算作本会话工作，也不冒充第三方盲审。

| 本次固定输入 | bytes | SHA256 |
| --- | ---: | --- |
| `decisions/2026-10-20-ft08-read-q-limited-acceptance.md` | 3626 | `b8e92a07ae21f00e46116f32778d307d23129db478262fb01b6abb4aef5451c9` |
| `docs/verification/FT08-Stage-D-D3a2-1f-plan.md`（下称计划） | 25419 | `a85d07faa255e1a3d28a652c49f1d7bf892a2295aab555c47ee38d3d84dc63cc` |
| `docs/verification/FT08-Stage-D-D3a2-plan.md` §8（L119–133） | 26502 | `ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e` |
| `research/2026-10-19-FT08-v021a-v021-01-addendum.md` | 16716 | `27cc3d9f0a8def94cc21686e6b5452ecb96a207322a86e40328278911d22db28` |
| `research/2026-10-19-FT08-v021a-v021-01-recheck.md` | 8100 | `a1006f23aec7e51a1597b939dd897ad0493cc01aa22b1793e5c71d3368e281f9` |
| `decisions/2026-10-19-ft08-v021-adoption.md` | 5908 | `f86d21f10a51eaf9813aca7bf71f95ee447363672e7c67bbf59beeabdf5520e7` |
| PM 合同 `research/2026-10-19-FT08-structure-outline-v0.2.1.md` | 80940 | `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084` |
| 技术 v0.1.2 `research/2026-10-19-FT08-technical-proposal.md` | 78668 | `4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8` |
| `research/2026-10-20-FT08-stage-d-d3a2-1e-read-review.md` | **17247** | **`690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`** |
| `research/2026-10-20-FT08-read-b3r2-review.md` | 26189 | `e5d5fdde5e26c65bebda6c7ad53e62c4dbcdae3654ac769548beaf81f0319754` |
| `docs/verification/FT08-READ-root-IO-runbook.md` | 20812 | `f56f1132af34aacf2e0641004a600c4a4419b9d1d918cc431a86ad5b73a8465a` |
| `decisions/2026-10-20-session-per-task-policy.md` | 1869 | `23904d5c64b280ff6697b07c0fd0cff1fbda2c1ef3b41b7c676b237abcdd8173` |

## A. 源、行号与行为漂移

**已验证：没有所点名四文件的字节/行号漂移，也没有产品行为修改。** 计划读取源为 `b3089cd004d83d0ce4f3f9b742afdfa1bd881a82`；feature 指针仍为 **`e6bfa1bbeb31353561231d1ea056ce1b10a9876f`**。实际工作区位于 `test/ft08-read-r9-b3r2`，HEAD **`bd72be2604347cd71bb17c8aca4bfa8748f2227c`**，不是 feature HEAD。`git status --short -uno` 为空，只表示 tracked clean；现场已有未跟踪产物，未清理、导入或当作已固定源码。

以 `git diff --name-only A B` 检查全部路径，并核产品路径及指定 LIFE 文件 diff：

| A → B | 变更路径数 | 分布 | docs/tests 之外 |
| --- | ---: | --- | --- |
| b3089cd0 → e6bfa1bb | 72 | docs 63、tests 9 | 0 |
| e6bfa1bb → `5cd44bdd662a9a92a90491ef67a58fc5e785bb89` | 227 | docs 220、tests 7 | 0 |
| e6bfa1bb → `1ea48be076f3bbce3192db21b4999b39f7eaea31` | 376 | docs 369、tests 7 | 0 |
| e6bfa1bb → `ec024949d666cf73e5c5cda8c75b37c686657c8c` | 610 | docs 603、tests 7 | 0 |
| e6bfa1bb → bd72be26 | 741 | docs 734、tests 7 | 0 |

以上均为双端树比较，未用空的 merge-base diff 混淆分支差异。全路径集合已排除产品、内容、资源、项目配置、包被修改；`src`/`project.godot`/`data`/`assets` 和 `tests/formal/ft08_life_runner.gd` 的显式 diff 也均为空。不能把“产品相同”写成“测试相同”——新增 READ IO 测试仍在 test 分支。

| 文件 | bytes／SHA256（盘上与上述固定 Git 四文件相同） |
| --- | --- |
| `src/formal/session/session.gd` | 42648／`d9f24496ab8aabde683fb4b4af38e605d516ed00752aa021c5d67f783001c242` |
| `src/formal/save/world_store.gd` | 15248／`c1ac80432d58878428c1201f6ce38e432e02946cbe87b0bc0a556dc6f9b2e0eb` |
| `src/formal/session/observations.gd` | 19533／`f3a69f6b3e82762898e5d9906a715ab791cfc658105c8682822dfb938c959d46` |
| `tests/formal/ft08_life_runner.gd` | 26534／`ed821ed9bc111341fbb5e3aec2b0bcfc651b021e38a018dd09bbe5d1d4693cc0` |

逐项核对计划 §3（L42–51）：

| 计划所引端点 | 当前精确位置与行为 | 最小更新 |
| --- | --- | --- |
| Session.start／LIFE 工厂/boot | Session L117；LIFE `_add_main` L21–27、`life_mount` L99–110。`formal_main.gd:238–242` 是 factory→hook→连接 changed→start；`ft07_ui_runner.gd:241–243` 注入原双钟 | 行号仍成立；LIFE 范围可精确到 21–27，不能只复制其 seed |
| submit L240–285 | L271–272 拒绝先返回；L273–278 原校验→capture_command→_save；成功后 L281–283 通知。`commands.gd:173–185` 同值 research 返回 PRIORITY_SAME | 无行为更新 |
| online L861–894、922–943 | 原 frame 调度、每帧同一个截止域；SAVE_EVERY 在 L32 为15。L933 捕获，L934 的 `<15` 且无事件才走内存发布；否则 L940–943 保存 | 无更新；T16 的周期触发成立 |
| _save/_save_checked L620–652 | L621 一次原 Store；失败按 ro_reason 分 readonly/halted；L628 保存冻结候选；L635 成功才 _published；L642–647 校验真实候选 | 无更新 |
| Store.commit L330–408 | 原锁/token、seq 高水位、拷贝候选换seq、真实 pending/读回/rename；W L357–360、R L369–373、N L379–380/394–395、D L381–383/391–408 | 无更新，不需新产品 seam |
| _published L594–610 | **L595–596 先清 pending/new_round→L597 world→L602 accept→L603 清侧车→L604–606 清布局态→L607–610 更新 last_saved_seq/ckpt/last_step** | 计划 L47 的“accept 后清 pending”顺序不精确，见 P3-02；其四点取证方案可保留 |
| Observations capture/accept | `_packet` L160–165，capture_step L168–192，accept L283–329。capture 分配 serial；accept 才 pub+1、入桶/明细与投影发布 | 无更新；不能要求捕获前后全部私有状态相同 |
| retry/_resume/_recover | L654–675 同 pending 再保存；L712–720/734–758 零 gap 直接 ready；L198–214 会产生真实状态通知 | 无更新；不能把 recovering 名称或 episode_count 变化算成真实补算 |
| begin/end_recovery L80–105 | L84 可增加内部尝试号；L95–102 在无模拟且完整时不分段，无成功批时回退最近完整摘要 | 无更新；adopt 须含 `_last_complete_recovery`、`_recovery_committed`，保留同 projection |
| RecordingSession | `ft07_recording_session.gd:1,19–59,111–124` 仍直接继承真实 Session，原参/原返回；health 包括缺 exit/绑定错误 | 无更新，不另改 Session 基类或绕过最终门 |

增补与旧 recheck 中 e6b4eb08 的行号只是其历史固定源定位，**不能**移作 e6bfa1bb 行号；当前执行引用以上映射。b3089cd0→e6bfa1bb 的源码漂移项为0；上表说明勘误不冒称新提交引入的回归。

## B. 四 job、配方与可执行性

**已验证（静态）：四 job 分离正确，S0–S8 判据足够明确，无必须修改产品才能完成的已知点。推断：可以按真实 frame、既有 fault 和测试端透明探针实现；动态可达性、保护及探针透明性仍待新会话取证。** 当前没有 `ft08_v021*` 实现，未运行不算失败。

配方依据为增补 L31–35/43–79、总计划 L121–133、专项计划 L63–119。独立读取五 JSON 与原 Commands/Session：八台参考坐标在 `reference-cases.json:3–68`，成本1020C、自然余款980C（L69–77）；按零旋转 footprint 独立重数19个无重叠格，新增 C1(9,9)未占且远离原链。新 C1 价格50C。测试种子明确另设2000C/RP0，不能冒充自然成长。`d3_seed:46–58` 会取当前墙钟并设大资金，LIFE seed L85–88 还把 RP 设为1234567，故只复用构造方法，必须在 seed commit 前显式固定 A/余额/RP/研究与开关，不照搬其默认值。

`economy-time.json:3–9,33–45` 给 offset360、早高峰[360,540)、居民0.050C/E；原八台 G1=24E、R1=6E/0.10RP/E、U1=60E、四网段各80E。16步均在同价段，科研优先后售18E，每步900000µC/600000µRP。这是一组静态预期；每步原报告仍必须实证没有其他保存事件，不能只用这些方程认定运行通过。

| 子例 | t/ckpt/n | coins_uC／rp_uRP | 硬判据 |
| --- | --- | --- | --- |
| S0 | 0/0/0 | 2000000000／0 | A=1700000000000ms、mono0；合法种子真实 commit/close，原 Session 加载 ready；无 job/queue/catchup/hint，账与明细空 |
| S1 | 1/0/1 | 2000900000／600000 | 双钟同步+1秒，真实 frame；未完成 job 同钟续泵 |
| S2 | 1/1/1 | 1950900000／600000 | 实际 submit build C1(9,9,0)成功；新ID9、费用−50000000 在 open，不新增经营秒 |
| S3 | 1/1/1 | 同S2 | 同值 priority research 拒绝 PRIORITY_SAME，无 commit/capture/发布增量；请求 trace 本身正常增加 |
| S4 | 2/1/2 | 1951800000／1200000 | build 闭入本步桶，open归零；2−1=1 不保存 |
| S5 | 15/1/15 | 1963500000／9000000 | 逐秒推进，无额外提交；sale13500000/build−50000000/RP9000000，open0 |
| S6 W/R/N | 已发布15/1/15；候选16 | 旧同S5；候选1964400000／9600000 | 16−ckpt1=15，真实 Store 入口命中；halted/pending、ro_reason空；旧核心账冻结 |
| S7 W/R/N | 同S6 | 同S6 | 同fault再真实 retry10次失败；同 pending/侧车完整值/hash/serial，不重跑经营/capture/accept |
| S8 W/R/N | 16/16/16 | 1964400000／9600000 | 清fault，第11次retry成功，sale14400000/build−50000000/RP9600000、open0；只接纳候选一次 |
| D | 16/16/16 | 同S8 | done原 rename 及target hash验证成功；本次1个成功commit，无 halted/失败循环；再retry＝NOTHING_TO_RETRY，无新commit/账/秒 |

W/R/N 每 job 的 Recording 与 explicit_default 两 lane 各自 fresh 保存根、完整重走前置，互不复用 pending/锁/世界。每 lane 的 **S6–S8 为12次尝试＝11失败+1成功**，其中首次失败+10次失败retry+最后成功retry；seed/build不计入12。以 s_build 为准，seq依次+1…+12、失败期间 last_saved_seq=s_build；若 seed1/build2，则成功seq14。D单独seq3成功。两lane四job合计目标区间74次尝试/66失败/8成功，不能把它报作一个 Session 的次数；shutdown等收尾保存另列、不混入目标区间。

W须保留半写 pending；R落盘 pending 可以完整，失败来自比较缓冲被翻位；N完整 pending 保留且target缺失；D已移动为正确target。禁止要求所有候选落盘字节相同、失败目录完全不变或 pending 都坏；Store依法替换seq和封套，Session冻结pending/packet完整业务载荷不得变化。首次失败前后的私有 event_serial 可由16到17；S6形成后重试固定。无其他发布时 pub为16→失败仍16→成功17，不能把serial分配当已发布。

取证边界足够：Store原 super 返回→Obs accept enter/exit→原 changed 首次完整T16/ckpt16→retry返回ready（计划 L55、116–120）。Store-return仍可见旧world；accept内部ckpt可仍为1，pending已清；完整发布后的 changed 才检查 world/账/ckpt一致。失败的公开 DTO 允许 state由ready变halted；成功retry的中间通知可为recovering/完整性stale。**冻结的是已发布金额/窗口/事件/来源与候选，不是要求所有状态字段、query_us或selected缓存逐字不变。** 老读者已返回容器仍须原样，最新查询不得提前读T16。

S6起双钟固定 wall=A+16000/mono16000000，成功候选anchor同wall。原 retry 不再 tick；零credit检查无 C0/catchup/恢复批/新segment，最终 n16、不新epoch、不造恢复通知。内部 episode_count可增加，公共摘要在最终ready应维持合法无恢复语义；不能清hint/summary/state掩盖偏差。

测试端可行路径：`ft08_rec_store_probe.gd:13–22` 的全属性adopt/同一writer状态，`ft08_pub_observations_probe.gd:9–19,36–53` 的capture/accept一次super，`ft08_read_step_probe.gd:6–25` 的OperatingStep原属性/原参/原返回计数。**只借透明模式**：旧REC spy L30固定T7201且会重设fault，不能直接拿来证明T16/D；LIFE spy也非四fault实现。新spy不得重开/关闭原Store、换token、伪造返回或漏近期内部槽；projection对象保留同一身份。原Main仍唯一take消费者，探针回调同步只读、有界、无await/业务请求/抢take。

尚未固定但属新会话实施准备的项目：新文件实际SHA/提交、run-id、driver精确argv、seed验证结果、adopt覆盖清单/相等检查、同步changed订阅位置、完整快照序列化/hash方案、逐字段身份差异名单及最终结果文件格式。现有计划已说明目标与失败出口，这些不是需改合同的判据空缺；运行前必须落入manifest/源码，未就绪不得先跑。需特别固定全DTO比较中的 state/临时恢复完整性与身份字段语义，不能整块删DTO/receipt规避差异。

**不批准点：**若真实执行发现只有新增/修改产品 Session/Store/Codec/projection seam、公共setter/DTO/argv故障入口、经营/保存规则、强写ckpt/job/pending/queue或降低budget才能取得证据，立即留partial与未运行后续并停止；本ready不覆盖这些改动。当前静态核对未发现这种必要性。

## C. 旧证据承接与不可替代项

本次亲读相关交付/复核和当前决定，另直接读取下列 run 的原 `*/result.json` 和 `final-integrity.json`，重数 results[].ok。下表“x/y”沿旧报告含义为**总checks/failed**，不是把失败项又计成通过项。本次未重跑、未重验全部旧归档成员或图片，也未重新验收这些子批。

| 固定旧证据 | 读到的结果/final与可承接范围 | 不可抵 V021 |
| --- | --- | --- |
| PUB-N：`run-20261019T164020Z-d3a2-pub-r3/pubn-01/result.json`；SHA `ee11aba61cf58ded2ef50008da7c9256226cc573a8c9796a58dbb564e3aadf67` | N80/0，真实首步/建C1/同值拒绝/第二步。该run readers65/4，**final pass=false**，不得拼成整轮PASS；后续PUB/PUB-D限缩收口见 `decisions/2026-10-20-ft08-pub-d-acceptance.md`，旧探针P3保留 | 第二步2−1=1不保存；没有周期T16、11失败1成功或D |
| CASH：`run-20261019T170248Z-d3a2-cash-r2` | sources347/0、zero328/0、adapter20031/0、precision1153/0；final=true。14类、100真实零tick、单次保存失败/retry可承接；原首轮347/1与FAIL不改 | 到期触发保存、升级/move费用，不是健康参考链的50C/T16三故障长retry |
| REC：`run-20261019T183300Z-rec-five` | tailw/r/n各248/0，五job1068/0，final=true；三tail SHA依次 `48a34bd89df1a1b8c437ffc5166d1a10dd465ebd02e9fafd559b9a067a18fa13`、`d9471114c04b4ff427e633be3a98dc463f37c56c46c793ff0291d55473291a8f`、`389edb55063c028c049ea31261f16d54bf3fd2d3fd537a71b4f0003932854886` | T7201恢复末批、零流及恢复汇总不能抵 online n15→16或D |
| REC最新R1：`run-20261019T192559Z-rec-r1` | 七job1208/0、final=true；48+92+158+166+3×248。`decisions/2026-10-20-ft08-rec-acceptance.md`限定闭合IR-REC-01/R1，产品已含88eb7811修复，原红测/材料P3仍保留 | 历史摘要回退/提交标志不等于本同Session零gap retry一次接纳已测 |
| LIFE：首轮 `run-20261019T195517Z-life`、续补 `run-20261019T201307Z-life-resume` | 首轮final=true，选readonly70/0+bankrupt83/0；续补60/0+119/0+172/0+87/0=438/0、final=true，**分源591/0**。中间positive的round_fail23/2、final=false、后续未跑保留 | 不拿新epoch重载n0、失败新轮重建或旧摘要正控代本冻结候选n16；不写同源六job全跑 |
| READ：`run-20261019T205100Z-read`、`run-20261019T205800Z-read-notify-r2` | 前四3905/0；原notify29/2、final **FAIL; STOP**。R2 notify170/0、functional_integrity_pass=true，但pass=false、**INCOMPLETE (IO not demonstrated)**。分源功能4075/0可承接 | DTO/双读/无预测/唯一take功能、原8000预算不证明本保存矩阵或IO/预算达标 |
| B3R2／READ有限证据 | 固定ec024949、绑定引擎/库/负载/同域时钟，437 Q、455窗、五类各437/437未捕获相交，误差±0.573µs。当前决定L13–22、B3R2复核L3–7均限定承接 | 不等于Q无IO；C字体open/mmap/close与metadata、U_DEVICES metadata/fcntl未获资源豁免；dup3/直接syscall/内核PgIn/跨OS/长期成本仍未知 |

交付报告当前指纹：PUB `4787b5e68520c1ec7b8b49299c18fc6e0185d42ef966144df5b1e785de341768`；CASH `919deaadc43290f6aca31a3a0bc1ed34af4ba54da54bc239ba4719c681f0cea7`；REC `6cf0ee4b25355e21f74382120cdc31f6965c7696609c2f54c0cffd75521719ef`；LIFE `b9a604d6f9405ec6d78f618b4f6cb50415e4404b122f4ddc23572dd340d295c5`；READ `73be329b0b946c4de242c6875e73540a52f49e2914fd22731f718ab2dafe8b7a`，分别对应 `FT08-Stage-D-D3a2-1a/1b/1c/1d/1e.md`。

以上旧绿灯只降低重复研究需要，**没有任何一项被本报告记作V021运行PASS**。旧源与当前产品并非一律相同：PUB/CASH早于后续projection/REC修复，相关历史证据只按原范围承接；本次新增V021必须用最终固定产品重取。原 IR-READ-01/P2 是仍开放的既有验证缺口，**不计入本次新增问题数，也不因本ready被关闭**；用户明确允许保留它并转下一子任务。

## D. READ身份、授权、权限与分支边界

**READ复核应绑定当前盘上 17247B／`690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`。** 本次重新读字节并计算hash，与计划L22和runbook L11一致。17235B/38c870ac…8834仅是早先handoff所引历史身份；本会话未持有该版字节，不猜修改原因，不声称两版内容等价，不改旧记录。新执行输入manifest同时列690固定件、本readiness及15:24决定；这样可解除计划L22的身份未定事项，不需要修改READ旧报告或撤销P2。

Stage D授权来自FT-08任务L20、25–30、v0.2.1采用记录和已核增补；15:24决定L26–29明确停止IO扩链并转V021准备，先本PM复核再派新执行会话。本次用户又将本会话限为只读复核，因此：**范围上允许后续test-only V021；本会话不实施、不自动派工。** 旧runbook的root IO操作、用户输密码、go/attach路径均不再是V021任务步骤，不能沿用为权限授权。只承接其保护原则：真实App/argv/hash、串行互斥、隔离HOME/verification/log、默认根仅metadata/canary、异常保留、退出/锁清理。

预期实施无需新增服务、依赖、联网/付费、账号/密钥/系统权限或sudo/root；使用既有本机引擎与原guard的普通测试执行。**这是静态范围判断，不是已测环境权限可用。** 如普通执行环境无法完成原互斥/隔离检查（runbook L60记录过ps拒绝），不得跳门或记“无实例”；保留环境阻塞交统筹另处置，本ready不预批新权限。

当前test分支未合回feature：不能把bd72be26标成feature HEAD、把e6bfa1bb说成包含B3R2文档，也不能为拿旧证据先合并整条test链。本建议以e6bfa1bb为产品/基础测试锚，在后续单独V021测试分支固定新增测试提交；旧test证据用明确commit/path读取或按固定字节存档引用，READ IO工具不参与新业务。若统筹选择另一个执行基点，须记录实际full SHA并重核产品零diff及全部依赖文件；本次没有切分支/建分支/commit。分支整理另案，不是V021先决门禁，也不授权产品、PR/push/合并或部分M2包。

## E. 就绪结论、问题分级与最小任务包

**ready：没有需先返修的P1/P2计划缺口，未发现必须改变产品的实施障碍。** 下列两项只涉及文档说明，新会话把本报告和原计划共同作为固定输入即可，无需原位重写已固定计划。

| ID／级别 | 定位、影响 | 最小处理 |
| --- | --- | --- |
| V021-RDY-01／P3 | 计划L7、150仍写IO A/B/C待答/A优先，已被15:24决定L26–29取代；若单读旧计划可能错误等待或转root IO | 新派工引用当前决定：IO链停止，保留READ/P2，按本review后单独派V021；计划L3读取基线保留为历史，另在manifest锁新执行SHA |
| V021-RDY-02／P3 | 计划L47把清pending写在accept之后；当前Session L595–603相反。不是源码漂移，也未破坏其L55四点取证，但可能误写accept-enter断言 | 按A表精确顺序：Store-return旧world/原pending；accept-enter新world/pending已空/侧车仍在/ckpt尚旧；完整changed/返回后才核全部发布态。不得为此改产品或变更合同 |

Standards新增：P1/P2/P3＝0/0/1（RDY-01，交接说明）；Spec新增：0/0/1（RDY-02，取点说明）；**去重合计0/0/2**。没有把既有IR-READ-01/P2、旧PUB探针P3、REC材料P3重新计成新发现。

以下仅为交统筹的新执行会话任务包，**尚未派发/接受/开工，不构成该会话已in-progress**：

1. **目标与完成标准。** 只实现并运行FT08-V021-01的W/R/N/D，取得当前固定产品上S0–S8、T16自然保存、冻结候选、11失败1成功、D正确成功及一次接纳证据；不接D3b/D4/其他子任务。执行者交review或明确blocked，不能自行验收/关闭。
2. **固定输入与源码边界。** 先读本报告、上述计划/增补/recheck/采用决定、FT-08任务、15:24决定、会话政策、AGENTS/PROJECT及原launch保护。产品锚 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`，READ复核只绑690。从其新建独立测试分支、锁真实测试commit及以下五JSON/依赖hash；只复制固定Git来源，不把现场未跟踪缓存/保存产物当源或overlay。
3. **文件范围。** 建议仅新增 `tests/formal/ft08_v021_runner.gd`、`ft08_v021_store_probe.gd`、`ft08_v021_observations_probe.gd`、`ft08_v021_oracle.py`、`ft08_v021_driver.py`；确有需要的新测试辅助件先在manifest列明。复用既有Main工厂、原RecordingSession、原Step探针与launch_guard；旧runner/spy/guard/判据不改。只新增本子批报告/交接/新run证据，测试提交局限tests/docs；不操作已有test链或产品提交。
4. **先准备后运行。** 写独立整数oracle及合法seed；固定两个lane的双钟/余额/研究/配置，验证全属性adopt、同锁token/projection、一次super与原返回；准备静态/compile-only、互斥、HOME/默认根保护。精确argv和watchdog写driver/manifest；任何门失败即停，不把compile当业务checks。不得先裸跑以试探保护。
5. **顺序。** write→readback→rename_absent→rename_done串行；每job Recording/default两fresh lane。每lane完整重走S0–S8；D到S5后1次成功+NOTHING_TO_RETRY。首个原发硬失败、脚本错误、超时或互斥冲突停止，保留partial/FAIL，依赖后续NOT RUN；不改期望继续凑总数。
6. **判据。** 逐项执行B表和原计划§5–7：seed/build另列、原frame每秒双钟同步、原报告空保存事件、T16真实commit命中、W/R/N各12/11/1、冻结pending/packet/hash/serial、完整world与分类、双读旧容器不变、pub16→17/n15→16、四个提交/发布取点、无C0/真实恢复批/新epoch/segment。正常开关/状态与身份差异单列，所有业务字段保留；不能使用被验Obs.reconciles算expected。
7. **时间盒。** 一任务一新会话；建议准备/实现45分钟、证据收口15分钟作为首次检查点，未完即落盘交接，不承诺小时内通过。运行采用原计划上限：每job含两lane外层180s；每实际step 5s或512 pumps先到即止；原budget_us=8000且同一截止域。Store日志≤32/lane、Obs边界≤128/lane、真实step明细16/lane、trace4096/case及所有mount最终硬门；溢出不是截断后PASS。超时/压缩/退化即按政策交接换会话，不自动抬限或扩任务。
8. **交付绝对路径。** 新证据根为 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft08/<实际新run-id>-v021/`，四job/lane分目录；报告建议 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1f.md`；交接建议 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/handoff/handoff-ft08-v021-01-20261020.md`。这是未来目的地，当前未创建；如已存在不覆盖，改新版本名并登记。
9. **证据必须自包含。** 输入manifest/源码影响面及全部hash；seed/Codec/锁释放/真实boot；S0–S8步骤流/双钟/报告；commit-attempts/fault/seq/token摘要及原返回；冻结候选/侧车与已发布DTO/events；accept/changed/retry退出四点；双lane完整业务对照/身份白名单；原request trace与mount/health/缺exit/overflow最终门；自有generation/pending原字节副本与SHA/可decode分类；guard/App/argv/互斥/HOME/canary/默认根metadata/退出/锁/日志/final；新run SHA256SUMS及所有失败/NOT RUN。关键保存副本需在原Store正常清理前留证，不能为保档改Store清理。查询窗口内不写证据，不外推READ动态IO或性能通过。
10. **禁做与验收链。** 禁改src/资源/五JSON/经营/保存/公共DTO、禁强写Session内部状态、禁新产品seam、禁sudo/root/IO扩链/费用权限变化、禁裸启动或读取用户默认档内容、禁旧证据回写、禁PR/push/合并/导出M2。只可在自己隔离验证根按原Store协议保存；不删外部锁/用户进程。交review→PM首验/非执行者源码证据复核→既定独立/跨模型及统筹终验；如验收者补做关键实施，该部分另安排未参与者审查，无人可审则留待审，不冒充独立通过。

## F. Standards／Spec与未解项

**Standards：**计划范围与锁定规范§7事实源、§19独立审查、§20权限、§21交接、§23未验明列相容；test-only、不改旧证据、不自我关闭、固定源与原保护门均明确。一任务一会话按政策L5–9/13执行；旧计划作者session不是未来V021会话。本次直接交付指定新报告，未擅自更改任务状态、合同/判据或要求重新确认已明确授权的范围。RDY-01在新任务输入中已消歧，旧runbook不恢复root权限。

**Spec：**与合同§5.1/5.2/5.3（L117–185）、§6.1–6.3（L189–217）、§13.4、V08-07/12（L311/316）及采用增补相符。父稿§14.1(a)的普通第二步故障由增补§5（L85–89）共同优先替换；不得继续用t2期望，也不扩大为父稿(b)/(c)/(d)全集通过。无产品变化、无新故障语义、无公共DTO契约扩充；D是成功负控，零credit检查不借“恢复”清在线窗。RDY-02是取证说明勘误，不改变上述判据。

| 分级 | 本次结论的证据强度 |
| --- | --- |
| **已验证** | 文件字节/SHA与当前Git指针/树差异；指定源码当前行号及控制流；READ固定件690身份；旧result计数/final读取；参考占格/成本/整数配方；当前明确授权和禁做范围 |
| **推断** | 在既有产品路径和透明测试探针下可完成四job，无已知必须改产品点；隔离新测试不需新增服务/费用/权限。两者不等于引擎实测、权限正控或性能验证 |
| **待验证** | 新runner/driver/spy实际实现、编译/透明性/锁与保护门、各job实际命中、12次尝试完整冻结/一次接纳、Main通知时序及双lane一致性；均NOT RUN |

仍开放：V021实际运行与验收；READ IR-READ-01/P2、C/U必要性/有界性与内核/直接syscall等发布前风险；D3b预算/性能/内存/FT04新增成本、D4/Stage D/FT-08/M2、Windows/native/真人。新执行若发现产品缺陷或权限缺口须另报，不能因本ready自动授权修产品、扩IO或抬时间盒。原8000预算未改，也未由本次静态复核记作达标。

交接结果：产品侧得到可执行配方/当前源映射/明确取点，尚无新增产品运行证据；协作侧保留单任务单会话、固定SHA、历史FAIL与权限边界，报告本身仍待统筹终核。本次为复核交付通知，无需用户重答既定选择；下一步只由统筹在新会话派V021实施，本会话至此停止。

## 附：五JSON固定字节身份

目录为 `content/formal-f1-content-1.0.0/`，均相对e6bfa1bb及上述test分支产品零diff。新执行还须重新写入自己的manifest核对，不以本表代运行前保护。

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| buildings.json | 18355 | `d074de16fedec3d47231bde449a7b7856593363444204c41d8080d3a7450572f` |
| economy-time.json | 2674 | `03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5` |
| fields.json | 11510 | `bd4fbfd46cd50c8c5809ace18a9b88cf8c61c7a20dbbecbbe8c461c932d7ec12` |
| reference-cases.json | 11345 | `4f09c128f0f9a9db15b25c45d2a5093e11136e8affed71273724c8ea446f886d` |
| technology.json | 4838 | `5c5515d6f018ea64585e0ad1568a5d3b57af7512490e7ed40e4a0a212cee2980` |
