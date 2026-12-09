# G1 内容 v1.0.1：统筹补证与验证状态（2026-10-29）

G1 内容合同片由 DeepSeek V4 Pro 备用执行者完成（Claude provider 全部 `unknown provider`），commit `379a2c51`（`feature/g1-footprint-1x1`，父 `105164c6`）。内容版本 `formal-f1-content-1.0.1`；冻结的 1.0.0 保留；G1 `footprint_r0=[[0,0]]`、`shape_name=one`；只改 G1，其他 21 项未动。

## 已核过的结果

- G1 内容：`content/formal-f1-content-1.0.1` 五 JSON；`Catalog.CONTENT_ID`/`DEFAULT_DIR`/`CATALOG_SHA` `7245c410…`；export preset/gates 同步。
- 执行者报告的核心测试：ft03_model 400/0、ft04_model 258/0、ft03_ui 199/0、ft07_ui e02 19,724/0 + legacy 476/0、ft10_layout_a1 1,015/0、ft05 2,642/0（第 5 轮）；旧档 1.0.0 fail-closed 判 mismatch，不迁移。
- **统筹补跑的 A2 UI suite（G1 分支）**：`docs/verification/evidence/ui-layout/g1/g1-a2-suite/final-integrity.json` FINAL True、source_unchanged true；15 jobs / 0 failures：spec 461、a1 1,015、art 341、matrix 3,393、ft03ui 199、ft07ui 20,285、help 660、settings 143、tutorial 224、notify 137、pages 52、details 56、sale 319、matrix-shot 3,571、a1-shot 995。说明 G1 1×1 与 A2 UI 能共同通过现有 A 布局矩阵。

## 未闭合项 / 不得声称

1. **ft08_d3a1 `--job=id`**：执行者后台运行 12 分钟无 `d3a1.json`，仅 GDExtension 噪声；统筹已 kill，标记 **NOT RUN/timeout**。需用 FT08 的有界窗口/Watchdog 方式重跑，不能当 PASS。
2. **ft05 间歇失败**：执行者 5 轮中 2 轮失败（`V06 aid` 参考道、`IR01 online aid`），其余 3 轮全绿；失败点是救助/在线 tick 金币边界，疑似既有 Heisenbug，与 G1 占格无直接关系。**未定位根因**；独立诊断片另行安排，不能把 2,642/0 当成稳定全绿。
3. **ft05_v03 load/reopen**：M1 归档世界是 1.0.0 时代字节；需按 1.0.1 重生成 M1 通道（外部输入）并更新 M1_SHA；未做。
4. **导出/冒烟**：未做；最终 A 构建等圆点/迷雾视觉片后统一导出。
5. G1 地图精灵视觉仍是高塔/3 格高外形（D-04 视觉外溢政策允许），碰撞/占格已是 1×1；不要让美术高度误导为逻辑占格。
6. 提交身份为 `郭勇 <guoyong@MacBook-Pro-2.local>`（本机自动配置），与历史身份可能不同；验收留意。

## 下一步

- 圆点默认隐藏/按需 + 未购扩建迷雾（UI 视觉片）在 G1 分支之上做；
- 之后统一导出 A 测试构建（content 1.0.1、G1 1×1、A2 UI、圆点/迷雾）；
- ft05 Heisenbug、ft08 d3a1、v03 M1 归档另列，不阻塞 G1 内容候选，但阻塞“G1 全量/FT-05 全绿”声明。
