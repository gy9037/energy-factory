# R9d6 发布字体准备（与R9g6返修并行）

状态：accepted（仅候选准备范围）；2026-11-04 已完成独立预审与统筹终复核，见文末；不是产品字体或发布验收通过。用户要求持续推进至上线标准；2026-11-03-r9g2-cover-and-600font.md已明确正式发布前引入可商用CJK 400/600对应face，由PM/设计关闭来源/授权/包体/Windows回退/样本门槛。此次只准备可审候选，不改当前合法Regular fallback、不改产品或现行设计定值。

负责：原设计term_3bf3e085-0458-4e54-989c-b678c5b2dd36，「画面整理·设计门户（恢复）」；唯一统筹thread01a1a640-708b-7523-b70d-ee432f591134。原执行者term_566c9813在R9g6修三项确定差异，原独立A3继续审图；不得重复实现或自签独立验收。

R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P=R/product/energy-factory-art-p2-r2。先读R/P规则、上述决定、r9-design-a3-response.md§4、固定9d8a3f20 src/formal/ui/r3_style.gd及已有字体登记。核实际model/session、接受时间、参与关系、读源证据后标in-progress。

工作：
- 核现用系统fallback、400/600角色与导出缺口；只读当前源，不跟随可变工作树替代固定基线。
- 优先一套可商用、含简体中文与英文/数字、真实400/600face的字体；核官方来源/版本/许可原文（法律/许可信息用官方当前页面验证），不据搜索摘要或系统安装即推定可再分发。最多两候选，明确建议但不当批准。
- 下载候选只能放本任务新研究目录，记URL/版本/hash/许可文件/包大小/face元数据。允许生成独立HTML或图像同文样本与文本度量，不运行产品、不抢GUI；不写P/assets或改当前设计。
- 用已有设计字体角色/关键中文长名/金额/按钮同文样本检查缺字、真600、数字宽度、行框24/26/28等；实测平台标明macOS，Windows保持待实际运行。不得用缩字/裁字解决适配或偷偷放宽定值。输出对现有布局影响和交原执行者接入的有限清单。
- 不同时推进英文产品S5b，CHINESE-ACCEPTED.done依赖保持。

报告：R/research/2026-10-30-ui-design-pack/r9d6-font-preflight.md；证据新目录R/research/2026-10-30-ui-design-pack/font-preflight-r9d6/；任务回写阶段检查点及完成/未做/阻塞。交review，候选不等于当前字体或发布通过。无push/PR/merge/发布，暂无产品commit。

## 实际接受 / 开工记录
- 时间：2026-11-04 13:39:45 UTC（Asia/Singapore 21:39:45）。
- 执行身份：Codex（系统标识基于 GPT-6）；精确服务模型后缀和当前运行 session UUID 未向本会话暴露，不能独立核验。任务登记终端为 term_3bf3e085-0458-4e54-989c-b678c5b2dd36，仅作分派映射，不冒称已核实运行 session。
- 接受本字体候选准备；已读任务、R/P AGENTS、11-03 字体决定，已只读 git show 固定 9d8a3f207a517508455dbe0f59599f87ea39e5ba 的 r3_style.gd；bold(base) 实际返回 base。继续官方候选来源/许可、元数据与独立样本度量。
- 参与关系：本项执行者；不承担产品实现、独立验收或统筹，不代用户批准。维持合法 Regular fallback。
- 写入限本研究证据/报告与本任务记录；不运行产品、不抢 GUI、不改产品/release，无 commit/PR/push/merge。

## 阶段交接：字体候选预审完成 / review
- 实际身份补证：环境 CODEX_THREAD_ID / CODEX_SESSION_ID 均为 `01a18ba8-2388-7d23-89b5-46df2a28e41b`；精确服务模型后缀仍未暴露，系统标识 Codex / GPT-6。核验只读指定环境键，未查询协调会话或 orchestration。初始“未知session”保留为当时记录。
- 固定产品：`9d8a3f207a517508455dbe0f59599f87ea39e5ba`，6份源码/配置快照逐字节与git对象回核一致。
- 已完成：IBM Plex Sans SC静态400/600与Noto Sans SC真实变量轴400/600两候选；官方许可与固定版本下载/hash；2091条含中文源码片段、861码点及关键样本；同文3张proof逐张目视；数字/24-26-28行框/长金额与按钮预算；离线HTML链接检查。
- 建议：优先进入Noto的有限接入验证；默认轴是100，不可误用。IBM缺✓/数学负号等与600数字宽差，保留备选。Noto默认行高度量仍需结合现有tight规则实际验证；不改变定值。长金额压力例超6.5px，保留待PM/设计处理。
- 未做/未关闭：产品字体接入、Godot运行、Windows、实际PCK/缓存/性能、浏览器运行、独立验收、最终字体批准。精确服务模型后缀未知。未推进S5b，CHINESE-ACCEPTED.done依赖保持。不等COVER、未修改其结论。
- 只改本任务与研究目录；现用fallback、产品、release未动；无commit/PR/push/merge。原R9g6执行者/A3职责不变，本Agent不自签验收。
- 产物绝对路径：
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9d6-font-preflight.md`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/font-preflight-r9d6/index.html`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/font-preflight-r9d6/verification.json`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9d6-font-preflight.done`
- 下一步：由唯一统筹安排PM审候选形态/许可条件，再分派原产品执行者有限接入；本研究交付不等于该接入已获批准。
- 最终回读时间：2026-11-04T13:56:24.820123+00:00。

## 候选准备终复核 2026-11-04T22:05:26.976465+08:00

统筹Codex gpt-6-astra/thread01a1a640-708b-7523-b70d-ee432f591134，未参与候选生成或产品实现，不称第三方盲审。已实际读候选报告995812ee…、未参与实现的独立报告b0c231ee…及recheck/官方对象、Noto许可全文、固定tight消费者；重算报告/Noto原件hash，并实际打开Noto16/20与IBM18/20对照图。独立重算1240/12/9条无差异；Noto两个层级可见、IBM负号方框可见。候选准备在声明范围验收通过，可供同一原执行者进行隔离Godot实验；不批准产品全局替换，不关闭字体发布门槛，不代用户视觉批准。现有24/26/28行框、长金额超6.5及tight两行风险保留。

下一任务tasks/UI-IMPL-R3-R9g7-FONT-ISOLATION.md为prepared，尚未实际投递；A3原生窗口交回后再投递并核本人接受。不冒称已经接入。
