# UI S2 P2-02 fix2 非作者 PM 复验

日期：2026-10-27。结论：**needs-fix**。

原 P2-02“deferred 残留页头背景”的修复与定点视觉成立；但候选新增 **P2-03：正常页头路径反复产生 missing-meta 产品 ERROR，现有门禁未拦截、报告未披露**。因此不接受本候选为 S2 整体通过，不启动 S3/S4。P1=0；未关闭 P2=1；原 P3-03 参数文案已修，其他已知证据边界保留。

Codex 为非主要执行者 PM，未参与实现。主审独立读源码、日志、记录，重算封存与保护清单，亲自打开 24 张原始 PNG；按 code-review 技能由只读 Spec／Standards 代理分别复核规格和证据规范。未运行 Godot、runner、finalize，未改产品、素材、任务、旧报告或任何证据；只新增本报告，无本轮 commit／PR。最终接受仍待 OpenCode 统筹；不是作者自验，也不冒称盲审。

## 固定版本与路径

- R = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- P = `R/product/energy-factory-art-p2-r2`
- Q = `P/docs/verification/evidence/ui-remainder/run-20261026T163400Z-s2-fix2`
- M = 同级 `run-20261026T151619Z-s2-fix`；N = 同级 `run-20261026T142335Z-s2`。
- E/F = 同级 S1 `run-20261026T124045Z`／`run-20261026T131611Z-s1-fix`。
- 实测 HEAD／候选：`17c5c7596a0fc998ed4d3b2fc92f3771cc27410e`；父：`90e8fed0a27a30b4b7823ce9202658571ad59f44`。tracked clean。
- 规格：本轮用户要求、`R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md` 的 fix2 分派、前轮 `R/research/2026-10-26-UI-REMAINDER-S2-fix-pm-review.md`；输入报告及交接顶部 fix2 段。

提交相对父提交共 **12,649 路径**：Q 下 12,638 项（含 SHA256SUMS），另 11 项为 3 产品源码、1 runner、5 工具、报告及交接。提交包含继承 S2 WIP，不能把三份产品文件全称为 fix2 新改动。与 M/fix-03 受测快照比较，src 下仅 `ui_art.gd` 不同；本轮新增产品差异限于 optional_header。固定受测身份以 source-manifest 和当前字节一致性为准，而非运行时旧 HEAD 字段。

## P1／P2／P3 裁定

| 项目 | 裁定 |
|---|---|
| P1 | 无新增确定性 P1；未发现覆盖旧封存或保护区写入。 |
| 原 P2-02 | 背景归属、deferred 撤回、当前尺度重挂、往返与目标视觉均满足定点要求；原残留缺陷本身可关闭。 |
| **新 P2-03** | **未关闭：ui_art.gd:108、113 的缺失 metadata 读取产生普通 ERROR；job/final 只检测 SCRIPT ERROR，漏过新产品运行错误。必须修复后再交审。** |
| 原 P3-03 | 已关闭：报告说明 run-root 必传、attempt 有默认值，与工具一致。 |
| P3 保留边界 | import 的两条历史缺场景 ERROR 单独分类；header 展示夹具不代表完整正文／输入路线。无额外产品阻断与 P2 重复计数。 |

### 新 P2-03 的确定证据

`P/src/formal/ui/ui_art.gd:108`：

```gdscript
var owned: StyleBox = title.get_meta("ui_header_owned", null)
```

第 113 行同样读取可能不存在的 `ui_header_previous`。封存引擎实际在 key 不存在时输出：

```text
ERROR: The object does not have any 'meta' values with the key 'ui_header_owned'.
   at: get_meta (core/object/object.cpp:1053)
       [0] optional_header (res://src/formal/ui/ui_art.gd:108)
       [1] _ui_optional_title (res://src/formal/formal_main.gd:486)
```

previous 的回溯指向第 113 行。日志已证明这不是仅理论风险，也不只发生在独立 Label 测试；真实 FormalMain 调用与全套功能 job 均触发。首次挂载没有 owned，deferred 后又移除了 metadata，重复调用会再次报错；无原 local override 时 previous 也可能缺失。

主审对 stderr 按准确消息独立计数：

| 集合（不含 import） | 新 missing-meta ERROR | 说明 |
|---|---:|---|
| Q/fix-01/jobs/s2/stderr.txt | **147** | owned 138，previous 9 |
| Q/affected-02/jobs/*/stderr.txt | **656** | 七个受影响测试 job |
| Q/suite-final/jobs/*/stderr.txt | **1,274** | owned 1,109，previous 165；11 个测试 job，sale 无此错 |
| Q/negative-header/stderr.txt | 138 | 负控本身的目标断言另计，不能称此日志无 ERROR |
| Q/negative-save/stderr.txt | 147 | 与正向专项同类问题 |

suite 分项：art57、matrix168、ft03ui30、ft07ui576、help84、settings56、tutorial93、notify18、pages21、details3、sale0、matrix-shot168。

`docs/formal-art/ui_remainder_run.py:42–44` 只把 `SCRIPT ERROR` 纳入 script_errors 和 pass；`ui_s2_finalize.py:39–44` 使用该字段，所以本次 0 failures、exit0、no SCRIPT ERROR、final PASS 全可同时为真，而产品仍反复输出 ERROR。这不否定数字与封存真实性，但不能解释为运行无异常。报告第 19 行“无 SCRIPT ERROR”字面为真，顶部及交接没有披露新增普通产品 ERROR；应在同一 P2 中补门禁与说明。

另有 import 每次两条 `Cannot open file 'res://formal_main.tscn'`／`Failed loading resource`，旧 N/s2-final、N/suite-02 与新 Q/fix-01 的 import stderr 字节相同，SHA `be9176bfdda64482b780091a47ee28b880d893c97517f331e5f7ed33055cd56b`。这是已有隔离导入证据限制，**不混计为本次 metadata 回归，也不能用它为新增产品 ERROR 豁免**。

### 最小返修与复验范围

1. 仅保护上述两处读取：先判断 `has_meta()`，存在才读，否则赋 null；保留现有 owned/current/previous 的对象身份逻辑。不要通过关闭日志、预吞 ERROR 或把错误列入豁免来“修复”。
2. 正常挂载、首次 apply、repeated deferred、恢复原背景路径均要求无新的 missing-meta ERROR；runner／finalize 增加普通 ERROR 分类和失败条件，产品源码回溯的未解释 ERROR 不得通过。已有 import 两条须独立列数、说明限定，不能 blanket 忽略所有 ERROR。
3. 保留本次 72 条背景断言、原纹理／几何／所有权测试及两负控；补门禁负控，证明注入该产品 ERROR 即使断言 failures=0、exit0，也会阻断最终通过。
4. 新独立 run，先专项及受影响测试，再交新最终 12 job；保留 Q 及旧 N/M/E/F、失败、中断与负控。源变更后不能拿本 Q 作为修后候选的完整运行证据。不需要重新设计皮肤，不改产品业务、字号／行高／动态文字／经济／五 JSON／schema／save store／设置持久化；不扩大到 S3/S4。

本报告只给出修复范围，没有实施或修改任务状态。

## 原 P2-02 修复核对

**已验证源码行为正确，除上述新增 ERROR：**

- `ui_art.gd:108–119` 用 owned 与当前 local StyleBox 的实际对象身份比较；只有当前 override 仍是助手自己的对象时才撤回。previous 存在则恢复该原 local override，否则移除 local override、回到当前 Theme 继承。
- 外部调用方中途替换了背景时，deferred 不删除外部替换；清除助手 metadata，后续 applied 重新捕获当前外部背景。
- 第 122–129 行 applied 按当前 s 取得 page-header StyleBox，设置新的 owned；旧 original 在正常重复 apply／跨尺度 apply 时不会被自身背景覆盖。
- 无 Title.text、font、custom_minimum_size、顺序、父节点或尺寸 setter 新增；没有改原 24*s 高度门。Title 身份与布局契约由下述真实挂载断言补证。
- 无原 local override时恢复 Theme，而非缓存旧 Theme 对象，可随当前尺度主题生效。现有三面板实际继承为 StyleBoxEmpty。

**72 记录与 72 图已机械复核，不等于 72 图全部目视：**

`ft10_ui_s2_runner.gd:93–155` 每个启动尺度挂载真实 FormalMain 的 SP／TP／HP，序列为 `start,start,100,125,125,150,150,100`。三个 start × 8 步 × 3 面板 = 72。三个启动尺度各自每个面板的 Title instance 全程一致；记录全部 visible=true，72 个对应 PNG 均存在。

| 当前尺度 | 条数 | status／实际背景 | local override |
|---|---:|---|---|
| 100 | 24 | applied／StyleBoxTexture | true |
| 125 | 24 | deferred／StyleBoxEmpty | false |
| 150 | 24 | deferred／StyleBoxEmpty | false |

第 107 行检查 identity/text/parent/index/minimum，第 123–125 行检查重复调用前后 font/line-height/height 及实际背景不变；第 127 行核 Title 在可见 overlay.box 内。第 84–91 行按当前尺度核纹理身份、96×48*s 尺寸、32/12/12/12 切片、36/0/12/0 内容边距。100% 的实际 Title 高度记录有 24/29/35，150% 有 34/35；这里的“不改变高度”是同尺度 helper 调用前后相等，不伪称所有 100% 记录都高 24，或跨尺度几何完全相同。

fresh 短 Label 无 override；另有自定义 local StyleBoxFlat 在多尺度 apply→defer 后恢复、重复 defer、外部中途 replacement 保留、reapply 后再次恢复 replacement。这些是独立样本断言，与真实三面板继承空背景的 72 条记录分开。

**negative-header 有效但日志不干净。** 独立 runtime 只把 `owned != null and current == owned` 改为 false，保留其他代码。2261 checks／135 failures、exit1，无 SCRIPT ERROR；失败精确为：

- deferred removes owned normal override：36；
- deferred actual inherited background：36；
- deferred no page-header texture：36；
- original override restored：24；
- foreign replacement restored after reapply：3。

共 135，正好命中缺清理／恢复路径；不是超时或无 result 假杀。其 138 条 missing-meta ERROR 另列，不能把有效负控等同无产品错误。

## 新回归、计数归一化与完整性

| 集合 | 封存结果 | 复核意见 |
|---|---|---|
| fix-01 | 2521／0，exit0 | 数字、argv/test/source/result SHA 链成立；含 147 产品 ERROR，不能整体通过。 |
| affected-02 | 8557／0，七测试 job | settings143、tutorial224、help660、art343、matrix3405、ft03ui199、matrix-shot3583；含 656 产品 ERROR。 |
| suite-final | 28625／0，全十二测试 job | art343、matrix3405、ft03ui199、ft07ui19504、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583；含 1274 产品 ERROR。 |
| negative-save | 2261 checks／6 failures，exit1 | 三尺度 halted 的 symbol 与 exact texture 各一条，6 条目标被杀；非六种保存状态。 |
| affected-01 | 外层中断，不完整 | 保留 import/settings 结果、tutorial argv；缺 tutorial exit/result 和最终 final，未计入成功 attempt_gates。不能当成正常退出或已完成。 |

成功 job 确为 exit0、无 timeout／SCRIPT ERROR；import 单列，不计十二测试 job。三成功 attempt 的来源与结果链独立审查一致；没有用旧完整 suite 替代本次新 suite。此前稳定信息页与保存成功勾正反切换的限定继续保留，不因本次定点复验扩称真实磁盘故障／经济全链。

### ft07ui 19,534→19,504

独立从 N/suite-02 与 Q/suite-final 的原始 result 重算，以案例 id 和将 `/key-数字` 归一为 `/key-N` 后的名称比较：

- 唯一断言 **3499→3499**，缺失 0、新增 0；
- 80 个重复计数项变化，全部 E02 NAV-05，净差 **−30**；
- 逐项变化与 `Q/normalized-count-audit.json` 一致；
- 旧 runtime、新 runtime、当前 ft07_ui_runner 的测试字节 SHA 相同。

因此没有“删掉 30 条断言”证据；不能仅凭总数降低判回归。时序造成 observer/baseline 重复检查次数变化是合理推断，报告已经以推断表述，不将它冒充精确调度因果证明。该计数结论不抵消新 ERROR。

### 独立重算

- **Q/SHA256SUMS 12637／12637 全匹配**；按工具声明排除 .godot/home/scratch/__pycache__ 后，实际成员与封存路径集合相等，0 漏项／0 多项。final 在 seal 前写入；seal 自身不递归封入。
- fix-01、affected-02、suite-final 各 **1973** 项 source-manifest，runtime 与当前 P 逐项 SHA 全匹配。tracked clean；候选为固定 17c5c759。
- 218 个成功 PNG 实际 SHA 全与 screenshots.json 相符；专项 130 图含 72 页头，130 条 shot records 全 arrived=true、synced=true、waited=0。218=专项130+suite88，不混入 affected／中断图。
- protected before/after **1631** 普通文件清单相同，当前全量重算无差异。
- old-evidence before/after **248098** 普通文件清单相同，当前全量重算无差异；另扫描路径集合：0 新增／0 删除。包括旧 N/M/E/F、旧 FT10 clean/P2/P2b/mutations 等清单内普通证据；旧 blocked checkpoint 保留，未见历史重写。
- 旧失败／中断均保留，包括 N 的 s2-01／suite-01、M 的 fix-01／fix-02、本 Q 的 affected-01。素材源 273 项 guard 结论及保护范围维持，未扩大成本轮素材权利／整包艺术质量复审。
- symlink 身份／目标未完整审计，普通文件全量匹配不外推该范围。

## 主审实际目视与签认边界

本轮逐张打开 **24 张 Q/fix-01 页头 PNG**，均为 1280×720：

1. 三面板各 start100 的 step0/3/5/7：100→125→150→100，12 张；
2. 三面板各 start125 step0 与 start150 step0，6 张；
3. 三面板各 start100 step4/6，重复 deferred，6 张。

实际文件及完整 SHA 在末尾列出。其余 48 张页头图、218 图中的其他图只作机械校验，未计入主审目视；未借前轮看图数量累加。

**目标视觉限定通过：**100% 有蓝灰页头背景及左短金饰线；125/150% 页头背景撤回，标题恢复在面板原背景上；返回100%重新出现。标题中文完整、无顶边或右边裁切，字体随尺度变化，没有为了塞入背景缩字；重复 deferred 未见旧背景复现。外层弹窗左侧竖金线是原 dialog 装饰，不能误认成页头残留。

**不能据此签整页：**runner 第 126–131 行以 show()/hide() 展示，未走各面板 open()/refresh() 全流程。Tutorial／Help 正文在这些图中未填全；Settings 在 start100→125/150 的截图仍保留“当前界面100%”及选中100%文字；背景 HUD 还可见前一显示夹具的 blocked。源码中 Settings.open:143、Tutorial.open:205、Help.open:185 才会刷新状态／正文／适配，因此本组图只证明页头样式、文字与容器，不是正文状态正确或真实点击路径证据。这一限制不否定目标页头，也不新增“产品空白页”误报；完整页面回归与本轮 header 探针须分开。

S3/S4、46 件全接、Windows/native、物理 DPI、跨字体、长文字/root_tag、性能、全部主题与1920视觉、真实输入仍未验。既有历史裁切、F03–F06 fallback、F02 业务限定不因本报告消失。结论仅针对本次固定候选，不关闭 FT-10／M2。

## Standards

最终独立只读复核：来源链、计数归一化、中断保留、提交范围成立，原 P3 参数文案已修。但 run.py 与 finalize 仅检测 SCRIPT ERROR，漏过本次普通产品 ERROR，报告未分类披露；按锁定规范第19节验证充分性、第23节异常／未验透明要求，在同一 P2-03 补门禁与文档。历史 import 两条与新增产品错误严格分开。该轴 1 条 P2 级证据门问题，不与 Spec 的同根问题累计成两个独立缺陷。

## Spec

原 P2-02 生命周期实现及72条测试满足请求；实际图像支持目标背景撤回／恢复。但新读 metadata 的正常路径产生确定的产品 ERROR，要求两处 has_meta 防护并补无此 ERROR 的运行门。该轴 1 条 P2 产品缺陷；不扩大到重新接线或重审整批。

两轴最严重均为同一新 P2-03。**原背景修复可接受，当前交付整体 needs-fix。**

## 关键文件与证据 SHA-256

以下 P/Q 为上文绝对根定义。SHA 均本轮独立计算。

| 文件 | SHA-256 |
|---|---|
| P/src/formal/ui/ui_art.gd | b9e39aacaed9110aae526b130acf85f79a834d6d3d1d5a500e0fabdb8b7e8ea2 |
| P/tests/formal/ft10_ui_s2_runner.gd | 46a18fa51924845714d4fcd10e010bd146198a080d91f60c75839d1a7efe2353 |
| P/docs/formal-art/ui_remainder_run.py | de2b77128a772f76f343d76a265c29e6355a06daef25ac283655d0cf011f7b5c |
| P/docs/formal-art/ui_s2_finalize.py | 2a20c6f0c603b6fc2262524661b60d843af8a0727eedf872947b947787410120 |
| P/docs/verification/FT10-UI-REMAINDER-integration.md | 3da42fe917be138339bff597450006daf472e397ba7ddfd7ed06decbb585a52e |
| P/docs/handoff/handoff-ui-remainder-integration-20261026.md | 4daaa145d227b51837d18548343fa4b1b1b3208c61e6d819f4a6fb23ed541acb |
| Q/SHA256SUMS | faa06c5226648bb01f0fa50c4967c41f7bbc7991e363bceaff86cf4d8422f5dc |
| Q/final-integrity.json | ee0870f6a824655475f741a7adccab354854a18b21091fef1038ab144b82c7bd |
| Q/fix-01/source-manifest.json | 6019bdae9103d9789aa64d9969275145b5836a5966f6662c2aac56669a5966be |
| Q/fix-01/jobs/s2/s2-records.json | 09beec53db793318166af87c46aa5b82a16a29e8b0681ce31ecfab4b15d9150c |
| Q/fix-01/jobs/s2/stderr.txt | 14ed6267a31666ba744756f500e02d7b51d4f40c3448cee10a31be546f92ddd6 |
| Q/suite-final/jobs/ft07ui/stderr.txt | 54bd86266691d5f18da3351ad566bf26b542dbce17ab79e657456ad9d2013303 |
| Q/suite-final/jobs/ft07ui/result.json | 9e36ef5b8f21beb507d93f1a51e868586767ee8d48f72a336d9d6ee04d323d59 |
| Q/normalized-count-audit.json | a7f907ce83a3c404374e757850c7a26e65b96611254c96722b29a57514194a09 |
| Q/source-and-count-audit.json | c9d1afec2cd85d6720238f5818c430c0d456aa5af9b4399be5f41e91832d243f |
| Q/negative-header/result.json | 9c83ddf3dfa02a423dfc2b614ba9678070fd04c398cf0943443f10fae6cc0c2f |
| Q/negative-header/exit.json | 404af8deab6a48b746ba7e21145f6e978cf4a57baa0653e39e990e988ee5b7fb |
| Q/negative-save/result.json | cb853bad03d533c3ebaf5bdec9bf918aafea52e745fb17f814b160844162b344 |
| Q/execution-notes.md | 321fa149f34426ff6c57f1bbbe85d30533122dea4399a590a072375d12ef43bc |

## 实际打开图像清单

以下相对目录统一为 `Q/fix-01/jobs/s2/screens/`。仅这 24 张计入主审实际目视。

| 文件 | SHA-256 |
|---|---|
| header-start100-step0-100-SettingsPanel.png | b00e1d0c1248430abf4a2696b66ca42d53e65984d3847680ce048a34f539b82a |
| header-start100-step3-125-SettingsPanel.png | 8733faec0b57f993d19994f2e5dccad66b4f8de656ea55c1e130e7338627bb7c |
| header-start100-step5-150-SettingsPanel.png | 257d4e8c4fdb2fb30bbf7b5dec342961410c1447f12c5f38877a1a17336baa65 |
| header-start100-step7-100-SettingsPanel.png | df6a8862c1aa80bf63c0481640db1f4ed36d58a7e75218c464e84e48ad304c24 |
| header-start100-step0-100-TutorialPanel.png | a352f92e0636b605cfbeac74139efaa6154d3b246e56cf339134282642ad95d9 |
| header-start100-step3-125-TutorialPanel.png | 33c397fa8a54782c9c967ffed188edc37f6050036ebf90b9dc342c1dbd74da8d |
| header-start100-step5-150-TutorialPanel.png | b78d03bf3989af659882afa0127ed3e667cb884f52725ee020b6f75bbf7438d8 |
| header-start100-step7-100-TutorialPanel.png | a352f92e0636b605cfbeac74139efaa6154d3b246e56cf339134282642ad95d9 |
| header-start100-step0-100-HelpPanel.png | 9cd6e8b2b9244fa75c74737df906c13f4815a23316ebffac72722e418f3202df |
| header-start100-step3-125-HelpPanel.png | f12278282ee083692641ea86d2946bba5d5d98ba990dc229edb648279388e717 |
| header-start100-step5-150-HelpPanel.png | 7c85d438239f21d90fddfb070f3ddf570c6461a3f2700a61071e5779d2fb9515 |
| header-start100-step7-100-HelpPanel.png | a2fce611def7774b5c6cbf741a4a7a70e7d0823c6a0f95319cf150337ce23f97 |
| header-start125-step0-125-SettingsPanel.png | 9031a2908eaff75120130b60ba26d437eda34c6881b90e07166d7fb02a4eda36 |
| header-start125-step0-125-TutorialPanel.png | 33c397fa8a54782c9c967ffed188edc37f6050036ebf90b9dc342c1dbd74da8d |
| header-start125-step0-125-HelpPanel.png | f12278282ee083692641ea86d2946bba5d5d98ba990dc229edb648279388e717 |
| header-start150-step0-150-SettingsPanel.png | f71e60d8caf97921560e3de29c62601acb0cdec710b62a63066bda17a04614d3 |
| header-start150-step0-150-TutorialPanel.png | b78d03bf3989af659882afa0127ed3e667cb884f52725ee020b6f75bbf7438d8 |
| header-start150-step0-150-HelpPanel.png | 7c85d438239f21d90fddfb070f3ddf570c6461a3f2700a61071e5779d2fb9515 |
| header-start100-step4-125-SettingsPanel.png | 8733faec0b57f993d19994f2e5dccad66b4f8de656ea55c1e130e7338627bb7c |
| header-start100-step4-125-TutorialPanel.png | 33c397fa8a54782c9c967ffed188edc37f6050036ebf90b9dc342c1dbd74da8d |
| header-start100-step4-125-HelpPanel.png | f12278282ee083692641ea86d2946bba5d5d98ba990dc229edb648279388e717 |
| header-start100-step6-150-SettingsPanel.png | 257d4e8c4fdb2fb30bbf7b5dec342961410c1447f12c5f38877a1a17336baa65 |
| header-start100-step6-150-TutorialPanel.png | b78d03bf3989af659882afa0127ed3e667cb884f52725ee020b6f75bbf7438d8 |
| header-start100-step6-150-HelpPanel.png | 7c85d438239f21d90fddfb070f3ddf570c6461a3f2700a61071e5779d2fb9515 |


