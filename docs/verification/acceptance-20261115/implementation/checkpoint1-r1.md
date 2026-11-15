# WRAP-01 r1：动态导览修正

状态：review；执行者 `/root/acceptance_fixes`，统筹独审发现固定8px留白对进阶状态不充分，本轮本人修复并交复审。第三批 LAY-MARK/OVERLAY 实施已按要求暂停；截至本报告没有第三批源码变更。stage2-project 仍是冻结的旧候选，已知 WRAP 缺陷不得关闭。

## 接收的阻断

独审 evidence：`../audit/checkpoint1-dynamic-wrap.json`，67种真实目录导览格式×6组合，18条失败。F02/F03/F04启用后下一扩建 E1/E2/E3 的金额/格数，与初始F01不同；原8px固定留白令1280@150出现新的2.24em行尾。首批只验证新档不足，首批312/0不能覆盖这些状态。

## 修正

仅 tutorial_panel.gd，撤销固定8px。使用当前完整导览文本、实际字体/字号与现有容器宽度，按与 Label 相同的 TextServer WORD_SMART 规则计算行尾；选择0到1em范围内能消除≥2em非末行空尾的最小右留白。没有按场地/研究状态/分辨率写特例。文本、字号、C1外框、其他按钮和全局R3/E2不改。

按文本、字体对象、字号和容器宽度缓存；只在这些值变化时重新排版。容器尺寸/可见性/字体与导览内容更新会触发一次延后适配，避免逐帧重复排版。若未来未知文案在允许的留白范围内无解，选择最小空尾，不谎称保证任意未来内容；现有目录状态由下面穷举实际覆盖。

产物：checkpoint1-r1-source.patch（相对冻结stage2的单文件diff）/checkpoint1-r1-source.json；新runtime `.local/energy-factory-collaboration/acceptance-fixes-20261115/wrap-r1-project`。未覆盖其他验证者的stage2、未运行GPU或外发/提交。

## 验证

- `dynamic-width-experiment.json`：67种格式在各宽度逐px测量，1280@150对全部格式共同满足的最小留白14px；这是诊断数据，不是把14硬编码成新方案。
- `wrap-r1-catalogue.json`：67种格式逐条＋把全部67段合并的压力例，共68×6＝408案例，既有四条断行判据全部0失败。判定使用既有独立于新布局算法的 `_b7_break_problems`。
- `wrap-r1-runtime-result.json`：60套真实UI保存fixture（新档、全部启用后下一扩建1/2/3、全部扩建 × 六尺寸缩放 × 明暗），1200 checks / 0 failures，exit0，22,424ms。每个fixture先World.validate，再正常载入；实际Label字体/宽度检查全部可见正文，逐字还原等于tutorial_tour输出，帧间留白稳定，首屏/到底无被切文字行。这是测试保存状态，不冒称实际玩到所有进度。
- 首次运行脚本的 margin 类型推断报错，Godot却exit0，未当成功；错误脚本和日志保留（wrap-r1-runtime-parse-error.gd、wrap-r1-runtime.log）。显式int修正后上述1200条实际结果才算验证。
- 旧18反例、312/2及固定留白首批结果原样保留；真实新PNG和独立核阅仍待完成。

成功headless日志仍含既有macOS CA读取错误，未改变权限/证书。不宣布整体或视觉验收通过，无commit/PR。

既有12槽完整矩阵复跑：wrap-r1-matrix.json，3393 checks / 0 failures，exit0，27057ms；包含设置、教程、帮助、布局、焦点与只读状态对照。
