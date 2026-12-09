# B1 储能出售实际库存量显示——独立复核

日期：2026-10-19。**结论：通过（限B1固定源码及所交定点证据）；原DCO-02显示缺项在本范围闭合。** 未发现新增应列级别的缺陷。新导出包及其验收不在本轮；不关闭任务、不合并、不自行放行M2。

## 固定对象与方法

| 对象 | 固定版本 |
|---|---|
| 基线 | `15d8248291b30ccdf3d0069bb586bc3ca58c514f` |
| 产品fix | `100f2b8a4d2542dd88984f6b0410b150b65f9590` |
| 最终运行源 | `4db39bd7f0224ac6adc68c520d52716d5345a75b` |
| 证据交付 | `618390344996e8e84be5df89637f92059b604677` |
| 报告/本审观察HEAD | `e6b4eb08d65fd101a25024be6bf76e645ed8a76d`，`docs/verification/FT07-R03-stock-display.md` |
| E3 | `docs/verification/evidence/ft07/run-20261019T051330Z-r03-stock-r3/` |

判据为[tasks/FT07-R03-stock-display.md](../tasks/FT07-R03-stock-display.md)、已采用FT07 v0.2数量显示/qk条款、[用户A1/B1/C2决定](../decisions/2026-10-19-m2-kl05-01-waiver.md)及[前轮独立复核DCO-02](2026-10-19-double-closeout-independent-review.md)。未读取PM首验正文或以其结论代核。

本审未参与实施/取证；按`code-review`技能分开读取规范轴与合同轴，主审独立审读源码、重计原始断言、复算哈希并目视8张PNG。**未运行游戏、引擎、runner或GUI，未投递输入，未读取真实用户档内容。** 原运行结果是本轮审读/重算的证据，不声称独立实跑。只新写本报告和[复算附件](B1-independent-evidence-20261019/)，无产品/包/原证据修改、无commit。

## 必核结果

以下源码行号绑定最终运行源`4db39bd7`；其产品内容与fix及交付一致。

| 判据 | 独立核对的源码与原证据 | 结果 |
|---|---|---|
| 仅UI/只读数据 | `git diff 15d82482...4db39bd7`的产品路径仅`src/formal/ui/layout_dialog.gd`，44增/4删。新增`_stock_lines`按真实设备ID只读已发布`session.world`；数值仅进文本缓存，没有写入quote/qk/intent/nonce/交易/存档。 | 已验证 |
| 零与非零身份 | `layout.gd:353–383,585–589`仍仅纳入STOCK_LOSS的zero/nonzero；`:426–430`执行前重报价校验旧qk。E3 zero组显示0 mE；0→1 mE及1500→0均改变风险/qk、拒绝旧确认且不写交易；重新显式确认后可按新零类成交。 | 静态＋原记录符合 |
| 非零量更新不换qk | `layout_dialog.gd:569–577`按新发布world刷新；`:651–662`逐座读当前实际值。E3 operating组实际经营tick使1500/2500→12500/13500 mE，报价及确认实时段更新，qk和已确认`_shown`不变；3344/5566边界发布后仍沿旧非零qk成交。 | 静态＋原记录符合 |
| 快照/当前值分开 | `:730–741`冻结报价及独立`_shown_lines`；`:667–678`只重建追加的“执行前实时预览（当前值）”段，不重写冻结前缀/确认身份。返回、关闭、确认时清理文本缓存（`:293–296,942–945,1063–1066`）。原记录比较冻结字符串前缀及完整`_shown`，跨零时也保留旧快照1500与当前0的区别。 | 已验证 |
| 执行时丢弃/资金 | 确认仍走原Session交易入口`:746–765`；`layout.gd:439–470`复制执行时世界，删除当前sold行，不把库存换成金币。E3记录执行时3344/5566 mE的两座真实ID移除、退款仅60 C、双击只记1笔；资金降到0时COINS_SHORT拒绝并保留确认，收入后不自动成交，再次显式确认才执行。 | 静态＋原记录符合 |
| mE单位与精度 | `:660`使用整数`%d mE`，无E换算/浮点舍入；与现设备面板单位一致。0、1 mE及19位/16位长整数原文和截图均可核。 | 已验证 |
| UI100/125 | 独立目视`stock-render/screens/fit100-*`与`fit125-*`全部8图：各为preview、confirm-top、confirm-snapshot、confirm-live。每图1280×720，长数字在窄预览栏换行且未横截，确认框的快照/当前值段、mE及确认/返回按钮可见，纵向内容可滚动。 | 此证据范围通过 |

`publish`直接复制/发布世界的跨零/资金边界与自然经营tick分开记录。19位`9223372036854775807`及16位`9007199254740991`只用于显示构造世界，未被经营/保存；不把它们当合法储能容量或存档载入上限。截图来自实际渲染的SubViewport，功能主要由UI信号及固定Session时钟驱动，不能替代原生/真人输入。

## 独立复算及失败保留

本审自写只读[audit.py](B1-independent-evidence-20261019/audit.py)，结果见[audit.json](B1-independent-evidence-20261019/audit.json)。未执行作者驱动。

- E1/E2/E3索引分别**35/37/109项，总181项全部匹配**，集合与archive-selection一致；逐项字节也与报告提交的git blob对应。每轮索引中显式列出的邻接`-home-canary/own-marker.txt`按唯一精确白名单核对，不接受任意越界路径。
- E3固定source **1,393文件**大小/hash与fixed-input及运行源git blob全部一致；overlay为空，HEAD-equal清单89项。三轮wrapper均为`a95210e20f731472d1516d505ebd9e5c8a5bbb78ff5e4e633a595ecdc55954fd`。五份E3 argv的runner/profile/wrapper哈希、独立verification-dir与同目录log关系均符合。
- 8张PNG的集合、SHA256和尺寸全部符合登记，再逐张目视；未只采用执行者visual-review文字。
- 五份内部`results[].ok`独立重计，再对内部/外层/summary：

| E3标签 | 检查/失败 |
|---|---:|
| stock-functional | 101/0 |
| regression-model | 205/0 |
| regression-session | 280/0 |
| regression-ui | 469/0 |
| stock-render | 49/0 |
| **合计** | **1104/0** |

五外层均PASS、exit=0；默认目录元数据before/after原JSON逐对相等、stderr为空，final PASS。这里只核既有隔离记录，不重新访问真实默认档或复跑canary。驱动无KNOWN_FAIL/ALLOWED_STDERR例外。

E1原外层`FAIL; STOP`、SCRIPT ERROR、exit=-15、无完整内部result、final=false仍在。E2内部**95/1**、exit=1、final=false仍在，失败明确为资金夹具未购土地`UNPURCHASED F01-E1`而确认未打开。`4db39bd7`只补测试选址须通过原Commands.build的已购地检查；不是改产品让非法交易成功。E3新目录通过没有覆盖前两轮。summary的`failure_not_rewritten=false`仅为E3无失败时的适用范围说明，未把此歧义布尔值当证据改写判据。

相对`15d82482`，**所有既有`docs/verification/`跟踪文件blob均未修改/删除**；相对`61839034`，后续报告澄清也未改三轮证据。除UI外，已有UI runner只更新一处与新摘要对应的文本断言，原风险/qk/交易断言保留。当前跟踪工作树干净；未对历史未跟踪source/cache/scratch作全目录未变保证。

## Standards

规范轴未发现明确规则违例或需要报告的判断性代码气味。改动限UI、只读真实值、源/证据分版、失败保留及交review符合任务和规范§19/§23。新测试既检查显示，也检查Session状态、身份与一次成交，不只是复制实现字符串。

## Spec

合同轴未见新增源码契约缺陷；原DCO-02要求的逐座最新数量、快照/当前值、零/非零qk、跨零再确认、执行时丢弃和mE整数单位均有源码及定点证据对应。两轴各0项新增发现；不把既有运行记录审读称独立行为实跑。

## 问题清单与承接

**本次新增问题：无。** 下列为结论边界，非B1失败项：

1. 本轮未导出新包。旧source4194d26a／ZIP`2e3a9ddf…490f4`不含B1；将来M2包须绑定含此fix的新源并验包，不能用旧包充当修复交付。
2. 新导出、移机、真人、Windows及其它倍率未验；不以UI100/125的SubViewport截图扩大结论。
3. 已读用户A1/B1/C2决定：M2前性能门禁被明确豁免，性能未达事实/KL-05-01保留；S10未验转FT11。未把这两项重新当B1阻塞，也未将其改写为通过；S2-c/1440预测仍未获放行。

交回统筹及后续DeepSeek复核链：**B1独立复核通过；不自行关闭任务或宣布M2 Ready。**
