# ART-UI-REMAINDER 统筹终验（限定：剩余 UI 美术素材包）

2026-10-26（Asia/Shanghai）。**结论：接受 ART-UI-REMAINDER 素材包限定收口（46 个设计／92 个美术文件＋预览/映射/规格/证据）。** P1 首验发现的 14 张空白父页面截图已撤回并修复；P2-01 保存成功图标语义已按 PM 退出条件完成定点返修，Codex PM 复验 pass。**不表示产品接入、Godot 导入、真实 100/125/150 运行时、Windows/性能或正式发行权利已通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 交付根 D | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/art-ui-remainder-20261024/` |
| 任务 | `tasks/ART-UI-REMAINDER-20261024.md` |
| 执行者 | OpenCode / `concertcalendar/gpt-6-astra`；session `ses_e88eca664ffeSarT5GvRd7EYPH`（原 `ses_e91c06174ffeNJUIyMC6fQ5NoR` 因外部路径权限阻塞已停止） |
| PM 首验 | `research/2026-10-26-art-ui-remainder-pm-review.md`，22,276B/SHA `53abc575e8528d87f132fd5f9a3d35afb891e8079863fd34e1da7e792f63714d`，needs-fix（唯一 P2-01） |
| PM 复验 | `research/2026-10-26-art-ui-remainder-pm-recheck.md`，10,006B/SHA `c6878db4fb42e0ecba175f3a87129c0082304962b1c7537022c0107e0fb87e7f`，**pass** |
| 交接 | `D/HANDOFF.md` 9,033B/SHA `f7818a1fbc59f82f5ea4610f2ddaf3389cf245f254552661105bc0fdd9f4d405`（顶部 P2 返修段覆盖初始结论） |
| 验证 | `D/verification.json` 19,555B/SHA `7c80bb7e1c0147110c95c147df607f621172ff3e14937a5f6204fbf05ebb3bc4`；`parent_screenshots` 18/18、`save_semantics` 4/4、`status=PASS` |
| 封存 | `D/SHA256SUMS` 26,042B/SHA `4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5`；273/273 逐项通过；P1 247 项旧封存保留 `75fbcfaef15e66dcc464bb2b58e75048e09f85d8cd895540c9a735ae58f7afdb` |
| 产品参考 | `product/energy-factory-art-p2-r2`；素材交付时 inputs 基线 `11451350`，当前 HEAD `44be722b`（差异仅 `tests/formal/ft10_art_runner.gd`），tracked clean；未由本任务写入产品 |

## 二、统筹独立抽核

1. **数量与封存**：46 个唯一设计、46 SVG＋46 PNG＝92 个美术文件；B0 14、B1 11、B2 21；`shasum -a 256 -c SHA256SUMS` 实际 273/273 OK、0 FAILED。旧 P1 247 项清单与旧 18 张父页面 PNG 保留未改。[已验证]
2. **P1 空白截图**：旧 `evidence/pages-{100,150}-{2..8}.png` 共 14 张仍为单色空白，但只作为负控/撤回记录；新 `evidence/p1-r1/` 18 张截图经 18/18 目标可见性、DOM、像素统计通过。统筹抽检 `pages-100-2/3`、`pages-150-2` 目视有对应页面内容；PM 已亲自目视全部 18 张。[已验证·PM 目视＋统筹抽检]
3. **P2-01 保存图标契约**：`efui-icon-save` 的 manifest `states` 改为 `saved_success`，仅保留 `src/formal/formal_main.gd` 消费者并新增 `consumption_contract`；`mapping.md` §SaveState 强制契约与 `build.py` 的 SAVE_CONTRACT 一致，成功条件为 `state==ready && tick_job().is_empty() && queued()==0`；非成功分支 error/lock/clock/warning/无图标，禁止沿用上一帧成功图标；动态 `top_save.text` 保持独立文字。`evidence/p2-save/results.json` 4 案、6 行状态、24/24 真实图像引用与像素/DOM 复算通过。PM 已目视四张新图并复算。[已验证]
4. **92 素材字节未变**：P2 返修只改契约/说明/预览/证据，92 个 SVG/PNG 的实际 SHA 同时匹配当前 manifest、P2 前 manifest、P1 247 项旧清单与 `evidence/p1-before-assets.json`。[已验证]
5. **P3 收口**：inventory 区分盘点时 `30b63068` 与最终 inputs `11451350`＋逐文件 SHA；代表页改为“抽取部件子集对照”，不再承诺完整同字段/布局。[已验证·文档]
6. **边界**：产品各树只读，本任务无产品写入、无 Godot 导入、无 commit/PR、无外部消息；产品 tracked clean。素材来源/权利字段为项目署名、All rights reserved、internal use only、third_party_artwork=false。[已验证]

## 三、接受范围

- **接受**：46 个设计／92 个 SVG+PNG；B0 共用按钮五态/资源栏/真实符号，B1 面板/弹窗/卡/选中/五语义条/分隔，B2 四信息页与设置/教程/帮助/通知的共享页头、导航/状态符号和必要空态；三份预览 HTML、两张 100/150 联系表、inventory/brief/mapping/inputs/manifest/分批清单/总封存/验证脚本与证据；SaveState 保存成功图标的消费契约；P1 返修与旧封存保全。
- **不接受为已完成/不覆盖**：产品接入、Godot 导入/StyleBoxTexture 九宫格/真实 hover/pressed/focus/键盘 Tab/popup、125% 与 1280@150 真实场景、全量数据密度/64 设备列表/全部帮助主题、Windows/其他系统字体/性能/对比度/无障碍、首次玩家图标识别、用户审美签字、正式发行权利审查、M2/FT-10/Steam 宣传片。素材包验收不等于产品 UI 完成。

## 四、P1／P2／P3

**P1：0。**

**P2：0。** P2-01 已在素材契约与合成预览层关闭；产品接入时必须按 `consumption_contract` 实现，不能只按 ready 或“已保存”文字粗略显示成功勾。

**P3（记录，不阻断本包）：**

1. PM 已目视 18 张父页面、2 张联系表、index/representative 与 4 张 P2 图；用户本人尚未逐张目视，不能称用户视觉签字。
2. 新父页面截图为 1600×1800 离屏画布、目标置顶；不是 Godot 物理窗口或 1280@150 游戏内证据，底部留白属画布剩余。
3. 未跑 125%；100/150 为 HTML 示例，不等于引擎运行时缩放。
4. `index.png` 是早期首页单个 viewport，未覆盖 46 件全量；全量由两张联系表覆盖。
5. 保存故障/只读/排队/补算的图标契约依赖产品接入时保留原 `top_save.text` 与状态分支；预览未穷举有 job 且 q>0、recovering 追加 job_text 等全部组合。
6. 旧 14 张空白图仍保留在 `evidence/` 供负控；后续引用必须指向 `evidence/p1-r1/`，不得误用旧图。
7. 素材为授权内衍生候选，无精确整页批准图；正式发行前仍需权利/风格/平台审查。
8. 产品 HEAD 在复验后推进到 `44be722b`（仅测试文件）；本验收固定 inputs `11451350` 的 14 个消费者 SHA，不把后续产品改动回写到本包基线。

## 五、下一步

1. **产品接入另立任务**：在美术 v2 接入收口后，从新的产品 HEAD 起，按 `mapping.md`/manifest 接入 46 件；保持 `FOCUS_NONE`、设置仅会话、信息页数据/菜单价格/通知保存后呈现不变；先做九宫格与 100/125/150 实际场景，再交 PM/独立/统筹验收。
2. **用户可选目视**：入口 `D/index.html`、`D/representative.html`、`D/pages.html`、`D/evidence/p1-r1/index.html`、`D/evidence/p2-save/index.html`；如需用户 1x 确认再发飞书。
3. 不关闭 FT-10/M2，不把本包写入产品完成；美术 v2 产品接入与 FT-06/FT-04/05/首次玩家/M2 仍按各自任务推进。

本记录为素材包终验；文件自身 SHA256 由交接/任务记录定位。统筹未参与制作，PM 已做非作者图像首验与定点复验；本记录不冒充第三方盲审。
