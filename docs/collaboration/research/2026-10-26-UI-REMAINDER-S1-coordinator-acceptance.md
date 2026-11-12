# UI-REMAINDER S1 统筹终验（限定）

2026-10-26（Asia/Shanghai）。**结论：接受 UI-REMAINDER S1 限定收口。** B1 菜单选中文字预算、B2 1280@150 TUT-08 六定位可见性、主/草稿地图≥400 均通过 Codex 非作者定点复核；P1=0、P2=0。**不表示 S2–S4、46 件全部接入、完整 UI 视觉、Windows/DPI/性能或 FT-10/M2 通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ui-remainder-integration` |
| blocked checkpoint | `3d6d15be`（明确 not passed，保留） |
| S1 修复提交 | `8639aefc`（59 路径：46 SVG＋5 src/ui_art＋2 tests＋工具/记录；保护区 0 diff） |
| 新 run | `P/docs/verification/evidence/ui-remainder/run-20261026T131611Z-s1-fix` |
| 最终 suite | `suite-final-03`：12 测试 job **28,645/0**，exit 全 0，无 timeout/SCRIPT ERROR |
| 定点/试片 | `targeted-03` 343/3405/3583 全 0；`probe-final` 221/0；`art-selected-final` 528/0 |
| 负控 | `negative` 6/6 killed（缺图、错 SHA、错切、抢焦点、B1、B2） |
| 封存 | 新 run `SHA256SUMS` 31,425/31,425，4,387,528B，SHA `46bfec2d…ea06`；旧 E 4,244 封存/`e04c384e…b1c42` 保留 |
| PM 复核 | `research/2026-10-26-UI-REMAINDER-S1-fix-pm-review.md` 11,068B/SHA `f160d160…0e7f`，**pass（仅 S1 B1/B2/400 门/补证）** |
| 保护 | 普通文件 1,631/1,631、旧证据普通文件 147,282/147,282 与 before 一致；旧 clean/P2/P2b/mutations/E 保留；symlink 身份未完整审计 |

## 二、统筹独立抽核

1. **B1**：`build_menu.required_width` 读取实际 icon/separation、normal/hover/pressed/hover_pressed/disabled/focus、selection、panel、scroll panel/滚动条边距；125/150 主菜单/草稿选中 U1–U3 文字/前缀/价格/tooltip/FOCUS_NONE 通过；未依赖固定 16*s。[已验证·PM 复核＋源码]
2. **B2**：教程局部恢复 12/8 弹窗边距、按钮纵向 2px；1280@150 六定位完整、in_scroll=true、disabled=false；结束复看/跳过/关闭可达断言通过。[已验证·PM 复核＋截图]
3. **草稿地图 400**：`layout_dialog` 侧栏 270*s→256*s，150% 回收 21px；最终主/草稿地图 ≥400（最窄 402），未扩窗口/缩字/删旧断言。[已验证]
4. **运行链**：suite-final-03 12 job 逐一 argv/test/source SHA/result/exit 一致；新 run seal 31,425/31,425；旧 E 4,244 未改；负控 6/6 由目标断言/导入器杀死，不是脚本异常。[已验证·PM 独立重算]
5. **视觉**：PM 实际打开 10 张新图（probe 4、主菜单 selected 2、草稿 selected 2、locate 2），确认 U3 末字完整、六定位完整、无字号缩小/明显断裂；本终验采用其限定视觉签认，不重复声称全量目视。[已验证·PM]

## 三、接受范围

- **接受**：S1 的 46 SVG 逐字节导入与记录；`ui_art.gd`/18 个 style ID 的共用按钮/面板/状态条试片接线；B1 菜单选中文字预算修复；B2 教程局部布局修复；主/草稿地图≥400；S1 新 run/负控/失败保留；旧 E/旧 clean/P2/P2b/mutations 保全；P3 注释口径。
- **不接受为已完成/不覆盖**：S2–S4；46 件全部实际接入（当前 18 style IDs，27 符号仅导入，page-header 仅 probe）；保存成功勾未接入产品；S1 整包视觉全量；125/1920 所有状态；100% 历史长行裁切；草稿背景透出；Windows/DPI/物理 1920/性能/24h/首次玩家/无障碍/发行权利；FT-10/M2。

## 四、P1／P2／P3

**P1：0（S1 范围）。**

**P2：0。** B1/B2/草稿 400 已由 PM 定点复核关闭。

**P3（记录，不阻断）：**

1. `build_menu.gd` 顶部注释仍称固定 16*s/100–150 全部不裁，与当前多态皮肤及保留 100% 历史裁切边界不符；只修注释。
2. 地图最窄 402px 仅余 2px，文字预算紧；字体/DPI/平台变化需复测，不外推 Windows/物理 DPI。
3. 保护/旧证据统计为普通文件范围；symlink 身份/目标未完整审计；no_settings_files=false 是隔离 HOME 的 Godot editor_settings，不是产品设置持久化。
4. S1 失败 attempts（suite-01/02/03、targeted-02 等）保留；不得统称已通过。
5. PM 目视为 10 张定点图，不等于 128 张全量或全部页面状态目视。

## 五、下一步

1. **S2–S4**：从 `8639aefc` 继续，按方案 S2 页面头/符号、S3 设置/教程/帮助/通知、S4 回归/交接；单一写者、新 run/证据、保留 S1 失败/旧证据。S2 先做资源图标/SaveState 全分支/四信息页导航/卡/状态/空态；S3 再做面板/页头/通知；S4 12 槽、96 最小内容、负控、视觉。
2. 保存成功勾接入必须继续遵守 `saved_success` 契约，不能只按 ready 或文字含“已保存”。
3. 用户当前 SHA 批准/合并仍另需；不 push/merge。FT-06/FT-04/05/首次玩家/M2 按各自任务继续。

本记录为 S1 限定终验；PM 做非作者技术/视觉复核，统筹未参与执行，不冒充第三方盲审。文件自身 SHA256 由交接/任务记录定位。

## 六、PM 报告身份补记（2026-10-26 22:33）

- S1 fix PM review 终稿为 **16,601B / SHA `88c7d0158e01c71014724f43e196aa3811b89bdf0d55d798682f2277d2138dbc`**（22:17 追加证据 SHA/10 图清单）；本记录正文引用的 11,068B/`f160d160…0e7f` 是初稿快照。终稿结论仍为 **pass（仅 S1 B1/B2/400 门/补证）**，未新增 P1/P2；本次不因附录重放行，也不改变 S1 限定范围。

