# 第三、四批独立源码与证据审查

2026-11-15，审查者 acceptance_audit，未参与产品实现。范围为冻结 stage3-project / stage4-project；未改产品、未运行 GUI，不混后续 E2 或几何候选。

**结论：未发现本批必须返修的源码缺陷，可继续独立视觉验收。** 必须保留两个未完成范围：NOTICE 实际悬停弹窗完整可读的 GPU/原生证据；LAY 完整图例与 DEV 固定操作的当前50条几何失败。本批“意义仍可辨”的短图例断言不能用于关闭完整图例要求。

## 第三批

`field_view.gd:_mark_rect` 从原绘制公式提取，不改变原半径、格交集、边缘clamp或合法集合。标签避让取全部实际绘制圆的外扩4px，包含邻格和边界clamp；此新全圆规则仅在layout的 toolbar_tag_enabled 下启用。主地图不被暗中改为无标签fallback。selection_model 每帧重建，preview_frame 每帧重建/清空，避免残留 tag_fallback。

G1三候选都无空间时，原标签全文传到既有CenterTitle，字体取与地图绘制相同的默认Font、字号LABEL_FS=13；清空恢复原粗体标题与round(14×scale)，主题刷新后再refresh。通过CONNECT_DEFERRED从draw通知，只有fallback文字变化才emit，不在draw期间同步改布局。未改选中设备、朝向、合法格、命中或移动规则。该通过范围针对当前G1标签三候选和现有主体交互，不能扩写为所有未来对象注记都已审过。

Backdrop由半透明黑改为不透明R3.C_BG，在全屏布局模态中覆盖外侧12px区域，消除底层状态字透出；其本身仍全窗STOP，未解除模态阻挡。12px是内部面板几何，不意味着必须让下层文字透出。Esc退出建造/取消移动、正常关闭均由原handler保留。颜色实际观感仍须看GPU。

独立核三文件清单SHA与对应冻结副本：一致。逐条重算第三批r4 576/0、主地图回归247/0；240例矩阵0圆碰撞、144个fallback与标题全文匹配。读基线比较中的合法格和绘制圆相等结果，并抽源码确认公式等价。旧184个冲突不是简单隐藏✓后通过。r4只断言图例以“✓ 可规划”或“先选建筑”开头，故它只证最低可辨内容，**不证明完整资金/科技/土地语义常显**。

## 第四批

NOTICE仅将autowrap关闭、clip开启，初始和退出高缩放的max_lines统一为1，原字号/ellipsis/鼠标模式保留。`_refresh` 仍把 notice 原文同时赋给text与tooltip；未删字、未改通知来源/历史、未加自动弹窗或新存档字段。由于完整信息依赖既有tooltip，不可以只凭字符串相等称实际弹窗已验收；当前批次明确留下该限制，未新增键盘入口也未声称新增。

已交48组目标都先检查可见非空，然后才测单行、原文、tooltip、栏高与字体容纳；raw672/0、12槽matrix3393/0与汇总一致。未检出0目标跳过掩盖。

独立补测 `checkpoint34-probe.gd` / `checkpoint34-probe-result.json` / rows、execution、日志：Godot headless实际exit0，67 checks/0 failures。同一EXP-03实例经原设置handler按100→150→125→100切换，每次更新为当前、超长压力串、短提示；全文和tooltip同步，始终1可见行且状态栏等于锁定高度。没有退出高缩放又回两行的回退。超长字符串是显示压力测试，不冒称实际游玩事件。

## 范围与后续

当前 geometry-current-result.json 的2129/50已逐条核实；50不是旧字体失败直接搬运。具体两行头与动作条候选另见 geometry-candidate-review.md，不能由第三批通过顺便自批。NOTICE真正悬停全文/鼠标可达，Backdrop外边缘和fallback字体视觉，需要独立新渲染核阅。

所有原失败记录保留。日志含既有macOS CA错误；正常exit不代表无ERROR。机器核对见 checkpoint34-verification.json；无commit/PR/外部写入。
