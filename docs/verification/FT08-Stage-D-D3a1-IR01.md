# FT-08 D3a1／IR-D3a1-01 独立失效补证（交 review，未验收）

开发-Codex（临时执行者）；登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。起点 `253e34b375c55ed20f81e47e12fea88850521b09`，产品固定基线 `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`。

依据研究根 `research/2026-10-19-FT08-stage-d-d3a1-review.md`（12,263B；SHA256 `581ff0bcadcb5aabe3b2e81957538a0b0ea69cc627a763fa24105a8a5db6aa29`）唯一 P2，新增 `tests/formal/ft08_d3a1_ir01_runner.gd` 的独立 `ir01` job。两个全新 mount 各经合法 WorldStore 保存／boot、真实 Session.frame 发布 valid 样本，只执行一次真实 upgrade 或 research，同步读取完整 DTO，再发布下一真实经营步。无先行 move 或其他结构命令；记录完整命令返回／前后世界、DTO、当前额定值、原 step、trace 与观察器健康，最终硬门沿用所有 mount 的绑定／缺 exit／溢出／健康检查。

upgrade 例选 G1 #1：L0→L1，当前 config 1→2／rates 保持1；旧样本 t0／来源版本／原值保留且 stale；下一步 t1 实绩 24,000→31,200mE 恢复 valid。research 例重新 boot，选 C1 #2，只买 T2-02：当前 config 保持1／rates 1→2，当前额定散热 3,000→3,300mH；旧 t0 能力值仍3,000且 stale；下一真实步 t1 能力3,300且 valid。此段为预先锁定判据，尚未代表实际运行结果。

首提交仅固定新增测试／本报告；尚未编译或运行。新 run 另存 prepare／parse／ir01／final，保护继续采用实际 App、原启动守卫、隔离 HOME 读写边界／默认目录元数据核对／EF-P5-TEST 互斥。旧 D3a1 runner、ID119/0、报告及所有原失败不改写；产品零 diff。仅本 P2 补证，不启动 D3a2／D3b／D4，不宣布 Stage D／FT-08／M2通过，不出包。完成后交统筹安排独立回核；无PR／push／合并。

## 首轮失败与测试端点修正（原件保留）

首源 `116b255df7de49e3655de990fd6b2594650ca241`；`run-20261019T161036Z-d3a1-ir01` prepare／parse PASS，ir01 **167/8 FAIL**，final FAIL。没有脚本异常／保护变化，两个 mount 硬门健康；不把原失败改写为通过。

- research 在命令前已 `selected_actual.source=recovery`、`window60.n=0`，root=waiting；命令后 selected_actual 和 latest_step 的 completeness 已 stale，root仍 waiting。`Observations.view` 以在线窗 n=0决定 waiting，只有核心 status=valid 时才将根状态合成 stale；不能把这份恢复样本当作已要求的 online valid 基线。故不改 waiting→stale 测试期望，而补真 frame 的零时间前置：冻结双钟，在T0经真实 frame 消耗可能残留的窗口 focus-in resume_hint，再推进一个在线秒；并把 online＋valid 作为硬前置，失败即不执行目标命令。保存 boot／零时间 frame 前后 clocks 与完整 DTO，禁写私有状态。
- 两例错误要求命令提交后内部 `Session.last_step` 等于原报告；`Session._published` 对没有经营步的命令提交清空该瞬态字段。合同要求核 public DTO 的旧 sample／source／version／values，原逐键保留与 stale 断言不变；原内部报告前后仍照实记录。
- 两例 `args_summary.args` 误按原数组比较；原透明观察器为有界 `{type:Array,size,head}`。按实际既定摘要结构核完整命令及参数，不改观察器或真实命令。

以上分类来自首轮原 DTO／源码分支，未发现需要产品修正的证据；新源新run将实际验证修正夹具，不覆盖首轮。旧 ID119/0及旧报告身份继续锁定。

## 最终固定源与实际补证

测试修正源 **`8fc8645beaf04bfb309448a1e020cd53269b043e`**（首源 `116b255d`）；无overlay。新 run：[`run-20261019T161400Z-d3a1-ir01-r2`](evidence/ft08/run-20261019T161400Z-d3a1-ir01-r2/README.md)。prepare PASS，parse PASS（compile-only，非业务计数），**ir01 173/0 PASS，final PASS**。仅此一个补证job，两个独立 mount；原六job和旧ID119/0未重跑。

| 实际取点 | upgrade：G1 #1 | research：C1 #2／T2-02 |
| --- | --- | --- |
| 独立合法 boot＋首个真实在线步 | worldT1，sample_t0，source online，root／selected valid，当前config/rates 1/1 | worldT1，sample_t0，source online，root／selected valid，当前config/rates 1/1 |
| 唯一真实命令返回 | `submit("upgrade",[1,0])` → `{ok:true,reasons:[]}` | `submit("research",["T2-02"])` → `{ok:true,reasons:[]}` |
| 同步命令后、下一经营步前 | worldT仍1，当前L1／config/rates 2/1，额定31,200mE；旧sample_t0／source online／pub1／来源版本1/1／原24,000mE及全部values不变 | worldT仍1，当前config/rates 1/2，额定3,300mH；旧sample_t0／source online／pub1／来源版本1/1／原3,000mH及全部values不变 |
| 旧实绩失效 | selected、字段latest_step、root及device/page projection均stale；core仍valid | selected、字段latest_step、root及device/page projection均stale；core仍valid |
| 下一次真实 Session.frame | worldT2；sample_t1／source online／pub3／版本2/1；实绩31,200mE，selected／字段／root valid | worldT2；sample_t1／source online／pub3／版本1/2；实际本C能力3,300mH，selected／字段／root valid |

每例目标命令前 trace=0，仅一对 `submit` entry/exit，之后 frame 没有第二业务命令；无move／重排／建造／启用夹杂。research 后全部设备／场地结构逐字不变；upgrade 后所选设备除level外不变、研究集合不变、占地不变。两次命令各自发布pub2，保留pub1旧样本，下一经营步再发布pub3，不混淆根publication与旧sample来源publication。

实现取点：新runner `ir01_case` 从第36行开始；第45行保存boot／双钟，真实零时间frame位于49行，online valid硬前置62行；唯一命令68行及同步DTO70行；旧样本逐键与stale在79行起；下一真实步117行及新sample/version/valid核对123行起。源脚本字节/hash见 `source-bindings.json`。独立整数期望为24×1000、24×1.30×1000及3×1.10×1000，不调用观测代码产生期望。

`ir01-01/cases.json` 完整保留两例的 `boot`／`settled_boot`／`before`／`return`／`before_next_step`／`after_next_step`：原世界、公开DTO、当前额定、瞬态原step、现金事件、trace、observer health。r2 两例boot的resume_hint实际均false，零时间frame没有生成样本；首轮恢复来源已由原DTO证明，但“当轮由focus-in触发”的具体触发链**仅为源码支持的推断**，未补造该事件或把r2称为复现该触发。产品 `formal_main.gd:194` 的focus/resume→hint、`Session._online:869` 的恢复入口与 `Observations.view:345` 的n=0→waiting解释该风险；投影 `information_projection.gd:102` 按来源config/rates标stale。r2直接证明本次要求的两个 online valid→单命令 stale→真实下一步 valid 子例，无需改变产品completeness分支，也未改成期望waiting。

## 保护、归档与待审边界

两轮每次引擎前后EF-P5-TEST/Godot/Energy互斥均清；默认档仅元数据核对，default／watched OS前后一致、HOME canary拒绝读写；固定源与只读输入未变、无未预期stderr／watchdog／未退出进程。实际引擎路径、SHA、guard、sandbox、argv、进程与文件绑定见各run原件。无原生／真人输入，无新增UI截图主张；本轮以真实Session命令、原DTO／step和trace日志补证。

观察器复用原 `ft07_recording_session.gd`，未作修改：每例1对entry/exit，共4行JSONL，与两个mount trace一一一致。required=2／registered=2／archived=2，最终硬门PASS（绑定、真实Session基类、健康、缺exit、溢出等原门完整保留）。本轮不新增故障注入，不声称覆盖十方法全动态路径。

执行者只读归档自检 `drivers/audit_ir01.py`／`artifact-audit.json`：重核173/0、两条命令／2mount／4trace行、完整状态与版本链；核首轮167/8和final FAIL保留、旧ID119/0／旧runner／旧报告身份不变。30个旧FT08 run的3071个索引成员及索引SHA前后完全一致；这包括旧D3a1首轮／r2证据。原报告仍10,230B／`7afb76f04f6f9171733ad293f68e7e36b325a6d2fa06ae6ee3a268d1df2ab0ab`；原runner仍22,361B／`302e12d9abf85b6a231d17cb8ed9e48949ebaafa0281a529d9c2b5ad8c8e7ff1`。本次两轮另各新增SHA256索引，不覆盖任何旧索引或失败。

本报告为**IR-D3a1-01补证交review**，不自行关闭P2；请统筹交Codex定点回核。产品相对5d028f5f零diff，五JSON／schema／价格／经营规则未改。**D3a2／D3b／D4未启动，Stage D／FT-08／M2未宣布通过**；无M2包／PR／push／合并。最终证据提交另在回执给出；报告本身不嵌自身hash以免身份递归变化。
