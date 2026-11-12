# M1 意外切换与执行交接

2026-10-15，状态 **review**；本次按用户派工由“开发-Codex（临时）”接替限额用尽的 Claude，Claude 恢复后由统筹安排换回。一任务一执行者；本执行者不做 PM 自验收或独立审查。

模型/session：交接卡与任务登记为 `GPT-6.1-Sol xhigh`、`term_0facade5-de10-4e10-928c-00c1d2e35a05`。运行时 API 未暴露精确模型/推理参数，不能独立核验；已向用户说明。无模型切换 API。本会话实施与后续 PM/独立测试角色分开。

接棒基线 `c1b2298`，分支 `feature/formal-f1-foundation`。接收 8 个已修改文件（export_presets/catalog/formal_main/commands/session/field_view/reasons/selection_panel），以及 assets/formal/、docs/formal-art/ 和 art_v004/confirm_dialog 新 UI 脚本；另有先前自动生成 `.uid` 未跟踪项，未清除、未整批纳入提交。原 demo 未修改。

Claude 在途工作已实现 M1 A+ 的正常/热维修、取消维修、单机暂停恢复、热风险提示、新一轮与失败重试、B01/B02 v004 接入。接棒后补充真实 Session/命令/无窗口 UI 的定点回归，修复 1280×720/125–150% 下长告警挤出操作按钮和 150% 新一轮确认框宽于屏幕的问题；确认框限宽、详情可滚动，操作按钮保留在可见区。

当前结果：M1 754/0；FT03 模型389/0、UI199/0、FT04 Session176/0；FT04 模型首次258/0，最后一轮257语义/其它检查通过、1项密集布局4ms候选超时（4798.6µs，非锁定硬门槛），保留待性能复评。美术198文件/22四向哈希和形状校验无问题；启动守卫21拒3放全通过。首轮测试驱动解析错误、原版未限宽反例与全部后续结果均留证，不伪称第一轮通过。

证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/m1/run-20261015T025253Z/`。验证脚本为 docs/verification/m1_verify.py、m1_package.py，产品测试脚本 tests/formal/m1_runner.gd、m1_package_probe.gd。

已完成：实现提交 `c29ac5de02c8f340b60e65f8be584680a71d1f71`（信息注明“接棒自 Claude 未提交工作”）；固定包 `builds/formal-f1/c29ac5de02c8f340b60e65f8be584680a71d1f71/macos/EnergyFactoryFormalF1-M1.zip`，SHA256 `f575c994971d20022d048929f1fd38ebcc869dc1e222c975d8d80fc46ddbf3e7`；模板普通启动exit0、固定PCK+同版引擎实窗23/0（最终受保护新目录两次23/0），源/ZIP/app哈希无漂移，试跑进程全部结束。报告绝对路径 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/M1.md`。

默认目录原全程比较：P4相同；正式根由不存在变为若干空引擎目录，无经营档/日志，超出FT02只允许空根的判据，**原比较保留失败**。新增Mac子进程deny-write沙箱后，canary真拒写、受保护模板入口及两次实窗树元数据逐次相同。不得删除原目录或改写初次结果。U17副作用及补充启动层交PM/独立审查，不由本执行者关掉。其它工具初轮解析/路径/合成事件时序失败均留证，详见报告。

下一步：未参与实现的PM首验→独立复核→统筹调度agent/用户试玩；复核U17新增写保护和4ms候选未达，按需定点返修。无新PR、无push/合并/发布/新远端。出售设备/拆除及FT05后续救助/自动维护未扩入；卖电闭环保留；B03/B04未动。研究根任务表由统筹更新，本会话只在F1写交接。

原生 GUI 工具探测失败：`orca skills get computer-use --json` 返回 `Unable to determine Orca.app path from symlink: /usr/local/bin/orca`。包探针采用实窗渲染及合成引擎输入，不冒称真实鼠标、原生 Cmd+Q 或系统关窗验收；Windows/PM/独立/agent/用户试玩待后续。

## 独立复核后两项P2定点补齐（2026-10-15）

按统筹返修只处理M1-IR-01/02：同一已发布Tick的经营时段、场地实绩、四网段实际输入/有效总容量/配电分配/缺段和瓶颈；≥60秒已提交离线结果卡及维修/热坏等全部报告字段，完整恢复多job汇总保留，短恢复不自动弹但手动可查。确认只关闭，不再发钱/保存。附带M1-IR-03：Mac验证入口默认deny-write保护，不再opt-in。经济/存档模型、内容、资产与导出配置未动。

产品提交 **`6a6f80cae25718f98b62129d63d291f6197421d8`**；新固定包 `builds/formal-f1/6a6f80cae25718f98b62129d63d291f6197421d8/macos/EnergyFactoryFormalF1-M1.zip`（69,798,910B），SHA256 **`8e5eb8768e7edb046035f8d35a71069be91aa36563d739b8d66da605eb7cb459`**。旧c29包、原证据及原失败记录未改。最终新包定点71/0，受影响Session176/0；三个真实PID正常退出，115.656秒间隔的长恢复显示115秒/+132C/维修1，15.790秒间隔的短恢复17秒/+20.4C不自动弹且可查。新包普通启动exit0；12次保护前后元数据相同，最终无游戏实例、源/ZIP/App完整性通过。

报告绝对路径 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/M1-IR-fixes.md`；证据根 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/m1/run-20261015T093548Z/`。model/session与独立性说明沿上文，详见新报告。首次导出命令SHA录入错误在引擎启动前被拒，已纠正并记录，未生成错包。

状态 **review**：交统筹安排未参与实现者对两个P2及默认保护入口定点复验，再由统筹推进agent试玩链。4ms候选与U17初次false继续保留，本执行者不关闭。未重跑整轮754或自然600秒路线；原生输入/Windows等原保留项未代验。只在F1工作树写入，无PR/push/合并/发布。
