# FT-10 T2-fix：H14 正文 P2-1 文案收口（执行报告，review）

状态：**review**。执行者不自我验收；不关闭 FT-10/M2；不写 Windows／首次玩家／物理 1920／性能通过。本报告只覆盖 PM T2 首验 P2-1（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-22-FT10-t2-review.md` §三）；T2 其余内容仍以 `docs/verification/FT10-T2-tutorials.md` 为准（该报告 §2／§8 只加了指向本报告的状态行）。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-T2-fix-dispatch.md` |
| 执行者 | Claude Opus 5.5（`claude-opus-5-5`），Claude Code CLI；session ID 执行者侧不可见，记为未知；唯一主要执行者 |
| 分支／起点 | `feature/ft10-t2-fix`，自 `feature/ft10-t2-tutorials` @ `8f6d314c` 新建 |
| 提交 | `2d358f78` feat（文案）→ `09fa2822` test（精确断言）→ docs 提交（本报告、T2 报告状态行、交接、run 与开发期证据）。无 push／PR／merge |
| 时间 | UTC 2026-10-22 03:15 开工；03:17 开发期 h/t2 及负控；03:18:05–03:26:28 受保护全量 run；随后写文档。约 20 分钟，未触 1h 检查点／2h 上限；无中断、无 WIP 提交 |

## 2. 改动

### 2.1 产品（`2d358f78`，1 行）

`src/formal/ui/help_panel.gd:46` H14 正文“已知限制”段中间一句，按 PM §三 建议句：

- 旧：`八段教程都按真实经营事件判定完成（TUT-06 还需确认已阅读 H07、H08、H12）。`
- 新：`教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。`

整段现为（与 PM 建议句逐字一致）：“已知限制：设置页尚未接入。教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示“导览已阅”，不代表全部解锁或已掌握。完成历史见“通知历史…”。”[已验证：`git diff 8f6d314c 2d358f78` 只此 1 行 1 处]

未改：谓词／facts／`progress.gd`／UI 结构／其它 Help 正文（H01–H13 与 H14 前半）／锚点／经济／五 JSON／schema／合同／旧证据。

### 2.2 测试（`09fa2822`，+7 行，只增不减）

T2 前后都没有测试逐字锁定这一句：h `H-bodies` 只断言 `body.text.begins_with(BODIES[hid])`（自比较）与关键词子集；t2 `T2-ui-T08` 只断言打开的是 H14。因此不存在需“更新”的旧精确断言，改为**新增**精确断言（严格度上升，原断言一条未动）：

| 文件 | 新增 |
| --- | --- |
| `tests/formal/ft10_h_runner.gd:294–297`（H-bodies） | 渲染后 H14 正文中以“已知限制”开头的行集合 **精确等于** 上述整段字面量（测试内独立字面量，不读 `BODIES`）；旧句“八段教程都按真实经营事件判定完成”不出现 |
| `tests/formal/ft10_t2_runner.gd:842–844`（T2-ui-T08） | 从教程面板“阅读…”打开的 H14 帮助正文，“已知限制”行集合精确等于同一字面量 |

## 3. 验证

### 3.1 开发期（非受保护）与负控：`docs/verification/evidence/ft10/t2fix-dev-20261022T0317Z/`

- 修正版：h 652/0，t2 198/0。[已验证]
- 负控：`help_panel.gd` 临时换回 `8f6d314c` 旧句 → h 652/**2**（两条新断言）、t2 198/**1**（T2-ui-T08 新断言）；即新断言能抓住旧句。随后恢复，sha256 `e5802823…dc4ed7a` 与 `2d358f78` 一致。[已验证]

### 3.2 受保护全量 run（判据）：`docs/verification/evidence/ft10/run-20261022T031756Z-t2fix`

快照 `09fa2822`（`tests_commit_is_head: true`）。驱动由 t2r2 `ft10_run.py` 复制，只改 docstring 首行（加两行说明）与 canary 文案；jobs／parses／`P2_DELTA`／guard（`9c969b4d…`）不变（`help_panel.gd` 已在 `P2_DELTA`，prepare 断言通过）。顺序 prepare → 15 parse → 22 headless → 6 LIFE → 14 窗口 → final，同一时间一个引擎，UTC 03:18:05–03:26:28。[已验证]

- final **PASS**：57 个结果精确集合（15 `PASS (compile only)`＋42 `PASS`）；输入未变、defaults／watched OS 路径与基线相同、HOME canary 通过。
- 42 job 合计 **27,956 检查／0 失败**：h 652/0、t2 198/0、hshot 93/0、t2shot 19/0、t1a 267/0、t1b 224/0，其余见 `final-integrity.json` 与各 `*-result.json`。
- 116 个 process gate 全 `games:[]`。
- `SHA256SUMS.json`：2,695 文件，文件 SHA256 `244e8f00…bda3d504`（排除规则沿 t2r2：source/、inputs/、.godot、__pycache__、canary 目录、符号链接）。
- t2shot 截图 4 张（1280×720／1920×1080 × 100%／150%，离屏 SubViewport）。

**与 t2r2 计数差异**（27,742 → 27,956）：h +2、t2 +1 为新增断言；另 ft07ui 19,624→19,819、pubd-p0/p1/readers/s1 各 +4 来自未改动的 runner——历史 run 中这些计数本就波动（ft07ui 在 t1bfix／h／hfix／art／art2／t2／t2r2 为 19,449–19,854；pubd 同组在 159/163、196/200、61/65、121/125 之间），推断为运行时长相关的循环检查数，不是本片引起；均 0 失败。[计数已验证；原因为推断]

### 3.3 旧证据 0 diff

`git diff --name-only 8f6d314c -- docs/verification/evidence` 为空（docs 提交前）；t2r2 全部 2,695 个文件按其 `SHA256SUMS.json` 复核 0 不符；t2（run 1）、t2r2 已跟踪文件 `git status` 无修改。[已验证]

## 4. 未做／未验证

- 未做（按派工）：PM P3（仅 H14 seen→tick、恢复批、layout_apply 失败 retry、导览按钮 on-screen、H 标签、t2 恒真断言等）；谓词；Help 其余／Settings／12 档／首次玩家／美术；push/PR/merge。
- 未重跑 T2 变异负控 M1–M12（本片只改一句文案；文案负控见 §3.1）。
- 未验证：Windows；物理 1920；建议句的内容审签字（PM §七：建议句也需内容审签字）；截图人工审美。

## 5. 风险与建议

- P1／P2：无新增。
- 提醒：PM P2-2 建议的发布说明句（“旧档已确认 H14 的，升级后首次真实经营步会把 TUT-08 标为导览已阅”）不在本片范围，未写。
- 建议：PM 短确认 H14 句与 §2.2 断言；随后统筹终验；FT-06 对 `progress.gd` 的复核与 Codex 独立复核仍按 T2 链条进行，本片不替代。
