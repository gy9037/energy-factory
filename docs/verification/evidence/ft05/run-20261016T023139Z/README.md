# FT-05 WIP 3dc7983：真实路径重跑结果

2026-10-16，开发-Codex（临时）；登记模型/session：`GPT-6.1-Sol xhigh` / `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时未提供独立核验字段。按统筹许可验证WIP；**本轮无commit/最终包，设计v2复核及最终实现交付仍待定**。交接备忘见 `docs/handoff/FT05-return-to-Claude.md`。

固定源码 **`3dc798364fef9456c7c55b8fafbb5ecc19fed844`**；上下文HEAD **`13ae7e2811860a0b717da2defdadd8f9aa583703`** 仅多设计v2文档。`source/`由git archive选取454项产品/FT05 runner输入，hash见`fixed-input.json`，逐次输入完整性均通过。未为测量调整产品/runner/规则表。机器Apple M1 Max，详细环境见`machine-and-scope.json`。

## 实际结果

| 类别 | 执行与结论 |
| --- | --- |
| 解析/类型检查 | `realpath-parse`真实App路径exit0、stderr空，通过 |
| 功能 | 固定runner headless `realpath-run` **490/0**；实窗 `realpath-window` **490/0**。同一矩阵两种运行，不当980个独立用例 |
| 截图 | `realpath-window/screens/` 9张：升级确认/结果、普通/BUILD/MOVE标志、150%界面、救助离线、破产/新轮；SubViewport真实渲染＋脚本信号，未做原生鼠标/键盘 |
| 小负载冷/热 | N=7、F=1、候选1、实际q=1；两次冷查105836/104732µs，各candidate=6、forecast=361、hit=0；热入口1427µs，candidate=6、forecast=0、hit=1；规范世界不变 |
| 六场密集冷/热 | N=1801、F=6、候选6、实际q=1；冷查7949367/8251324µs，各candidate=6、forecast=361、hit=0；热91329µs，candidate=6、forecast=0、hit=1；规范世界不变 |
| 六场多候选/满窗目标 | N=783、F=6、候选522；validate通过并先写fixture。**首个冷assess在40秒进程限时内未返回，watchdog停止本轮PID；样本0个**。实际q/forecast未知，不能声称已跑满1440，不能填0ms/完整通过 |
| 保护/收尾 | HOME canary读写均拒、hash/mtime不变；每次真实默认根仅查元数据，前后一致；454输入未变；各次启动/结束互斥检查均空。限时停止后未再启动引擎 |

冷热定义为**新OperatingStep/空预测缓存**与**同一精确入口肯定命中**；Econ已编译，第二冷样本fresh-cold是同进程新实例，不是新进程。样本仅测原assess，不含外层真实tick、Session复制/校验/保存/UI。原runner不同小太阳夹具首查另为86522µs（headless）/91757µs（实窗），不混进本表分布。

**已验证**：热命中仍先执行6次候选tick；六场冷查7.95–8.25秒、热91.3ms。**推断**：当前同步调用存在界面长阻塞风险，实际Session.frame/main._process未测。4ms/33ms仍是候选，不自行定硬门槛，不以热态/均值称预算达标。这支持交结构优化评估，不能证明最坏预算或预测等价已通过。

## 负载与未全测范围

外部`drivers/ft05_cost.gd`只构造显式合法世界，锁定科技/六场mask/购地/原footprint，未改规则。dense先每场N1–N4/U1/坏G1/健康G2，用单格U1填满1885个已购可建格，各场占格=已购可建格，无重叠。是该策略的密集样本，**不是22类混合/冷却接触最密/绝对最大设备证明**，不是自然进度。

densefull每场N1–N4/U1、8台L2 R1、密集坏G1；F01另有坏G6及健康G2，U1填缝。目标是多台低费不合格后找到高费合格者和未来满窗无售电；未返回，**目标实际到达、实际q、1440计数均未验证**。只保留合法fixture/hash及启动停止日志；不机械追加超长样本，按统筹许可标未全测。

完整V09的20冷/100热/3新进程、逐因果失效、多候选冷/热组合、22类/冷却密度、无缓存无剪枝参考等价、Session.frame/main._process最长阻塞、分层hash/候选/未来耗时未全执行。V02–V08新增覆盖、归档M1真实验证代兼容、最终包/原生输入也未补齐。490/0不替代这些新增项，FT-05尚未交完整实现review。

## 隔离与启动历史

HOME账户/变量身份不变；sandbox拒子进程读写真实HOME，例外仅本轮目录及只读实际App；固定source仅.godot可写，两个真实默认档根另deny-write。是**HOME访问隔离**，不能称替换HOME环境。canary在范围外自建相邻目录，读写拒绝且hash/mtime不变；默认档只查递归元数据，没有读档内容。

首次parse-*在sandbox-exec的execvp阶段拒绝、Godot未执行：argv用.tools别名，读例外用实际App路径。两工具hash相同，属**验证基建路径问题，非产品解析失败**。用户明确批准只改真实路径、保护不变继续，随后解析/功能/截图成功。原README/摘要/索引分别保留`README-first-stop.md`、`execution-summary-first-stop.json`、`SHA256SUMS-first-stop`。

实际引擎只读共用`product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot`，未改该工作树。198项SVG texture cache按固定源SHA/源MD5绑定，仅置snapshot .godot/imported，见`import-cache-binding.json`；没有复制script cache或改固定输入。

原PID10719非用户所有，统筹已关闭并隔离默认写入物；不再以它当阻塞。每次仍实际查所有游戏/EF-P5-TEST，结束清零，不裸开模板。所有新文件只在F1。

## 复核入口

- `execution-summary.json`最新摘要；每个realpath-*-result.json及realpath-*/result.json为完整断言/成本/部分fixture。
- 各标签argv/process/exit、stdout/stderr、default-before/after/comparison、input-integrity、after-*-process-gate保存启动/停止/保护链。
- `drivers/wip_validate_realpath.py`当前编排；parse-v1/function-v2驱动及版本JSON保留已执行版本；launch_guard.py固定取自3dc7983。
- `home-canary.json`、`isolation.json`、`home-and-default-protection.sb`绑定边界；`fixed-input.json`及`import-cache-binding.json`绑定输入。
- `git-state-before-handoff.json`/`git-state-final.json`逐项列提交/未提交；历史uid/残留未清理或整批暂存。`SHA256SUMS`排除可重建source及.godot，但包含原始结果/截图/隔离记录。

下一步交统筹核对WIP结果/成本及预备交接；等PM v2通过后落实缓存/生命周期约束、评估同步阻塞方案并补验证。**无commit、无最终合入/导出、无独立验收/关闭声明**。
