# Checkpoint 4 · NOTICE-BAR

状态：review，非整体通过。Issue #15；执行 /root/acceptance_fixes；精确模型标识未暴露，session与hash见checkpoint4-source.json。仅formal_main.gd三处局部设置变化，无经济/存档/完成通知A逻辑变化，无提交/PR/外发/GUI。

## 已验证根因与修复

notice-baseline.gd/json/log：EXP-03、T-06、STATE-OFFLINE、STATE-HALT，6尺寸缩放×明暗共48实际UI场景。当前SourceHan下EXP-03 1280@100的两行24px字+行距令状态栏从锁定40px被撑到51px，挤地图；不是把历史图的“截半行”直接冒称当前复现。其他目标当前单行可容。

初始notice与退出高缩放恢复统一为单行；禁止自动折行，启用clip与现有ellipsis。原字号、原文、原完整tooltip、mouse_filter、通知历史和离线结果入口均不变。没有加自动弹窗，没有把状态栏消息写入成就/教程历史，也没有新增任何存档字段。长串只在当前单行可视尾部省略，全部原文仍由既有悬停tooltip承载。

## 验证与限制

notice-stage4.gd/log、notice-stage4-result.json、notice-stage4-geometry.json：48目标全部先断言实际可见且非空，再核可见行=1、原文与tooltip逐字等于notice、保留鼠标访问、状态栏严格等于LayoutSpec规定高度、完整字体行与Label在框内；672 checks / 0 failures，exit0，17169ms（计数含场景建立断言）。EXP-03 1280@100状态栏回到40px，其他五组合高度仍原定值。

stage4-matrix.json/log：既有12槽设置/帮助/教程/布局/焦点与只读状态回归3393 checks / 0 failures，exit0，27202ms。

这里只核tooltip完整字符串及原可访问控件，不冒称已看真实tooltip窗口；独立GPU须补EXP-03 1280@100长提示与悬停全文。完整消息键盘入口并未新增；若验收要求超出既有悬停方式，须单列消费者交互修复，不能从本批推断完成。日志保留既有macOS CA错误。

冻结stage4-project，checkpoint4-source.patch为相对stage3单文件diff。此前各冻结副本未覆盖。下一批几何当前50失败见geometry-current-review-request.md，仍明确未解决。
