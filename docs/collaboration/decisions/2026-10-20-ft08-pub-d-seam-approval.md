# FT-08 PUB-D 受控失败 seam 批准（2026-10-20）

- 状态：批准实施（仅限本文范围）；不是 PUB-D 通过、Stage D 验收或 M2 放行。
- 计划提交：`f1ee3aed`（仅计划文档，30,673B/SHA `98d60551…712c`，与批准记录一致）。
- 依据：Codex PUB 定点复核 `research/2026-10-19-FT08-stage-d-d3a2-1a-pub-review.md`（P2 PUB-D 未验；允许在无既有非致命屏障时，经统筹批准增加最小内部失败返回 seam）；执行者方案 `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1a-PUB-D-plan.md`，30,673B／SHA256 `98d60551bc9ca172f710d21021686ea79ba11acd7153183dba4bb32bfe8c712c`。
- 范围：采用方案 Option B，在 `information_projection.gd` 增加两个默认 false 的测试入口（封存失败、查询失败）及内部 `{ok,value,error}` Result；由原 `publish`／`Observations.view` 决定 stale／unavailable。预计产品改动仅 `information_projection.gd`、`observations.gd`、`information_text.gd`；测试新增 PUB-D runner／oracle，并定点适配 PUB-S 的 projection 属性结构断言。
- 必须保持：默认无故障行为不变；无 argv／JSON／存档／公开 Session setter 入口；不新增／删除／改公共 DTO 键、类型、方法参数、values 或状态枚举；不改经营、价格、保存、Codec、WorldStore、模型及五份 JSON；不保留上一份全局 source，不扩历史表；不把失败样本从活 world／last_report 补造。
- 恢复：查询故障清除后只从当前最新可信封存源重投影；封存故障清除后必须等下一真实经营步成功封存并发布，零 tick 命令不能补样本。失败 Result 不改变 core n／账／publication，不进入 core gap，不阻断真实命令／通知／保存时序。
- 必测：D-S0 冷封存、D-S1 热封存、D-P0 冷查询、D-P1 热查询与连续替换、D-ID 身份／正常空值负控、D-R 双读／Main 唯一 take／通知、D-B 有保存要求的有限边界、D-DEFAULT 默认 no-op 与 guard 负例；封存与查询分别有主证据，旧 PUB／CASH 失败证据不覆盖。
- 停止条件：若实现需要超出上述三份产品文件、修改公共合同／保存／经营，或需要通用异常捕获／异步 worker，先停止并回报，不自行扩大范围。P3 IR-PUB-02 满额省略不在本批修复。
- 交付后：新源新 run、报告与证据交 Codex 独立复核；Codex 通过后由统筹终核。PUB-D 通过前 PUB 整体仍保留，Stage D／FT-08／M2 不得宣布通过。
