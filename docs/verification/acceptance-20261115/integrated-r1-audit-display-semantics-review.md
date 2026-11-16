# 显示语义候选独立审查

2026-11-15，Codex `/root/acceptance_audit`。**代码与提供的headless证据通过限定审查，无必须返修项；最终GPU/集成复验仍开。** 未改产品或启动引擎。

完整读取 `implementation/display-semantics/candidate.patch` 与probe/plan；实际相对stage4只有 formal_main.gd、information_shell.gd、layout_dialog.gd 3个UI文件变化，逐hash匹配。原1751条断言全true；核对结果记录见 `r3-semantics-verification.json`。

OPS：顶栏从“有perf时取last_step.t”改为已发布world.t，契合OPS current_config时点；新增tooltip说明“当前经营时间；已结算实绩按各记录标注的时点显示”，OPS行明确“当前经营时间”。原 operating_feedback 仍取step.t，运营明细保留真实[begin,end)及“历史实绩，非当前市场”。Session/经济/观察/存档源树无变化，未把历史电价改成当前价，亦未伪造经济时钟。这可关闭原C2-OPS-CLOCK-SPLIT的代码层缺口。

Probe不是仅比两处UI自洽：每12组合真实10ticks取得world10/step9，直接比权威world/current_config/current phase、三价格和倒计时；暂停命令后推进一tick；对每个phase合法seed后真实Session tick覆盖boundary−1/0/+1并有no-last-step；真实第二Session持锁readonly。每次刷新世界和last_step全量不变。控制时钟与seed属于测试，不冒充自然玩家运行。

LAY：移动设备的preview.self_id!=0复用原新建的完整可规划文案，消除“先选建筑”与真实合法圈并存。仅显示caption变化，没有改legal_fn、placement_reasons、标圈、input或草稿应用。12组合覆盖新建、仅选中空闲、键盘移动、移动中平移、取消、长按移动、取消；full caption及tooltip保留，draft/world不变。它不解决独立的stage4单行头放不下问题，不能用本候选替几何r3验收。

下一步：看最终GPU确认当前经营时间长label不挤裁；最终集成同时核几何两行头与移动caption，且原历史区间仍完整。用户8处文案取舍与本次复用原文/时点纠错分别记录，勿互相当成批准。
