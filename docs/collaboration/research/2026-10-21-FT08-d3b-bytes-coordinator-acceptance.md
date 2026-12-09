# FT08-D3B-BYTES + C 补测：统筹终验记录

2026-10-21（Asia/Shanghai）。**结论：接受 bytes-counts 的限定 PARTIAL 与 C 活动页补测的限定 PASS；P2-BYTES-01、P3-BYTES-01 关闭；本任务新增 P1/P2/P3＝0/0/0。** 本记录不代表 D3b 全量、D4、V021 整体、Stage D、FT-08、M2、CPU/frame/heap 性能或任意输入瞬时堆通过。

## 身份与独立性

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 bytes-counts/C 补测执行，未参与 PM 首验，未参与非执行者复核；各复核均为独立新会话、只读完成。本终验不是第三方盲审。
- 执行者交 REVIEW/PARTIAL 或 PASS 限定，未自我验收；未改产品/旧证据。

## 固定输入

| 文件 | SHA256 |
| --- | --- |
| bytes 报告 | `fa96f5e64aabaf9bb3bfc3101736f62550e9107c191a0c0ca3dc47753254255c` |
| bytes 交接 | `7da4af07f9dce9cedec9b0b331ba690efebdffa5e8ffdfadff5650fed50631de` |
| bytes PM 首验 | `eb7e54c03318e23ed6620e1638e133344fcd6395acd369c2ef7c29704f8b2c91` |
| bytes 独立复核 | `0d605822d98fb2a997c1b08d9c7155515b1d82c25cd94d44bcfb7345c92931c9` |
| C 补测报告 | `e1acda19acd234c577dee22cd8183c96b9dc021f65fed2c0b7acf390cf23037e` |
| C 补测交接 | `be855c69905c2dcfb55bf0f913b657ef39b0bcdb7125b42bf150d82a31af7143` |
| C 补测 PM 首验 | `6d2f2a105d80e5ee0dfcc8dd1a3c97839e943040026f71c95b54a6b27667797a` |
| C 补测独立复核 | `3cb22472888b60a8acd5e3cbfca384f1ead7997e45921f36e3fb4c8e273ddc0b` |
| v4 执行包 | `c1838a0bc1f3016f65d7693aca841001ab61e2a091ebdaaa3580c4f79aefaefd` |

- bytes 分支 `test/ft08-d3b-bytes-counts` HEAD `39682ad4`；C 补测分支 `test/ft08-d3b-bytes-c-supplement` HEAD `5031b7de`；实现提交 `5060c1e1`；产品锚 `e6bfa1bb`。

## 本会话独立抽核

1. **边界**：bytes/C 两分支从产品锚仅新增 tests/docs/evidence，产品路径 0；tracked clean；bytes/0R/0/V021/READ 分支未移动。
2. **bytes 计数**：normalizer 36/0、windows 6,940/0、dense 9,645/0、recovery 156/0＝**16,777/0**；Python 复算 7,253/0；最终 run 686/686、旧 0R 376/376。
3. **字节门**：最大实际 API DTO 76,487B（出售预览）；产品持有根实测保守和 528,577B；全活 JSON 保守上界 **10,394,101B < 16,777,216B**；静态临时并集 9,713,281B（最大单项 8,531,428B 为 936 设备×64 槽×104B＋11,776 引用×20B＋两份 world 的静态高估）；单 DTO 均 <524,288B。
4. **数量门**：在线 0/1/59/60/61 实际 0/1/59/60/60，最多 60 桶；六场 41/48、344/386（386 为预留）；open/恢复 7×14；每设备实测最大 11 源标量≤32；明细 256/clipped、API 64/64/64/64、65 负控 BAD_LIMIT；F06 346 台分页 64×5+26；同 t 100 成功零 tick。
5. **F-dense**：1885 净地/936 台/1802 占地格/2296 物理边/1924 唯一设备对；958 命令（5 启场+17 扩建+936 建造）；原 Commands/World.validate/Codec/Store/Main.boot/62 tick 实证；2944/11776 仅作 bbox/引用上界。
6. **C 补测**：operations 页先打开并全程活动；100 次同 t 命令全部成功、未排队、零 tick，publication+100；最终 582/0、复算 834/0；100 次 changed 后原页自然刷新；最大产品端点 36,923B、活动页 DTO 30,788B；v4 顶层 fixed 已改为 bytes 源身份，旧 v3 未改。
7. **保护/旧证据**：guard/HOME/canary/默认根 metadata/互斥/watchdog/锁清理通过；无 sudo/root/fs_usage；旧 bytes/0R/0/V021/READ 证据未改；bytes 收口因上下文压缩停止的 PARTIAL 已由 C 补测覆盖其唯一 P2，未覆盖项仍保留。
8. **复核**：bytes PM/独立均接受限定 PARTIAL；C 补测 PM/独立均“通过限定”，P2-BYTES-01/P3-BYTES-01 可关闭，无新增问题。

## 关闭与仍开放

- **关闭**：`P2-BYTES-01`（C 活动页 100 命令覆盖）与 `P3-BYTES-01`（v4 源身份修正）在本任务范围内关闭。
- **仍开放**：D3b 全量/D4、1000 导航、完整 FT04、CPU/frame/heap 性能门（0R P2-02/03/04、frame SIG11 FAIL）、任意非法布局瞬时峰、完整输入/确认/恢复矩阵、V021 整体、READ INCOMPLETE、IR-READ-01/P2、旧 FAIL、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人、真实 OS 故障。
- 本任务只证明固定合法用例的字节/数量上界与 C 活动页短跑；不证明完整性能、堆峰或任意输入。

## 下一步

1. 派 **D3b-0R2**（新会话，test-only）：只聚焦 frame exit SIG11 根因与 timer/帧覆盖，不重开 CPU/heap、不新增 native/权限；给出 P2-03 是否可关闭或保留 INCONCLUSIVE 的明确结论，并更新可运行 frame 入口。
2. 若 frame 仍不可判，转独立可判的 `nav1000`/`ft04` 结构/业务子任务，相关性能门继续 INCONCLUSIVE；不把局部绿数写成整套 D3b。
3. 仍无 PR/push/merge/发布。

本记录为 bytes + C 补测统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
