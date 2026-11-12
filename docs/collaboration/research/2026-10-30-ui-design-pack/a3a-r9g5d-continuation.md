# R9g5d A3 独立续审交付（旧固定版；非最终通过）

记录时间：2026-11-04T22:17:13.698324+08:00。状态：**review / FAIL；特殊矩阵仍 PARTIAL，待新版固定 SHA 复验**。本报告补足原报告未看的 56 张特殊图，不替换旧报告、不签 R9g6，不批准地貌/G1 或发布。

## 身份、范围与固定证据

- 独立 A3：实际模型 `gpt-6-astra`，session `01a19c3e-52f7-7951-b3a7-f4fc51a728ed`；接受时间 `2026-11-04T21:31:42.824226+08:00`。本 session rollout 的 turn_context 实核模型，见 [接受/开工证据](acceptance-final-evidence/a3a/r9g5d-continuation/acceptance-start.json)。未参与产品、测试、设计、候选包实现；本轮只新增审查证据和任务回执。
- 固定源码/测试 `9d8a3f207a517508455dbe0f59599f87ea39e5ba`；done commit `f8ea99d544912b4164d75b973533e6efcae7d366`；报告 commit `64a1452d548265b7f9aad941875b3220299f0f5f`。固定 suite runtime 6 个消费者/测试文件与该 Git blob 相符，见 [source-audit](acceptance-final-evidence/a3a/r9g5d-continuation/source-audit.json)。没有把可变工作树作为本轮候选。
- 56 张实际 PNG 全部重新核 SHA，0 不符；每批最多 4 张，14 批的实际目视时间与观察已逐批回写任务（21:35:31—21:42:09）。不是由哈希相同推定目视通过。
- [逐图 CSV](acceptance-final-evidence/a3a/r9g5d-continuation/review-56.csv) 与 [完整 inventory](acceptance-final-evidence/a3a/r9g5d-continuation/inventory-56.json) 逐行保存实际绝对路径、完整 SHA、候选 SHA、场景/存档身份、窗口、请求缩放、原始缩放字段、主题、设计 parent variant/路径/哈希、六项评分、差异及限制。精确特殊状态设计缺失处按 PARTIAL，父壳效果图不冒充专用设计图。
- 唯一统筹 `01a1a640-708b-7523-b70d-ee432f591134`；唯一执行者负责 R9g6 返修。本人无产品/测试/设计/包修改，无 commit/push/PR/merge/发布。

## 覆盖与结论

本轮 56/56 张已逐图，**全页 56 FAIL**：每张仍存在已确认的工具栏底色差异；适用的 100% 教程位置、150% 工具行框差异也继续存在。此计数不等于 56 个新缺陷，不表示每个 G1 组件都失败。六项逐项保存，只有全部一致才能全页 PASS。

原 special-images 集合现为 **70/70 静态图已看（前轮 14 + 本轮 56）**；动画、真实输入与未提供图不随之通过。主 192 张保持原报告 150 FAIL / 34 PASS / 8 PARTIAL；额外 36 张保持 18 FAIL / 10 PASS / 8 PARTIAL；原 A3b 36 项已有 33 张、指定 3 张宽屏夜间异常徽章仍缺，不把正常选中图替代异常徽章图。这些集合可能交叠，不能相加宣称独立图片总数。

原报告 [a3a-r9g5d.md](a3a-r9g5d.md) 未改，SHA256 `9e21275aaf2f93c2c06211a82cb14bd2308f7cf6f4a32c390aab160d7567f996`。旧 PASS 只在其原限定状态成立，均不转为新版结论。

已看特殊状态包括 hover、四朝向选中、单徽章/故障/过热、左右下边缘、30% 聚合、选中热损坏。当前帧多数 G1 单一底座框/标签/徽章自身完整；不依据静态四朝向图签连续旋转通过。主动平移边缘或 30% 远景的灰区不是默认 COVER 缺陷。NORMAL 是故障夹具名，实际 heat_broken；不能把文件名当正常运行身份。

## 本轮新增确定差异（已即时回写，统筹确认执行者接受）

1. **G5C-LAND-EDGE / P2，遮挡 FAIL。** `ZH-G1BADGE-EDGE-BOTTOM-R0-1280x720-100-day`，完整 SHA `88d6f613939f87767c67f58238bd58d6270ff0a29d5783e5d0a88ec7e4bd6337`。土地说明浮层约 `(78,526,185,26)` 覆盖主底座左部，右侧机箱与徽章自身完整。固定 formal_main.gd:1234–1247 建浮层、1775–1784 仅高缩放/build 移出、1914–1951 更新内容。依据 A3 无遮挡及主底座可见要求；不扩张 R9d4 为所有 100% 都强制改布局。需底边 100% 昼夜静态/hover/selected 新证据；不自修相机、世界或设计。尚无本人原生复现，只是实际目视+固定源确认。
2. **G5C-SHOT-META / P2，证据字段缺陷。** 8 张 `ZH-G1-R0..3-1280x720-150-day/night` 请求 UI 150%，raw `ui_percent=129`。固定 ft06_k4f_runner.gd:171 记录 `roundi(fm.ui_scale*100)`，TYPE_SCALE150 实为 9/7；主截图另用请求值覆盖，ZH 继承截图没有。不是产品自动变 129% 的证据。已在本轮 inventory 分列 `requested_ui_percent=150` 和 `raw_shot_ui_percent=129`，按请求 150 关联设计；原 raw 不改。新证据需 UI 设置、字级比例、地图比例三字段分开。

完整定位/要求见 [findings.json](acceptance-final-evidence/a3a/r9g5d-continuation/findings.json)。原三项 `G5-TOOL-BG`（#14181c 对 #17272D）、`G5-GUIDE100`（按钮 y639 对643、标题20对21）、`G5-TOOLROW150`（47px 行框/y58 对44px/y60，土地说明85对84）继续 FAIL。返修 Working 或预计完成不闭合它们。

## 原始运行与固定源码的独立审查

下表是**本人独立读执行者 raw/消费者，不是本人重新跑测试**。原始零失败不等于所有视觉/原生矩阵通过。原始路径与 SHA、逐条选取断言见 [bounded-raw-audit](acceptance-final-evidence/a3a/r9g5d-continuation/bounded-raw-audit.json)。

|范围|本轮核读相关断言|该 raw 总检查/失败|确认范围与限制|
|---|---:|---:|---|
|animation|33 / 0失败|230 / 0|4 pivots、0/3/6/9 姿态、reduced_motion、停止/离屏模式、world 不变；未覆盖完整连续周期。|
|badge|162 / 0失败|1017 / 0|34 组徽章规则；本人另以 grow(4) 复算 U/S/T 保护与4px内边界，0交叠/0越界；探针不检查 LandChip，不能抵销底座遮挡。|
|long_text|18 / 0失败|1017 / 0|T06 六窗口/缩放长原因滚动、按钮/返回焦点；不是金额上限验证。|
|layout_fail_reentry|22 / 0失败|20002 / 0|图纸写失败保草稿；世界写失败 HALTED、nonce/世代与 pending、重试；未原生故障重跑。|
|land_fail_reentry|38 / 0失败|4567 / 0|F01/F02 成功/半程/清除/重挂载、F02拒绝、F01资金不足；F01前置拒绝支路可能 skip；内存 saved 夹具重挂载不是实际磁盘重启。|
|focus_geometry|168 / 0失败|3381 / 0|控件焦点 rect 可见；不证明焦点环像素、hover/pressed 的完整外观。|

独立几何结果见 [badge-geometry-recompute.json](acceptance-final-evidence/a3a/r9g5d-continuation/badge-geometry-recompute.json)。固定 source 保护对象为 G1 U/当前 S/T，不能把邻 C1 的相叠直接升级为规范外的新失败。动画 consumer 的 `_process` 与缓存索引已读；停止缓存帧和实际“无跳帧连续循环”分开记录。

## 原生 GUI 接力：实际执行与释放

原执行者本人 21:57:54.076162+08:00 明确释放后，本人先实核无游戏进程；22:00:35.196753 接受/检查开始。固定包实际启动 **22:03:18.936574+08:00**，PID **48559**；原生 AX 关闭 **22:13:01.152+08:00**（运行约9分42秒）。22:13:21.551 完整 `ps` 复核无 Godot/Energy Factory，PID48559 不在，新 save 无 lock。**22:13:41.362430 本人回执明确交回 GUI**；之后不再 getApp/观察游戏或操作 Orca。见 [接力任务](../../tasks/GUI-RELAY-R9G6-A3-20261104.md) 与 [gui-released](acceptance-final-evidence/a3a/r9g5d-continuation/native-run-02/gui-released.json)。

固定包及新隔离档身份：

- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5d_candidate/EnergyFactoryFormalF1.zip`：SHA256 `9b8590fdb700472e9157bc2f539953f0e81a4b26a9b7d1f8480d0069c6bcfbf1`。
- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5d_candidate/Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test`：SHA256 `27e8524c98eb034cd868f5b77e0281765e81609ca0e707dca876bef350877013`。
- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5d_candidate/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck`：SHA256 `1ed9c701f719118447ec6d13889271fd66fd8969bca49b50e579c1f98b58349f`。
- 隔离 HOME：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/r9g5d-continuation/native-run-02/home`；隔离 save：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/r9g5d-continuation/native-run-02/save`，启动前为空，新建 G1 #1，F01(3,3),rot0；无 fixture 注入。
- 原生 app 标题 Energy Factory Formal Test，截图1280×748含28px标题栏，客户区1280×720，UI100/day。mac CUA 未返回数字 windowID，不编造；以路径/PID/argv/新档交叉核身份。
- Shell 沙箱 `ps` 初次拒绝已记录，再经许可完整实核；CLI 阻塞没有误记成 CUA 不可用。应用启动审批等待不计实际运行时间。

|真实输入/观察|本次结论|边界|
|---|---|---|
|鼠标打开建造→选G1→首次地图点击→Escape；金币2000→1640，出现G1|PASS，仅这条首建路径|本轮未重新运行红绿负控/门禁 mutant，不替代此前或新版矩阵|
|实际运行4帧→点击暂停→3帧→点击恢复→4帧|暂停/恢复状态切换 PASS；动画完整周期 PARTIAL|暂停3帧热94/寿命506不变，叶轮ROI哈希相同；恢复热96/98/99/100、寿命504/502/501/500且叶轮姿态不同。采样约1.3–1.6秒，不是连续视频或12帧有序完整周期|
|再次暂停后主页面 Tab|not-verified|该截图不足以辨认实际焦点环，不猜PASS|
|打开设置，真实 Tab 从100%移到125%|该焦点样本 PASS|125%按钮出现清晰外框；未点击/Enter，当前 UI 设置仍100%。不算125%布局复验，也不覆盖其他按钮态|
|设置页减弱动态|原生 not-covered|界面明确“尚未接入”；不伪造操作，不与 harness 的直接变量测试混用|
|关闭窗口、进程/锁检查|已释放|退出后不再观察 app，避免自动重启；执行者可按接力规则实核后接回|

无风扇的 G1 后续升至热130、寿命0并 heat_broken；暂停过热机仍损寿命是该场景已呈现规则，不报为新暂停故障。最终 world-43.json seq43/t579、1640金币、唯一G1 paused/heat_broken，payload checksum 独立核相符。本轮14张原生 PNG、11个分阶段时戳、包/存档哈希、真实输入及限制均见 [native result](acceptance-final-evidence/a3a/r9g5d-continuation/native-run-02/result.json)，没有修改截图。

## 有界残余执行单（通知唯一统筹/原执行者，不请求新批准）

以下是有界下一批，不降低原锁定验收要求；原执行者已实际收到清单，当前先 R9g6 固定源/全 suite/新包。本报告写入时未发现 `UI-IMPL-R3-R9g6.done`，尚未验任何新版 SHA。

- **M01 G1连续周期/暂停恢复**：PARTIAL: 固定包新隔离档原生R0 1280@100 day首建/暂停/恢复已执行；运行4帧/暂停3帧/恢复4帧，暂停ROI相同且94热量506寿命不变；恢复姿态与热量/寿命更新。未取得完整连续12帧周期或视频。 下一步：新固定包保留原生暂停/恢复复验；补至少两完整有序周期时间轴、12帧序列及四朝向×昼夜各12帧几何，不能用本次1.3–1.6秒间隔采样替代96帧或无跳帧结论。 责任：A3原生；原执行者补固定夹具帧及记录。
- **M02 减弱动态**：PARTIAL: 原始reduced_motion冻结断言已核；本次原生设置页明确显示减弱动态尚未接入，未伪造入口/操作。 下一步：原执行者在新SHA提供同一G1运行/减弱/恢复三个阶段的时间帧与world不变断言；A3核实际消费者。无原生入口不伪造设置操作。 责任：原执行者补证；A3独立核源/帧。
- **M03 G1边缘/徽章/角度**：70/70现有特殊图已看；34组徽章grow4独立复算0交叠0越界；全页仍FAIL 下一步：补指定ZH-G1BADGE-R1/R2/R3-1920x1080-100-night异常+N三图，带rot/status/ids/U/S/T/combo和完整截图；G5C-LAND-EDGE另补1280@100昼夜底边静态/hover/selected。原有四朝向昼夜帧规则继续开放。 责任：原执行者。
- **M04 hover/pressed/focus/disabled**：PARTIAL: 原生1280@100 day设置页Tab从100%到125%有可见焦点环（当前设置仍100%）；主界面Tab未确证焦点环；其他控件/主题/150%及hover/pressed/disabled矩阵未实测。 下一步：原生1280@150 day对普通关闭、金色主动作、危险取消、禁用升级各走normal/hover/按住/Tab焦点，捕捉可达状态（禁用按下须无动作）并检查外环不裁切；同一控件rect保持。1920@100 night补代表焦点帧，不代所有控件矩阵。 责任：A3原生。
- **M05 布局保存故障/重入**：PARTIAL: ft07ui22条实际原始断言已审，源码读取故障注入/未提交/保留草稿/待保存事务；未原生重跑 下一步：原执行者新SHA固定临时档：图纸写入失败保草稿；布局交易写入失败HALTED保nonce；关闭重入/重试，记录世界/文件世代与提示。A3核新结果及失败/重入屏幕，禁止在用户真实存档注入。 责任：原执行者补固定证据，A3核验。
- **M06 地形购买失败/清除/重入**：PARTIAL: terrain38条原始断言已审，F01/F02成功与重入、F02拒绝、资金不足覆盖；F01拒绝支路可能skip，未当通过 下一步：保持F01/F02各成功→过渡→清除→重新载入的四帧；补F01确定拒绝及资金不足各一帧/结果，记录购买集合/金币/障碍alpha与其他包未动；真实退出再读磁盘与内存saved夹具重挂载区分。 责任：原执行者。
- **M07 金额/长中文极值**：PARTIAL: T06六尺寸长文滚动18原始断言；主图正常金额/r0中文已审；真实长金额包络未验证 下一步：按实际合法内容/格式器构造0、正常和已支持最大整数三档，1280@150分别核LAY预测/采购、EXP差额、顶部金额；长中文场地/科技/失败原因核完整详情。越出锁定包络则报blocked给设计，不缩字。T06不是金额极值替代。 责任：原执行者提供合法值来源和截图；A3逐看。
- **M08 滚动未看区域**：PARTIAL: REG/LAY02下部，DEV-ALERT及OPS-DETAIL未完整覆盖 下一步：REG-LIST1280@125/150×day/night底部4帧；LAY02相同四组合底部4帧；r0专项1280@150四角度×day/night报价底部8帧（仅完全相同内容可按哈希去重，保留全部场景到PNG映射）；DEV-ALERT1280@150day寿命/维修/动作下部1帧；OPS-DETAIL同组合顶部/策略/暂停1帧，连旧下部；ZH-G1BADGE-SELECTED1280@100昼夜右栏路径底部2帧。每帧记录滚动值/最大值/固定动作rect。 责任：原执行者。
- **M09 首击红绿负控**：前报告核原始红绿/门禁突变/30冷启动，不能冒称均为最终SHA原生；本次9d8固定包第二个隔离档首建一次成功，仍不等于广泛首击矩阵或新版PASS。 下一步：新SHA必须保留原23条及门禁红绿负控；新包原生首击重新验证，不能沿用9d8一次PASS或8af诊断30次为新SHA。 责任：原执行者新证据+A3原生。
- **M10 外部门槛**：OPEN 下一步：COVER125/150用户决定、地貌/G1最终造型及当前SHA用户批准；字体发布替换；Windows、英文、性能、真人首玩、公证分别交对应负责人。 责任：唯一统筹协调；用户/设计/平台审查。

明确剩余阻塞：精确特殊状态设计 variant 不全；3张宽屏夜间异常徽章缺图；滚动区域/金额包络等未看；无连续完整动画时间序列；其他按钮态与125/150原生矩阵未跑；新版固定证据尚未交付。600字重 regular fallback 是 P2 发布门槛，布局判断不借此豁免其他差异。COVER125/150、地貌/G1最终造型及当前SHA用户批准、Windows/英文/性能/真人首玩/公证保持开放。后续 Noto 隔离实验由唯一执行者承担，本A3不改字体或包。

## 56 张逐图结果索引

下表 `六项` 顺序为布局/元素完整性/视觉样式/无裁切遮挡/文案/关键动作同屏，P=PASS，F=FAIL，*=PARTIAL；全页结论全部 FAIL。完整 SHA、实际路径、窗口/缩放/主题/场景及设计对照见上方 CSV/JSON；同批观察共享说明，但各张均实际打开。单项 P 仅限当前可见静态范围。

|序号|实际图 tag|SHA前12|六项|具体差异|
|---:|---|---|---|---|
|0|BUILD-HOVER-1280x720-100-night|3bd938e515cd|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|1|BUILD-HOVER-1280x720-125-night|7e065f548dc0|P/*/F/P/P/P|G5-TOOL-BG|
|2|BUILD-HOVER-1280x720-100-day|6013a74e078b|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|3|BUILD-HOVER-1280x720-125-day|a8b9f12b2e83|P/*/F/P/P/P|G5-TOOL-BG|
|4|BUILD-HOVER-1920x1080-100-night|0bd414a78683|P/*/F/P/P/P|G5-TOOL-BG|
|5|BUILD-HOVER-1920x1080-125-night|6cd2dc9a3bc8|P/*/F/P/P/P|G5-TOOL-BG|
|6|BUILD-HOVER-1920x1080-150-night|b36e90a3a4eb|P/*/F/P/P/P|G5-TOOL-BG|
|7|BUILD-HOVER-1920x1080-100-day|1fe02a224c2a|P/*/F/P/P/P|G5-TOOL-BG|
|8|BUILD-HOVER-1920x1080-125-day|f9da5df0a58c|P/*/F/P/P/P|G5-TOOL-BG|
|9|BUILD-HOVER-1920x1080-150-day|b4403189a938|P/*/F/P/P/P|G5-TOOL-BG|
|10|ZH-G1-R0-1280x720-100-day|1cb4dd308ccc|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|11|ZH-G1-R0-1280x720-100-night|5fb8d3784cdd|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|12|ZH-G1-R0-1280x720-150-day|68226d238a15|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|13|ZH-G1-R0-1280x720-150-night|1ed4526d82d4|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|14|ZH-G1-R0-1920x1080-100-day|c9933fbb6286|P/*/F/P/P/P|G5-TOOL-BG|
|15|ZH-G1-R1-1280x720-100-day|fb55670f7ada|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|16|ZH-G1-R1-1280x720-100-night|3fe247758166|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|17|ZH-G1-R1-1280x720-150-day|e82dd5e984f0|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|18|ZH-G1-R1-1280x720-150-night|2322506e9964|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|19|ZH-G1-R1-1920x1080-100-day|aa9d1e366aa4|P/*/F/P/P/P|G5-TOOL-BG|
|20|ZH-G1-R2-1280x720-100-day|acebec84c79b|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|21|ZH-G1-R2-1280x720-100-night|d1789d0e584b|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|22|ZH-G1-R2-1280x720-150-day|a33433d9d6b0|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|23|ZH-G1-R2-1280x720-150-night|9a395a3f0b2c|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|24|ZH-G1-R2-1920x1080-100-day|b4f2d976d7ae|P/*/F/P/P/P|G5-TOOL-BG|
|25|ZH-G1-R3-1280x720-100-day|fc0d404b416b|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|26|ZH-G1-R3-1280x720-100-night|fc1c147b81d9|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|27|ZH-G1-R3-1280x720-150-day|e5b1e35d882e|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|28|ZH-G1-R3-1280x720-150-night|51c170aeaa14|F/*/F/P/P/P|G5-TOOL-BG, G5-TOOLROW150|
|29|ZH-G1-R3-1920x1080-100-day|2ac13f8bc539|P/*/F/P/P/P|G5-TOOL-BG|
|30|ZH-G1BADGE-NORMAL-R0-1280x720-100-day|d1bdf02d44b8|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|31|ZH-G1BADGE-OVERHEAT-R0-1280x720-100-day|97e4759374a0|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|32|ZH-G1BADGE-SINGLE-R0-1280x720-100-night|1e847cf70268|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|33|ZH-G1BADGE-NORMAL-R0-1280x720-100-night|d1359bc1713f|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|34|ZH-G1BADGE-OVERHEAT-R0-1280x720-100-night|3b62699b827f|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|35|ZH-G1BADGE-NORMAL-R1-1280x720-100-day|cb8814dcc381|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|36|ZH-G1BADGE-OVERHEAT-R1-1280x720-100-day|f7db0280b268|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|37|ZH-G1BADGE-SINGLE-R1-1280x720-100-night|9dc7d125a30f|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|38|ZH-G1BADGE-NORMAL-R1-1280x720-100-night|d9ab42962326|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|39|ZH-G1BADGE-OVERHEAT-R1-1280x720-100-night|54d8156e79ce|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|40|ZH-G1BADGE-NORMAL-R2-1280x720-100-day|6a40e166de39|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|41|ZH-G1BADGE-OVERHEAT-R2-1280x720-100-day|ed23f7461de1|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|42|ZH-G1BADGE-SINGLE-R2-1280x720-100-night|045a70507fcb|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|43|ZH-G1BADGE-NORMAL-R2-1280x720-100-night|1471381ccb22|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|44|ZH-G1BADGE-OVERHEAT-R2-1280x720-100-night|39951e77dc73|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|45|ZH-G1BADGE-NORMAL-R3-1280x720-100-day|256e5a39a897|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|46|ZH-G1BADGE-OVERHEAT-R3-1280x720-100-day|b1d8c3d65c96|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|47|ZH-G1BADGE-SINGLE-R3-1280x720-100-night|6f998d99577a|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|48|ZH-G1BADGE-NORMAL-R3-1280x720-100-night|b9cdd7f6214d|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|49|ZH-G1BADGE-OVERHEAT-R3-1280x720-100-night|07462eb15b7e|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|50|ZH-G1BADGE-AGG3-R0-1280x720-100-day|bdfd8a3f246f|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|51|ZH-G1BADGE-EDGE-RIGHT-R0-1280x720-100-day|28204d57be12|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|52|ZH-G1BADGE-EDGE-LEFT-R0-1280x720-100-day|d3ded3aa345b|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|
|53|ZH-G1BADGE-EDGE-BOTTOM-R0-1280x720-100-day|88d6f613939f|F/*/F/F/P/P|G5-TOOL-BG, G5-GUIDE100, G5C-LAND-EDGE|
|54|ZH-G1BADGE-SELECTED-R0-1280x720-100-day|74db2f1250db|F/*/F/*/P/P|G5-TOOL-BG, G5-GUIDE100|
|55|ZH-G1BADGE-AGG3-R0-1280x720-100-night|29e1d771ffba|F/*/F/P/P/P|G5-TOOL-BG, G5-GUIDE100|

## 交付与协作结果

完成本任务可做范围：56图逐看、2项新缺陷即时记录、固定源/raw审查、有限矩阵清单、约10分钟真实原生运行和明确释放。仍待新版复验的项没有用计划、Working、旧PASS或静态图关闭。唯一执行者返修，本人未跨界补实现；统筹另行终验。任务以 review/partial 交付，产品未通过、阶段未关闭。此次为审查交付通知，无需用户重复批准；新固定SHA review检查点到后再接续独立复验。
