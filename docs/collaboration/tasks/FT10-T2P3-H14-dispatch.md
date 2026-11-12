# FT-10 T2 P3 ＋ H14 文案收口（派工）

状态：**dispatched（2026-10-22 16:45；执行者待接）**。产品源单写；一任务一会话；不自我验收。

工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：S 限定终验 HEAD `5a7cae57`（base `2da69b1d`；`feature/ft10-s-session-settings`）。
新分支：`feature/ft10-t2p3-h14`。
时限：**3h 硬上限；1.5h 检查点**；压缩/限额即停并保留 WIP＋交接。

## 依据

- S 统筹终验 `R/research/2026-10-22-FT10-s-coordinator-acceptance.md`（P2-1：H14 是合并/发布前门槛）。
- PM S 复核 `R/research/2026-10-22-FT10-s-review.md` §六：H14 改为“本版本设置仅本次会话有效，持久化未接入”，同步 h/t2 两处逐字断言。
- T2 统筹终验 `R/research/2026-10-22-FT10-t2-coordinator-acceptance.md` §五：T2 P3 test-only 小片——恢复批 TUT-05/06、layout_apply 保存失败 retry、导览定位 on-screen、H 标签、t2 恒真断言；M2 前收口。
- T2 报告/复审 P3 明细；合同 v0.2.1 §5.1/§6/§7。

## 目标

### A. H14 文案（唯一产品文案改动）

`P/src/formal/ui/help_panel.gd:46` 的 H14 中：

- 旧：`已知限制：设置页尚未接入。`
- 新：`本版本设置仅本次会话有效，不保存；持久化尚未接入。`

同步：

- `P/tests/formal/ft10_h_runner.gd:297` 的逐字断言；
- `P/tests/formal/ft10_t2_runner.gd:844` 的逐字断言。

不得放宽/删除断言；只替换对应句。H14 其余正文（教程/成就/导览语义）不动。

### B. T2 P3 test-only 收口

1. **恢复批 TUT-05/06**：补 fixture，使 TUT-05（开关＋同轮库存变化）与 TUT-06（两 phase＋充放＋H07/H08/H12）在恢复批入口上取得真实 facts；只补测试/夹具，不改谓词。
2. **`layout_apply` 保存失败 retry**：补测试覆盖 layout_apply 保存失败→retry；若暴露真实产品缺陷，**停下写 blocked/报告**，不擅自扩产品范围。
3. **导览定位 on-screen**：断言 TUT-08 定位按钮在目标滚动位置可见/可点（1280×720@100 与 1280×720@150 至少各一；如已有 1920 离屏证据可加）。
4. **H 标签**：修正 `ft10_h_runner.gd` 中过时的 `H-seen` 标签（实际 H03/H13），不改断言强度。
5. **t2 恒真断言**：替换 `ok(true)` 为真实可失败断言（读取对应状态/计数），不得用新的恒真替代。

不做：T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast、12 档、首次玩家、设置持久化、save layer 补丁、经济/五 JSON/schema/合同改动。若 P3 项实际已由现有测试覆盖，报告须给出具体断言位置并标“已覆盖”，不得虚构新增。

## 测试与证据

- 从 `5a7cae57` 新建分支；产品改动仅 H14 一句（若 B 发现真实缺陷则停止，不合并）。
- 新受保护全量 run：一引擎串行；0 failures、final PASS；覆盖 S 140/0、h、t2、t2shot、ft07ui 等既有 job；旧 run 0 diff、旧证据不改。
- 至少 2 个变异/负控：H14 回旧句应被 h/t2 抓住；t2 恒真断言替换后应能因状态变化失败（或在报告中给出等价说明）。
- 截图：导览定位 on-screen 证据；1280@100/@150（必要时 1920@150 离屏）。
- 运行前后 save root/default root 无 settings 文件（沿用 S 的 NOFILE 口径）。

## 交付

- commit feat/test/docs；报告 `P/docs/verification/FT10-T2P3-H14.md`；交接 `P/docs/handoff/handoff-ft10-t2p3-h14-20261022.md`；证据根 `P/docs/verification/evidence/ft10/run-<UTC>-t2p3h14`。
- 报告须分列：H14 文案、五项 P3 的“新增/已覆盖”、run 计数、旧证据 0 diff、未做/未验、P1/P2/P3、模型/session、绝对路径。
- 状态 review；不 push/PR/merge；不关闭 FT-10/M2；完成后交 PM 首验→统筹终验。
