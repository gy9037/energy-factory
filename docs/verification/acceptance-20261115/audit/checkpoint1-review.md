# Checkpoint 1 独立审查：需要返修 WRAP-01

日期：2026-11-15。审查者：Codex 子代理 acceptance_audit，未参与产品实现；本次仅新增审查脚本及证据。本结论不代替 GUI 视觉验收或项目终验。

## 结论

**revise：1 项必须返修 CP1-R01。** 历史面板 V01 的源码修复及已交功能证据未发现必须返修问题；WRAP-01 的固定右留白会在后续正常状态产生新违规，不能以当前 312/0 单一世界状态关闭。无需用户新增设计决定，继续按既有排版规则修正并验证即可。

审查固定于 `implementation/checkpoint1-source.patch`、`checkpoint1-source.json` 和 `.local/energy-factory-collaboration/acceptance-fixes-20261115/project`，基线 `a465e3821f379bdcde70cd33309fad60231fdbd9`。7 个变更文件的运行副本 SHA256 均与清单相符，未混入第二批在产品工作区的修改。

## CP1-R01：固定 8px 右留白新增动态导览行尾空白（必须返修）

位置：冻结副本 `src/formal/ui/tutorial_panel.gd:155`，`TourBody.margin_right=8`。当前 `formal_main.gd:tutorial_tour` 按各工厂启用状态、科技及扩建包动态生成文本；首批用新档导览通过，不能覆盖后续工厂状态。

独立核查使用实际目录、实际文本格式、实际字体、交付测得的六组文本宽度及字号，并调用既有 `_b7_break_problems` 判据。枚举 67 条单段文本 × 6 组，共 402 例；18 例在 1280×720 / 150%（正文宽 816px、字号 21px）出现约 2.24em 非末行尾空白。至少其中 9 例对应 F02/F03/F04 已启用、对应科技已研究、下一扩建为 E1/E2/E3 的正常可达状态。另 9 例的“已启用但科技未研究”组合未证明可达，不计真实状态缺陷数量。

代表文本：`F02 河湾工厂：已启用；下一扩建 F02-E1：需 T2-00（已研究），1704 金币，新增 71 格`。现宽度在“金币，新增 ”之后留下约 2.24em；同一保护文本恢复原 824px 宽度，此条及上述失败样本均无该判据失败。因而这不是纯旧记录，而是本次 8px 凑宽引入的可复现排版反例。

证据：`checkpoint1-dynamic-wrap-audit.gd`、`checkpoint1-dynamic-wrap.json`、`checkpoint1-dynamic-wrap.log`（本目录）。Godot 4.7.2 headless 实际退出 0。该核查直接验证 TextServer 排版，不是实机走完工厂进度，也不宣称已看见新 GUI 截图。

完成条件：修正正文布局，覆盖上述 9 个正常状态及原初始状态；六组分辨率/缩放下现行禁止断裂和非末行尾空白判据均通过，原先两条失败不得恢复；随后独立核对代表性新截图与完整动态文本是否仍可读。不要为使测试通过改弱阈值或改变实际金额/科技/扩建内容。

## 其他源码与测试审查

- **V01 已验证（源码/已交证据）：** `_open_history` 取消 `history.info` 上的图标，保留标题图标。MoneyLabel 的内部富文本控件填满父控件，父 Label 的图标左边距不能约束内部正文，原图标叠字根因与修复一致。普通通知生成、关闭/重开、保存/独立进程重启证据可追踪。实际视觉是否通过仍由新的 GUI 证据确认。
- **cjk 处理已验证（静态）：** layout_dialog 的 totals/diff 与 tutorial 的 status/step/review/tour/help/result 在显示层使用既有 R3.cjk；未改 quote、库存或世界数据。`r3_style.gd` 与基线一致，没有暗中恢复 E2 全局规则。未包装的静态 Note 与未到达提示无金额/单位/乘号等保护对象，未发现具体遗漏缺陷；不能据此保证所有未来文本。
- **测试比较已验证（静态）：** 四个变更 runner 将界面文本比较前调用 plain，消除显示保护符；预期文案、金额、交易条件和断言未被删除或放宽。stock runner 使用父 runner 的 DisplayCopy 定义。此类文本归一化符合当前生产显示机制。
- **需补执行记录：** 改过的 `ft07_stock_runner.gd` 与 `ft10_t2_runner.gd` 未列入 checkpoint1 已执行清单。修订后补其针对性运行；目前不是已证实的产品错误，也不算已运行通过。

## 证据抽核及边界

独立重算 `checkpoint1-verification.json`：6 份回归 JSON 哈希均与清单相符，逐条布尔失败数与汇总一致。初始 wrap 与 width 两轮均 312 checks / 2 failures，保留失败原始记录；最终 wrap 312/0；b10 289/0（执行在 8px 修改之前，不能充作最终布局回归）；layout 20322/0；最终 tutorial matrix 3393/0。以上计数是脚本检查条目，不是独立 UI 场景或缺陷数。

24 份 history 输出及对应进程记录合计 276 checks / 0 failures，退出码均 0；场景为正常建造产生通知、保存后独立进程恢复，非注入已读/已完成状态。受控时钟及 headless 的限制保留。日志中的 macOS 系统证书 `ret != noErr` 信息未删除，不声称日志 ERROR 为零。

本次没有编辑产品、执行 GUI、改业务状态、外发消息或进行验收关闭。必须返修项是独立 TextServer 证据支持的实现回归；完整视觉通过、第二批建造卡/错误条，以及整体任务终验均不在此结论内。
