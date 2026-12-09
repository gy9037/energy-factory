# 2026-10-29 FT-04/05 lane 批准后的合并范围

用户 2026-10-29 对 2026-10-28 01:20 的 FT-04/05 lane 终验（accepted-limited）回复“按你建议推进”，据此记录本次批准的合并范围。

## 批准对象

- `feature/ft0405-lane-closeout` @ `ba0d867cd4eed27b2da0db4678c813df1a9233ec`（父 `677747b7` → `f62fd71d` → `5ae3b8b2` → base `e66f5e66`）。
- 终验 `research/2026-10-27-FT06-FT04-05-lane-closeout-coordinator-acceptance.md`：accepted-limited，P1=0/P2=0，tracked combined 56/56；不关闭 FT-04/05/FT-06/M2。

## 统筹核对到的栈事实 [已验证]

- `origin/main` = `7e1c46badeff9d73c5ca3bcc542fa937bcecdf3d`（P0 合并提交）。
- 本地 `HEAD` 比 `origin/main` 多 **359 commits**；其中包含 P1–P4、FT-06、FT-10、美术、UI 和本 lane。
- 远端仍有 P1–P4 的 open PR：#5（P1→main）、#6（P2→P1）、#8（P3→P2，draft）、#10（P4→P3）；Windows/首次玩家/M2 未通过。
- 本 lane 相对 UI 分支的切片只有 4 commits：`5ae3b8b2` → `f62fd71d` → `677747b7` → `ba0d867c`；UI 分支 `feature/ui-remainder-integration` 是它的直接祖先 `e66f5e66`。

## 决定

1. 本次只做 **lane → UI 分支的本地 fast-forward**：`feature/ui-remainder-integration` 从 `e66f5e66` 前移到 `ba0d867c`。UI 分支的历史保留，lane 的 accepted-limited 结果进入 UI 集成线；不产生新 commit。
2. **不 push、不 PR、不 merge `main`**。`origin/main` 保持 `7e1c46ba`；远端 P1–P4 PR 不动。
3. 合 main 留待栈上门禁（P1–P4 Windows、首次玩家、M2、全量证据）明确后按栈顺序处理。若用户要求现在合 main，需要明确确认“整条 359-commit 栈 + 绕过 P1–P4 Windows 门禁”的范围；本次“按你建议推进”不按该解释执行。
4. 本次不改变 FT-04/05、FT-06、M2 的关闭状态；lane 仍 accepted-limited，未验项（Windows/首次玩家/性能/全量旧证据 rehash）继续保留。

## 记录

- 用户批准：2026-10-29（Asia/Shanghai），原话“按你建议推进”。
- 终验：`research/2026-10-27-FT06-FT04-05-lane-closeout-coordinator-acceptance.md`（9,070B / SHA `f1740f80…f4b0`）。
- 后续入口：`README.md`、`onboarding/current-stage.md`、`tasks/FT-06-content-achievements.md`、`tasks/coordinator-session-handoff.md`。
