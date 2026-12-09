# FT-08 E02 C2b-matrix（5016／1 FAIL 保留；交 review）

执行者：开发-Codex（临时接替 Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。本报告为执行者交付，不代 PM／独立复核。

**整体 FAIL**：matrix-01 共 **5016 检查／1 失败**，唯一失败为 **popup Esc closes popup only**。12 档导航／焦点截图分组 4673／0，120 张原图齐备；四个变体均执行，popup 关闭未通过。final 保持 false；没有改产品／测试／观察器、没有弱化或重跑。

## 1. 固定源与入口

新 run：[run-20261019T120525Z-e02-c2b-matrix](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/README.md)。

- Source：**574b51a39cf0dbe1f8f8cdfa25fba9bc181a74f1**；测试夹具提交 **87a7790ba31fc4dfe370a2b778549ec1a40a0db7**。git archive 固定源，**零 overlay**；103 个 src／tests／content 文件逐字节等于固定提交。
- 只执行 **--job=matrix**；新驱动没有 qc／regression／all 运行入口。另做一次 check-only 编译及 final 保护收尾。未启动 Stage D、未判 Stage C 通过、无 M2 包。
- 真实 Godot App 路径＋固定 FT02 launch guard＋sandbox-exec。实际 argv 无 headless，采用真实渲染器生成 PNG；Tab／Enter／Esc down/up 注入真实 SubViewport／Control。**这是合成输入的渲染验证，不是原生输入或真人验收。**
- [source-binding](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/source-binding.json)、[fixed-input](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/fixed-input.json)、[argv](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01-argv.json)绑定实际源、驱动、引擎与保护；命令与移机／新 run 重建条件见 README，不能原目录重跑。

| 固定文件 | 字节／SHA256 |
| --- | --- |
| src/formal/formal_main.gd | 59,903B／03edd26ead59330a69bc622105310aec637928861486752db1c6c359cddd9abb |
| tests/formal/ft07_recording_session.gd | 12,412B／0b230a2e9f8140d1294eb31d844274457486c96d2cb653714ead4a0701c1841b |
| tests/formal/ft07_ui_runner.gd | 97,794B／f06c657c47438edbcaec98fd63aec3f3bae92041e155f69f3198e813574d1ccf |
| tests/formal/ft07_e02_runner.gd | 17,816B／411804cc039da795731ae94069c38cb07999973437111e68204a8111fc65e625 |

以上四文件同时等于 87a7790b 与本次实际快照。驱动 matrix_run.py SHA256 为 **0915800478a99faacfb49943cfdf7adca174c757c3ec3039339784e4fdba885e**。

依据仍是 [E02 v0.2.1 采用记录](../../../../decisions/2026-10-19-ft07-e02-tab-expectation-v021.md)及 [C1 review](../../../../research/2026-10-19-FT07-E02-c1-review.md)的 C2 承接项；本次不变更合同。

## 2. 实际结果

编译 parse-matrix-01 **PASS（check-only）**；matrix-01 **FAIL**，引擎记录 36,590ms，外层进程 53.672s；无脚本／解析错误、无 stderr error、无 watchdog，进程正常退出 1。不能因无错误日志而转为 PASS。

| 分组 | 检查／失败 | 结论 |
| --- | --- | --- |
| C2 setup | 4／0 | 内容／目录前置 |
| E02 12 matrix | **4673／0** | 12 档四入口／四页、连续键盘返回、研究／单售确认与 120 张焦点截图的现有断言通过 |
| E02 variants | **338／1** | popup 实际打开但 Esc 关闭断言失败；隐藏来源／已释放来源／禁用环节点断言通过 |
| observer final gate | 1／0 | **16 个 required mount** 均实际绑定 observer／真实 Session 基类且健康，无缺 exit／溢出／失联 |
| 合计 | **5016／1** | **FAIL，交 review** |

原始 [result](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/result.json)、[matrix-12](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/matrix-12.json)、[variants](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/variants.json)、[nav-key-events](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/nav-key-events.json)、[observer-runs](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/observer-runs.json)完整保留。

868 条常规导航事件有实际 before／after、原键码／down-up、trace 区间及允许／实际根记录。本轮请求 trace 96 条：实际 entry 只有 sell_issue_nonce／layout_issue_nonce／sell_drop_nonce／layout_drop_nonce，各 12 次；顶层 UI 根是单售签发／丢弃各 12 次，其余为透明 super 下的 layout 子调用。**没有执行出售成交、研究提交或 QC 队列**，不声称十方法全部动态覆盖。确认页进入后默认取消焦点，Esc 取消确认与返回来源／回地图按固定测试执行。

## 3. 12 档与截图

分辨率为 **1280×720／1920×1080**；各 UI100／125／150，分别 day／night。每档 10 张：四入口焦点＋四页焦点＋研究确认取消焦点＋独立单售确认取消焦点，共 **120 张**。每个组合都有实际 theme_fixed 断言；地图缩放始终 **100%**，没有将 UI 缩放等同于地图缩放。

截图目录：[matrix-01/screens/](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/screens/)。

命名为 <宽>x<高>-<UI百分比>-<day或night>-entry-<页>.png／page-<页>.png／confirm-research.png／confirm-sale.png，页名为 region／operations／research／devices。

[screenshot-audit](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/screenshot-audit.json)只读重算：

- **120／120** hash 等于原矩阵记录；PNG 签名／所有 chunk CRC／zlib 行长度／像素尺寸有效。
- **120／120** 当前 focus 的可见 bounds 有效、宽高大于 0 且完整位于对应 viewport；独立复算矩形通过。
- 运行时每张非黑采样 **256–272 点，均 >32**。该数来自实际 Godot 图像采样；后处理没有伪称独立重建像素。
- 120 个 PNG 文件有 **86 个不同 hash**；相同画面的原字节仍逐文件保留，不要求无意义的强行去重或改图。

执行者实际查看 **14 张原图**，样本覆盖全部 12 档、四页、入口及两种确认；样本中的焦点框／目标可见，确认内容及取消按钮可读，确认面板不透底。[visual-review](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/visual-review.json)逐图列 hash。**未逐张目视全部 120 图，不把焦点几何／非黑断言外推为所有内容或所有控件的完整视觉验收。**

## 4. 唯一失败：popup Esc 关闭

**已验证事实**：

1. 合法 selected 夹具正常 boot，UI150；实际 Tab／Enter 进入设备页并聚焦类型筛选，Enter 后真实 OptionButton popup.visible=true。
2. 固定测试在 ft07_e02_runner.gd:311–315 将 Down／Up／Esc 的 pressed=true／false 事件依次注入 PopupMenu.push_input(event,true)，各键后等待两帧。
3. 期望为 popup 隐藏且信息页仍可见；实际 variants 记录 **visible_after=true**，对应合取断言失败。popup no business attempts 与 map identity unchanged 均通过；该 mount 观察器健康，trace 为空。
4. 原测试继续完成隐藏来源、释放来源和禁用节点三变体，然后观察总门／退出；这属于同一次固定 job 的既有控制流，失败没有被忽略或覆盖。
5. final-integrity.pass=false 保留。保护检查本身全通过，不能抵消业务断言失败。

[popup-failure-analysis](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/popup-failure-analysis.json)关联四条原断言、最后一次常规导航事件、该 mount 完整观察档案与原文件 hash；[源码摘录](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/popup-source-excerpt.txt)来自固定源。

**待定位边界**：三键的 popup 直注路径没有分别写入 nav-key-events，退出时的信息页 visible 值也未独立保存；本轮没有 popup 截图，120 张截图属于前面的矩阵。不能将这些缺失补写成“键已由原生 popup 正确消费”或“信息页已关闭”。**尚不能区分产品传播、原生 popup 行为与合成注入端点问题，不先判产品缺陷，也不修改期望消错。**

下一步由 PM／独立复核核对上述固定源与失败证据；若需诊断／修测试／修产品，应先限定具体范围，再用新源／新 run。当前无返修、无额外运行。

## 5. 保护、保留与协作结果

prepare／解析／matrix 前后及 final 互斥检查均无 Godot／Energy／EF-P5-TEST；守卫使用真实 App argv、独立 verification／scratch／日志；HOME 身份不改，子进程 HOME 读写边界＋自有 canary 验证通过。默认保存根只核元数据、不读内容；默认根与 watched OS 路径前后相同，源／不可写输入 hash 不变、进程结束。

旧 C1／C2a／Stage C／首轮 QC FAIL／QC-r2 PASS 的 **527 个索引成员**执行前后重算相同，原 469／1 与四类故障门原样保留；未改旧报告或证据。本轮只新增本报告及独立 run。

后处理首次把 request-trace 的 mount／record 外壳当记录，产生 KeyError: phase；audit-v1.py 与 audit-01-abort.json 保留。修正只解包 record 做派生计数；新 audit 无引擎启动能力、不修改 raw result／trace／PNG／final，也没有游戏重跑。

协作边界：固定版本／失败／未验项分别记录，执行者不自验收、不推进阶段。只完成本次 matrix 运行及证据交付；**Stage C 保留，Stage D 未启动**。regression／原生／真人／Windows 均未跑；QC 独立复核仍由统筹另行安排。此次为结果通知，无需重复授权本次已完成运行；后续返修范围待统筹明确。
