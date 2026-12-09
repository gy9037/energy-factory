# FT08 READ：Q 的 libc 有限证据承接与停止 IO 工具链（2026-10-20）

- 来源：用户 2026-10-20 15:24 飞书回复“按照你的建议来就行”，即选择统筹建议的 ①：停止继续投入 IO 工具链，承接 Q 的 libc 有限证据，C/U 与内核/直接 syscall 覆盖留作发布前风险，转入 V021/D3b/D4。
- 依据交付：
  - B3R2 报告 `product/energy-factory-formal-f1/docs/verification/FT08-READ-root-IO-r9-b3r2-run-20261020.md`，18,161B／SHA256 `a52691f8974a620b4ff607c33929ad8a63048288295fbbce6c3dfad4cef8db1e`；交接 `docs/handoff/handoff-io-r9-b3r2-20261020.md`，SHA256 `c2085d2483a5c04c27e1e4c5b9a4506443098154b640d385a380f975aebe1fa2`。
  - 提交 `eb4de98a`（证据 124 项）＋`bd72be26`（报告/交接/哈希），分支 `test/ft08-read-r9-b3r2`；相对 `e6bfa1bb` 产品/测试零 diff。
  - PM 联读复核 `research/2026-10-20-FT08-read-b3r2-review.md`，26,189B／SHA256 `e5d5fdde5e26c65bebda6c7ad53e62c4dbcdae3654ac769548beaf81f0319754`；结论“保留；接受固定通道下 437 个 Q 窗五类无相交的有限证据；READ 仍 INCOMPLETE”，新增 P1/P2/P3=0/0/0。

## 承接的有限事实

在固定产品源 `ec024949`、已绑定引擎/库、fresh 负载与同域时钟模型下：

- 六组正控（独立 C、无关 C、Godot PRE/POST）通过；唯一认证器修复为端口整值归一化，bind/peer/path/fd/PID/TID/时窗语义未放宽。
- 437 个 query、455 个窗，五类（file/mmap、metadata、readv/writev、FD 生命周期、网络）各 437/437 未捕获相交事件；0 个精度不合格窗；最近间隔 12923/32µs（约 403.8µs）；时钟误差 ±0.573µs。
- C 首壳捕获字体 `open`/`mmap`/`close`（FD10、3,202,372B，trace 尾前未见 munmap）、metadata 87、未认证 `fcntl_other` 26；U_DEVICES 捕获 metadata 13、`fcntl_other` 4；其余 U 窗本通道未命中。

## 未承接 / 保持开放

- 不能据此验收“Q 无 IO 合同”、C/U 资源豁免或整个 READ；不能把“未命中”写成“零 IO”或“产品缺陷”。
- 未覆盖：dup3、直接 syscall、不可 interpose/其它运行时、`fcntl_other` 语义、内核 PgIn/物理逐事件、跨 OS、未来负载/长跑/性能；C 字体与 U 设备访问的调用栈、必要性、有界持有与成本未证。
- 原 **IR-READ-01/P2**、READ INCOMPLETE、r9 NOT RUN、B3/B3R1 not certified、全部旧 FAIL、Stage D/FT-08/M2 门禁保持原状态，不因本决定关闭。
- `focus-events.json.query_ids` 的 label/id 比较瑕疵已有独立补记，主结果（455 窗/437 Q）不受影响；不据此回写旧台账。

## 决定与后续

1. 停止继续扩展 IO 观测工具链（不再派 B4/root/内核追踪）；上述有限证据作为 READ 的限定输入保留。
2. C/U 与内核/直接 syscall 覆盖、资源必要性与有界性登记为发布前风险；若发布前或 Windows 验收需要，另立新任务，不能直接复用本决定放行。
3. 转 V021-01（W/R/N/D）实施准备：先由 Codex PM 对既有 `FT08-Stage-D-D3a2-1f-plan.md` 做当前源（`e6bfa1bb`/`ec024949`）就绪复核，确认 READ 复核身份差异与测试配方边界后，再派新执行会话；随后 D3b、D4/验收分别新会话。
4. 分支整理：A1/B1/B2/B3/B3R1/B3R2 的 test-only/docs-only 证据位于 `docs/ft08-read-r9-a1` 与 `test/ft08-read-r9-b1-observation-diag`→`b2`→`b3`→`b3r1`→`b3r2`；`feature/formal-f1-foundation` 仍在 `e6bfa1bb`，产品/测试零差异。是否将 test-only 证据合回 feature 分支，由后续整理任务按 docs/test-only 处理，不改变产品代码。
