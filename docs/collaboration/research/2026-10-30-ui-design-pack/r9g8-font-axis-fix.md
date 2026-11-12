# R9g8 单层显式轴隔离返修 — review

本人 gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3；唯一主要执行者，不自验收。接受09:49:07，实际运行起点见run-inputs/full-run-inputs；排队不计运行。产品9965ab3f、HEAD f1e1ae23，产品src/tests/content和候选包均无本轮修改，无新增产品commit/PR。

## 测量结果与限制

已验证：未改字节的Noto FontFile直接作为最终FontVariation基底；显式wght400/600、embolden0，保留原spacing=-round(fs*.2)。先18/24 gate再full；editor和真正隔离PCK均运行exit0。400→600→400返回相同400实例/RID，刷新仍400；每组100/400/600墨迹不同。首版checker将RID省略的默认100坐标误要求显式100，exit1原样保留；supported_axes实记(100,900,100)，新checker分别核默认负对照/显式400/600及像素，不改旧raw/产品断言。

full每个运行37图、597个控件+18预算记录；两运行不叠加统计。597墨迹掩码、有效轴均一致；原7组/三权重/六控件和按钮/金额逐ID映射见old-to-new-id-map.json。原93失轴和96plain高失败在对应负对照仍重现，其中100高32、400/600高64；93对应的新单层全部真轴成立。扩充矩阵统计：plain196控件/0轴失败/163高失败；旧tight196/136轴失败/0高失败；新单层205/0轴失败/0高失败。不同集合分账，不能将136当原93回归增长。

新单层保留三处墨迹越框：两张LAY压力金额(26与真实24框)右侧墨迹6px，advance总327>320（minimum宽169>162）；通用24px/28高/600 Button底部墨迹1px、minimum未超高。后者是扩充六控件通用样本，真实22/24页标题是Label，实测未越框；不能冒称已有产品24/28按钮缺陷。未缩金额文案、未增卡高、未额外负spacing。

普通金额总269、schema边界fixture总317；压力123,456,789,012.34保持327，未声称自然业务可达。真实采购18/24、400标签+600金额、LAY路径20/26与18/26、主路径20/28、页标题22/28和24/28、三个36高上下padding2按钮均补测。actual-text页另用固定源码字符串/对齐；这是按固定消费者参数的隔离重建，不是产品整页集成覆盖，不证明所有合法金额/多语言域。最终三处tight调用消费者仍须另案接入验证：共享r3_style.gd:164，layout_dialog.gd:797，supply_path.gd:203。原fallback未换。

ROI覆盖requested/actual并向四边各扩12px，标题移远、相邻行白/橙分色；四向越界和相邻行墨迹见analysis.json。baseline_layout_prediction仍为推导，不声称引擎baseline实测。实际看图gate与full的LAY24、24/28、actual-text页，无标题混入；原PNG不裁改。plain/旧tight负例全部保留。

## 交付与审查边界

证据目录font-isolation-r9g8：gate/full每job argv/process/exit/stdout，result.json/RID/层级/spacing/minimum/rect，80张新原始PNG，完整字体/OFL、隔离PCK、Windows exe/pck。Windows仅本地交叉导出exit0，未运行、不代表Windows或字体视觉批准。system_fallback=false，系统字体未用于实验，覆盖语料missing为空。旧R9g7 manifest119文件hash全未变；最终隔离源码hash与full启动前一致。source_unchanged和0产品契约diff见delivery.json。

实验交review，产品接入/字体视觉/发布门槛仍开，原金额和按钮失败不关闭。交同一非实施release_gate_audit第一审、统筹终复核；执行者未做验收。GUI字体子运行全部正常退出，释放回执gui-released.json；同一执行者接续独立R9g10诊断窗口。无push/PR/merge/发布。
