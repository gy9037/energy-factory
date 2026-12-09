# FT-08 Stage C 统筹终验与关闭记录

日期：2026-10-19。记录者：OpenCode2 统筹会话（未参与 Stage C 执行）。依据：PM 首验、Codex 独立复核、DeepSeek 跨模型验收、V08-05 G1 收窄及 Codex 定点复核。**本记录关闭 Stage C 的限定范围，不关闭 FT-08 全量 V08，不启动 M2 包，不代表 FT-06／FT-10 完成。**

## 固定对象

- Stage C 提交：`product/energy-factory-formal-f1/docs/verification/FT08-Stage-C-submission.md`，9,596B／SHA256 `a51cd3bfec0c3b16380e987140deaff88cafc1b290f347551ab6921dba0e0590`；总提交 `728c2556f2b960c46e34cbbcdefd5d8e0dc7815b`。
- PM 首验：`research/2026-10-19-FT08-stage-c-pm-acceptance.md` 19,220B／`a12044d3f0e7eb535b3c3ddf430de53f0e7e2c5e606a098fe52f51b8bda9c71d`，通过（限 Stage C）。
- Codex 独立复核：`research/2026-10-19-FT08-stage-c-codex-review.md` 15,530B／`7e85a5c873c1bdda0a95b6e01dc07aa35038dc97d6d26898a2023eb31b76bb97`，通过（限 Stage C；新增确定缺陷 0）。
- DeepSeek 跨模型验收：`research/2026-10-19-FT08-stage-c-deepseek-acceptance.md` 12,179B／`a1bae4bc9c4074708ccfdf1d47c48daa041a40b0c612f0dc50ea7b6672558dc5`，可接受（限 Stage C），保留 G1。
- G1 收窄：`research/2026-10-19-FT08-v08-05-scope-correction.md` 9,564B／`c9fc106ef445a7ce76609a6877d09636594520731a4167f0cbf82125adac139a`；Codex 定点复核 `research/2026-10-19-FT08-v08-05-correction-review.md` 6,791B／`caa70fc45839717a7c6b31135f7f8f401e5f7bfe144360b53087637707bc4b9c`，通过（仅收窄与 D-C03-G1 判据）。
- 组件证据：C1 源 `a7845327`／交付 `9ce854f9`（57静态/check-only）；C2a 测试 `f1b638c1`／交付 `95589a3b`（故障门）；QC r2 夹具 `87a7790b`／交付 `574b51a3`（389/0）；matrix 源 `574b51a3`／交付 `0cf3dcb6`（核心 4673/0＋120图，原整轮 5016/1 FAIL）；popup 测试 `9738ab24`／交付 `1b98a38e`（170/0；F07MAT-01 已由 `57903f59…82cb` 独立复核闭合）；regression 交付 `71366bd4`（19383/0）。
- 旧证据保留：`input-c3` 469/1、`details-c2/reg-ft07ui` 469/10、首轮 QC 364/1、matrix 5016/1、C1 首轮 parse/final FAIL 等原 result／final 均未改写。

## 终验结论（限定范围）

**Stage C 通过：运营／设备／独立单售接入，以及已采用的 E02 输入补修与请求观察子门。** 运营页的“当前固定价／当前时段接入”通过；设备详情、独立单售、B1 确认、单售数据链 319/0、详情 55/0、补图 61/0、QC 389/0、matrix 核心 4673/0＋120 图、popup 170/0、regression 19383/0 均按各自固定源核对。Codex 独立复算 15,910 断言、12 run／1123 索引、132 PNG；PM 复核 11 run／1092 索引；DeepSeek 复核计数、旧 FAIL、产品范围与证据层级一致。

**V08-05 的通过范围正式收窄**：当前固定价／当前时段接入通过；**下一确定时段价格、日照／phase、剩余经营秒尚未实现与验收，明确归 D-C03-G1**。PM/Codex 旧报告中的“V08-05 页面接入通过”按 G1 收窄稿联读，不表示 V08-05 完整条款通过。

## Stage D 必补项（不得被 Stage C 关闭掩盖）

1. **D-C01／V08-13**：固定新源、真实刷新完成后逐 12 档核四页关键中文正文／字段、长金额、多原因、六卡／16 节点／密集列表、滚动后必需动作与返回焦点；运营页只有页壳／英文键名或动作不可达则返修。
2. **D-C02／§4、V08-10**：单售零→正库存重确认、相关／不相关结构、目标等级／维修 qk 分支，M2 可售 S2/S3 代表、真实 queued 后成功成交、关闭不重复退款；保留 QC-Q0 合法拒绝。
3. **D-C03／V08-03..09/11/12/14**：完整业务、故障、恢复、现金、查询只读、性能/内存；并按 **G1** 补当前/下一 phase、三类当前/下一价、当前/下一日照系数、剩余经营秒、历史/当前区分，覆盖六边界 B-1/B/B+1 共 18 取点（含跨 0 点），记录实际发布 T／控件 text／geometry／截图；缺字段、价/日照错配、剩余 0/负、现实钟、候选/旧样本冒充当前、以新价改历史收入均不闭合。
4. **整合／性能**：Stage D 的 A/B/C 测量、FT-04 长离线新增观测层成本（此前 95.9s vs 13.3s）、故障/12 档/预算及完整集成；A1 旧 P-5 豁免不覆盖新层成本。

## 保留与未采用

- D-C01..03、G1 为 Stage D 必补；L-C01（十入口动态未全覆盖）本阶段可接受，但后续相关整合补真实 retry／new_round／takeover 请求边界；L-C02（Q1/H1 不可达）不伪造 `_sale`；L-C03（native／真人／Windows／OS 失焦）归 FT-11/12 获准通道；L-C04（popup native/fallback）仅在真实通道出现时补证；L-C05 旧 FAIL 分版保留；L-C06 popup 引用身份编排问题仍保留，下批硬前置失败应停手/新预检。
- 不采用：动态电价/U-05、价格编辑、价格效率、高价优先；不改五 JSON/schema/经营规则；不把 Stage C 当 FT-08 全量、不导出部分 M2、不启动 FT-06/FT-10 之外的 M2 包。
- 原生/真人/Windows、popup native/fallback、retry/new_round/takeover 动态、全 12 档正文视觉等仍未验；不得被本记录关闭。

## 验收链与责任

- 链路：执行者交付 → PM 首验 → Codex 独立复核 → DeepSeek 跨模型验收 → 统筹终验。PM 为规格作者但非执行者；Codex/DeepSeek 未参与 Stage C 执行。统筹未参与执行，但本终验不是第三方盲审；如需再盲审另安排未参与执行的审查者。
- 本记录关闭 **Stage C 限定范围**；Stage D 可启动，FT-08 完成/关闭、M2 包、正式发布仍须 Stage D 及其后续验收与用户当前版本确认。

## 下一步

1. 更新 `tasks/FT-08-information-pages.md`／`tasks/F1-formal-playable.md`：Stage C 已完成（限缩范围），Stage D 进行中/待派；G1 纳入 D-C03。
2. 启动 Stage D：先做 G1 显示实现＋D-C01 12 档正文矩阵，再做 D-C02/D-C03/整合/性能/故障；固定源、独立证据、失败保留。
3. 用户侧状态通知：Stage C 通过（限缩）、G1 与 Stage D 保留、M2 仍未放行；不要求用户重答已定范围。
