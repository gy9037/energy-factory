# FT10 UI remainder · S0/S1 执行报告

## 当前：S4 P2-01 补证 review 候选（2026-10-27）

依据 `R/research/2026-10-27-UI-REMAINDER-S4-pm-review.md` needs-fix，仅补两种 notice 的直接消费者证明。新执行会话 OpenCode `concertcalendar/gpt-6-astra`，session ID 工具未暴露；基线 `afb8496d5d832ee5309bd1eec5ac07148c6869a6`，分支 `feature/ui-remainder-integration`，开工 tracked clean。21:35:25Z 开始，23:05:25Z 检查点、23:35:25Z 上限；本片在检查点前完成。执行者提交 review，不自验关闭 P2-01/S4。

### 实际补证

新根 **`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-remainder/run-20261026T213525Z-s4-fix`**（以下 N）；旧 V 及 S1/S2/S3/Q/N/M/E/F 全保留。产品 `src/assets/content/scenes/project.godot` 相对 afb8496d 零差异；三个成功 attempt 的 source manifest 同时核当前产品、隔离 runtime 与 V 产品基线。

新增 `tests/formal/ft10_ui_notice_runner.gd`，复用原十二槽工具但覆盖自己的四场景；运行入口仅增加 `notice-` 路由，新增 `ui_notice_closeout.py`，无旧测试删改。12 槽为 1280×720/1920×1080 ×100/125/150 ×day/night，共 **48 条唯一消费者记录／48 张一一对应原 PNG**：

- TutorialEntry：真实新档 boot 显示，实际 `panel` 为 notice-info；未强改 visible 或挂测试 StyleBox。
- ReadOnlyBar：真实 WorldStore 持有 writer lock，另一真实 FormalMain boot 得到 readonly；另测无档 lock-conflict 的 blocked 分支。readonly 通过真实设置按钮信号应用尺度/主题；无档 blocked 页按产品契约不开放设置，使用正式 `--ui-scale`/`--theme` 启动参数并断言设置不打开。
- SelectionPanel/Warn：真实 G1 菜单 pressed → 建造预览 → 产品计算无相邻散热警告，滚动真实详情区到完整警告可见；原全文精确比对 `NO_COOLER_WARN`，Esc 退出预览。仅准备隔离空世界，并未调用 show_info 人工填文字。

`N/asset-consumers.json` 将每条实际绝对节点路径、visible/in-tree、StyleBox 类型/实例、实际纹理实例与缓存身份、源/产品 SHA、源尺寸、纹理尺寸、四边切片/content margin、节点与文字 rect、原动态文字、焦点/mouse 属性、裁剪祖先及同步 PNG SHA 关联。两类实际均为 StyleBoxTexture，切片 12×scale、content margin 全0；原 Label IGNORE、消费者 FOCUS_NONE，PanelContainer 原 mouse filter 如实保留，不能把容纳按钮的原面板称为新 IGNORE 装饰。真实 SubViewport 鼠标点击提示文字保持焦点且不打开模态，世界/seq/save树前后48组一致；只读 boot 另核持锁者文件未改。地图≥400×300、底栏与通知文字/按钮无越窗或最小尺寸裁剪断言通过。该点击不触发教程开始/接管这些写操作；原教程/保存动作回归另提供。

### 新跑、引用与封存

| 新 attempt | checks / failures | 内容 |
|---|---:|---|
| notice-03 | 2163 / 0 | 12×4 真实消费者、设置/Esc/只读/save 隔离 |
| related-settings-modal | 8557 / 0 | settings143/tutorial224/help660/art343/matrix3405/ft03ui199/matrix-shot3583 |
| related-save | 2521 / 0 | S2 保存状态/页头/信息页专项 |

成功测试均 exit0、无 timeout/SCRIPT ERROR、普通 ERROR0；每次 import 两条既有精确缺场景 ERROR 单列。argv 固定真实 runner 路径、engine/test/source SHA；继承 `_finish` 的 result.runner 仍写 ft10_s_runner，实际执行身份以 argv.test_sha256/source manifest 为准，不冒称执行的是 settings 测试。**没有重跑完整 suite 或九负控**：只引用 V/suite-final 28485/0 与 V/negative-results.json；产品字节不变与引用 SHA 见 `referenced-baseline.json`，旧失败/负控未覆盖。

最终新跑 **266 PNG**＝48 notice＋88 matrix＋130 S2，机械非空/尺寸/SHA 已核。`visual-index.html` 展示48张定点原图及节点/原文，完整其他原图清单在 screenshots.json。作者尝试读取1280@150 night selection PNG，被模型不支持图像输入拒绝，**目视未验，交非作者 PM**；不声称文字视觉/字体无缺字或全部像素正确。

失败完整保留：notice-01 2271/102、24 SCRIPT ERROR（测试错误地对 blocked 空 world 调用 Codec；误套有档设置期望；U3非产热机型）；notice-02 2163/36（仍用U3，warning自然为空）；notice-03 改测试为G1后通过。没有发现并修复产品缺陷，不把这些失败当通过证据。

保护普通 **1631/1631**、旧证据 **379095/379095** 前后0改/增/删，含 V 全根；源素材273不变。新 final 先写后 seal，**10652/10652** 成员及集合重算匹配，SHA256SUMS=`71b03b173db885b00fb1a86557ccb95d9bc7b698aa4daa796561bb04430b7872`。排除 `.godot/home/scratch/__pycache__` 与既有约定一致；symlink身份未审。根已封存，禁止追加。

下一步 PM 定点非作者复验两种纹理/48原图/真实锁与预览路径，再由统筹终验。仅提交 review 候选；无 push/PR/merge。chevron未接、设备既有缺字及其他P3保留，S5/Windows/物理DPI/性能未做；不关闭FT-10/M2。下方S4首次候选与历史记录保持原貌。

## 当前：S4 review 候选（2026-10-27；待非作者 PM 视觉/技术复核）

本轮仅执行者验证，不自验关闭。用户授权新S4会话，OpenCode `concertcalendar/gpt-6-astra`，工具未暴露session ID；起点`bf808028f1a4b19c54b0e152195282f888796832`、`feature/ui-remainder-integration`、tracked clean。S1/S2/S3已由R acceptance限定接受，下方待审文字为历史。20:04:52Z开始，21:34:52Z检查点、23:04:52Z硬上限；21:05Z前回归/封存完成，未到检查点。

### 改动及范围

- 产品src/assets/content/project.godot本轮未改。新增`tests/formal/ft10_ui_s4_runner.gd`继承原12槽完整行为矩阵，补每槽49页/状态；`ui_remainder_run.py`为`s4-` attempt选择新runner；新增`ui_s4_negative.py`、`ui_s4_closeout.py`，更新报告/handoff。
- 新证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4-r2`。
- 1280×720/1920×1080 ×100/125/150 ×day/night，通过真实设置按钮信号生效。每槽包含HUD选择、建造选中、四信息页顶/底、设置/Tab焦点、教程四态/复看底部、H01–H14顶/底、混合通知、保存历史、确认/帮助覆盖/单次Esc、恢复结果叠层。信息页等待真实250ms及dirty/region队列清空；世界/seq/save树与设置无持久化断言保持。
- 截图是Godot原生SubViewport，不是HTML合成或物理1920/DPI验收；每记录包含请求/生效尺度主题、viewport、物理窗口与系统DPI。混合通知/教程状态是显示夹具；真实持久后通知契约由原K4f137回归提供，不混称新端到端保存实验。

### 实际结果与封存

| 新attempt | checks/failures | 结果 |
|---|---|---|
| s4-final | 5743/0 | 原矩阵＋每槽49条新增页/状态 |
| suite-final 全12job | 28485/0 | art343/matrix3405/ft03ui199/ft07ui19364/help660/settings143/tutorial224/notify137/pages52/details56/sale319/matrix-shot3583 |
| s2-regression | 2521/0 | SaveState全部分支、稳定信息页、页头生命周期 |
| s3-final | 1781/0 | 教程四态/已读/帮助/混合通知/历史 |

所有最终测试exit0、无timeout/SCRIPT ERROR、普通ERROR=0；四import各两条既有精确缺场景ERROR单列。ft07ui同测试字节，19479→19364；归一化3499唯一断言全保留，无缺失/新增，见`count-audit.json`，重复次数差异不当删除断言。

**942张最终PNG**机械非空且逐图SHA/尺寸已核：S4 676（继承矩阵88＋新增588）、原suite88、S2 130、S3 48。新增588＝12×49，逐槽必需12类页面门全部满足。`visual-index.html`链接原分辨率PNG及S2/S3补证；`s4-final/jobs/s4/s4-coverage.json`含节点纹理身份/焦点/几何记录，`coverage-audit.json`核页集合。作者尝试读H03图，模型明确不支持图像输入，**目视未验；所有图供非作者PM逐槽复核，不以机械PASS代替视觉接受**。

9负控：错切36、装饰抢焦点276、保存错勾6、页头残留135、pending错勾18、帮助未读错勾99、混合通知漏教程图6，均exit1/ERROR0且必须匹配目标失败；缺图/错SHA由导入器非零及具体资产名拒绝。`negative-results.json`和各argv/变异前后SHA/raw结果保留。

**46项消费者审计**见`asset-consumers.md/json`，逐项源/产品SHA、尺寸、切片、节点属性与截图位置；41项由S4可见节点扫描观察，warning/error两项由本轮S2真实SaveState纹理断言/截图补充。按钮态记录明确是可见消费者已安装样式，不冒称每态均实际绘制。**显式blocked三项**：`efui-icon-chevron`仅导入无产品消费者；`efui-notice-info`/`efui-notice-warning`有产品接线但缺本轮扫描的直接纹理—截图证明。另保留125/150三Title deferred、IS可选页头未接、紧凑HUD重复图标省略。不称46/46全部接入。

保护普通1631/1631、旧证据332276/332276（含旧S1/S2/S3/Q/N/M/E/F及本轮首次超时基线目录）0改/增/删，素材273/273、导入器46/0。四final source1975项与runtime/当前产品一致。final先写后seal：**26138成员**，SHA256SUMS=`704d103a1cf0dfbf0a07979d2cf49125b6f77fab20f219cfca813480e39abc97`。范围排除隔离home/scratch/.godot缓存，与旧约定一致；symlink身份未审。

### 失败、边界与交接

首次`run-20261026T200452Z-s4`基线扫描被外层120s超时中断，仅两快照，保留不续写；r2完整重建。`s4-01`5947/50失败保留：48条新测试误认返回焦点应为画布，实际产品`formal_main.gd:811–814`恢复对应导航入口，修测试为精确入口；2条无设备上下文H03@150加入NEED_DEVICE提示导致正文需滚动，新增顶/底图及末端可达断言；原选中设备矩阵全文可见断言未改。无产品修复、无业务缺陷发现。closeout初用python3缺Pillow，未写产物；改`uv run --with pillow python -B ...`成功。

状态review；机械final.pass仅运行/证据门，不包含视觉或blocked资产关闭。P1/P2由非作者PM判定；当前未验为视觉、上述3项覆盖缺口、全部按钮态实际绘制、Windows/物理DPI/字体/极长数据/性能/首次玩家/发行。S4不等于M2或FT-10整体通过。提交review候选SHA由任务/最终消息记录，不push/PR/merge；下一步PM读取原图、消费者blocked和raw，统筹后终验。

## 当前：S3 review 候选（2026-10-27；S4 未开始）

**仅执行者交付，待 Codex PM 首验→统筹终验。** 用户本会话明确仅S3并要求commit；基线`b166f655a46009dae6349bf0606c71122ce79a7f`，分支`feature/ui-remainder-integration`，开工tracked clean。执行者OpenCode `concertcalendar/gpt-6-astra`新执行会话，session ID工具未暴露，未借用S2身份。18:52:01Z开工，20:22:01Z检查点、21:52:01Z硬上限；全部回归与封存在检查点前完成。下方S2 fix3 review是历史，S2已经R统筹02:46限定接受。

### 实际改动与映射

- `ui_art.gd`提取`label_symbol`以支持已有`step-*`资产；`label_icon`保原接口/metadata/纹理/几何契约，普通ERROR门及optional_header不改。
- 设置`SessionNote`接settings；教程Status接tutorial，八步依原completed→skipped→recommended→pending顺序显示check/三step图，`ok=false`清空，复看与帮助已读同步，Result仅info不猜成功。待保存/导览已阅等原生文案保留。
- 帮助SeenState用help/check，缺进度清图；14正文、标记已阅读、焦点/锚点仍原逻辑。三Title几何与S2页头门不动；类型图落现有说明区，不为页头增高。主HUD入口保持文字避免挤地图。
- CompletionToast增加两个IGNORE/FOCUS_NONE装饰：achievement与tutorial依既有两个数组独立显示，混合批次两图并存、原全文不拆。History Title接notifications，Info仅两保存数组均空时empty，否则notifications。历史仍只读saved_history，知晓仍只关闭。
- 首轮在1280@150产生9条几何失败：教程5个定位不可见、帮助H03正文少12px。取消冗余帮助TopicTitle图，将类型保在SeenState；教程body/ReviewBox局部separation=0恢复预算，未改字体、正文、业务或旧断言。

### 固定运行与证据

新根绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-remainder/run-20261026T185201Z-s3`。

| attempt | checks / failures | 说明 |
|---|---|---|
| s3-final | 1781 / 0 | 三尺度、8步四态/优先级/不可用往返、复看/已读/结果、14帮助主题正反、混合通知、历史空↔非空、缩放往返、world/seq/save-root不变 |
| s2-regression | 2521 / 0 | 保存成功勾全分支、信息页、页头生命周期无回归 |
| suite-final | 28600 / 0 | art343/matrix3405/ft03ui199/ft07ui19479/h660/s143/t1b224/k4f137/pages52/details56/sale319/matrix-shot3583 |
| affected-02 | 8557 / 0 | 局部修复后七job通过；追加S3测试前的快照 |

全部最终测试job exit0/no timeout/no SCRIPT ERROR/普通ERROR0；各import有两条既有精确缺场景ERROR单列。ft07测试字节相同，19539→19479仅重复E02 NAV-05计数变化；归一化唯一断言3499/3499，无缺失/新增，见count-audit.json（时序解释为推断）。每job argv/engine/test/source SHA、隔离HOME/XDG、日志/exit/result保留；三final source各1974项与runtime/产品一致。

四负控：pending错check18、未读错check99、混合教程图隐藏6、保存错勾6，exit1、目标断言命中、ERROR0。首个负控工具漏复制隔离导入cache产生17808资源ERROR，明确INVALID原样保留；修复工具后另建-r2，未把错误噪声算杀死。旧suite-01失败、早期s3-01及全部旧run不覆盖。

266最终PNG（S3 48＋S2 130＋矩阵88），逐图SHA/尺寸/机械非空已核；尝试两PNG输入被模型能力拒绝，**视觉未验**，不可称全108页/S4目视。asset-usage.json列46项源/产品SHA与继承/S3落点，不把每候选位置都说成已接。测试中的教程view/保存历史数组为显示夹具，真实持久后通知行为由原k4f137回归覆盖。

保护普通文件1631/1631、旧证据291195/291195零改/增/删，素材273/273、导入器46/0；symlink身份未审。final先写后seal：**23128/23128**重算匹配，SHA256SUMS=`581a3e4ff00047de6c371ee6524d55b83aa290c1cbf1efcea17422f39dba0e44`。封存包括失败与无效负控，不含隔离home/scratch/.godot缓存，范围同既有规则。

### 交付边界与下一步

当前无已知阻塞机械失败；P1/P2由非作者审查判断，不自验关闭。未验：新图目视、S4全108页、Windows/物理DPI/字体/长文字/性能/首次玩家；Title deferred落点与紧凑HUD纯文字维持显式边界。经济/五JSON/schema/session/save store/B04/旧菜单/场地图0 diff；设置仅会话。提交S3 review候选，精确SHA在任务/最终消息，避免自引用；无push/PR/merge。PM优先看1280@150 tutorial-locate/help、混合通知/历史及负控；本执行者到review停止。

## 当前：S2 P2-03 fix3 review（2026-10-27）

PM fix2复验needs-fix已读：上轮Q普通missing-meta ERROR确为147/656/1274条，被SCRIPT ERROR-only门漏过；下方fix2“机械通过”是当时历史，不能解释为无产品异常或验收通过。本轮产品仅两处get_meta改为has_meta存在才读、否则null；原对象身份/恢复逻辑与Title字号/行高/文字/顺序/高度门不变。

起点`17c5c7596a0fc998ed4d3b2fc92f3771cc27410e`，分支feature/ui-remainder-integration，执行者OpenCode `concertcalendar/gpt-6-astra` / `term_fc70d219-b063-4a0b-8a13-63267f5ac42c`。新根 `P/docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3`；18:06:14Z开始，19:06:14Z检查点、20:06:14Z硬上限，完成即停review。

**错误门：**新增共享`ui_error_gate.py`分类stdout/stderr全部ERROR；每job保留errors.json及gate SHA。未解释ERROR一律阻断，产品回溯单列；finalize重读原日志，不信旧pass字段。仅import的两条精确缺场景消息＋精确engine回溯＋无产品回溯、各一次，独立列为known_import_missing_scene；同消息出现在测试job、重复消息或附加产品ERROR均阻断。无关闭日志/吞错/metadata豁免。新门只读Q并准确检出147/656/1274，三个旧attempt均被拒绝，旧证据未改。

| 新运行 | 结果 | 普通ERROR |
|---|---|---|
| fix-01 S2专项 | 2521/0 | 测试0；import已知2 |
| affected-01七job | 8557/0 | 测试0；import已知2 |
| suite-final全12job | 28660/0 | 测试0；import已知2 |
| negative-header / negative-save | 135 / 6 failures，exit1，目标断言被杀 | 均0 |

suite逐job343/3405/199/19539/660/143/224/137/52/56/319/3583，退出全0，无timeout/SCRIPT ERROR。未修改任何旧Godot测试断言；72页头记录/所有权/纹理/几何/fresh短Label继续覆盖。新增门禁负控用独立Python进程注入真实格式missing-meta产品日志（非新Godot故障注入），exit0、failures0、checks0与checks1各一次，ERROR门、runner门、finalize门均拒绝；checks1排除仅靠零检查门拒绝。负控目录内伪造legacy final.pass=true是夹具，其result.json才是负控结果。已知import/非import/重复/mixed反例均测。

**证据封存：**218最终截图（130专项含72页头＋88矩阵），机械非空；作者不支持图像输入，本轮目视未验。三attempt各1973源项与runtime/产品一致；每job argv/隔离HOME/engine/test/source/gate SHA、exit/result/raw日志及截图SHA保留。保护普通1631、旧证据271491零差异，素材273/273；symlink身份未审。final先写后seal **10636/10636重算一致**，SHA `3b67e21a9b0ef6c5a8db02ac3c5d8b949a7b3d2b0e61eec2f39f3137ea9705a2`；工具快照在新根tools。

状态review，P2-03待非作者复验，不自验。Q/N/M/E/F/失败/负控均保留，业务/五JSON/schema/save/持久化未改；S3/S4未做，无push/PR/merge。Windows/DPI/长文字/性能及新图目视未验；交接顶部为恢复入口，提交精确SHA由交付消息固定。

## S2 P2-02 fix2 review 候选（2026-10-27；当前）

执行者 OpenCode `concertcalendar/gpt-6-astra`，分派会话标识 `term_fc70d219-b063-4a0b-8a13-63267f5ac42c`（未暴露独立 ses_* ID）。分支 `feature/ui-remainder-integration`，起点 `90e8fed0a27a30b4b7823ce9202658571ad59f44`；保留继承的6 tracked WIP及未跟踪runner/tools/旧证据。新根 `P/docs/verification/evidence/ui-remainder/run-20261026T163400Z-s2-fix2`。16:34Z基线、17:34Z检查点时全部引擎回归已完成，18:34Z硬上限内收尾。候选提交包含继承S2 WIP，本执行新增产品修改仅 `ui_art.gd::optional_header`。

**修复与实际验证：**以实际 StyleBox 对象身份记录自有override和此前local override。deferred仅撤回仍属本助手的背景，恢复原override或Theme继承；外部替换不误删。applied按当前尺度重挂texture/32-12-12-12切片/36-0-12-0内容边距。无Title文字、身份、字号、行高、布局顺序或高度门修改。

S2专项 `fix-01` **2521/0**；同一真实SP/TP/HP从100/125/150各起始，检查startup、重复档位、100→125→125→150→150→100。72条背景记录/72张页头图：100 applied 24条；125与150各deferred 24条，actual StyleBoxEmpty且无local override。核真实样式/texture/切片/margin、身份/父节点/顺序、调用前后font/line/height与可见框；fresh短Label保留；既有/中途替换override的恢复另有定点测试。图为真实SubViewport，show/hide仅用于可见展示，不扩称鼠标路径。

| 本轮结果 | checks/failures |
|---|---|
| affected-02：s/t1b/h/art/matrix/ft03ui/matrix-shot | **8557/0** |
| suite-final：全12 job | **28625/0** |
| negative-header：省略清除 | exit1，135 failures，目标新断言被杀，无SCRIPT ERROR |
| negative-save：halted错误成功勾 | exit1，6 failures，被杀，无SCRIPT ERROR |

全12逐job为art343、matrix3405、ft03ui199、ft07ui19504、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583；退出全0、无timeout/SCRIPT ERROR。ft07测试字节与旧版一致；比历史少30条仅发生于E02 NAV-05重复observer/baseline检查次数，所有归一化断言仍存在，差异清单在新根 `normalized-count-audit.json`；时序重复次数变化为推断，不伪造历史总数。affected-01被外层120秒超时中断，保留且不算通过；工具/Pillow及审计重试见 `execution-notes.md`。

**封存：**218张最终成功图（suite88＋专项130，后者含72页头），机械非空；作者尝试读图但模型不支持图像输入，目视未验。每job argv/exit/engine/test/source SHA、隔离HOME/XDG、result/log和截图SHA均保留；headless负控无截图。三成功attempt各1973项source/runtime/当前产品一致。保护普通1631、旧证据248098全0差异，素材273/273；symlink身份未审计。final先写后seal，12637成员，SHA256SUMS `faa06c5226648bb01f0fa50c4967c41f7bbc7991e363bceaff86cf4d8422f5dc`。工具run-root必传，attempt参数有默认值；本轮显式指定fix-01/suite-final/affected-02，修正P3-03文案。

状态 **review**，P2-02待非作者PM复验/统筹终验，不自我关闭；S3/S4、Windows/DPI/长文字/性能未验。旧blocked checkpoint、N/M/E/F失败及封存保留；无push/PR/merge。下一步只交当前候选SHA、72页头图和新断言/负控复核。

## S2补证review（2026-10-26；仅测试/证据，当前）

已全文读取PM `R/research/2026-10-26-UI-REMAINDER-S2-pm-review.md`，按用户要求新根`P/docs/verification/evidence/ui-remainder/run-20261026T151619Z-s2-fix/`，15:16:19Z开始，2h上限17:16:19Z；补证后停止交接，不S3/S4。原产品src所有字节与旧N/s2-final/source-manifest一致，本轮不改产品业务或显示代码。

### 信息页稳定门与直接证据

runner先等待0.25秒并核真实Time ticks至少250ms（单独SceneTree timer受引擎delta影响曾不足200ms，失败保留），然后有界180帧等待_dirty=false、_region_left=0；记录elapsed/page/state/instance/seq/retry，核ready下retry隐藏、state非空、world/seq不变。区域核F01已启用详情、F02启用费与扩建顺序；研究不再只显示裸ID。

三尺度研究T1-01执行done→prereq缺失→RP不足→足额→不足→缺失→done；核实际Button texture/meta、原生阶段全文与disabled；RP不足仍info非lock。设备真实type_filter信号empty→nonempty→empty；cash真实cash_events解析错误cursor→空→有记录→空→错误→有记录，并滚到event_text、核整个目标在scroll内。现金观察行是测试侧注入（未走真实赚钱命令），不声称经济链测试；world/save未由UI写入。四nav与Back均核真实texture和32*s，真实Back pressed关闭信息页。

**fix-03：1465/0、exit0、无timeout/SCRIPT ERROR；58张截图**，包括三尺度稳定四页和150%研究/设备空态/运营事件正反状态；shot沿真实frame_post_draw同步。info-regression新跑pages52/details56/sale319=427/0。当前只动测试，未重复全12job，旧suite-02成功作为未改产品基线引用，不冒充新跑。negative-save新副本错误勾6失败被杀。

### 页头P3观测（未伪称已修）

实际SP/TP/HP各100→125→150→100记录height/threshold/status/has_override：100%24/24 applied，125%29/30 deferred且override=true，150%35/36 deferred且override=true，回100重新applied。确认存在“deferred仍留旧背景”的事实；这些不是125/150新尺度应用成功。fresh短Label断言deferred且无override通过。当前仅补证授权，未修改ui_art去清残留，保留PM裁定/定点修复项；不能据总机械PASS宣布页头分支无问题。

### P3工具/失败保留/封存

ui_s2_finalize必传新根；attempt参数有默认值，本次实际指定身份明确，拒绝旧N、已封存根；根pass现同时要求attempt.pass/source_unchanged、每job exit0/no-timeout/no-script-errors/结果正计数且0failures、negative和guard。新final中attempt_gates明确列出两个成功attempt，不再只加计数。

fix-01因测试调用了不在继承链的on_screen parse失败；fix-02测试RP注入为int而产品为十进制String，SCRIPT ERROR且48失败；全部保留，改测试为原生类型后fix-03通过。无修改产品容错/断言放宽。旧N/E/F及全部失败/negative不动。

保护普通1631、旧证据229357前后0差异；symlink未完整审计，素材273/273。新seal10325成员、SHA256SUMS `4fa853101fee4e7317a226469450685d25fdf3df7836f7a2e4541ada7b4d1e24`，逐项重算通过，final先写后seal。新58图非空已核；执行者不支持图像输入，待非作者PM目视稳定region/research/events/empty设备图。

未验/待裁：页头deferred残留override、实际字体/DPI/极长数据/性能；S3/S4未开始。本次状态review而非自验通过。会话ctx重，停止执行并提供退化交接。

## S2交付review（2026-10-26T14:50Z；覆盖下方S1当前态）

用户在S1统筹限定接受后单独授权S2。本窗口14:23:35Z开始、14:50Z交付，未到15:53:35Z检查点/17:23:35Z上限。分支仍feature/ui-remainder-integration，基线`90e8fed0a27a30b4b7823ce9202658571ad59f44`，本片未commit/push/PR/merge；实际字节以新run source-manifest固定。S3/S4未开始，不自我验收。

### S2实现与范围

- FM原Label身份/名称/父路径/动态text保持，添加IGNORE+FOCUS_NONE的TextureRect子装饰，通过Label normal StyleBox左内容边距留36*s槽；图形32*s。coins/land/rp/tech/经营clock、SaveState符号与OperatingFeedback energy已接。ui_art缓存同源纹理，状态刷新不重新生成纹理；StyleBoxEmpty仍创建，性能未测。
- SaveState在原_refresh_save文本逻辑后按相同state/job快照独立赋值；ready且job空且q0才save，否则clock；halted/error、readonly/lock、recovering/clock、bankrupt/warning、其他无图。每次显式赋值/清空，未解析文本、不动session/保存。原代次/root_tag/job/queue/progress文字保留。
- IS内部四导航图、Back、区域卡region、研究done/check/真实prereqs不足lock/其他info；RP不足不当科技锁。设备真实筛选空列表empty，否则devices；运营market图，现金事件读取错误error、空events empty、其他info。原业务投影/价格/按钮禁用条件不改。
- SP/TP/HP Title可选页头：只在现有Title高度≥24*s时挂背景，未人为增高，较短处记录deferred。**未声称这三处均已显示页头**，本次未做专门可选分支覆盖；IS不存在独立Title，保原导航+图标，不额外加页头行，背景暂缓。FM主HUD四导航保持文字（内部IS已有图标），避免1280@150地图高度回归。
- 本片仅formal_main/ui_art/information_shell新增显示代码及测试工具；未S3教程步骤/已读/通知类型图标接线。原B04/菜单/场地图/内容/保存/经济均不变。

### 新run、测试与失败

根`P/docs/verification/evidence/ui-remainder/run-20261026T142335Z-s2/`；独立runtime/HOME/XDG、显式scratch/out、engine4.7.2、各job argv/test/source/engineSHA/stdout/stderr/result/exit。

- s2-01：458/0但SCRIPT ERROR（测试注入_job_kind却无OperatingStep phase），**final=false保留**；不以0 failures掩盖异常。修测试侧真实OperatingStep display字段，无产品放宽。
- s2-02：458/0，无脚本错误。
- suite-01：全组仅ft03ui地图room失败（1280@150高度289），final=false保留。去掉重复FM四页导航图标，保留IS内部图标，未改地图断言。
- **suite-02全12job28655/0**：art343、matrix3405、ft03ui199、ft07ui19534、h660、s143、t1b224、k4f137、pages52、details56、sale319、matrix-shot3583；退出全0，无timeout/SCRIPT ERROR。
- **s2-final476/0**：挂载真实FormalMain/Session，test-only注入状态/job/queue；三尺度60次状态与返回成功检查，精确原文/原生Label/纹理/IGNORE/FOCUS_NONE/world与seq不变；recovering total0与total10、有/无job另覆盖。4信息页导航精确图标断言。该测试证明显示分支，不声称真实磁盘故障触发路径全测。
- **negative-save**：独立runtime把halted图标改save，exit1/6 failures且无SCRIPT ERROR，正确被杀。S1负控不冒充S2。
- 最终截图**130 PNG**（suite-02 88、s2-final42），有真实Godot frame_post_draw同步、逐项SHA/尺寸/非空统计。S2新增42为1280×720的100/125/150，含保存各态/四信息页；非物理DPI、非HTML。作者无法图像输入，**视觉未验**，交PM目视。

### 保护与封存

普通保护文件1631/1631、旧证据205620/205620（含S1两个封存及失败/negative/home/runtime）0改/0增/0删；符号链接身份未完整审计。素材273/273核过。隔离editor_settings不是产品设置持久化；settings旧runner NOFILE通过。

新run final先写后seal：12676成员，SHA256SUMS `aa091429c18d0a7682512fcdabf8a85bb0a35952b096d7bae4f20588d9f87ad8`。final=true为机械结果，交付状态review不是验收通过。

### 未验/待非作者

可选页头实际落点与切片文字安全区尚需逐页目视/专项；IS页头背景暂缓。研究锁/RP不足/设备状态/运营各状态的专门正反切换断言不完整，现有pages/details/sale与截图仅有限覆盖；资源长文本/长root_tag/icon槽在1280@150的全边界、图像语义未独立目视，不称全部46资源接入。S3/S4、Windows/真实DPI/性能/无障碍未验。PM首验后统筹终验；不自动接S3。

## Review候选提交收口

用户在修复机械通过后明确授权提交。代码/测试/46SVG/助手/工具为`8639aefc`，追加在blocked checkpoint `3d6d15be`之后，未覆盖/amend旧checkpoint。本报告与交接另作docs提交，状态仍review；下方未提交措辞仅历史快照。

新run封存31425成员，SHA256SUMS `46bfec2dc8631a58798df10ca5ea5cb003a5cc5c9b58b8d3033bf7e774f3ea06`（4,387,528B）；旧E4244封存保留。新成功最终suite-final-03 28645/0、targeted-03 7331/0、probe-final221/0、art-selected-final528/0、negative6/6。失败attempt均原样保留，不以成功attempt覆盖旧结果。最终受测源到候选提交字节一致性及seal/保护复算见`docs/verification/UI-REMAINDER-commit-audit.json`。

交非作者Codex PM定点复核，尚未验收。没有push/PR/merge或S2–S4实现；旧E无追加，旧普通文件保护范围/链接未审计及视觉/Windows/DPI/性能限制继续保留。

## 2026-10-26 S1 B1/B2定点返修再交（覆盖下方blocked快照，review）

授权输入：PM全文`R/research/2026-10-26-UI-REMAINDER-S1-pm-review.md`及用户两次定点指令。13:16:11Z接受，14:02Z收尾，未到14:46:11Z检查点/16:16:11Z上限。仅S1，S2–S4未授权/未开始。

先按用户要求提交5个tracked WIP：`3d6d15be`，message明确blocked/not passed；只含5文件42行，不含未跟踪ui_art/assets/tools，因此该checkpoint不是独立可构建的完整交付。修复仍为WIP，真实受测源由新run逐文件source-manifest固定。无新增fix commit/push/PR/merge。

### 修复差异

- B1：BM required_width记录字形、实际icon/separation、panel L/R、各normal/hover/pressed/hover_pressed/disabled/focus边距以及独立selection边距、scroll panel/滚动条预算。局部菜单按钮左右4*s、panel2*s，选择前后均重挂紧凑边距；宽度向上取偶数像素，避免125%布局半像素原点放大到轮滚误差。不改字号/完整文字/价格/选中前缀/FOCUS_NONE。
- 草稿地图400：targeted-02暴露381px。我曾错误把新增400门槛限定主地图，用户纠正后已恢复主/草稿同样≥400断言；旧失败保留，不把381记通过。用户明确允许侧栏回收后，layout_dialog侧栏从270*s→256*s，150%回收21px；最新matrix/matrix-shot该断言与原字形/容器审计全部通过。
- B2：教程局部恢复原弹窗绝对12/8边距；局部Button主题纵向2px边距，字号16*s原样；不改六定位信号/业务条件/滚动下界。新增末尾TUT08四控件、EndReview、SkipAll/Close可达断言；原六定位滚到底完整可见断言保留。
- ui_art源字节未变，但参数变化后重跑probe：221/0，含100→125→150→100、独立切片期望、96×40*s短原生“确定”最小内容契约/字号/各态安全宽；不外推任意长文均可塞96。

### 新run与失败保留

新根`docs/verification/evidence/ui-remainder/run-20261026T131611Z-s1-fix/`；工具改为必传--run-root，拒绝旧E/已sealed根/已存在attempt；旧E根不再追加任何文件。

- targeted-01：art343/0、matrix3309/0、matrix-shot3487/0（旧布局断言通过）。
- targeted-02：343/0、3405/2、3583/2；失败即草稿381px地图，保留。
- suite-final、suite-final-02：分别因ft03ui125%轮滚误差0.5001>0.5失败，完整保留；未改阈值/断言。菜单外宽向上取偶数修正后最新ft03ui199/0。
- targeted-03：343/0、3405/0、3583/0，恢复草稿400门。
- **suite-final-03：全12测试job 28645/0、exit全0、无timeout/SCRIPT ERROR，final=true**。art343、matrix3405、ft03ui199、ft07ui19524、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583。ft07ui旧19679→19524为基于帧/等待迭代的动态检查数量，runner源未改、断言未删除；不能把计数波动称减少断言。
- **probe-final：221/0，4原生截图**；**art-selected-final：528/0**，补1280/1920@150 day/night主菜单selected与区域图；suite-final-03有88张12槽图含draft-selected/locate。每案完整argv/engine/test/source SHA、隔离HOME、stdout/stderr/result/exit，无复用旧结果。
- negative：独立runtime副本6/6被杀：缺图/错SHA导入非零；错切4失败、FOCUS_NONE→ALL6失败、B1漏边距4失败、B2取消教程局部皮肤2失败。无timeout/脚本错误冒充kill；保存勾负控留S2。没有产品/正式runtime注入。

### 保护、视觉、剩余

保护1631/1631、旧证据147282/147282（**普通文件，含旧E整根**）0差异；扫描跳过symlink，未证明链接身份/目标完全不变。旧clean/P2/P2b/mutations/E4244封存保留；研究素材273/273、导入46/0不变。

隔离HOME的`no_settings_files=false`来自Godot导入器editor_settings-4.7.tres，不是产品设置落盘；每attempt新字段列实际匹配路径并说明，产品settings runner NOFILE143/0通过。无syscall级不写盘保证。

新图交非作者PM目视；执行者无法图像输入，不自我验收。报告仍review，B1/B2仅机械复验通过，等待PM视觉与统筹终验。未进入S2–S4；保存图标未接；Windows/物理DPI/性能/无障碍未验。

2026-10-26。**S1 blocked / review：触发任务S1停止门，未通过验收；停止铺开，等待PM审查具体阻断。** S2–S4未开始。没有commit/push/PR/merge，不关闭FT-10/M2。

## 身份与固定输入

- 执行者OpenCode `concertcalendar/gpt-6-astra`，session `ses_e88eca664ffeSarT5GvRd7EYPH`；本批素材作者也是本次接入执行者，不自我验收。
- P：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`。
- 从`cb81ee87d9ff2a82474cd7d27620ba2c8f6d26b9`创建`feature/ui-remainder-integration`；旧feature/ft10-art-v2-integration未移动。HEAD仍cb81ee87，代码为未提交WIP，逐文件固定见run/source-manifest。
- 接受12:40:45Z，12:57Z回归停止并审计；未到14:10:45Z检查点/15:40:45Z硬上限，因实际停止条件提前交接。
- 方案SHA `3b5e68490096820bd17f0179d2f01f76168bcd3ba001f9e9a3ee297acd244040`；素材manifest `67b7aec5…51835`、273项seal `4fb5d945…b4e5a5`实际核验。
- 引擎4.7.2.stable.official.ed1daf0bf；MacOS环境见s0.json；运行env独立HOME/XDG、明确scratch/out，创建全新runtime无旧Godot缓存/extension_list。字体沿引擎系统回退，没有新字体；字体解析路径/真实DPI未单独测。

## S0恢复与适配

S0 tracked clean，未跟踪文件逐项登记（含新建guard工具、既有UID/证据，未删除/接管）；统筹任务声明无并行产品写者，pgrep未发现Godot进程。

10消费者相对方案44be722b有3处变化，亲读git diff：FM不再强写250*s菜单宽且StatusBar增加8px边距；BM required_width测量真实文本/选中前缀；SEL提示移出滚动区。均为已接受F4修复，本次保留这些结构，不退回旧方案宽度。其余7消费者SHA相同。

保护前后实扫：**1631/1631保护文件、139184/139184旧证据文件，0修改/0新增/0删除**；旧证据包含既有未跟踪文件，不仅git diff。素材273项再次全匹配。原source/model/session/save/content/project.godot/OP/B04/旧菜单/场地图无改动。默认玩家根未主动读写/清理；隔离HOME与旧runner NOFILE检查通过，不声称全系统syscall审计。

## 实际实现

新增46逐字节SVG于`assets/formal/ui-remainder-v1/`，PNG未导入；`ui_remainder_import.py --check`46/0。记录含源/目标SHA、尺寸/锚点/切片/语义/权利；导入不代表46/46使用。

`src/formal/ui/ui_art.gd`只处理显示，按s=1/1.25/1.5用Image.load_svg_from_string采样同一SVG，缓存纹理和StyleBox。纹理像素与切片同乘s、节点scale不变、expand=0；避免不明导入q倍数。此方法在首次使用读取SVG，之后缓存；未测性能预算，不在每帧重新读图。

先完成button-normal/panel/page-header三件试片，再接18个共用style ID。Theme重建挂5按钮态及HSeparator；FM明确TopBar/StatusBar/chips/菜单/SEL/通知条/overlay；BM/SP/HP/IS选中；IS区域card与运营card-inset。没有修改focus_mode/按钮图标/信号/disabled/业务文本/模态Esc、设置持久化或SaveState分支。**27个符号仅导入，page-header仅试片**；保存成功勾未挂任何产品状态，S2完整映射/往返待做。

修改现有5源：formal_main.gd、build_menu.gd、settings_panel.gd、help_panel.gd、information_shell.gd；新增ui_art.gd。SEL源、CD源、RR源不改，共享皮肤影响由回归覆盖。内容边距采用紧凑值，不宣称所有文字均在装饰安全区（视觉待验）。完整46行用途见`asset-usage.json`，18项标wired_candidate_blocked_layout。

## 真实运行（全部新执行）

根：`docs/verification/evidence/ui-remainder/run-20261026T124045Z/`。

1. `probe-01`：独立runtime import86s，native renderer试片**177/0，exit0**；100→125→150→100，3件窄/宽边角像素一致、切片参数/expand0、Theme按钮5态与FOCUS_NONE；4张1280×720截图、frame_post_draw同步、有界等待。机械试片通过；未完成非作者目视。
2. `suite-01`：独立runtime import54s，12个job **28608检查/24失败，final=false**，无timeout/SCRIPT ERROR。11 headless+1 windowed，截图88张，含12槽；不能标全量PASS。

|job|checks|failures|
|---|---:|---:|
|art|343|4|
|matrix|3309|10|
|ft03ui|199|0|
|ft07ui|19679|0|
|help|660|0|
|settings|143|0|
|tutorial|224|0|
|notify|137|0|
|pages|52|0|
|details|56|0|
|sale|319|0|
|matrix-shot|3487|10|

每job有argv/timeout/engineSHA/stdout/stderr/result/exit；源码与运行副本逐文件SHA一致。`suite-01`原失败结果与截图完整保留；不以probe成功掩盖集成失败。

92张PNG（4试片+88UI）逐项SHA/尺寸/非空统计在screenshots.json，全部非空仅为技术判断，不能替代目标页面可见或目视。截图来自真实Godot SubViewport、windowed renderer，不是HTML，也不称物理1920/DPI测试。作者模型无图片输入，目视未验，需PM核图。

## 阻断与停止依据

**B1：选中菜单文字回归。** art4条、matrix/matrix-shot各8条：125/150主菜单或草稿选中U2/U3保留完整text/tooltip/价格/icon/FOCUS_NONE，但可用文字区不足。例如150% U3字宽384px而available364px；125%321/304。推断为新增panel/selection内容边距与F4宽度预算未统一；目前未改旧断言或强增菜单宽度逃避。

**B2：1280@150教程导览可见性回归。** matrix及截图各day/night两条：TUT-08底部定位F01–F05未同时可见。推断为共享按钮/弹窗边距改变高度。S1门明确1280@150布局失败即停止，因此未继续调大范围/铺S2–S4。

下一定点修复建议：统一BM的实际normal/selection与panel边距预算，同时保持地图≥400；评估TP弹窗/按钮垂直边距与滚动下界，保持6定位按钮可达。不删断言、不缩文字、不改业务。需PM确认受阻切片续修后再跑相关runner；若改共享样式，再全组复跑。

## 封存与未验

run `SHA256SUMS`4244成员，SHA `e04c384e7acfaf440dec91384a5b6db712d015a6455b514a9447eb9d209b1c42`；包含runtime源字节及原始结果，排除Godot生成缓存/home/scratch/__pycache__和自身；源manifest固定每份源。不是旧run的seal，不改任何旧封存。

未做：本片负控（缺图/错SHA/错切/抢焦点）、专门实际hover/press信号组合测试、96最小按钮内容契约、S2保存图标往返、S3页头符号、S4至少108页截图/人工目视、Windows/性能/字体DPI。已有全套12槽runner不等于完成方案S4覆盖。

产品结果：可审导入/样式WIP与真实失败证据，S1未通过。协作结果：固定新基线、保留F4/旧证据、按停止门提前交blocked_review，不自我验收。下一步PM审阻断→授权范围内定点修复；本次不请求用户重选美术风格。
