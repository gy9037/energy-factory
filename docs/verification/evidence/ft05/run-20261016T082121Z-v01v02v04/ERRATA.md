# 勘误（2026-10-16，Claude claude-opus-5-5，会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb）

README.md 第 51 行及同轮回报中的“升级后 field_rev 不变”写错了。正确的说法是：**每次升级 field_rev +1**。

- 依据：
  - FT-02 技术方案 §8.4 第 411 行：凡已提交的命令改变了该场的设备集合、位置、朝向、**等级**、维修类别、已购土地或启用状态，field_rev 都加 1。
  - 产品实现：`Commands.upgrade`，src/formal/model/commands.gd:191。
- 运行证据本身没有错：
  - runner 断言 `field revision == rev+1`（tests/formal/ft05_runner.gd:142），run-v2 已通过。
  - `run-v2/result.json` 的 `records.V01` 共 44 条，`field_rev_after − field_rev_before` 全部为 1。
- 只有文字描述有误；产品代码、runner 和结果都没有改。为保持 SHA256SUMS 不变，README.md 不改，以本文件为准。
