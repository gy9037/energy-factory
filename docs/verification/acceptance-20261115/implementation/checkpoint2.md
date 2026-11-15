# 第二批实施检查点：建造末卡、原因条残形

执行者与授权同 checkpoint1.md；统筹在首批执行期间明确接续建造列表末卡裁切与原因条左侧残形两项。实现仅新增4文件变更，独立 patch/hash 见 checkpoint2-source.patch/json，无 commit / PR / 外部写入。首批 runtime 不覆盖，第二批 runtime 为 `.local/energy-factory-collaboration/acceptance-fixes-20261115/stage2-project`。

## 根因与候选

- 建造主栏和布局草稿的 R3 建造列表未接入 whole_lines，普通 ScrollContainer 会切到 Button 卡片中间。接入既有整行算法，让整张按钮卡作为单位；主栏手动布局改定位外层裁切容器，仍用原首卡、说明、结束按钮位置。首屏末位不得半卡；滚动中途保持自由滚动，不强制吸附。所有选项必须能完整滚达。
- 原因条旧“图标裁切”报告命名不准确。已实际看 BUILD-INVALID-1920x1080-125-night 原图，核 SVG：这是 notice-error 里的装饰竖条，x4..7、y12..36，非独立图标。通用上下12px九宫格把中段压成很短的残形（100% 单行时约1.5px）。仅此资源上下切片改8px，左右12px保持；实际竖条恢复为约7.5px及以上。圆角末端是否自然仍须新GPU目视，不能从切片数值判通过。
- MoneyLabel 的富文本铺满父框，忽略 Label 的内容留白。仅选择面板 Problems 开启新 opt-in `respect_content_margins`，rich 按现有 StyleBox 留白定位，缓存键包含留白；其他 MoneyLabel 仍保留原满框布局。颜色、原文字、金额、字号、原因判定均不改。

## 验证与失败保留

- stage2-probe 首次误读 layout_dlg.menu（真实字段 dmenu），脚本异常后未自行退出。保存原日志，经操作系统所需审批只终止已确认的本人 PID91410，退出143；没有触碰其他进程。r2修正字段继续。
- r2：540 checks / 8 failures。卡片首屏/末位、全卡可达、原因正文留白/高度均通过；失败仅执行者新设的“装饰条至少8px”试探阈值，100%实测7.5px。该阈值不来自用户设计规范，不能冒称产品不达标准。
- r3修正的是错误的测试对象：实际是竖条，不是8px图标，验证高度至少为宽度两倍，避免退化为短横划；不改本批产品代码。540 checks / 0 failures，exit0。几何详情 stage2-r3-geometry.json，含12组合主列表与草稿 top/middle/end、每个可见选择逐项完整滚达。
- r4对 FLOW-CANCEL-REPAIR 建立12组合：108 checks / 0 failures，exit0，但目标原因控件不可见，脚本提前return，geometry为空，实际未执行长原因检查。独审CP2-E01纠正：撤销先前“正文在内容框内且无纵向截断”的错误结论；保留原日志/脚本，不把跳过算覆盖。
- 本批需真实新截图和独立核阅后再验收。几何检查不能代替视觉结果；中途可能半卡是自由滚动观察，未隐藏为通过截图。

所有成功 headless 仍保留 macOS CA 读取环境错误，未修改权限/证书。旧独立视觉账和发布门槛不因此关闭。

## CP2-E01 补证（r5）

已撤销r4长原因结论。新增 stage2-probe-r5.gd / stage2-result-r5.json / stage2-r5-geometry.json / stage2-probe-r5.log：有效保存fixture（demo-8余额0），经正常建造选择与地图悬停handler令G1预览覆盖已占用格，真实生成“· 与已有设备 #2 重叠”与“· 金币不足，还差 360 金币”两条原因。12组合先断言目标实际可见且至少两行，然后核RichText内容框/高度与竖条退化；180 checks / 0 failures，12条非空geometry，exit0，4362ms。使用冻结wrap-r1-project（四个第二批文件与stage2相同），隔离scratch。此为有效测试状态+正常handler，非原生GUI操作，尚不代表任意未来原因长度。
