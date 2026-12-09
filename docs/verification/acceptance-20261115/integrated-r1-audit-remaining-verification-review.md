# 剩余验证脚本与实际结果独立审查

2026-11-15，Codex `/root/acceptance_audit`，只读，不执行引擎、不改产品。已完整读六脚本、runner、fault adapter及原始结果；源/脚本hash、实际断言计数和执行摘要见 `remaining-verification-review.json`。

## 结论

**补强后已有真实有效的限定覆盖；不能以这些绿项关闭所有字体/原生/重开非默认状态。** 首读发现的虚假或不足覆盖已立即反馈执行者并补入：A11隐藏income消费者改为可见round/end/next；确认正文增加实际RichText内容底部到达；门禁增加有焦点控件转故障后Enter与Tab排除；文件hash改递归；OPS显式visible/nonempty。早失败留在attempt/baseline目录。

原始结果现为OPS732/0（隔离重排候选），TYPOGRAPHY1271/0，state-core46/0，state-gates162/0（隔离即时门禁候选），archive35/0，bankruptcy176/0。raw结果数及false计数独立重算吻合，所有对应execution真实exit0，当前六engine.log无SCRIPT ERROR。不是本审查重新运行。

## OPS：先红后绿确为可见消费者

原表36场景（LIST/DETAIL/ALERT×12）732/20，首屏居民需求倍率落在实际clip外；新 `ops-firstscreen/candidate.patch` 只有把经营时段卡移到同列实时流向之前的2行，列宽/字体/文案不变。已独立核单文件hash。

`observed`现要求is_visible_in_tree、非空、viewport与clip祖先交集；key/value均检查首屏，p0/p1/p2/资金四消费者同时验证MoneyLabel原文金币隐藏、实际富文本图标替换及ensure_control_visible后的rich矩形。它没有把不存在的“全部电价首屏”条件加进规范，其他价格首屏位置有记录。测量仍不覆盖兄弟遮挡/实际glyph染色，须用GPU确认；改变卡片顺序应在具体候选图中明确披露，不能冒称与旧顺序像素相同。

## TYPOGRAPHY：测量与设计通过分开

82条实际记录=18设置+40确认（含追加FLOW-END）+24宽屏。FLOW-ACTIVATE已纠正为information.confirmation，旧fm.confirm假消费者24红保留。A11已查实际可见round/end/next，而非隐藏income卡。

确认中LAY02@1280/150双主题真实scrollrange135px，正文底端按rich.position.y+get_content_height与可见clip比，固定按钮位置/原文不变；不是无滚动也算可达。首行条件当前只查rich顶部≥clip.top及可见，不查第一行完整高度，故只能称首段起点可达；glyph半行与首行完整性继续交GPU/既有whole-line测试。字体实际SET标题100/125/150=16/18/21 Regular，不是凭scale整数推20/24；这些是测量，不自动说明SET局部设计层级已通过。各face/rect/行框保留记录供定点比图。

## ST01：门禁与seq正确解释

原66/4中的三项disabled不是fixture伪造：`show_page→invalidate`原本仅dirty，0.2s后才_refresh_operations；页面打开可见首帧按钮仍默认可用。业务Session.submit始终拒绝非ready，鼠键/直接command没有写世界或文件。这是显示/可交互样式间隙，非保存权限绕过。

隔离 `state-gates/candidate.patch` 把既有operation/auto_maint/round门禁提到 `_sync_operation_gates`，invalidate立即同步，重计算只读判断不改业务；昂贵信息刷新仍0.2s。_built之前返回，正常open已有有效host/session，未见新增生命周期空引用路径。候选162/0比强化baseline162/3，三红正对应首帧。脚本真使用持锁Session、原owner字节残留锁、store故障；从已enabled且持焦点priority按钮进入halted再Enter、30次Tab不进入disabled、递归文件树与world/seq/pending不变均有效。它仍是合成viewport事件，不替代原生OS鼠键。

重试seq旧1→3正确：world_store.gd:388–409在写故障前已预留seq2并留下pending；Session.retry提交同候选但用下一seq，不能要求last_saved+1。新断言使用fault后seq_hw+1，且第二次重试完整快照不变；没有以改存储契约抹除失败。原错误期望保留。

## ST02：真实文件回滚，注入范围准确

独立把adapter三个调用还原并删测试函数后，逐字等于原SaveRoot。archive-fail/newdir-fail/rollback-fail/success四支用真实隔离目录，成功路径是真rename/mkdir，只有指定失败调用返回注入错误；不是只拼notice字符串。

我另读实际目录并重算old-world.json、nested/blueprint.bin：四支均与记录hash相同。失败前原位、回滚成功原位、回滚失败backup、成功backup+空新root均符实际结果，rename_calls1/2/2/1。UI notice指向实际位置，不暴露绝对路径，不伪称新局成功。**此证据只证明原归档函数及消息formatter在注入I/O错误下的行为**，不是自然OS权限故障或完整点击“新开一局”全过程；产品持锁禁止归档仍需沿既有门禁/集成测试核。

## ST03：自然推进有效，默认值合同有剩余

合法近耗尽seed明确coins0/life1000，随后没有改权威状态：t2真实aid/开修；维修恢复后完整寿命推进；t605真实购买压余额至5.8；t608真实破产余额8.44，first_aid=1，显示“本轮已停止 · 最后记录：寿命耗尽”；并未伪造余额0/第二次援助。重开t608保留、设备清空、资金2000、aid重置，实际保存代数55→56。另unassisted.bankrupt=1是公开标注的合法展示fixture，不声称自然达成。

两处重开入口visible+enabled，真实信号打开同确认、取消不改world/seq，再确认保存；真实非空blueprint文件hash保持。已有非默认A01/A04、TUT01、phase_mask30、blueprint_fields1及layout_flow.saved给出有意义保留/重置证据。

**仍需补非默认合同fixture（已反馈执行者）：** 本次破产前RP=0、研究只有T1-00、expansions=[]、F02..06未启用、priority全sale、paused/auto=false、txn_log=[]；相应相等/清空断言是弱覆盖，不能据此证明非零RP/额外科技/已扩建场地/非sale策略/非空txn的重开合同。另做合法非默认进度fixture并明确synthetic contract，不必重复600tick自然链或改业务。这个缺口不否定已实测自然援助→破产。

## Runner与最终衔接

run.py记录before源hash、argv、engine/stdout、实际exit和SCRIPT ERROR检查，240s超时，不以工具接受当完成。当前没有自动记录probe自身hash或after源hash；本独审已存当前脚本hash，但后续最终运行应一并保存当次script及after源hash，避免测试文件继续修改后把新版本当旧运行证据。该要求是证据固定，不需增加产品代码。

OPS重排与即时门禁分别基于display-semantics，二者都改information_shell，不可简单覆盖复制；仍需与几何r3/copy候选一起在最终冻结源回归。当前产品stage4，不因本报告变成已集成或已终验。
