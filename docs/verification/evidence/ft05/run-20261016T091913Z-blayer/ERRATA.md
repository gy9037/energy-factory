# 勘误（2026-10-16，Claude claude-opus-5-5，会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb）

依据：PM 复核 `research/2026-10-16-FT05-blayer-pm-check.md` R-E1。

## 错在哪里

README.md 第 93–94 行“结果”列中的“设备 162”“设备 522”**不是设备数**，而是获得急救的设备 ID。这两个数取自 `equiv-large-*/result.json` 中 `cases[0].trace` 的 `aid_device` 列（列名见 `trace_cols`）。large-d 是 waiting，`aid_device=0`，该行没有误标。

## 正确的夹具身份

逐项取自原始 JSON。本目录的数据来自 `equiv-large-*/result.json`；N、F、耗尽台数、q 和 validate 结果来自 `../run-20261016T060545Z-profile/{bmid-v2,c-v2,d-v2}/result.json`。

| 场景 | start_sha（本目录）= profile world_hash | 总设备 N | 启用场 F | 正常耗尽 G1 | q（profile 单次冷判定探测到第几个候选） | 急救设备 ID（aid_device） | candidate_ticks（本目录，整个用例合计） | 步数 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| large-bmid | `98059445…bddb185`（= bmid-v2） | 783 | 6 | 524 | 87 | 162 | 1044 | 2 |
| large-c | `eec3a2a4…dd884e449`（= c-v2） | 784 | 6 | 522 | 319 | 522 | 1914 | 1 |
| large-d | `48a9520b…7e780161f`（= d-v2） | 784 | 6 | 522 | 321 | 0（waiting，无急救） | 3852 | 2 |

- 三个 start_sha 与 profile 的 world_hash 逐字相同（完整 64 位见两边 JSON）。profile 中这三个夹具的 `validation_errors` 都是 `[]`，即 World.validate 通过。
- candidate_ticks 是用例内所有步的累计值，不是单步值。本目录没有分步记录。profile 中单次冷判定的值分别为 522 / 1914 / 1926，仅供对照，不据此推断本目录的分步构成。
- q 是 profile 中冷判定的 `samples[].actual_q`（等于 `probe_summary.first_eligible_position`）。本目录的 equiv 驱动没有记录 q。
- 原 README 第 131 行的“candidate_ticks 1044–3852”同样是累计值。

## 处理方式

- 只有文字标签有误。
- 运行载荷、结果、等价判断和 SHA256SUMS 都没有改。为保持 SHA256SUMS 不变，README.md 不改，以本文件为准。
- 今后的结果直接写明 N / F / q / 夹具哈希。
