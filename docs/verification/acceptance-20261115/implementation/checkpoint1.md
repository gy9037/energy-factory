# 首批实施检查点：通知历史与中文断行

主要执行者：Codex 子会话 `/root/acceptance_fixes`，精确底层模型标识未由环境提供，不编造。任务已本人接受；身份回执见 acceptance.json。基线 a465e3821f379bdcde70cd33309fad60231fdbd9，分支 fix/acceptance-20261115；无 commit / PR / 外部写入。

当前：实现候选已完成，定向 headless 验证通过；既有功能回归继续，真实图像及独立核阅待统筹安排。未自行验收或宣布整体通过。

## 已验证根因与改动

- GUI-V01：history.info 实际为 MoneyLabel，内部 RichTextLabel 铺满父 Label；UIArt.label_icon 只给 Label 的 StyleBox 留白，rich 绘制不遵从这个留白，重复正文图标压在正文中间。只清除正文装饰图标，标题通知图标保留；空历史和有内容历史处理一致。不改 MoneyLabel 通用绘制或通知数据。
- WRAP-01：差额 totals/diff 与教程 _wrap 使用任意逐字折行，文本也未走已有 R3.cjk。局部接入现有 WORD_SMART / cjk，原字面文案和字号不变，不改 R3 全局规则，也未恢复 E2。
- 首轮改动实测发现 1280@150 的导览正文虽不再拆“41 格”/行首冒号，但产生 2.00 / 2.19 em 行尾。保留失败。对实际宽度探针后，给导览正文增加 8 px 右侧留白（独立 MarginContainer），不改已批准 C1 窗口边界、其他文字、按钮和字号；实宽 824→816。其他组合仍满足四条断行规则。此局部排版候选需视觉核阅。
- 四个既有 runner 的显示文案比较改为先 R3.plain 再比较原字面期望，NBSP/WJ 仅为排版保护字符；未删除验收断言或放宽期望。

## 真实执行证据

1. 首次直接产品树 headless 启动遇到既有导入缓存缺 fontdata / 历史 GDExtension 引用，exit 134，没有验证结论。原 wrap-probe.log 保留。随后使用独立 runtime，复制当前 src/tests/assets/content/project.godot 与 11月14已成功使用的导入缓存；未清理历史文件。
2. 通知功能：history-executions.json，12 组合（1280/1920 × 100/125/150 × 明暗）各首次和独立进程重启，共24进程、276 checks / 0 failures，全部 exit0。正常6次建造→真实保存→未读→历史→关闭→重启；未注入完成/未读标志。新增空/有内容历史图标及 rich 边界断言。不是原生 GUI 输入证据。
3. 首轮断行：wrap-result.json，312 checks / 2 failures；失败仅1280@150明暗导览正文长行尾。wrap-width-result.json 复测同样失败并记录候选宽度，不隐藏失败。
4. 最终断行：wrap-final-result.json，312 checks / 0 failures；实际产品 Label 宽度、字号、字体交给真实 TextServer，按既有四条标准判定。各段实际行文本见 wrap-final-lines.json。
5. 第十批回归：b10-regression.json，289 checks / 0 failures，在增加导览右留白之前运行；该候选后另以最终矩阵核查。

所有成功 headless 进程仍有 macOS get_system_ca_certificates 的 ret != noErr 环境日志，未改权限/证书；不得将错误日志描述为完全干净。脚本、每次进程真实退出码、保存文件与日志均留于本目录。

下一步：完成差额/教程既有回归，交统筹真实图像与独立检查；之后接续建造列表末卡裁切、原因行左图标裁切。首批源码冻结检查点见 checkpoint1-source.patch / checkpoint1-source.json。runtime 为 `.local/energy-factory-collaboration/acceptance-fixes-20261115/project`，只用于本轮隔离验证。

## 首批回归补齐

- ft07_ui 差额/交易/状态/输入/布局矩阵既有回归：20,322 checks / 0 failures，exit0，157,870 ms。未放宽原经济/存档/交易期望。
- ft10_12slot 12组合完整教程/帮助/布局/模态矩阵：3,393 checks / 0 failures，exit0，26,927 ms；包含最终8px导览留白的真实布局与滚动定位可达性。
- 首批已交 review；仍需实际新截图/独立核阅，不能自行关闭。全部源改动冻结于 checkpoint1-source.patch/json，第二批另账。
