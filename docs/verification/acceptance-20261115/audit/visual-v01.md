# GUI-V01 独立逐图核阅

2026-11-15，审查者 acceptance_audit。独立使用 view_image **逐张打开并查看24张原PNG**，不是按测试数或哈希推定视觉通过；未制作替代图、未操作GUI、未参与产品实现。

**结论：在本24张截图覆盖范围内，GUI-V01压字缺陷视觉通过。** 1280×720/1920×1080、100/125/150%、昼夜，每组合空记录及有记录各一图。标题左侧铃铛完整、与“通知历史·成就与教程进度”无叠压；正文起始“只列出…”以及成就/教程标题、项目圆点、记录全文均无图标覆盖；统计卡数字与关闭按钮完整可读。

空记录显示0/6和0/8以及两组“暂无”；文件名complete表示有记录场景，实际是A01/TUT-01各1条（1/6、1/8），不是全成就/教程完成。24图均未观察到本项新增剪字/压字。背景状态栏、其他页面和更长历史列表不在本视觉结论范围。

源码关联：core-3/source-before.json 与 source-after.json 全字典相等；formal_main.gd SHA256 `16f1fe42a987ef309672b449ec0a9d801f4a712d2d1667a811f527d93562f0bd`，对应首批_open_history取消正文图标、保留标题图标；money_label.gd SHA256 `18e721fb77051990adab286f4e3a74807115f331d126fa54ecbbc9461c9272e8`。其他依赖固定清单见该两文件；与checkpoint1-review.md源码审查和正常生成/保存/重启证据结合使用。

此次截图属于core-3冻结候选，其中TOUR仍是旧stage2候选，**本审查没有查看/签署TOUR的WRAP通过**。不将V01局部通过升级为整体产品或最终SHA验收。

## 逐图记录

以下每图已亲看，V01判定均PASS；SHA256由实际PNG重算并与captures-core.json一致。详细机器记录见visual-v01.json。

|原图路径（仓库相对）|SHA256|视觉结论|
|---|---|---|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-100-day.png|`1cc59f97721690263d1165ea0e8e85775ca462fcba8f5dcfadc0adee4cf7a12f`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-100-day.png|`9aa3b7c2853a2a04b877b6bbd83a03c9eb90ce727e33e29e2a0bf8e1780a136e`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-100-night.png|`d7bfa406878f038eeea1a934c027662154ffa6a00d00912f02e1d61e62ab64ad`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-100-night.png|`9573e9e5159293906cfb7d1833add01b01d4623a7c2c97d28d15375c77e34144`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-125-day.png|`f33be299b0b3ca7c25b11665764bc89c7dbfdecfdeefc3e56d86f3da17ce0041`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-125-day.png|`b4e9626e22c0eca29944820438baf5f4bc240cae16ee6f2209f683bbca0601ea`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-125-night.png|`8720caf6401ce7bf7f387062ce268354273a3488e2ac7bdaaa0b6aa36f6da966`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-125-night.png|`27a6b7072f010b57f11d9d5e6b5b544edd49d88e5448a812547c4f020c799279`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-150-day.png|`c5be84990b9bffa4a5aef71722e86dd3954dba25b758f6855274a846493fb743`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-150-day.png|`7d823cfc35c9d2fe88b9b0ee04304f6ff8ec9b04867a3b5e20a75b753f5c88be`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1280-150-night.png|`870d44096f2952fb3698b119c83d7126fe9f7f99c17cfee4f252e849a79dbd6d`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1280-150-night.png|`2270b6fc91373faac78f5d641925a90572cc04cb1094f9c57c37b63ce2d1fbea`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-100-day.png|`739088b6668508d894cab811b60f381b7270ab0ae6de497f4c76ed7a76845564`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-100-day.png|`46aaf562963a0f687622ad7ecd94a0e5ff1028674dcd7acf377c55e438e96c33`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-100-night.png|`3233844ecb2c9c66f293c640ec6079ffdfe14e8cc4d836c4e82321e22aa8e4cf`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-100-night.png|`10d15c20cc72dbc44a2cbf79a7e087a33f51279faff63009b35e89eb90b942b0`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-125-day.png|`8dc0340e0ad0b1fe6aba7af15626bcf9097d3429709308433e2f28d030e3a200`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-125-day.png|`459c8b2c22e5d71f1ef7809b2e9a296a8aae5f5ca4b6b21d52930901844ec214`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-125-night.png|`51d1c8673747f314f968e9b6727271f05a39430e823444a1d5e508ae9b2494b6`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-125-night.png|`60a00d740b0600185fc58ded54e4e9f8710ca3ff954e63732160a1a5f72d9a1e`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-150-day.png|`a99b430f59821bd85302a12b48a93868376bd5e6c070413b10eda803b5e116ae`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-150-day.png|`934df3c496dcbe0fce2e7ceb1a990be914ca8962fce82d22575ad562ee39253c`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-empty-1920-150-night.png|`e3e03edad6341be5b10b43af8d2bb256354c62af80c7fd8f984d444a8ea7e23f`|PASS：正文无遮挡，标题铃铛保留|
|research/2026-11-15-acceptance-fixes/render/core-3/screens/HISTORY-complete-1920-150-night.png|`cabb5f8c0d0facacc25a43d8be9f97b75ac5d6e5ade7eb3fbca2b5b7889b2d0b`|PASS：正文无遮挡，标题铃铛保留|
