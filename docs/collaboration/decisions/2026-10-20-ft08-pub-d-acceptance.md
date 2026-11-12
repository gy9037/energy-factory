# FT-08 PUB-D／IR-PUBD-01 限定验收（2026-10-20）

- 状态：PUB-D 与 IR-PUBD-01 限定通过；PUB 子批（PUB-N/G/S/readers/PUB-D）按明示范围收口，P3 探针注记保留；不是 Stage D、FT-08 或 M2 验收。
- 依据：原 PUB 复核 `research/2026-10-19-FT08-stage-d-d3a2-1a-pub-review.md`（PUB-N/G/S/readers 限定通过，PUB-D 保留 P2）；PUB-D 交付 `8c8485b3` 与报告 13,418B/SHA `d70ad32b…c646`；P2 补交 `177f978b` 与报告 7,439B/SHA `f1006bc1…f153f`；Codex 定点回核 `research/2026-10-20-FT08-stage-d-d3a2-1a-pub-d-ir01-recheck.md` 10,320B/SHA `39e5f667…141a`，结论通过、无残留。
- 验证事实：红测 `run-20261019T181128Z-pubd-ir01-red` packed 59/2 FAIL 保留；绿测 `run-20261019T181348Z-pubd-ir01` packed 97/0、s0 117/0、s1 163/0、p0 65/0、p1 125/0、default 269/0，total 836/0、final PASS；修复 `498dcbbb` 相对 `8c8485b3` 仅 `information_projection.gd:44` 一行；旧 44 run/4,272 成员未变；原 PUB-D 八组、首轮 parse FAIL、default 265/5 保留。
- 范围与限制：PUB-D 证据跨 `7456421c`/`3aeae577`，P2 绿测在 `498dcbbb`；Codex 接受分源承接，不能写成同源全组 PASS。P3 IR-PUB-02（Main 探针满额时部分阶段静默省略）未修、非阻塞保留。PUB-N/G/S/readers 及 PUB-D 的结论均按已测范围限定；不覆盖 REC/LIFE/READ/V021、性能、Stage D、FT-08、Windows/native/真人或 M2。
- 后续：REC 剩余五 job 在最终产品源（`498dcbbb`，测试 HEAD `177f978b`）新 run 续跑；LIFE/READ/V021/D3b/D4 与 Stage D 验收另行进行。
