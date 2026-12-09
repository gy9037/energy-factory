# FT-08 Stage D／D2：交付待 review（未验收）

执行者：开发-Codex（Claude不可用期间临时接棒）；登记模型GPT-6.1-Sol xhigh，session term_0facade5-de10-4e10-928c-00c1d2e35a05（运行时档位无独立核实字段）。基线5d028f5fbbbced786bfcbde5f0026e20ebd4cc79；准备稿归档971a3d5a，20,649B／SHA256 1f9c5c5bb046e8c94c087f9aa9fe88671dcb38faa31f36e395801efdb48ec317。

D1定点独立复核通过（仅G1/D-C01）：研究根research/2026-10-19-FT08-stage-d-d1-review.md，12,667B／SHA256 47d512283d3ee3e22ca68a2361c4663feb5d46455eed8b1c4c74b924ab60096c。本轮已读取并硬校验该身份，通过后才开始新增测试；不改变D1源或旧证据。

范围和夹具／预期／比较边界见[只读计划](FT08-Stage-D-D2-plan.md)。本批预期产品零改动；如果实际需要改产品，先携失败证据报统筹。**Stage D、FT-08、M2未通过，不启动D3全量、不导出M2包。**

实施切分：第一提交新增D2专用runner，先编译并运行ZP/SR/SU/SX/L/R/ST/CTRL的16个协议／代表案例；沿真实保存/boot/Session命令/经营步与原RecordingSession硬门。第二提交再接QS/QC真实多帧QUEUED成功、关闭查看、自然出队、默认Session及重放。原Q0合法拒绝不改。最后归档运行封套／结果／原失败／截图／索引及最终报告，交review，不自行验收。

首个测试提交96371473时尚未编译或运行；该历史停点不当作交付完成。

## 协议批次实绩与后续QS/QC

首轮run-20261019T144932Z-d2-protocol固定96371473：prepare/parse通过，protocol-01在维修完成变体中脚本中止，无完整内部result计数，final=false保留。初始验证档#1为完整G1；end_t=5的维修必须处理tick-start k=5后才完成并发布T6。runner停在T5仍维修，旧qk有效，原出售成功后误选已删除#1，在formal_main.gd:764读空设备报kind。原world-2.json在T5有sold=[1]/net_C=0收据，可解释此链，不判产品缺陷。另一相关结构夹具(1,3)不在F01初地，改为已购(3,2)→(3,6)。

仅测试修正91577b0f：按真实维修步边界推进；选择前检查目标存在；预期拒绝未成立就结束本案；留进度快照。新run-20261019T145515Z-d2-protocol-r2固定91577b0f：prepare/parse PASS、protocol-01 **849/0 PASS**（16例）、final PASS。产品相对5d028f5f零diff。首轮FAIL不回写；修正后有真实S2/S3各一座出售、结构/等级/六维修/库存/排除项对照。完整证据及独立验收待本批收尾。

## 最终运行结果（按统筹指令立即收口）

**protocol 849/0 PASS；queue 93/0 PASS；成功 run 的 final PASS。产品相对 5d028f5f 零 diff。D-C03／D4 未跑，Stage D、FT-08、M2 未通过。** 本报告提交 review，不自行验收；不再跑引擎或扩展分析。

| 固定 run／源 | 实际结果／边界 |
| --- | --- |
| `run-20261019T144932Z-d2-protocol`／96371473 | prepare／parse PASS；protocol-01 脚本崩溃，无完整内部 result；原 final **FAIL** 保留，不回写 |
| `run-20261019T145515Z-d2-protocol-r2`／91577b0f | prepare／parse PASS；protocol **849/0 PASS**、16 例完成、16 mounts 最终观察硬门 PASS；final PASS |
| `run-20261019T150132Z-d2-integrated`／`a35b8845c6d21ce1eda50d7c54d2949047348ae6` | 无 overlay；原 prepare PASS 后恢复，parse PASS（编译）；queue **93/0 PASS**、1 mount 最终观察硬门 PASS；final PASS，仅汇总本目录 parse＋queue |

协议与队列按各自固定源分列，不能写成同源全量通过。恢复后遵统筹指令未重做 protocol；`protocol-carry-forward.json` 固定 r2 原结果 hash。integrated 原 `drivers/d2_run.py` 保留 prepare 身份，派生 `drivers/d2_queue_run.py` 仅用于本次 parse／queue／final；未改产品或测试判据。原首轮崩溃、91577b0f fixture fix、所有已有 final FAIL 及旧证据均保留，不用后续 PASS 覆盖。

协议覆盖：D2-ZP 真实经营使 S1 库存 0→12,000 mE，旧确认 NEEDS_RECONFIRM，显式新确认后成交；SR 相关结构、SU 同场远处结构均重确认，SX 异场结构 qk 稳定；逐座 0→1／1→2；normal／thermal 各 start／cancel／complete 六维修分支；S2／S3 各一座真实单售（123,456／234,567 mE，退款 240／320C）；CTRL 非零→另一非零、正常磨损及余额变化不强制重确认。每次成交检查仅删除目标、其他完整设备列／异场／科技／RP／next id 保持、单笔原格式 receipt、执行时退款、单笔 single_sale_refund（含零退款）、无 layout_refund 双计。显式合法科技／资金 seed 不冒充自然成长路线。

QS／QC：F01 暂停场的零库存 S1 #9 配合 F02 合法完整链路，真实 online probe 多帧。实测已发布 T0／候选 T1、phase=probe；实际 SubViewport Tab／Enter 打开设备及独立出售确认，接纳 `queued=1`（返回 ok=false／QUEUED）。原接纳根 root_id=3；自然 drain 为独立 root_id=5、origin=queue、queue_id=1、accepted_root_id=3，原 nonce／qk／目标不变。15 次自然帧后成交：T1、sold=[9]、moved=[]、bought=[]、net_C=-30；单笔退款 amount=30000000、unit=uC。未伪造 job／queue，未手动调用 online_done／run_queued。

确认自动清空后实际 Esc 关页，关闭及成交后重开／再关闭均无新 UI 业务根或 queue；真实可达为零根路径，不凑一根 drop。显式 API 重放返回同一收据，world／events／本验证目录存盘 hash／观测 publication 不变，无重复退款。独立隔离目录的真实默认 Session 同 seed／双钟／nonce／预算，经 14 次 frame 自然完成；完整最终世界、真实执行前世界、业务返回及现金 source／kind／scope／amount／unit 对照一致，随机 epoch／cursor 不要求相等。原 QC-Q0 合法 NEEDS_RECONFIRM 与 H0 冻结证据不改。合成输入不称原生／真人。

证据根（相对本报告目录）：`evidence/ft08/` 下上述三目录。各目录保留 fixed-input／scope-preflight／isolation／argv／stdout／stderr／process-gate／default-comparison／input-integrity／final-integrity 及实际结果；r2 和 integrated 另有 d2-case-records、进度快照、request-trace、observer-runs 和截图。共八张原图：首轮两张、r2 四张、queue 两张；不重做 D-C01 矩阵。源码／纹理缓存／生成 inputs 可依固定源重建；验证 scratch／save 不整体入库，首轮两份自建隔离诊断档按原字节副本归档，不含用户默认档。

保护结果：真实 App、隔离 HOME／验证目录、默认档仅元数据检查不读内容、HOME canary 拒绝读写；引擎前后 EF-P5-TEST／Godot／Energy 互斥检查通过，默认根及 OS 状态元数据一致，固定源与只读输入未变。固定启动守卫 SHA256 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。首轮异常由封套停止。各 final 原件为保护和结论依据。

`integrated/drivers/audit_d2.py` 随交付归档，**本次未执行**；不将其存在写成新增 audit PASS。统筹要求立即收口，停止扩展分析；只归档已有原件、生成文件 SHA 索引并提交。没有新增产品改动／回归／性能结论。

未验及下一步：**D-C03 全量／D4 整合收尾未跑，Stage D 未通过**；原生／真人／Windows、本批之外的回归及性能内存整轮仍待后续安排。不同源 849 与 93 不相加冒充单次全量；全部历史 FAIL 持续保留。交 PM／独立复核／统筹验收；本次不导出 M2 包，无 PR／合并／发布。
