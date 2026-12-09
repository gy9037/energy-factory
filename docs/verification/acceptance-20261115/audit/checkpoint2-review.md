# Checkpoint 2 独立审查：源码未见阻断，证据陈述须修正

日期：2026-11-15。审查者：Codex acceptance_audit，未参与产品实现；未运行 GUI、未编辑产品。本审查仅针对第二批冻结副本 `.local/energy-factory-collaboration/acceptance-fixes-20261115/stage2-project`，不是工作区后续 WRAP 修订。

## 结论

**未发现第二批源码必须返修缺陷；必须纠正一项验证陈述 CP2-E01。** 建造菜单整卡滚动与原因正文留白可继续进入独立 GPU 视觉验收，不能据此关闭整个批次或声称所有长原因已通过。

当前 `checkpoint2-source.patch` 实际为 **4 个 diff / 4 个文件**，与 source.json 和 checkpoint2.md 的“4文件”一致，未观察到第5文件。四文件的 SHA256 均与冻结副本相符。原先“patch实际5”的疑点经当前内容核对不成立，见 `checkpoint2-verification.json`。

## CP2-E01：r4 长原因正文验证实际没有执行

**已验证。** `implementation/stage2-r4-geometry.json` 是空数组；`stage2-result-r4.json` 的108条均为 FLOW-CANCEL-REPAIR fixture 设置断言，没有 reason 正文断言。`stage2-probe-r4.gd:46` 在 problems 不可见时直接 return，故该页未执行内容框/高度检查。

必须把 checkpoint2.md 的“r4对额外长原因页…正文在内容框内且无纵向截断”改为真实结果：12组建场景完成，目标原因控件不可见，长原因核查未执行。若要保留长原因覆盖结论，应选择实际有可见多行原因的状态，先断言目标可见且确实多行，再核 rich content height 与可见区域；不得把0目标/跳过计为通过。此次没有据此认定产品截断，只认定证据不足。

## 源码审查

- `money_label.gd:61–75`：offset 每次同步，默认 inset=0；现有生产代码中未发现外部修改其 rich offsets 的调用者，默认与原 FULL_RECT 的0offset一致。新 opt-in 仅 Problems 开启；读取 normal StyleBox 内容边距，四方向与绘制框对应，边距进入缓存键，缩放/皮肤变化会重新生成排版。未改变文本、金额或业务判定。
- MoneyLabel 的父 Label 最小高度仍由父文本和 StyleBox 测得，没有增加 rich 最小高度回写。rich fit_content 与缩小后的内容宽度参与富文本排版；两种文本不同（金币替换图标、字号对应图标高度），不能静态保证一切动态文本。已交可见原因24例及本次单行金额压力抽核未见纵向越界；CP2-E01所指多行覆盖仍不能冒称完成。没有发现足以要求无依据改动通用组件的反例。
- `ui_art.gd:38`：仅 notice-error 切片从上下12改8。源SVG为96×48，竖条 x4..7/y12..36，位于左边中段；新中段高32，竖条占24/32，故交付的 `centre*24/32` 几何计算成立。左右12保持竖条宽度。上侧圆角半径8、y1起，8px切片未完整覆盖整个圆弧末端，视觉是否仍自然必须看新渲染，不能只凭比例宣布“圆角完整保留”。
- r2“至少8px”并非设计要求，改成竖条高≥宽2倍可作为实现者自定的退化检查，但也不是用户批准的最终视觉标准。r2失败被保留，不能将该阈值调整描述为旧需求改变。
- `build_menu.gd:256/652`：整行包装在添加到父级后调用，手动布局定位外层 clip；已有 whole_lines_fit 将 Button 作为完整单元，原 scroll 子控件/引用保持，末端padding允许最后卡完整滚达；中间不吸附，符合自由滚动边界。未改科技/分类显示规则。

## 独立补核（已执行，不是 GUI）

`checkpoint2-probe.gd`、`checkpoint2-audit-result.json`、`checkpoint2-audit-geometry.json`、`checkpoint2-audit-execution.json/log` 均位于本目录。Godot 4.7.2 headless 实际 exit0，288 checks / 0 failures。计数含建场景断言，不能称288个独立画面。

对两个分辨率×三个缩放、主建造和草稿菜单，共12菜单，逐一切换4分类。预期集合独立从目录 kind_order 与当前分类规则构造，不先过滤按钮 visible；核查显示集合等于预期，且每个预期按钮能完整滚达，共48分类场景。全部分类每次均22种，包含当前锁定/解锁对应卡。没有发现“隐藏了漏卡再被visible过滤跳过”的问题。尚不是所有科技解锁组合的穷举，但本补核覆盖当前冻结fixture的全部目录选项。

对6组合实际可见的 FLOW-REPAIR-DISABLED 原因，先断言可见，再在实际原因模板内作金额70/1000/1000000/999999999999的显示压力抽核，24次 rich高度未超内容框。大金额为纯显示压力值，不声称实际经济路径可达，亦不充作多行长原因或原生点击证据。

## 交付证据核对及限制

逐条重算：r2 540/8、r3 540/0、r4 108/0、money回归71/0、tutorial matrix3393/0、b10回归289/0；总数与raw results一致。r4的0失败仅代表其实际执行的fixture断言。r3几何48条中24条为菜单、24条为可见原因，未把不可见目标统计为通过。

本次 headless 日志保留 user://日志目录写入失败及macOS CA错误，报告正常退出不等于日志无ERROR。没有视觉PASS结论；新GPU证据、首批WRAP返修及全部遗留问题终验由统筹分别处理。
