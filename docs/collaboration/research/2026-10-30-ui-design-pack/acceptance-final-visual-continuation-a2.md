# R8 中文候选独立视觉续审 A2（部分交付，补图受阻）

日期：2026-11-02。状态：review / needs-fix；代表页目视已完成，后续补图因模型上下文容量阻塞停止。不是整体通过或发布批准。

## 身份、版本与方法

- 独立验收者：Codex / GPT-6（当前开发者上下文身份）；用户提供的上下文标识为 GPT-6-Astra，精确 serving model ID 未暴露，不能独立认证 Astra 后缀。分派角色标识为 term_1e2c566c，非工具确认的 session ID。
- 固定候选：7c7a9d3f968be4f7c4a30fde3efbeea03e65ee5d；release/2026-11-02_ui_r3_final_cn。所有被看截图先核 release CSV SHA，再目视。图片虽存于 product 的历史证据目录，哈希与固定 release 清单一致；未将 R9 当前代码或改图当作 R8。
- 本轮是已有截图的独立目视，本会话产品实际运行 0 次；未重跑或冒领其他会话已完成的包启动、存档、自动化测试。功能、点击、滚动、保存与动画行为全部未测。
- 已读任务分派、A1 报告、CSV、HANDOFF 页面清单并恢复协作规则。未重审原十页或 A1 P0 页。ZH-G1BADGE-R1/R2/R3 因用户 A2 清单明确列入而重看相同证据，保留 A1 原结论。
- 76 个 CSV 页面/阶段 ID（含 F01/F02 的 8 个购买阶段）均已看代表图；另看 24 张补图，共 100 次图片阅读，其中 3 路径与 A1 重复。每批最多 4 图。737 个匹配范围 CSV 条目完成 SHA 核验不等于 737 图目视；实际目视及交付重核为 100/100 SHA 一致。
- 代表图默认 1280×720 / UI100% / day；TERRAIN-REG-LIST 仅有 1920 代表图。ZH-T06 的 CSV 主题为空，记录为空而非擅填 day；底部状态栏目视显示白天。场景及存档来自旁证 metadata，专用探针未给存档身份的明确记 unknown。
- 本轮为布局、文案、可见遮挡/裁切及资源外观审查，未逐页读取设计 PNG 做像素配对。文字要求参考 HANDOFF 与 authoring；不能声称全部设计一致性验证完成。

## 图片能力与中断

前 100 张图片实际进入模型，可辨识控件、文字与图像：例如远景地图四周灰底、六场地页右侧收入/供电链/按钮裁切，以及图纸确认窗前后台数字。图片能力此前可用。随后尝试读取 LAY-04 night100/day125/day150 与 TERRAIN-F01 night100 共四图时，工具返回：`Output exceeded the available model context and was truncated.` 本批未获得可视内容，已从已读记录剔除。该容量阻塞不是产品失败；依用户指令先落盘后停止，不用文件名、哈希或自动化记录补作目视。尚余 36 张计划补图，全部 not-verified。

## 逐页结果

76 个 ID：29 pass（有限视觉）、29 needs-fix、17 fail、1 not-verified。pass 只涵盖本行可见布局/文字；不含背景旧问题关闭或功能通过。fail 指明确可见严重缺陷；needs-fix 包含 P2 与继承的地貌问题，不以数量替代严重度。

| Page ID | 结果 | 已读证据 | 可见结论与边界 |
|---|---|---|---|
| EXP-01 | needs-fix | A2-001 | 弹窗新增41格/492金币/前置/余额及缺92均清楚，返回/取消/禁用购买完整；共同说明仍称购买只去除本段迷雾，实际R8树障碍且HANDOFF迷雾不采用，需统一文案。 _authoring/data.json 的 EXP 旧文案也含迷雾，因此属于设计/实现一致性待统一，不单独归责实现偏离。 功能行为未测。 |
| EXP-02 | needs-fix | A2-002、A2-077 | 弹窗新增41格/492金币/前置/余额及缺92均清楚，返回/取消/禁用购买完整；共同说明仍称购买只去除本段迷雾，实际R8树障碍且HANDOFF迷雾不采用，需统一文案。 _authoring/data.json 的 EXP 旧文案也含迷雾，因此属于设计/实现一致性待统一，不单独归责实现偏离。 功能行为未测。 |
| EXP-03 | needs-fix | A2-003 | 购买反馈+41/492及105格清楚，画面矩形林带拼接仍明显；静态不验证清除事务。 功能行为未测。 |
| EXP-04 | needs-fix | A2-004 | 弹窗新增41格/492金币/前置/余额及缺92均清楚，返回/取消/禁用购买完整；共同说明仍称购买只去除本段迷雾，实际R8树障碍且HANDOFF迷雾不采用，需统一文案。 _authoring/data.json 的 EXP 旧文案也含迷雾，因此属于设计/实现一致性待统一，不单独归责实现偏离。 功能行为未测。 |
| BUILD-HOVER | needs-fix | A2-005 | 悬停白框和风力发电机运行中标签可读，框包低塔且底部空白，V-P2-03；地貌V-P1-01。 功能行为未测。 |
| BUILD-INVALID | needs-fix | A2-006、A2-078 | C1占用格红预览、重叠#2提示、确认不可用，空格✓有区分；热风险黄框完整，背景V-P1-01。 功能行为未测。 |
| BUILD-LOCKED | needs-fix | A2-007 | S1需T2-00、金币足仍不能建的原因明确，前往研究/不可用放置可见；背景V-P1-01。 功能行为未测。 |
| BUILD-MOVE | needs-fix | A2-008 | C3→C6、1×1、方向键R/Enter/Esc说明及取消放下清楚，预览下✓贴在机身/底座附近；框与地貌既有问题。 功能行为未测。 |
| BUILD-PLACE | needs-fix | A2-009、A2-079 | 合法绿色预览C6/确认放置可见，空位✓与占用格区分；V-P2-03及V-P1-01。fixture标=A-02，本轮依BUILD-PLACE专门ID审，不重写A-02结论。 功能行为未测。 |
| BUILD-REMOTE | fail | A2-010、A2-080、A2-098、A2-099、A2-100 | 30%远景四周大片灰底，场地图缩成矩形小贴图；8设备汇总可读，V-P1-01直接复现。 功能行为未测。 |
| FLOW-ACTIVATE | needs-fix | A2-011 | 2000金币/初始64格/不赠设备/执行重检清楚，返回确认完整；建议留1020C基础链中的C后缀与中文金币规范不一致，新增文案问题。 功能行为未测。 |
| FLOW-CANCEL-REPAIR | pass | A2-012 | 取消热修剩10s/120金币不退/保留温度寿命/取消暂停及手动恢复说明完整，继续维修默认焦点、确认动作可见；仅对话框视觉。 功能行为未测。 |
| FLOW-END | pass | A2-013、A2-081 | 不可撤销、金币重置2000、清除/保留和保存失败停本轮说明完整；返回默认焦点与确认清楚。 功能行为未测。 |
| FLOW-RECOVERY | pass | A2-014 | 120秒+144金币、已保存无需领取、知道了只关闭说明完整；不把自动弹窗决策D1关闭。 功能行为未测。 |
| FLOW-REPAIR | pass | A2-015、A2-082 | 热修120金币10秒/不降温/修后暂停需手动恢复/高温寿命风险及余额完整；前景无裁切。 功能行为未测。 |
| FLOW-SELL | needs-fix | A2-016、A2-083 | 退款35金币、快照/实时区别和不退升级维修费/可能断链清楚，返回确认完整；损坏维修状态显示ok / none、t=10等内部值，中文文案需要转译（不改契约）。 功能行为未测。 |
| FLOW-UPGRADE | needs-fix | A2-017 | 仅升级单座/保留字段/锁定科技及禁用确认清楚；出力E/s新增热H/s仍为未解释缩写，与中文电量/秒热量/秒不统一。 功能行为未测。 |
| H02 | pass | A2-018 | 占地旋转/建造/移动保留规则及坐标说明完整，14导航项、返回/标记已读清楚。 功能行为未测。 |
| H03 | pass | A2-019、A2-084 | 热修/普通修/自动维护/救助/破产长文完整，定位运营风险按钮及未选设备提示可见。 功能行为未测。 |
| H04 | pass | A2-020 | 科研优先/研究所需120RP与1RP仍差119解释清楚，两定位按钮完整，未读提示无裁切。 功能行为未测。 |
| H05 | pass | A2-021 | 单座升级分次收费/不恢复寿命热量/不计退款可读，底部返回标记完整。 功能行为未测。 |
| H06 | pass | A2-022 | 六场地启用/整包扩建/永久地形不收费/新轮重付规则可读，区域定位可见。 功能行为未测。 |
| H07 | pass | A2-023 | 充放电规则及mE与E换算有解释，出售库存/升级不填满可读。 功能行为未测。 |
| H08 | pass | A2-024 | 六时段/需求上限/1440经营秒与本地时间无关说明完整，定位可见。 功能行为未测。 |
| H09 | pass | A2-025、A2-085 | 草稿与经营/图纸存字段/两步应用冻结报价/失败原子说明完整，三定位按钮均可见；高大的底部按钮未遮文。 功能行为未测。 |
| H10 | pass | A2-026 | 退款公式、净结算、现金明细/保存失败规则完整，定位现金明细可见。 功能行为未测。 |
| H11 | pass | A2-027 | 保存失败/只读/离线8-16-24小时与无需领取说明可读，底部状态说明及返回完整。 功能行为未测。 |
| H12 | pass | A2-028 | 经营时钟、06-18自动昼夜、本会话主题不持久化明确，两个定位按钮完整；06:00发生跨行，未丢字。 功能行为未测。 |
| H13 | needs-fix | A2-029 | 操作快捷键与未接入功能说明完整；定位按钮显示设置·keys，中文漏译。 功能行为未测。 |
| H14 | pass | A2-030 | 版本内容/成就教程不发奖励/已读不等掌握/本地进度清楚，动作完整。 功能行为未测。 |
| REG-DETAIL | needs-fix | A2-031 | F01区域64格/E1增加41/492前置和收入实绩可读；缩略图矩形接缝，岩峡崖壁文字仍不符森林，继承V-P1-01/V-P2-01。 功能行为未测。 |
| REG-LOCKED | needs-fix | A2-032 | F02缺T2-00与缺1008金币同时列出，启用禁用/查看研究明确，地形缩略图仍有拼接。 功能行为未测。 |
| OPS-ALERT | needs-fix | A2-033 | 1风险设备红条/发电停机红节点/定位按钮清楚；本场发电正常可能指场地暂停开关，与设备停机需区分，待文案解释；现金日志仍C/RP。 功能行为未测。 |
| OPS-DETAIL | needs-fix | A2-034、A2-086 | 已滚动至时段/现金日志，价格与资金可读；日志售电1.2 C未中文化；fixture称经营明细in view，但本图不能证明近60秒经营统计表可见。 功能行为未测。 |
| OPS-LIST | needs-fix | A2-035 | 两图同类运营首页，六段路径/策略/自动维护需T2-01禁用明确；可支持自动维护锁定外观，不能当独立整页锁定状态；现金日志C漏译。 功能行为未测。 |
| OPS-LOCKED | needs-fix | A2-036 | 两图同类运营首页，六段路径/策略/自动维护需T2-01禁用明确；可支持自动维护锁定外观，不能当独立整页锁定状态；现金日志C漏译。 功能行为未测。 |
| RES-ALERT | pass | A2-037 | 保存失败红条、研究禁用说明、顶部重试完整；夹具故障由策略修改注入，不能证明真实研究提交失败分支。 功能行为未测。 |
| RES-DETAIL | pass | A2-038 | T1-01所需120/当前0/缺120/前置已完成与禁用研究完整，说明需保存成功再完成。 功能行为未测。 |
| RES-LIST | pass | A2-039 | 四列科技卡整齐，阶段/前置/成本/已研究有区分，下部有滚动条，首屏12卡完整末行未看。 功能行为未测。 |
| RES-LOCKED | pass | A2-040 | T2-00缺前置T1-02与360研究点分别说明，解锁设备/启用资格不含费用明确，定位及禁用动作完整。 功能行为未测。 |
| DEV-ALERT | needs-fix | A2-041、A2-087 | 热损坏横条/维修不降温/修后暂停、120热0寿命一致；热修主按钮可见；下行恢复/出售超出首屏，滚动后可达未测。 1920 补图显示 heat_broken、E/s、H/s 原始值，收紧为 needs-fix（A2-P2-02）。 功能行为未测。 |
| DEV-DETAIL | pass | A2-042 | 选中G1行、1×1、L0、热0寿命590与出售/定位/移动/升级锁定清楚；完整详情在下方未看。 功能行为未测。 |
| DEV-EMPTY | pass | A2-043 | 0设备空态清楚，风机360金币1×1与去建造按钮完整。 功能行为未测。 |
| DEV-LIST | pass | A2-044 | 8行设备及占地状态完整，右侧未选说明明确，返回与筛选可见。 功能行为未测。 |
| DEV-LOCKED | pass | A2-045 | 与DEV-DETAIL同夹具，已建设备的升级需T1-01明确且按钮禁用；只覆盖升级锁定，不覆盖未启用场地整页锁。 功能行为未测。 |
| SYS-PROGRESS | pass | A2-046 | 历史0/6、0/8、仅列已保存/不重弹/不改游戏和暂无列表清楚，关闭可见；非满列表。 功能行为未测。 |
| SYS-PROGRESS-DONE | needs-fix | A2-047 | 成就已达成并保存/A01接通链与知道了可读；presentation夹具不能证明真实保存达成，背景V-P1-01。 功能行为未测。 |
| LAY-02 | needs-fix | A2-048、A2-088 | 二次确认冻结报价/净收入5/余额992→997/出售C1、保留7及散热风险完整，返回草稿/确认应用都可见；只审前景，不外推草稿主界面。 1920 补图前景保留7/应用后997与背景采购摘要保留8/余额992并列，缺少清楚的时点区分；A2-P2-03 待核，不断言结算错误。 功能行为未测。 |
| LAY-04 | fail | A2-049、A2-089 | blueprint saved夹具但当前截图无图纸库/保存项，主草稿右栏无供电路径同屏，G1叶轮被地图上边裁掉，继承V-P1-02；LAY-04保存界面状态未被直接展示。 1920 可见图纸库“演示布局第1代”及供电路径/预测，保存动作仍不在截图；1280 的问题不被宽图抵销。 功能行为未测。 |
| LAY-07 | pass | A2-050 | 未保存草稿会被演示布局覆盖、只变草稿不应用游戏、返回/覆盖载入明确；只审前景。 功能行为未测。 |
| LAY-08 | pass | A2-051 | 不可恢复且只删图纸文件、不改游戏和草稿、保留图纸/确认删除完整；只审前景。 功能行为未测。 |
| TERRAIN-F01 | fail | A2-052、A2-090 | 六场地标签横排撑宽界面，右侧收入数值/供电链输电降压节点/扩建按钮被窗口右沿裁切；新P1多场地页横向溢出，另V-P1-01拼接。 功能行为未测。 |
| TERRAIN-F02 | fail | A2-053、A2-091 | 1280六场地标签态同样裁掉右侧收入/供电路径末列及扩建按钮；F02河岸、F03森林、F04峡谷、F05海岸能辨但地块矩形分段明显。 功能行为未测。 |
| TERRAIN-F03 | fail | A2-054、A2-092 | 1280六场地标签态同样裁掉右侧收入/供电路径末列及扩建按钮；F02河岸、F03森林、F04峡谷、F05海岸能辨但地块矩形分段明显。 功能行为未测。 |
| TERRAIN-F04 | fail | A2-055、A2-093 | 1280六场地标签态同样裁掉右侧收入/供电路径末列及扩建按钮；F02河岸、F03森林、F04峡谷、F05海岸能辨但地块矩形分段明显。 功能行为未测。 |
| TERRAIN-F05 | fail | A2-056、A2-094 | 1280六场地标签态同样裁掉右侧收入/供电路径末列及扩建按钮；F02河岸、F03森林、F04峡谷、F05海岸能辨但地块矩形分段明显。 功能行为未测。 |
| TERRAIN-F06 | fail | A2-057、A2-095 | 10×10草地与林缘可辨，六场地标签态右栏同样横向裁切；拼接仍在。 功能行为未测。 |
| TERRAIN-REG-LIST | not-verified | A2-058 | CSV仅1920图，六图地貌缩略图可见且矩形贴片突出/F01文案旧问题；页面标题/状态/动作文字缺失只剩黄色小丸点。该专用资源探针不能证明完整区域页可用，不替代REG-LIST旧结论。 功能行为未测。 |
| TERRAIN-BUY-F01-0-before | fail | A2-059 | 购买前64格100000→fading105格99508，左上/右边/底部初始林带变淡可辨，永久外缘未见消失；同六场地横向裁切。静态序列不证明真实事务。 功能行为未测。 |
| TERRAIN-BUY-F01-1-fading | fail | A2-060 | 购买前64格100000→fading105格99508，左上/右边/底部初始林带变淡可辨，永久外缘未见消失；同六场地横向裁切。静态序列不证明真实事务。 功能行为未测。 |
| TERRAIN-BUY-F01-2-cleared | fail | A2-061 | cleared图仍可见淡林带，与fading相近；reentered视角变大后内圈障碍消失，设备保留。不把文件名当动画已完成证据；同右侧裁切。 功能行为未测。 |
| TERRAIN-BUY-F01-3-reentered | fail | A2-062 | cleared图仍可见淡林带，与fading相近；reentered视角变大后内圈障碍消失，设备保留。不把文件名当动画已完成证据；同右侧裁切。 功能行为未测。 |
| TERRAIN-BUY-F02-0-before | fail | A2-063 | F02初始64/100000→135/98296，左岸包林带变淡，河道与对岸地貌保留；同右侧裁切。 功能行为未测。 |
| TERRAIN-BUY-F02-1-fading | fail | A2-064 | F02初始64/100000→135/98296，左岸包林带变淡，河道与对岸地貌保留；同右侧裁切。 功能行为未测。 |
| TERRAIN-BUY-F02-2-cleared | fail | A2-065 | cleared仍有淡林带，reentered左岸变空而河道保留；视角变化且动画时序未经本轮运行，不能确认清除耗时/原子性。六标签右栏裁切。 功能行为未测。 |
| TERRAIN-BUY-F02-3-reentered | fail | A2-066 | cleared仍有淡林带，reentered左岸变空而河道保留；视角变化且动画时序未经本轮运行，不能确认清除耗时/原子性。六标签右栏裁切。 功能行为未测。 |
| ZH-AGG | fail | A2-067 | 远景灰底大面积露出；聚合徽章、风机底座标签和选框挤在一起遮模型，右侧状态/维修按钮清楚；继承V-P1-01/V-P2-02。 功能行为未测。 |
| ZH-G1-R0 | needs-fix | A2-068、A2-096 | 低塔选中亮、其他设备淡化、底座标签及参数可读；框下方大空白，V-P2-03。 功能行为未测。 |
| ZH-G1-R1 | needs-fix | A2-069 | 各朝向低塔/其他建筑淡化可辨，无当前选中塔裁切，框大留白与地貌问题仍在；未验证动画。 功能行为未测。 |
| ZH-G1-R2 | needs-fix | A2-070 | 各朝向低塔/其他建筑淡化可辨，无当前选中塔裁切，框大留白与地貌问题仍在；未验证动画。 功能行为未测。 |
| ZH-G1-R3 | needs-fix | A2-071 | 各朝向低塔/其他建筑淡化可辨，无当前选中塔裁切，框大留白与地貌问题仍在；未验证动画。 功能行为未测。 |
| ZH-G1BADGE-R1 | needs-fix | A2-072 | 按A2明确清单重复看A1徽章专图，状态图标+2继续遮低塔，原结论不变。 功能行为未测。 |
| ZH-G1BADGE-R2 | needs-fix | A2-073 | 按A2明确清单重复A1专图，状态徽章+2继续遮塔，V-P2-02保持。 功能行为未测。 |
| ZH-G1BADGE-R3 | needs-fix | A2-074 | 按A2明确清单重复A1专图，状态徽章+2继续遮塔，V-P2-02保持。 功能行为未测。 |
| ZH-T06-short | pass | A2-075 | 备份开新局短文/失败尝试回原名/真实备份目录可读，返回默认焦点、备份开新局完整；CSV未写主题，底栏实际白天。 功能行为未测。 |
| ZH-T06-long | pass | A2-076、A2-097 | 超长原因/目录人工探针已滚到下部，正文换行和滚动条、固定返回/备份开新局保持可见；不证明真实长路径备份行为；CSV未写主题，底栏实际白天。 功能行为未测。 |

## P1 / P2 分诊

| ID | 级别 / 状态 | 实际观察及证据 | 后续验收边界 |
|---|---|---|---|
| A2-P1-01 | P1 / 新发现 | TERRAIN-F01…F06 的 1280@100 day 六场地标签态，右侧收入数值、供电路径末列、扩建按钮遭横向裁切；购买八阶段同现。A2-052…057、059…066。1920 对照 A2-090…095 右栏完整。 | 需固定版本复验 1280 及全部缩放/主题；六标签最小宽度导致溢出是推断，未读实现定位原因。不能把资源探针直接等同真实多场地存档行为已测。 |
| V-P1-01 | P1 / 保持开放 | R8 地貌矩形拼接仍明显；BUILD-REMOTE、ZH-AGG 大面积灰底，宽图及 REMOTE 夜/125/150 仍出现。A2-010、067、080、098…100。 | 不因 A1 v3 资源专项改善或 R9 正在改而关闭 R8 问题。 |
| V-P1-02（LAY-04 延伸） | P1 / 保持开放 | LAY-04 1280 草稿右栏供电路径/图纸库未同屏且 G1 叶轮顶端裁切；1920 可见库项，但保存动作未在截图。A2-049、089。 | 非原 LAY-01 重审；不把看不到按钮断言为功能不存在。高缩放/夜景未验。 |
| A2-P2-01 | P2 / 文案一致性待统一 | EXP-01/02/04 仍说明购买去除迷雾（A2-001/002/004/077），与 HANDOFF:59 暗雾不采用、树障碍实景冲突；authoring:20136/20167 也留旧迷雾词。 | 设计与实现共同澄清用词；不自行批准新表述，不误判为实现独有偏离。 |
| A2-P2-02 | P2 / 中文呈现需修 | FLOW-ACTIVATE 的 1020C；FLOW-SELL 的 ok/none；H13 设置·keys；OPS 现金日志 C；DEV-ALERT 宽图 heat_broken；FLOW-UPGRADE/DEV-ALERT 未解释 E/s、H/s。A2-011、016、017、029、033…036、087。 | 仅修呈现需求，不要求改内部字段/契约。H04 明确解释 RP、H07 明确解释 mE/E，不将所有专业单位一律视作漏译。 |
| A2-P2-03 | P2 / 展示时点歧义待核 | LAY-02 宽图前景保留7/余额992→997，背景采购摘要保留8/余额992，缺少可辨的前后时点解释。A2-088。 | 可能是原状态与报价预览并列；本轮不据此断言算钱错误或数据不同步，需复核文案与信息一致性。 |
| V-P2-01/02/03 | P2 / 原结论保持 | REG-DETAIL 岩峡崖壁仍配森林；ZH-G1BADGE +2 遮低塔；G1 选框底部留白。A2-031、068…074、096。 | 用户对地貌/G1 新造型批准仍未发生；不替设计选择锚点。 |

OPS-ALERT 同时出现设备停机与“本场发电正常”，可能分别表达设备与场地暂停开关状态；记录语义风险待核，尚不新增已证实模拟故障。F01/F02 cleared 命名图仍有淡林带，reentered 图内圈障碍消失但视角变化；只确认所见，不以命名证明动画已完成、事务原子性或清除耗时。

## 资源与批准边界

本轮 TERRAIN 为 R8 v2 产品探针，ZH-G1 为 R8 低塔/徽章呈现；不是再次审核 terrain-production-v3 资源包，不改变 A1 的 v3 专项有限结论。中文界面已批准的设计范围与待用户视觉批准的地貌/G1 新造型分开记录。资源可辨、局部文字可读均不等于用户批准，也不说明并行 R9 已接入或已通过。TERRAIN-REG-LIST 的六张缩略图可看，但标题/状态/动作缺文字，只能作为资源探针，完整页面 not-verified。

## 未验证矩阵

| 范围 | 本轮覆盖 | 未验证 / 原因 |
|---|---|---|
| 全部 A2 ID | 76 个代表图；其中 TERRAIN-REG-LIST 用1920替代，ZH-T06主题CSV空 | 不是全部窗口×UI×主题；A1 未看的矩阵原样保留。 |
| 重点宽图 | 21 张1920@100补图，详见 A2-077…097 | 其余1920、所有未列变体均未验证。 |
| 可疑页补矩阵 | BUILD-REMOTE 1280 night100/day125/day150（A2-098…100） | 其余36张已安排补图受容量阻塞；清单如下。 |
| 页面可达性 | 截图内按钮可见、滚动条可见 | 点击、键盘焦点、屏外按钮滚动可达、弹窗真实流程均未测试。 |
| 功能与保存 | 所有图片按旁证标注夹具 | 产品运行0次；经济/供电/建造/修理/离线/备份/原子保存/重进效果均不新增功能通过。 |
| 专用夹具身份 | metadata已有字段照录 | TERRAIN/ZH探针缺真实存档身份；RES-ALERT由策略修改注入故障，DEV-LOCKED只显示升级锁，OPS-LOCKED只显示自动维护锁；不可外推独立功能分支。 |
| A1 与原10页 | 保持已接收结论及旧记录 | STATE-ERROR无图、陈旧锁专属夹具等A1缺口未补；A3等R9b固定候选后复验。 |
| 用户/发布门禁 | 无新增批准 | 用户视觉、当前SHA批准、Windows、英文、真人首玩、公证与此前性能/发布开放项均不关闭。 |

下列仅已定位/核 SHA，未目视；最前4项是工具截断批次，不计入 manifest 的已读 assets：

| Page ID | 窗口 / UI / CSV主题 | 状态 |
|---|---|---|
| LAY-04 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| LAY-04 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| LAY-04 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F01 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F01 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F01 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F02 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F02 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F02 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F03 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F03 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F03 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F04 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F04 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F04 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F05 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F05 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F05 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| TERRAIN-F06 | 1280x720 / 100% / night | not-verified（容量阻塞） |
| TERRAIN-F06 | 1280x720 / 125% / day | not-verified（容量阻塞） |
| TERRAIN-F06 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| EXP-02 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| BUILD-INVALID | 1280x720 / 150% / day | not-verified（容量阻塞） |
| BUILD-PLACE | 1280x720 / 150% / day | not-verified（容量阻塞） |
| FLOW-ACTIVATE | 1280x720 / 150% / day | not-verified（容量阻塞） |
| FLOW-SELL | 1280x720 / 150% / day | not-verified（容量阻塞） |
| FLOW-UPGRADE | 1280x720 / 150% / day | not-verified（容量阻塞） |
| H13 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| OPS-DETAIL | 1280x720 / 150% / day | not-verified（容量阻塞） |
| DEV-ALERT | 1280x720 / 150% / day | not-verified（容量阻塞） |
| LAY-02 | 1280x720 / 150% / day | not-verified（容量阻塞） |
| ZH-AGG | 1280x720 / 100% / night | not-verified（容量阻塞） |
| ZH-G1BADGE-R1 | 1920x1080 / 100% / night | not-verified（容量阻塞） |
| ZH-G1BADGE-R2 | 1920x1080 / 100% / night | not-verified（容量阻塞） |
| ZH-G1BADGE-R3 | 1920x1080 / 100% / night | not-verified（容量阻塞） |
| ZH-T06-long | 1280x720 / 150% / not-recorded-in-CSV | not-verified（容量阻塞） |

完整待补路径及 SHA 位于 `acceptance-final-evidence/continuation-a2-progress.json` 的 unread_supplements；该清单不代表实际读取。

## 独立声明与交接

本人未参与本次产品实现、设计或资源制作，未修改产品、设计或 release，未 commit / push / merge / 创建 PR。只写审查报告、证据索引、完成/中断标记和任务交接。A1、原视觉报告、总验收报告保持不变。既有运行证据属于原独立运行会话，本轮不冒称亲自重跑。

产品结果：已完成代表页抽查，发现需修问题，不能宣布整体验收通过。协作结果：保留原81条证据并追加100条，能力失败批次从已读数排除，场景身份未知处不猜测。容量问题导致计划补矩阵未完，下一会话从下列未验证清单继续；先核候选与图像能力，再按需补证。分派任务保持 review / needs-fix，A2补图子项 blocked。无需用户重复授权；本次为部分交付与中断通知，无需回复。

## 证据账本（实际读取100图）

每条记录绝对路径、CSV行号、SHA、页面、窗口、UI、主题及场景/存档。SHA匹配仅证明证据文件与R8清单一致；不证明功能正确。完整探针记录另在 manifest。

### A2-001 · EXP-01

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第336行；SHA匹配。
- 路径：[EXP-01-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/EXP-01-1280x720-100-day.png>)
- SHA256：`d07b0c67b054b7be9d534b2c60150c82836a04da096de7e2a79e1fdc22fff22a`
- 场景/存档：`{"fixture": "demo-8 · T1-01 not researched", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-002 · EXP-02

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第348行；SHA匹配。
- 路径：[EXP-02-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/EXP-02-1280x720-100-day.png>)
- SHA256：`ed6c4b6b16666e48197e1fc062832a0b5f1a514706cd9c2dc9c6da4828b4bb7f`
- 场景/存档：`{"fixture": "demo-8 · T1-01 researched", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-003 · EXP-03

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第360行；SHA匹配。
- 路径：[EXP-03-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/EXP-03-1280x720-100-day.png>)
- SHA256：`bf4e7e60a92c49c23e54a4313ba6f0367437991fbb3b815ced835d9565f050aa`
- 场景/存档：`{"fixture": "demo-8 · E1 bought", "state": "ready", "save_seq": 2, "world_t": 1, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-004 · EXP-04

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第372行；SHA匹配。
- 路径：[EXP-04-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/EXP-04-1280x720-100-day.png>)
- SHA256：`242a446a29e34c06a3c1cd90a9fa3bb8d5b5daa544249c497beb20731fa98a85`
- 场景/存档：`{"fixture": "demo-8 · T1-01 researched · 400 金币", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-005 · BUILD-HOVER

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第264行；SHA匹配。
- 路径：[BUILD-HOVER-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-HOVER-1280x720-100-day.png>)
- SHA256：`6caa4e919f7a54c0f2c36db35f17af1eeea9df656739431af429234c34b79898`
- 场景/存档：`{"fixture": "demo-8 · hover G1", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-006 · BUILD-INVALID

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第276行；SHA匹配。
- 路径：[BUILD-INVALID-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-INVALID-1280x720-100-day.png>)
- SHA256：`691f38b38c6df8a87dd2bf2a926126acc38114f3ed0166f04d7e15d93ad920e4`
- 场景/存档：`{"fixture": "demo-8 · building G1 over C1 (occupied)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-007 · BUILD-LOCKED

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第288行；SHA匹配。
- 路径：[BUILD-LOCKED-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-LOCKED-1280x720-100-day.png>)
- SHA256：`8ee410c4b3aed7e57950beab0c5573e971fc714662c290455e273457a807be81`
- 场景/存档：`{"fixture": "demo-8 · locked S1 opened", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-008 · BUILD-MOVE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第300行；SHA匹配。
- 路径：[BUILD-MOVE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-MOVE-1280x720-100-day.png>)
- SHA256：`13823a932b3892fb82cbf8c1b9fc83e53c7c70fb411d5a2340bcc2900dd30a71`
- 场景/存档：`{"fixture": "demo-8 · G1 keyboard move preview (3 cells down)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-009 · BUILD-PLACE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第312行；SHA匹配。
- 路径：[BUILD-PLACE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-PLACE-1280x720-100-day.png>)
- SHA256：`bdf3da15bbf240c9bc62be3c969320a30fa12df77979fd85d67df063624420f2`
- 场景/存档：`{"fixture": "demo-8 · 10 s online (= A-02)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-010 · BUILD-REMOTE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第324行；SHA匹配。
- 路径：[BUILD-REMOTE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-REMOTE-1280x720-100-day.png>)
- SHA256：`76e7ab0f3d50d8ceb11d5758a802b43606523fcd2fabbe713d12aad8225a3341`
- 场景/存档：`{"fixture": "demo-8 · far view (30 %)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 fail。

### A2-011 · FLOW-ACTIVATE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第594行；SHA匹配。
- 路径：[FLOW-ACTIVATE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-ACTIVATE-1280x720-100-day.png>)
- SHA256：`ea7517ddbd5a35f17b16165a04c76f6115c74b33fe3895cbc041b1866144ccfb`
- 场景/存档：`{"fixture": "demo-8 · T2-00 researched · 5000 金币", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-012 · FLOW-CANCEL-REPAIR

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第606行；SHA匹配。
- 路径：[FLOW-CANCEL-REPAIR-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-CANCEL-REPAIR-1280x720-100-day.png>)
- SHA256：`902732939d7e90b10ed262aaf99feca621c48de22b612660db8a70757fe74f72`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken · heat repair running", "state": "ready", "save_seq": 2, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-013 · FLOW-END

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第618行；SHA匹配。
- 路径：[FLOW-END-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-END-1280x720-100-day.png>)
- SHA256：`3d80b42dacfdb68865f645afd23b27adc28fd5ec9b694067b20458e72b179289`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-014 · FLOW-RECOVERY

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第630行；SHA匹配。
- 路径：[FLOW-RECOVERY-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-RECOVERY-1280x720-100-day.png>)
- SHA256：`0bec103cddf9e8e2043aabb14179eb4f004c8765f5691a10c8f9ac9c0e1d9177`
- 场景/存档：`{"fixture": "demo-8 · 120 s offline · result card", "state": "ready", "save_seq": 3, "world_t": 120, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-015 · FLOW-REPAIR

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第642行；SHA匹配。
- 路径：[FLOW-REPAIR-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-REPAIR-1280x720-100-day.png>)
- SHA256：`b190d71ec2434ac7edd700f90cf6e12d73063b8bc4e91246dfd66e7c357459cb`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-016 · FLOW-SELL

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第654行；SHA匹配。
- 路径：[FLOW-SELL-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-SELL-1280x720-100-day.png>)
- SHA256：`847694967207f4b50dfb933d7ffd9ddc918d361b9cd904c7262ebf17663f02f7`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-017 · FLOW-UPGRADE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第666行；SHA匹配。
- 路径：[FLOW-UPGRADE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-UPGRADE-1280x720-100-day.png>)
- SHA256：`79e36a810f8c7542ddb6501190e46dad9a90e7077f9061e72efe5da6a3ba1953`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-018 · H02

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第690行；SHA匹配。
- 路径：[H02-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H02-1280x720-100-day.png>)
- SHA256：`ba64e0eaba59c8c97772fd29e00e209b7693046ccda8b76ce8e0e4586b9c46fc`
- 场景/存档：`{"fixture": "demo-8 · help H02", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-019 · H03

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第702行；SHA匹配。
- 路径：[H03-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H03-1280x720-100-day.png>)
- SHA256：`192b077aed212ae953e20aedf232f5e1d03e03cb734c936eac5062897057bc9e`
- 场景/存档：`{"fixture": "demo-8 · help H03", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-020 · H04

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第714行；SHA匹配。
- 路径：[H04-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H04-1280x720-100-day.png>)
- SHA256：`4838f19d4e38ace9cf4b0fde6813afc47f879a1b0626d0cac4d5b32d5ef83430`
- 场景/存档：`{"fixture": "demo-8 · help H04", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-021 · H05

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第726行；SHA匹配。
- 路径：[H05-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H05-1280x720-100-day.png>)
- SHA256：`b844a913c2c78f6f70e05cbc994172eae5016037f484c6a374629e5d6e3b3c6f`
- 场景/存档：`{"fixture": "demo-8 · help H05", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-022 · H06

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第738行；SHA匹配。
- 路径：[H06-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H06-1280x720-100-day.png>)
- SHA256：`e2ea4f578be2722e806ab5e0a7c9b0924e51897e9b3458113fb645fc22415fbc`
- 场景/存档：`{"fixture": "demo-8 · help H06", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-023 · H07

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第750行；SHA匹配。
- 路径：[H07-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H07-1280x720-100-day.png>)
- SHA256：`cff0947d6568ca4f5bcfe9cc124d7710144d8eca9949f990ddd03528ca0e4f05`
- 场景/存档：`{"fixture": "demo-8 · help H07", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-024 · H08

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第762行；SHA匹配。
- 路径：[H08-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H08-1280x720-100-day.png>)
- SHA256：`25d2c7d7fc193c7ca65009ba32d5b0bd60c3c9599ca2a2a6e04e151230e751d9`
- 场景/存档：`{"fixture": "demo-8 · help H08", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-025 · H09

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第774行；SHA匹配。
- 路径：[H09-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H09-1280x720-100-day.png>)
- SHA256：`583cf5e7e6a7d99828732c540fae7f4af0cb52f15bd4e467a484fc2f5a110d6d`
- 场景/存档：`{"fixture": "demo-8 · help H09", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-026 · H10

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第786行；SHA匹配。
- 路径：[H10-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H10-1280x720-100-day.png>)
- SHA256：`0fe429c193a966dca6795de904d641becd8a3ad39d3f196de064836be5118cfa`
- 场景/存档：`{"fixture": "demo-8 · help H10", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-027 · H11

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第798行；SHA匹配。
- 路径：[H11-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H11-1280x720-100-day.png>)
- SHA256：`9136442284430ea35f792d4cbd72a0ad333da4121936387f20b8e28b46818f23`
- 场景/存档：`{"fixture": "demo-8 · help H11", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-028 · H12

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第810行；SHA匹配。
- 路径：[H12-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H12-1280x720-100-day.png>)
- SHA256：`85fcb44f9789d044b2149dc6c68ffcded6417d7cf17295f78690dbfd859c9512`
- 场景/存档：`{"fixture": "demo-8 · help H12", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-029 · H13

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第822行；SHA匹配。
- 路径：[H13-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H13-1280x720-100-day.png>)
- SHA256：`63fb8a73113af893be3717ec50f066ac702f2188abf086d89e66c4ff15d4ea36`
- 场景/存档：`{"fixture": "demo-8 · help H13", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-030 · H14

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第834行；SHA匹配。
- 路径：[H14-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H14-1280x720-100-day.png>)
- SHA256：`c20c2836dca651443f109939806dd6c18fdf26f3161fce309f215898192b8fb7`
- 场景/存档：`{"fixture": "demo-8 · help H14", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-031 · REG-DETAIL

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第954行；SHA匹配。
- 路径：[REG-DETAIL-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/REG-DETAIL-1280x720-100-day.png>)
- SHA256：`eba7963f596e9a39cc69959e7f11092f21b45e3b6be8ea4701c8b4b3cac5a256`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-032 · REG-LOCKED

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第978行；SHA匹配。
- 路径：[REG-LOCKED-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/REG-LOCKED-1280x720-100-day.png>)
- SHA256：`91354b9357ae3e0449e323825e27fb0ba8f697c8545a28ce9a79bc0ad9bd3800`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-033 · OPS-ALERT

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第906行；SHA匹配。
- 路径：[OPS-ALERT-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/OPS-ALERT-1280x720-100-day.png>)
- SHA256：`c1da506d7e67223f7360d1a1476572cc6fb6dac4238556000d2996635aef047a`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-034 · OPS-DETAIL

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第918行；SHA匹配。
- 路径：[OPS-DETAIL-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/OPS-DETAIL-1280x720-100-day.png>)
- SHA256：`f0c7c27b8c6fde70a3ab505f416f13218bee93daf4e36c52eba1deafe64895ea`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · 经营明细 in view", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-035 · OPS-LIST

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第930行；SHA匹配。
- 路径：[OPS-LIST-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/OPS-LIST-1280x720-100-day.png>)
- SHA256：`a36bd02ab8abaef52461c8609d55f4d71ffb43f290b4575183bba44a152f8620`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-036 · OPS-LOCKED

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第942行；SHA匹配。
- 路径：[OPS-LOCKED-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/OPS-LOCKED-1280x720-100-day.png>)
- SHA256：`a36bd02ab8abaef52461c8609d55f4d71ffb43f290b4575183bba44a152f8620`
- 场景/存档：`{"fixture": "demo-8 · 10 s online (= OPS-LIST)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-037 · RES-ALERT

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第990行；SHA匹配。
- 路径：[RES-ALERT-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/RES-ALERT-1280x720-100-day.png>)
- SHA256：`40c16e6387017fd4e186b66a431829a2657f8197b1923fa2fd8cbda7594def8f`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · save fault (halted)", "state": "halted", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-038 · RES-DETAIL

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1002行；SHA匹配。
- 路径：[RES-DETAIL-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/RES-DETAIL-1280x720-100-day.png>)
- SHA256：`83a3b9e53c4f1ac1fb9eb1c42fab1bb6d8a34d6e74a79c12807291bd936c30b5`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-039 · RES-LIST

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1014行；SHA匹配。
- 路径：[RES-LIST-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/RES-LIST-1280x720-100-day.png>)
- SHA256：`abdbd08deea4d3e7a1663eecb88b15cc376afdda5eea7c2efdc9ee28990a6a1d`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-040 · RES-LOCKED

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1026行；SHA匹配。
- 路径：[RES-LOCKED-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/RES-LOCKED-1280x720-100-day.png>)
- SHA256：`1b550876340b7da36f59723a2cc1881da1ffa71372a8b70e9cfd94b736a8694e`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-041 · DEV-ALERT

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第534行；SHA匹配。
- 路径：[DEV-ALERT-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-ALERT-1280x720-100-day.png>)
- SHA256：`c05121bfeb3a2768e1145466cf8d83fdbfa35c05c655ebd5c0baabf4fbd33af7`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-042 · DEV-DETAIL

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第546行；SHA匹配。
- 路径：[DEV-DETAIL-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-DETAIL-1280x720-100-day.png>)
- SHA256：`3fb89db1c6c99015dfc7ccf9b420473d21d8175cde345fa6ab095f2e17c3b479`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-043 · DEV-EMPTY

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第558行；SHA匹配。
- 路径：[DEV-EMPTY-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-EMPTY-1280x720-100-day.png>)
- SHA256：`7ed7610d9910492df45b4f6fcd1c03325b1401f38abdb9aab4beafb1c4403bbc`
- 场景/存档：`{"fixture": "new save · empty", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-044 · DEV-LIST

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第570行；SHA匹配。
- 路径：[DEV-LIST-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-LIST-1280x720-100-day.png>)
- SHA256：`f011bf80a8dc6fe3a900a20032c8e48342a95f0d62d154e1a3e6603a72ebb405`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-045 · DEV-LOCKED

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第582行；SHA匹配。
- 路径：[DEV-LOCKED-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-LOCKED-1280x720-100-day.png>)
- SHA256：`3fb89db1c6c99015dfc7ccf9b420473d21d8175cde345fa6ab095f2e17c3b479`
- 场景/存档：`{"fixture": "demo-8 · 10 s online (= DEV-DETAIL)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-046 · SYS-PROGRESS

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1038行；SHA匹配。
- 路径：[SYS-PROGRESS-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/SYS-PROGRESS-1280x720-100-day.png>)
- SHA256：`d4d712c88e7d32f60ac18715b91f07f4d5baaf866bb9d3c0cf6b5a2e8d79ad81`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · 通知历史 (saved completions)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-047 · SYS-PROGRESS-DONE

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1050行；SHA匹配。
- 路径：[SYS-PROGRESS-DONE-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/SYS-PROGRESS-DONE-1280x720-100-day.png>)
- SHA256：`10ca016568b9063c74174c3124b6466c997fa24c5d29a7aaadc75b3c72af41fa`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · completion card A01 (presentation)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-048 · LAY-02

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第858行；SHA匹配。
- 路径：[LAY-02-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-02-1280x720-100-day.png>)
- SHA256：`27c4d9334575d2ad92c0e17359f1bdc1a3643759392f0fb92e4484c9504389c0`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · draft without C1", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-049 · LAY-04

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第870行；SHA匹配。
- 路径：[LAY-04-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-04-1280x720-100-day.png>)
- SHA256：`0c455336db6c6f32acff99029034c4ee16bd3f25622c9383ffbdef1d51e3543c`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · blueprint saved", "state": "ready", "save_seq": 2, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 fail。

### A2-050 · LAY-07

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第882行；SHA匹配。
- 路径：[LAY-07-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-07-1280x720-100-day.png>)
- SHA256：`7d92217a49e4fcfa97043233411aac3a524710f60b9ac3528c115e0a53cb4f42`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · blueprint saved · draft without C1", "state": "ready", "save_seq": 2, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-051 · LAY-08

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第894行；SHA匹配。
- 路径：[LAY-08-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-08-1280x720-100-day.png>)
- SHA256：`e91c31e5d22d81f89fa0a80dc748017d979c355350192ff52f61be15b3034144`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · blueprint saved", "state": "ready", "save_seq": 2, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。

### A2-052 · TERRAIN-F01

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1116行；SHA匹配。
- 路径：[TERRAIN-F01-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F01-1280x720-100-day.png>)
- SHA256：`1ed007baaee91cfbef304db2b7f98774da2d4c094debc53c186d08b2060d8e4a`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F01", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-053 · TERRAIN-F02

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1128行；SHA匹配。
- 路径：[TERRAIN-F02-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F02-1280x720-100-day.png>)
- SHA256：`17a1eb3e2de6e0be38cd79daf59e0de8811fd22357210680312932712995f9d4`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F02", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-054 · TERRAIN-F03

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1140行；SHA匹配。
- 路径：[TERRAIN-F03-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F03-1280x720-100-day.png>)
- SHA256：`6989b758f37dfba9857005afa63fad25c88479a4d6cd21e8e6a1c691589b2ac0`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F03", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-055 · TERRAIN-F04

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1152行；SHA匹配。
- 路径：[TERRAIN-F04-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F04-1280x720-100-day.png>)
- SHA256：`a5b20a5d9d0ff1b6db3f25996fb880e77bfe3a66acdbf0c3f644b821c54fef5a`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F04", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-056 · TERRAIN-F05

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1164行；SHA匹配。
- 路径：[TERRAIN-F05-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F05-1280x720-100-day.png>)
- SHA256：`92142d43203629c211abd3b5fd30aa041d4342a755b8324ed41eb36f67ab3d25`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F05", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-057 · TERRAIN-F06

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1176行；SHA匹配。
- 路径：[TERRAIN-F06-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F06-1280x720-100-day.png>)
- SHA256：`e1062500f12a88950c98c5ab531b843bb065694398a9f98abe1ef213d97c0b1f`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F06", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-058 · TERRAIN-REG-LIST

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1188行；SHA匹配。
- 路径：[TERRAIN-REG-LIST-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-REG-LIST-1920x1080-100-day.png>)
- SHA256：`1d7f43766c676a16dca5473201b99fddd199f728c9d80b4a9534f21aae3a5a44`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-REG-LIST", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 not-verified。

### A2-059 · TERRAIN-BUY-F01-0-before

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1108行；SHA匹配。
- 路径：[TERRAIN-BUY-F01-1280x720-100-day-0-before.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F01-1280x720-100-day-0-before.png>)
- SHA256：`46dba307640d459cca5b1a469ede3a22b2e49eb5979de3c776ba9ef3b40e9660`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F01-0-before", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-060 · TERRAIN-BUY-F01-1-fading

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1109行；SHA匹配。
- 路径：[TERRAIN-BUY-F01-1280x720-100-day-1-fading.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F01-1280x720-100-day-1-fading.png>)
- SHA256：`a548fb35508ad6d1a0d7f271414a1f77e024951ecd571c72f085c2226ccd7fd3`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F01-1-fading", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-061 · TERRAIN-BUY-F01-2-cleared

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1110行；SHA匹配。
- 路径：[TERRAIN-BUY-F01-1280x720-100-day-2-cleared.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F01-1280x720-100-day-2-cleared.png>)
- SHA256：`a548fb35508ad6d1a0d7f271414a1f77e024951ecd571c72f085c2226ccd7fd3`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F01-2-cleared", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-062 · TERRAIN-BUY-F01-3-reentered

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1111行；SHA匹配。
- 路径：[TERRAIN-BUY-F01-1280x720-100-day-3-reentered.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F01-1280x720-100-day-3-reentered.png>)
- SHA256：`45fdbe00c8aa20e2e9edc48e9a9d9962e54bbf9a4eaf3e821c849deb42c7c9a8`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F01-3-reentered", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-063 · TERRAIN-BUY-F02-0-before

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1112行；SHA匹配。
- 路径：[TERRAIN-BUY-F02-1280x720-100-day-0-before.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F02-1280x720-100-day-0-before.png>)
- SHA256：`7eb7ad0aa630f879a96ad987c692e59902ec1d839bf2a794b088a878e90e3f5c`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F02-0-before", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-064 · TERRAIN-BUY-F02-1-fading

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1113行；SHA匹配。
- 路径：[TERRAIN-BUY-F02-1280x720-100-day-1-fading.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F02-1280x720-100-day-1-fading.png>)
- SHA256：`2f3c78b67272300d0a997b653f8260c30abdee5fe3aaef682756409a5b92154e`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F02-1-fading", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-065 · TERRAIN-BUY-F02-2-cleared

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1114行；SHA匹配。
- 路径：[TERRAIN-BUY-F02-1280x720-100-day-2-cleared.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F02-1280x720-100-day-2-cleared.png>)
- SHA256：`2f3c78b67272300d0a997b653f8260c30abdee5fe3aaef682756409a5b92154e`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F02-2-cleared", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-066 · TERRAIN-BUY-F02-3-reentered

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1115行；SHA匹配。
- 路径：[TERRAIN-BUY-F02-1280x720-100-day-3-reentered.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-BUY-F02-1280x720-100-day-3-reentered.png>)
- SHA256：`904e9a89ca977c0da48a42b24495e75de2f707066e9168e3d95b745210853e1d`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-BUY-F02-3-reentered", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。

### A2-067 · ZH-AGG

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1062行；SHA匹配。
- 路径：[ZH-AGG-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-AGG-1280x720-100-day.png>)
- SHA256：`74556e37e2df4141223d316e543fc104ef22fcb68b84eec00808e9a0c9d9e31a`
- 场景/存档：`{"fixture": "specialized probe ZH-AGG", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 fail。

### A2-068 · ZH-G1-R0

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1064行；SHA匹配。
- 路径：[ZH-G1-R0-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1-R0-1280x720-100-day.png>)
- SHA256：`0d82cb5aa68ffd958fd1af0d7f9d03fbda768e7f480c889dc653091c0e974d51`
- 场景/存档：`{"fixture": "specialized probe ZH-G1-R0", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-069 · ZH-G1-R1

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1070行；SHA匹配。
- 路径：[ZH-G1-R1-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1-R1-1280x720-100-day.png>)
- SHA256：`d32a4421d275546b0cbd2ada9fa868e8e38b7281cb57d2fbba297203434af19f`
- 场景/存档：`{"fixture": "specialized probe ZH-G1-R1", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-070 · ZH-G1-R2

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1076行；SHA匹配。
- 路径：[ZH-G1-R2-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1-R2-1280x720-100-day.png>)
- SHA256：`7a5080e056b0599679edd8d04c27d2114ee8ce3c9db93263c9a0ff98f9f9b558`
- 场景/存档：`{"fixture": "specialized probe ZH-G1-R2", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-071 · ZH-G1-R3

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1082行；SHA匹配。
- 路径：[ZH-G1-R3-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1-R3-1280x720-100-day.png>)
- SHA256：`78adbd9f45571bc41ae5af2db8a982141a3af17dd001d6795d7ee811e081090c`
- 场景/存档：`{"fixture": "specialized probe ZH-G1-R3", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-072 · ZH-G1BADGE-R1

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1090行；SHA匹配。
- 路径：[ZH-G1BADGE-R1-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R1-1280x720-100-day.png>)
- SHA256：`1b6fa2fddc5afe8b03dc0cf05cdfd8e205322c45b6750521a660e03b77030bb8`
- 场景/存档：`{"fixture": "specialized probe ZH-G1BADGE-R1", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-073 · ZH-G1BADGE-R2

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1092行；SHA匹配。
- 路径：[ZH-G1BADGE-R2-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R2-1280x720-100-day.png>)
- SHA256：`9a60d6546bf6802632dea3f8341046be36cad93c306def6deca07ca72858b5e5`
- 场景/存档：`{"fixture": "specialized probe ZH-G1BADGE-R2", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-074 · ZH-G1BADGE-R3

- 窗口 1280x720；UI 100%；CSV主题 day；CSV第1094行；SHA匹配。
- 路径：[ZH-G1BADGE-R3-1280x720-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R3-1280x720-100-day.png>)
- SHA256：`8d9d4449333ba570c32fb897842a568c039a3e5fc2c014d81bebb059e07a50a0`
- 场景/存档：`{"fixture": "specialized probe ZH-G1BADGE-R3", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。

### A2-075 · ZH-T06-short

- 窗口 1280x720；UI 100%；CSV主题 not-recorded-in-CSV；CSV第1097行；SHA匹配。
- 路径：[ZH-T06-1280x720-100-short.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-T06-1280x720-100-short.png>)
- SHA256：`86afc0b4fcd631ab0ff98d9cb348d67ae5161d6ece0215b4702385946bfe8090`
- 场景/存档：`{"fixture": "specialized probe ZH-T06-short", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 pass。
- 目视主题：day (visible status bar); CSV theme blank

### A2-076 · ZH-T06-long

- 窗口 1280x720；UI 100%；CSV主题 not-recorded-in-CSV；CSV第1096行；SHA匹配。
- 路径：[ZH-T06-1280x720-100-long.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-T06-1280x720-100-long.png>)
- SHA256：`fbd15eba0c49cf84d91f77a3d204b841e4ede3ed58b02df11250b54d69de3649`
- 场景/存档：`{"fixture": "specialized probe ZH-T06-long", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 pass。
- 目视主题：day (visible status bar); CSV theme blank

### A2-077 · EXP-02

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第354行；SHA匹配。
- 路径：[EXP-02-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/EXP-02-1920x1080-100-day.png>)
- SHA256：`d834a0c65aef05267f605c4314e36bb2b3164598199e709dc37361289cae25f0`
- 场景/存档：`{"fixture": "demo-8 · T1-01 researched", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：1920：EXP-02模态完整但迷雾文案不变；BUILD-INVALID/PLACE的占用红/合法绿、底部确认完整，PLACE地图顶灰条可见；REMOTE四周灰底更大，V-P1-01不随大窗口消失。

### A2-078 · BUILD-INVALID

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第282行；SHA匹配。
- 路径：[BUILD-INVALID-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-INVALID-1920x1080-100-day.png>)
- SHA256：`fc5aba1575bed377edcff69ad88766bc73764e182a1687b2cdd5b47d011f66bc`
- 场景/存档：`{"fixture": "demo-8 · building G1 over C1 (occupied)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：1920：EXP-02模态完整但迷雾文案不变；BUILD-INVALID/PLACE的占用红/合法绿、底部确认完整，PLACE地图顶灰条可见；REMOTE四周灰底更大，V-P1-01不随大窗口消失。

### A2-079 · BUILD-PLACE

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第318行；SHA匹配。
- 路径：[BUILD-PLACE-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-PLACE-1920x1080-100-day.png>)
- SHA256：`262179cf96a7bfcc29d427cbf44e8ef213a142418626a6552f83a17a6c732ccb`
- 场景/存档：`{"fixture": "demo-8 · 10 s online (= A-02)", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：1920：EXP-02模态完整但迷雾文案不变；BUILD-INVALID/PLACE的占用红/合法绿、底部确认完整，PLACE地图顶灰条可见；REMOTE四周灰底更大，V-P1-01不随大窗口消失。

### A2-080 · BUILD-REMOTE

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第330行；SHA匹配。
- 路径：[BUILD-REMOTE-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-REMOTE-1920x1080-100-day.png>)
- SHA256：`4037a58e34a5f5171c5e218ee08afba26f3d3349962aca8907ba0426e9cb9d71`
- 场景/存档：`{"fixture": "demo-8 · far view (30 %)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920：EXP-02模态完整但迷雾文案不变；BUILD-INVALID/PLACE的占用红/合法绿、底部确认完整，PLACE地图顶灰条可见；REMOTE四周灰底更大，V-P1-01不随大窗口消失。

### A2-081 · FLOW-END

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第624行；SHA匹配。
- 路径：[FLOW-END-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-END-1920x1080-100-day.png>)
- SHA256：`c81e1b0724202de291005390adac5e2232f0ef9fc278c2c02538548fe9b3c4f2`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。
- 补图批观察：1920 FLOW-END/REPAIR/H03长文与操作完整；FLOW-SELL的ok/none照旧，未见新增前景裁切。

### A2-082 · FLOW-REPAIR

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第648行；SHA匹配。
- 路径：[FLOW-REPAIR-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-REPAIR-1920x1080-100-day.png>)
- SHA256：`373d54d8eaeef8be8f8fe217e8085b5b4b9a46018e577bddd7f053a31f2f3c5f`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。
- 补图批观察：1920 FLOW-END/REPAIR/H03长文与操作完整；FLOW-SELL的ok/none照旧，未见新增前景裁切。

### A2-083 · FLOW-SELL

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第660行；SHA匹配。
- 路径：[FLOW-SELL-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/FLOW-SELL-1920x1080-100-day.png>)
- SHA256：`64edf4a0808f8b243fdab244a1c64e0043e29e9a0d74763f155c381066357671`
- 场景/存档：`{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：1920 FLOW-END/REPAIR/H03长文与操作完整；FLOW-SELL的ok/none照旧，未见新增前景裁切。

### A2-084 · H03

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第708行；SHA匹配。
- 路径：[H03-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H03-1920x1080-100-day.png>)
- SHA256：`1735df14b69e1d055d2d0ed3033c0ddf80f6e3bd752fd0e5ea7f0fb030b5e926`
- 场景/存档：`{"fixture": "demo-8 · help H03", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。
- 补图批观察：1920 FLOW-END/REPAIR/H03长文与操作完整；FLOW-SELL的ok/none照旧，未见新增前景裁切。

### A2-085 · H09

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第780行；SHA匹配。
- 路径：[H09-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/H09-1920x1080-100-day.png>)
- SHA256：`0824512dbc287aaf80d21162cd4f3b27ef8f60716ddf36aab0ce390885a9ed01`
- 场景/存档：`{"fixture": "demo-8 · help H09", "state": "ready", "save_seq": 1, "world_t": 3, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 pass。
- 补图批观察：H09完整；OPS-DETAIL 1920现金日志/最新更早按钮完整仍C；DEV-ALERT完整详情出现heat_broken、E/s/H/s等原始值，页结论由首屏有限pass收紧needs-fix。LAY-02确认窗完整，但背景采购摘要保留8/余额992与前景保留7/997不一致，记录P2待核，非经济错误断言。

### A2-086 · OPS-DETAIL

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第924行；SHA匹配。
- 路径：[OPS-DETAIL-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/OPS-DETAIL-1920x1080-100-day.png>)
- SHA256：`f6219a01beb0377ee40ada90d249d85ca1a438b85fa3f1e3881749673f7c8543`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · 经营明细 in view", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：H09完整；OPS-DETAIL 1920现金日志/最新更早按钮完整仍C；DEV-ALERT完整详情出现heat_broken、E/s/H/s等原始值，页结论由首屏有限pass收紧needs-fix。LAY-02确认窗完整，但背景采购摘要保留8/余额992与前景保留7/997不一致，记录P2待核，非经济错误断言。

### A2-087 · DEV-ALERT

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第540行；SHA匹配。
- 路径：[DEV-ALERT-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/DEV-ALERT-1920x1080-100-day.png>)
- SHA256：`10bfd6cf3a00be7fd4f3b33aa355d5a5495bdf99b9d98044fe81332ed0284b5f`
- 场景/存档：`{"fixture": "demo-8 · G1 heat-broken", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：H09完整；OPS-DETAIL 1920现金日志/最新更早按钮完整仍C；DEV-ALERT完整详情出现heat_broken、E/s/H/s等原始值，页结论由首屏有限pass收紧needs-fix。LAY-02确认窗完整，但背景采购摘要保留8/余额992与前景保留7/997不一致，记录P2待核，非经济错误断言。

### A2-088 · LAY-02

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第864行；SHA匹配。
- 路径：[LAY-02-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-02-1920x1080-100-day.png>)
- SHA256：`a05ae82627fc866ce75605c6174ad650dbfd85f8c0e3c010757ccb285876a96a`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · draft without C1", "state": "ready", "save_seq": 1, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：H09完整；OPS-DETAIL 1920现金日志/最新更早按钮完整仍C；DEV-ALERT完整详情出现heat_broken、E/s/H/s等原始值，页结论由首屏有限pass收紧needs-fix。LAY-02确认窗完整，但背景采购摘要保留8/余额992与前景保留7/997不一致，记录P2待核，非经济错误断言。

### A2-089 · LAY-04

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第876行；SHA匹配。
- 路径：[LAY-04-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/screens/LAY-04-1920x1080-100-day.png>)
- SHA256：`022db43993d46d49e1cbb0ccb04eea404214fefb6d4a0993445ab139bcd49017`
- 场景/存档：`{"fixture": "demo-8 · 10 s online · blueprint saved", "state": "ready", "save_seq": 2, "world_t": 10, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s4-shot/r3s1.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 LAY-04图纸演示布局第1代露出、预测与路径同屏，底部保存动作仍不在截图；1280失败不被宽图覆盖。TERRAIN-F01–03宽图收入/六段路径/扩建完整，1280横向溢出与尺寸相关；各图矩形地貌明显，F01有两侧窄灰边。

### A2-090 · TERRAIN-F01

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1122行；SHA匹配。
- 路径：[TERRAIN-F01-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F01-1920x1080-100-day.png>)
- SHA256：`2aad92665102aff2d3839e70081b24f58a1fb229f370747130198d67884cfcb1`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F01", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 LAY-04图纸演示布局第1代露出、预测与路径同屏，底部保存动作仍不在截图；1280失败不被宽图覆盖。TERRAIN-F01–03宽图收入/六段路径/扩建完整，1280横向溢出与尺寸相关；各图矩形地貌明显，F01有两侧窄灰边。

### A2-091 · TERRAIN-F02

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1134行；SHA匹配。
- 路径：[TERRAIN-F02-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F02-1920x1080-100-day.png>)
- SHA256：`928f6e308ca0e35c5e5d1fce66f62669b1efedc4d288167b3b222d29f0dec986`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F02", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 LAY-04图纸演示布局第1代露出、预测与路径同屏，底部保存动作仍不在截图；1280失败不被宽图覆盖。TERRAIN-F01–03宽图收入/六段路径/扩建完整，1280横向溢出与尺寸相关；各图矩形地貌明显，F01有两侧窄灰边。

### A2-092 · TERRAIN-F03

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1146行；SHA匹配。
- 路径：[TERRAIN-F03-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F03-1920x1080-100-day.png>)
- SHA256：`086886d5f46f1fcc0fba506ff88e9f9d26edb1741b5c53f4ae7b3e3104fa8114`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F03", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 LAY-04图纸演示布局第1代露出、预测与路径同屏，底部保存动作仍不在截图；1280失败不被宽图覆盖。TERRAIN-F01–03宽图收入/六段路径/扩建完整，1280横向溢出与尺寸相关；各图矩形地貌明显，F01有两侧窄灰边。

### A2-093 · TERRAIN-F04

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1158行；SHA匹配。
- 路径：[TERRAIN-F04-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F04-1920x1080-100-day.png>)
- SHA256：`030f78ffa0a3ee1a92e5da24e8f49e6014906039703ffd60df7cba2c9954224f`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F04", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 F04/05/06右栏完整，峡谷/海岸/河林差异清楚但矩形贴片显著；G1-R0框留白仍在、设备淡化正确可见。

### A2-094 · TERRAIN-F05

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1170行；SHA匹配。
- 路径：[TERRAIN-F05-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F05-1920x1080-100-day.png>)
- SHA256：`fcb27425882b9fbb0b62cf04be5d92ea69dd8ed3331167c4c1ce23173e119d5c`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F05", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 F04/05/06右栏完整，峡谷/海岸/河林差异清楚但矩形贴片显著；G1-R0框留白仍在、设备淡化正确可见。

### A2-095 · TERRAIN-F06

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1182行；SHA匹配。
- 路径：[TERRAIN-F06-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/shots-terrain/TERRAIN-F06-1920x1080-100-day.png>)
- SHA256：`517702b86d36371e9763e4d2a55b94390d00c8c44774f5cff13ee16ac3c28d9b`
- 场景/存档：`{"fixture": "specialized probe TERRAIN-F06", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r8/terrain-records.json`；本会话运行 false；页面归类 fail。
- 补图批观察：1920 F04/05/06右栏完整，峡谷/海岸/河林差异清楚但矩形贴片显著；G1-R0框留白仍在、设备淡化正确可见。

### A2-096 · ZH-G1-R0

- 窗口 1920x1080；UI 100%；CSV主题 day；CSV第1068行；SHA匹配。
- 路径：[ZH-G1-R0-1920x1080-100-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1-R0-1920x1080-100-day.png>)
- SHA256：`86488b28aa52d212b17775c62174d3616850cdc55b1f45044ea57a604d5ce473`
- 场景/存档：`{"fixture": "specialized probe ZH-G1-R0", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 needs-fix。
- 补图批观察：1920 F04/05/06右栏完整，峡谷/海岸/河林差异清楚但矩形贴片显著；G1-R0框留白仍在、设备淡化正确可见。

### A2-097 · ZH-T06-long

- 窗口 1920x1080；UI 100%；CSV主题 not-recorded-in-CSV；CSV第1102行；SHA匹配。
- 路径：[ZH-T06-1920x1080-100-long.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-T06-1920x1080-100-long.png>)
- SHA256：`900c8a9c05c24671822663cb4dca14e94894e7bb82bab4804ad29b0ed067d365`
- 场景/存档：`{"fixture": "specialized probe ZH-T06-long", "save_identity": "not recorded; not inferred"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/r3s1.json`；本会话运行 false；页面归类 pass。
- 目视主题：day (visible status bar); CSV theme blank
- 补图批观察：长备份1920正文滚动且操作固定，仍仅探针；REMOTE夜/125/150灰边依旧，125/150右栏滚动、固定扩建完整，未新增右侧横向溢出。

### A2-098 · BUILD-REMOTE

- 窗口 1280x720；UI 100%；CSV主题 night；CSV第325行；SHA匹配。
- 路径：[BUILD-REMOTE-1280x720-100-night.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-REMOTE-1280x720-100-night.png>)
- SHA256：`62c2fab626a54799e4fd6fa7535c89393710702d6dadf3873811d721492dd967`
- 场景/存档：`{"fixture": "demo-8 · far view (30 %)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "night", "theme_mode": "night", "theme_source": "启动参数"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 fail。
- 补图批观察：长备份1920正文滚动且操作固定，仍仅探针；REMOTE夜/125/150灰边依旧，125/150右栏滚动、固定扩建完整，未新增右侧横向溢出。

### A2-099 · BUILD-REMOTE

- 窗口 1280x720；UI 125%；CSV主题 day；CSV第326行；SHA匹配。
- 路径：[BUILD-REMOTE-1280x720-125-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-REMOTE-1280x720-125-day.png>)
- SHA256：`46518eb79a5ec82ec420e9a2c6e846f6d3ee8df098194d5b0be0d7f9b04e6381`
- 场景/存档：`{"fixture": "demo-8 · far view (30 %)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 fail。
- 补图批观察：长备份1920正文滚动且操作固定，仍仅探针；REMOTE夜/125/150灰边依旧，125/150右栏滚动、固定扩建完整，未新增右侧横向溢出。

### A2-100 · BUILD-REMOTE

- 窗口 1280x720；UI 150%；CSV主题 day；CSV第328行；SHA匹配。
- 路径：[BUILD-REMOTE-1280x720-150-day.png](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/BUILD-REMOTE-1280x720-150-day.png>)
- SHA256：`4b3c262ae32237e05c5ae1200a05eda04db453b92ef6e25036fd603952f77c41`
- 场景/存档：`{"fixture": "demo-8 · far view (30 %)", "state": "ready", "save_seq": 1, "world_t": 0, "theme": "day", "theme_mode": "auto", "theme_source": "自动（经营时间）"}`
- 旁证：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/r3s1.json`；本会话运行 false；页面归类 fail。
- 补图批观察：长备份1920正文滚动且操作固定，仍仅探针；REMOTE夜/125/150灰边依旧，125/150右栏滚动、固定扩建完整，未新增右侧横向溢出。
