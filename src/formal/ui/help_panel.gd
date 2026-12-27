extends Control
## FT-10 H help panel (contract v0.2.1 §5.1 HelpUI.open / return_to_source, §6 help ids, anchors, modals).
## Modal overlay like TutorialPanel, opened by the host over whatever layer is on top (help is read-only
## inside a modal). Shows one topic H01..H14: its body, the 定位 anchors for the host's context (field,
## device) and the explicit "标记已阅读" confirmation. Nothing here touches the Session or the world:
## a 定位 click only asks the host (anchor_requested -> request_anchor), "标记已阅读" only asks for
## submit("tutorial",["seen_help",id]) (seen_requested); opening, browsing a topic or locating never
## records it. The "已阅读" state shown comes from the host's tutorial_view (dry run of T1a's
## Progress.tutorial_action for the gate, nothing written).
## Help text is UI copy written from FT-01 v1.0.0 / contract v0.2.1 (source per topic in SOURCE); it is
## not an economy or contract value and changes no content JSON. H12 / H13 describe the session-only
## settings panel (S, U2=A): ui_scale and theme are locatable; motion / keys / save stay not wired.

signal anchor_requested(anchor: String)
signal seen_requested(help_id: String)
signal closed

const Progress = preload("res://src/formal/model/progress.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")

const TITLES := {"H01": "供电链", "H02": "占地与建造", "H03": "热／维护／救助", "H04": "科研与优先",
	"H05": "单座升级", "H06": "土地与启用", "H07": "储能", "H08": "需求／电价", "H09": "图纸与布局",
	"H10": "出售与资金", "H11": "保存与恢复", "H12": "两个时钟", "H13": "操作与辅助", "H14": "内容与版本"}
## Where each body comes from (for the PM / content review; shown nowhere in the game).
const SOURCE := {"H01": "v0.2.1 §6 H01；FT-01 §3.1、§3.3、§9.1", "H02": "v0.2.1 §6 H02；FT-01 §2.1、§8.1",
	"H03": "v0.2.1 §6 H03；FT-01 §4、§5", "H04": "v0.2.1 §6 H04、§5.3；FT-01 §3.2、§3.3、§7、附录D",
	"H05": "v0.2.1 §6 H05；FT-01 §2.2", "H06": "v0.2.1 §6 H06；FT-01 §6", "H07": "v0.2.1 §6 H07；FT-01 §2.3、§3.3",
	"H08": "v0.2.1 §6 H08；FT-01 §1、§3.2、附录C", "H09": "v0.2.1 §6 H09；FT-01 §8.2",
	"H10": "v0.2.1 §6 H10；FT-01 §4、§8.2、§9.1", "H11": "v0.2.1 §6 H11；FT-01 §1、§9.1",
	"H12": "v0.2.1 §6 H12、§7（本版本会话级；持久化未接入）；FT-01 §1", "H13": "v0.2.1 §6 H13；FT-01 §8.1、§9.2；T1b-fix 快捷键 T；S 会话设置",
	"H14": "v0.2.1 §6 H14；FT-01 §2、§6、§7"}
## R9g14b3 (C2-R9g14B2-H05-150-LEVEL-WRAP): \u2060 (word joiner) keeps 等级 on one line and \u00a0 keeps "等级 n"
## together; the body label wraps by words (AUTOWRAP_WORD_SMART) so these are honoured.
## R9g14b4: a break after "→" stays allowed (nothing no-break follows it); H02 keeps "从 1 起" together (\u00a0).
## R9g14b5 (C2-R9g14B4-HELP-JUSTIFY-LOOSE-LINE): the body is left-aligned again. ICU keeps a digit and the "→" after
## it together (UAX #14 LB23), so "等级 0→" was the smallest unit and H05's first line ended ~3 characters short; a
## \u200b (zero-width space) before each "→" of the 等级 chain is the controlled break point (等级 n stays whole).
## R9g14b7 (A4, C2-R9g14B5-H05-LINE-START-ARROW): the \u200b points are gone ("→" must not start a line; R3.cjk joins
## it to the word before) and the line ends at the six real body widths are set by small copy changes instead (each
## listed in the batch-7 report): H01 最后再由, H02 列是 A–Z 和 AA–AJ, H03 钱不够时, H04 也不会 / 已开始产点 / 有 1 研究点,
## H05 需单独付费 / 需要升级两次 / ，向上取整, H09 不保存金币, H10 按…重新计算 / 分别列出, H12 首次新档从经营时间,
## H13 按 R 旋转, H14 明确的阅读确认 / 导览已阅 (no quotes). Checked by ui_r3_s1 case_r9g14b7 (no ≥ 2 em tail).
## R9g14b8 (W3, standard of decisions/…-offscreen-render.md §12.2): with the b8 R3.cjk (no word list) each of those
## edits was measured again with the design original at the same widths; six go back to the design (H01 再由, H03
## 钱不够就, H04 不会让你少赚, H05 需要两次, H10 列出, H13 R 旋转: no line-start mark, no ≥ 2 em tail). The others stay
## (each still gives a 2.0–4.95 em line end with the design wording; see the batch-8 report): H02 和 AA–AJ, H04 已开始
## 产点 / 有 1 研究点, H05 需单独付费 / ，向上取整, H09 金币, H10 按…重新计算, H12 经营时间, H14 明确的 / 导览已阅.
## R9g14b10 (D2, batch-12 d / decision §16-4): H02 列是 A–Z 和 AA–AJ -> 列依次是 A–Z、AA–AJ (keeps the order; Godot
## probe at the five W3 widths: no ≥ 2 em tail, no line-start mark, no one-character last line). The other 13 stay.
## R9g14b7 (A1 / A2 / A5): RP -> 研究点 (H04, H11); H11 third paragraph and H12 as the design; H03 100 热量.
## (C2-R9g14B4-H02-150-ORPHAN-HANG / -GOUMAI-SPLIT) \u2060 keeps 行从 1 起 / 购买 (H02) and 按钮 (H03) on one line.
## R9g14b6: with Source Han Sans, H09 paragraph 2 ended on a lone "断。" at 897 px / 16 px; \u2060 keeps 判断 together.
## R9g14b7 (B1): BODIES is BODY_COPY after R3.cjk() (Chinese line-break protection: listed words, number + unit,
## no "×" / "→" at a line start, whole ranges); the copy below stays readable, with the earlier hand-placed joins.
const BODY_COPY := {
	"H01": "发电设备发出的电要经过四段电网才能卖出：升压（N1）→ 输电（N2）→ 降压（N3）→ 配电（N4），再由客户接入站（U）按当期价格回款。四段各至少有一座才算接通；缺任何一段，发电设备照常发热、磨损，但电全部弃掉，没有收入。\n四段之间不需要相邻或连线，系统自动连接；同类网段的容量相加，升压／输电／降压中最小的一段决定能往下送多少，配电决定客户和科研最多能用多少。储能接在降压之后，科研和客户在配电之后。\n运营页的实时流向会指出缺哪一环、哪一段容量最小，以及是需求少、科研占用还是储能已满。",
	"H02": "每种设施有固定形状（单格、竖 2／3／4 格、2×2、3×2、L 形、T 形），每次旋转 90°，不能镜像；L／T 形的缺口格和影子不占地。只能建在已购、未被占用、不是永久禁建（水、岩峡、林）的格子上。\n建造：在左侧菜单单击种类进入建造模式，预览显示占格、朝向、价格和全部缺失条件；左键或 Enter 在合法位置购\u2060买（新建为等\u2060级\u00a00），R 旋转，Esc 或“结束建造”退出。\n同场移动和旋转免费，并保留编号、等\u2060级、热量、寿命和维修状态。格子坐标的列依次是 A–Z、AA–AJ，行\u2060从\u00a01\u00a0起。",
	"H03": "发电设备运行时产生热量，没有自然降温；只有与它边相邻的散热设施能去热，多台散热按需求共享，同一对接触只算一次。热量高于 100 热量为超温：设备继续发电，但每秒另扣 10 寿命秒；暂停发电后残热仍超温也照扣。\n寿命耗尽时若仍超温，就是“热损坏”，否则是“寿命耗尽”。普通维修 5 秒、热修 10 秒，各自付费；维修期间不发电，维修也不降温。热修要手动确认，修完该台暂停发电，请看温度后自己恢复。取消维修不退费。健康设备没有维修按\u2060钮。\n研究 T2-01 后可开启本场自动正常维护：只自动付费修寿命耗尽的设备，不修热损坏、不降温，钱不够就跳过。救助：本轮第一次因寿命耗尽使全部收入为 0、且钱不够最便宜的修理费时，补足差额修好一台；第二次同样情况即本轮破产。新一轮清空资金和设备，保留科技、科研点、成就和图纸。教程不会要求你故意让设备热坏。",
	"H04": "科研设施只在实际用电时产生科研点（研究点）。每场可选“售电优先”或“科研优先”：先满足其中一方，剩下的电再给另一方。只有科研用电挤占了未满足的售电请求时才会少赚；客户需求已满、仍有弃电时，科研不降低收益。\n研究在研究页进行：每个节点列出全部前置、所需与现有研究点和缺额；条件满足后一次扣研究点并立即生效，没有倒计时，重复点击不会重复扣。T1-01“单座一级改良”需要 120 研究点。“已开始获得研究点（≥1 研究点）”只表示已开始产点：有 1 研究点时还差 119 研究点，研究按钮不可用。",
	"H05": "等\u2060级科技只给“资格”，不会批量升级：T1-01 允许升到等\u2060级\u00a01，T4-01 允许升到等\u2060级\u00a02。每座设备需单独付费升级，等\u2060级\u00a00→等\u2060级\u00a01→等\u2060级\u00a02 需要两次、每次都付费：升到等\u2060级\u00a01 是基价×0.8，升到等\u2060级\u00a02 是基价×1.6，均向上取整。\n新建的设备总是等\u2060级\u00a00，旁边的设备不会跟着升级。升级不重置热量和寿命；寿命耗尽或维修中的发电设备要先修好才能升级。升级费不计入出售退款。\n在设备页选中一台后点“逐座升级…”，确认框显示费用和效果。",
	"H06": "区域页有六个场地 F01–F06。研究对应科技只取得启用资格；启用还要在区域卡确认并支付启用费（F01 免费），启用只给初始地块，不赠送设备。\n每个场地按顺序扩建（F01 两段，其它场地三段），每段是一个整体土地包：价格＝新增可建格数×本场单价，确认框显示新增轮廓、格数、费用、前置和剩余金币。水、岩峡、林是永久禁建地形，扩建不会收费买它们。\n新一轮保留科技资格，但启用和扩建要重新付费；F01 初始地块免费恢复。",
	"H07": "储能设施把发电富余的电存起来，在电不够时放出；充放电没有损耗，不会凭空生电，也不会把电卖两次。燃气发电只补缺口，不给储能充电。\n每台储能有自己的库存（以 mE 显示，1 E＝1000 mE）、容量和充放速率；实际能放出的是库存和速率中较小的那个，不是额定速率相加。同一秒内不会既充又放。\n出售一台储能会丢掉它成交时的实际库存，其它储能不受影响；升级提高容量和速率，但不会把库存填满。",
	"H08": "电价是固定的分时价格表（虚拟价格，不能修改）。每个经营日有六个时段：夜间、早高峰、上午、正午、下午、晚高峰；日照、三类客户（居民、商业、工业）的需求倍率和价格随时段变化。\n每场每类客户有需求上限；某类客户的请求量＝该类接入站总吞吐与“本场该类上限×当期倍率”中较小的那个。多建接入站只能接住更多需求，不能提高单价或突破本场需求上限。收入＝各类实际交付×当期价格。\n经营时间：60 经营秒是一经营小时，一个经营日是 1440 经营秒（24 分钟），和你电脑的本地时间无关。",
	"H09": "“布局…”打开全窗口草稿：草稿只是预览，游戏照常经营。保存图纸只保存场地、种类、位置、朝向和名称，不保存金币、等\u2060级、库存、热量和寿命，也不改变游戏。\n应用分两步：点“应用到游戏…”看冻结的报价快照（缺几台要买、多几台要卖、逐台退款、净差额、预计余额），再点“确认应用”才执行；如果确认前布局、价格或风险变了，不会执行，会请你重新确认。资金按“现有金币＋合法退款≥采购总价”判\u2060断。\n图纸只能应用到同一个场地；种类、位置、朝向都相同的设备原样保留，其余同类设备按等\u2060级从高到低对应。应用失败不会半买半卖。",
	"H10": "出售一台：确认框冻结摘要，同时实时显示当前库存和预计退款；实际退款在成交时按该台实际建造价×10%×剩余寿命／寿命上限重新计算（向下取整），非发电设施按满寿命算，坏掉的发电设备退 0。升级费和维修费不退。出售储能会丢弃成交时的实际库存。\n布局应用里，退款可以抵采购（净结算），净差额可能是收入。运营页的现金明细列出售电收入、维修、购买、出售、升级、土地、救助等，裁剪旧明细不影响分类合计。保存失败时交易不算成功，请重试保存。",
	"H11": "游戏自动保存，顶栏显示保存状态。保存失败时出现红色故障条：地图停在失败前的状态、时间暂停、所有操作暂停，点“重试保存”；未保存的结果不会当作成功。另一个窗口正在使用存档时为只读（黄色条），确认另一个窗口已关闭后可以接管。\n离线回来时按同样规则补算，有效上限初始 8 小时，研究 T3-02 后 16 小时、T5-02 后 24 小时；结果卡说明有效与截断时长、金币和研究点变化、维修、救助和热损坏，点“知道了”即可，不需要领取。不足 60 秒不弹结果卡，可在“离线结果…”查看。\n首次指导尚未结束时，离线摘要先以非模态提示显示；可手动打开完整结果，引导卡保持可见。",
	"H12": "经营时间决定日照、需求和电价。60 经营秒为一经营小时，一个经营日为 1440 经营秒。\n主题默认随经营时钟：06:00–18:00 为白天，其他时段为夜晚；无法读取经营时钟时显示白天。首次新档从经营时间 06:00 开始，不读取电脑凌晨来决定画面。\n可在设置手动选择白天或夜晚。主题仅影响画面，不改变经营规则。本版本设置仅本次会话生效。",
	"H13": "地图：单击选中设备；悬停不触发操作；Tab 在地图和四个信息页入口之间切换。\n移动：按住设备 350 毫秒并移动至少 6 像素进入免费移动预览；或选中后按 M，用方向键逐格移动，R 旋转，Enter 确认，Esc 或右键取消。\n建造：单击左侧种类进入建造，左键或 Enter 购买，R 旋转，Esc 退出。拖动地图：鼠标中键，或按住空格再用左键拖动；滚轮以指针为中心缩放 75%／100%／125%／150%。布局草稿中按 Delete 移除选中设备。\nT 打开教程；F1 打开帮助（按当前位置选主题）；Esc 只关闭最上层的窗口。\n界面缩放 100%／125%／150% 和主题可在设置页切换；本版本设置仅本次会话有效、不保存，持久化尚未接入。减弱动态、窗口模式、快捷键查看本版本尚未接入。",
	"H14": "本版本内容：五个科技阶段共 16 个节点、22 种设施、6 个场地（F01–F06）、6 个本地成就和 8 段教程。成就和教程只记录在本机存档里，不发放金币或科研点；云存档未启用。全部解锁后仍可继续优化，不强制开新一轮。\n已知限制：本版本设置仅本次会话有效，不保存；持久化尚未接入。教程按真实经营事件或明确的阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示导览已阅，不代表全部解锁或已掌握。完成历史见“通知历史…”。"}
static var BODIES: Dictionary = _guarded_bodies()


static func _guarded_bodies() -> Dictionary:
	var out := {}
	for k in BODY_COPY:
		out[k] = R3.cjk(BODY_COPY[k])
	return out


## The 定位 anchors of each topic (§6 权威页面定位); {f} = the context field, {id} = the context device.
## H02 / H05 / H07 / H10 device anchors need a device in the context; H11 points at the status bar / the
## recovery card (no anchor); settings/ui_scale and settings/theme are session-wired (S), the other
## settings anchors stay NOT_FOUND with their own reason.
const ANCHORS := {"H01": ["ops.field/{f}/flow"], "H02": ["devices/{f}/{id}/select"],
	"H03": ["ops.field/{f}/risk", "devices/{f}/{id}/repair"], "H04": ["research.node/T1-01", "ops.field/{f}/flow"],
	"H05": ["devices/{f}/{id}/upgrade"], "H06": ["region.field/{f}"], "H07": ["devices/{f}/{id}/select", "ops.field/{f}/flow"],
	"H08": ["ops.field/{f}/flow"], "H09": ["layout/save", "layout/apply", "layout/confirm"],
	"H10": ["devices/{f}/{id}/sell", "ops.field/{f}/cash"], "H11": [], "H12": ["settings/theme", "ops.field/{f}/flow"],
	"H13": ["settings/ui_scale", "settings/keys"], "H14": ["research.node/T1-00", "region.field/{f}"]}
const NO_ANCHOR := {"H11": "保存状态在顶栏与故障条；离线结果在“离线结果…”和结果卡。"}
const NEED_DEVICE := "需要先在地图或设备页选中一台设备，才能定位到它。"

var cat = null
var topic := "H01"
## The host's context at open: {fid, device_id, source_key} (no rows / screen positions).
var context: Dictionary = {}
var view: Dictionary = {}
var blocked := ""
## Saved progress for H14 (Session.saved_history): {achievements, tutorials}.
var progress: Dictionary = {}
var title: Label
var topic_buttons := {}
var topic_title: Label
var body: Label
var body_scroll: ScrollContainer
var seen_label: Label
var anchors_box: HBoxContainer
var anchor_buttons: Array = []
var anchor_note: Label
var seen_btn: Button
var result: Label
var close_btn: Button
var box: PanelContainer
var list_scroll: ScrollContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	box = PanelContainer.new()
	box.name = "Box"
	cc.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	box.add_child(v)
	# UI-IMPL-R3 S4 (H01–H14): header (icon, 帮助, read-only note, Esc 返回) / topic list | topic / footer
	# (返回来源页面, 定位…, gold 标记已阅读). Node names and behaviour unchanged.
	_head = MarginContainer.new()
	_head.name = "Head"
	v.add_child(_head)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 10)
	_head.add_child(hh)
	_icon = TextureRect.new()
	_icon.name = "Icon"
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hh.add_child(_icon)
	title = Label.new()
	title.name = "Title"
	title.text = "帮助"
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hh.add_child(title)
	_note = Label.new()
	_note.name = "ReadOnly"
	_note.text = "只读：查看和定位不会改动游戏"
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_note.clip_text = true
	hh.add_child(_note)
	_esc = Label.new()
	_esc.name = "EscHint"
	_esc.text = "Esc 返回"
	_esc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hh.add_child(_esc)
	v.add_child(HSeparator.new())
	_mid = MarginContainer.new()
	_mid.name = "Middle"
	_mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_mid)
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 24)
	_mid.add_child(h)
	list_scroll = ScrollContainer.new()
	list_scroll.name = "Topics"
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_scroll.follow_focus = true
	h.add_child(list_scroll)
	R3.whole_lines(list_scroll)  # R9g14b7 (B2): no half topic row at the viewport edge (12SLOT-help)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 1)
	list_scroll.add_child(list)
	for hid in Progress.HELP_IDS:
		var b := _button(list, "Topic_" + hid, hid + " " + TITLES[hid], show_topic.bind(hid))
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		topic_buttons[hid] = b
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	h.add_child(right)
	topic_title = _wrap(right, "TopicTitle")
	body_scroll = ScrollContainer.new()
	body_scroll.name = "BodyScroll"
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(body_scroll)
	body = _wrap(body_scroll, "Body")
	# R9g14b3: wrap by words (CJK still breaks between characters) so the \u2060 / \u00a0 in 等级 n hold.
	R3.cjk_wrap(body)
	# R9g14b5 (C2-R9g14B4-HELP-JUSTIFY-LOOSE-LINE): left-aligned, no fill justification (no stretched letter spacing).
	# H05's ragged first line: b5 used a \u200b break before "→"; b7 joins "→" (R3.cjk) and fits the copy (see BODY_COPY).
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	seen_label = _wrap(right, "SeenState")
	anchor_note = _wrap(right, "AnchorNote")
	v.add_child(HSeparator.new())
	_foot = MarginContainer.new()
	_foot.name = "Foot"
	v.add_child(_foot)
	var fv := VBoxContainer.new()
	_foot.add_child(fv)
	result = _wrap(fv, "Result")
	hb = HBoxContainer.new()
	hb.name = "Buttons"
	hb.alignment = BoxContainer.ALIGNMENT_END
	hb.add_theme_constant_override("separation", 10)
	fv.add_child(hb)
	close_btn = _button(hb, "Close", "返回来源页面", return_to_source)
	close_btn.tooltip_text = "关闭帮助（Esc），回到打开帮助的位置"
	# R9g14b7 (A3, C2-R9g14B5-HELP-FOOTER-STACKED-LOCATE): one row of equal-height buttons as the design (返回来源页面 /
	# 定位… / 标记已阅读). Was an HFlowContainer whose minimum width is its widest child, so two or three 定位 buttons
	# stacked vertically and doubled the footer. _fit_footer() shortens the 定位 labels when the row is too wide.
	anchors_box = HBoxContainer.new()
	anchors_box.name = "Anchors"
	anchors_box.alignment = BoxContainer.ALIGNMENT_END
	anchors_box.add_theme_constant_override("separation", 10)
	anchors_box.size_flags_horizontal = Control.SIZE_SHRINK_END
	hb.add_child(anchors_box)
	seen_btn = _button(hb, "SeenHelp", "标记已阅读", func(): seen_requested.emit(topic))
	resized.connect(_fit)
	_fit()


var _head: MarginContainer
var _mid: MarginContainer
var _foot: MarginContainer
var _icon: TextureRect
var _note: Label
var _esc: Label
## R9g14b7: the footer button row (返回来源页面, the 定位 buttons, 标记已阅读) and its separation (px).
var hb: HBoxContainer
var hb_sep := 10
## R9g14b7: how the 定位 labels were fitted to the row: 0 full ("定位：研究页 · T1-01"), 1 short (no "定位：" prefix,
## full text in the tooltip), 2 short and sharing the remaining width with an ellipsis.
var anchor_fit := 0


## R3 look (also re-applied by the host on a UI-scale change).
func apply_r3(s: float) -> void:
	if box == null:
		return
	box.add_theme_stylebox_override("panel", R3.flat(Color("#18242c"), Color("#3a4a54"), s, 12, Vector4(0, 0, 0, 0)))
	# Compact when the window is shorter than the full panel (1280x720 at 125 / 150 %): tighter padding and
	# line spacing so a whole topic still fits without scrolling.
	var compact: bool = size.y > 0 and size.y < 660 * s + 48
	var pads := [Vector4(20, 8, 20, 6), Vector4(20, 8, 20, 4), Vector4(20, 4, 20, 8)] if compact else [Vector4(24, 16, 24, 14), Vector4(24, 18, 24, 12), Vector4(24, 12, 24, 14)]
	_note.visible = not compact
	for pair in [[_head, pads[0]], [_mid, pads[1]], [_foot, pads[2]]]:
		for i in 4:
			pair[0].add_theme_constant_override(["margin_left", "margin_top", "margin_right", "margin_bottom"][i], roundi(pair[1][i] * s))
	_icon.texture = UIArt.texture("icon-help", s)
	_icon.custom_minimum_size = Vector2.ONE * roundi(26 * s)
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title.add_theme_font_size_override("font_size", roundi(18 * s))
	title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(_note, s, 12)
	R3.muted(_esc, s, 13)
	topic_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	topic_title.add_theme_font_size_override("font_size", roundi(17 * s))
	topic_title.add_theme_color_override("font_color", R3.C_GOLD)
	body.add_theme_font_size_override("font_size", roundi(15 * s))
	body.add_theme_color_override("font_color", R3.C_TEXT)
	body.add_theme_constant_override("line_spacing", 0 if compact else roundi(6 * s))
	body.add_theme_constant_override("paragraph_spacing", roundi((3 if compact else 10) * s))
	body.add_theme_font_size_override("font_size", roundi((14 if compact else 15) * s))
	R3.muted(seen_label, s, 13)
	R3.muted(anchor_note, s, 12)
	R3.muted(result, s, 13)
	result.add_theme_color_override("font_color", R3.C_GOLD)
	for hid in topic_buttons:
		_topic_skin(topic_buttons[hid], s, hid == topic)
	for b in [close_btn] + anchor_buttons:
		_secondary(b, s)
	_gold(seen_btn, s)
	hb_sep = roundi(10 * s)
	hb.add_theme_constant_override("separation", hb_sep)
	anchors_box.add_theme_constant_override("separation", hb_sep)
	_fit_footer()


func _topic_skin(b: Button, s: float, on: bool) -> void:
	# R3 R4 (P3): 4-unit rows so the fourteen topics fit beside a two-row anchor footer (no list scroll bar).
	var pad := Vector4(8, 4, 8, 4)
	var normal := StyleBoxEmpty.new()
	normal.content_margin_left = roundi(pad.x * s); normal.content_margin_right = roundi(pad.z * s)
	normal.content_margin_top = roundi(pad.y * s); normal.content_margin_bottom = roundi(pad.w * s)
	var sel := R3.flat(Color("#3a3220"), Color("#3a3220"), s, 6, pad)
	var hover := R3.flat(Color("#1f2d36"), Color("#1f2d36"), s, 6, pad)
	var focus := R3.flat(Color(0, 0, 0, 0), R3.C_GOLD, s, 6, pad)
	focus.draw_center = false
	for slot in ["normal", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(slot, sel if on else normal)
	b.add_theme_stylebox_override("hover", sel if on else hover)
	b.add_theme_stylebox_override("focus", focus)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, R3.C_GOLD if on else R3.C_TEXT)
	b.add_theme_font_size_override("font_size", roundi(14 * s))
	# R9g14b6: Source Han Sans rows were 2 px taller each (14 rows = +28 px) and the H09 list scrolled at 100 %;
	# line box −1 above / below keeps the old row height, glyph size unchanged.
	b.add_theme_font_override("font", R3.trimmed(1, 1))
	b.icon = null


static func _secondary(b: Button, s: float) -> void:
	var pad := Vector4(14, 7, 14, 7)
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st := R3.flat(Color("#22313b") if slot == "hover" else Color("#18242c"), Color("#3a4a54"), s, 6, pad)
		if slot == "focus":
			st.draw_center = false
			st.border_color = R3.C_GOLD
		b.add_theme_stylebox_override(slot, st)
	b.add_theme_stylebox_override("disabled", R3.flat(Color("#151f26"), Color("#2b3a44"), s, 6, pad))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, R3.C_TEXT)
	b.add_theme_color_override("font_disabled_color", Color("#77858f"))
	b.add_theme_font_size_override("font_size", roundi(14 * s))


static func _gold(b: Button, s: float) -> void:
	var pad := Vector4(14, 7, 14, 7)
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st := R3.flat(R3.C_GOLD.lightened(0.1) if slot == "hover" else R3.C_GOLD, R3.C_GOLD.darkened(0.2), s, 6, pad)
		if slot == "focus":
			st.draw_center = false
			st.border_color = Color("#fff2cf")
			st.set_border_width_all(maxi(1, roundi(2 * s)))
		b.add_theme_stylebox_override(slot, st)
	b.add_theme_stylebox_override("disabled", R3.flat(Color("#5a4a30"), Color("#6b5838"), s, 6, pad))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color("#2a1d08"))
	b.add_theme_color_override("font_disabled_color", Color("#b8a888"))
	b.add_theme_font_size_override("font_size", roundi(14 * s))


static func _wrap(parent: Node, n: String) -> Label:
	var l := Label.new()
	l.name = n
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l


static func _button(parent: Node, n: String, t: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.pressed.connect(f)
	parent.add_child(b)
	return b


## R9g14b7 (A3): keeps the footer to one row. The row width is the buttons' minimum widths plus separations; when it
## exceeds the footer's inner width the 定位 labels drop their "定位：" prefix (the full label stays in the tooltip),
## and if still too wide they share the remaining width with an ellipsis. Buttons keep one height (one HBox row).
func _fit_footer() -> void:
	if hb == null or box == null:
		return
	var s := get_theme_default_font_size() / 16.0
	var avail: float = box.custom_minimum_size.x - _foot.get_theme_constant("margin_left") - _foot.get_theme_constant("margin_right")
	for b in anchor_buttons:
		b.text = "定位：" + anchor_label(b.get_meta("anchor"))
		b.tooltip_text = ""
		b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		b.custom_minimum_size.x = 0
		b.clip_text = false
	anchor_fit = 0
	if footer_row_width() > avail:
		anchor_fit = 1
		for b in anchor_buttons:
			b.tooltip_text = b.text
			b.text = anchor_label(b.get_meta("anchor"))
	if footer_row_width() > avail and not anchor_buttons.is_empty():
		anchor_fit = 2
		var rest: float = avail - footer_row_width(false)
		var each: float = floorf((rest - hb_sep * anchor_buttons.size()) / anchor_buttons.size())
		for b in anchor_buttons:
			b.clip_text = true
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			b.custom_minimum_size.x = maxf(each, 40 * s)


## R9g14b7: the footer row's minimum width (with or without the 定位 buttons).
func footer_row_width(with_anchors := true) -> float:
	var w: float = close_btn.get_combined_minimum_size().x + seen_btn.get_combined_minimum_size().x + hb_sep * 2
	if with_anchors and not anchor_buttons.is_empty():
		for b in anchor_buttons:
			w += b.get_combined_minimum_size().x
		w += hb_sep * (anchor_buttons.size() - 1)
	return w


func _fit() -> void:
	if box == null:
		return
	var scale_ := get_theme_default_font_size() / 16.0
	box.custom_minimum_size = Vector2(minf(1040 * scale_, maxf(0, size.x - 48)), minf(660 * scale_, maxf(0, size.y - 48)))
	list_scroll.custom_minimum_size = Vector2(roundi(180 * scale_), 0)
	apply_r3(scale_)


func setup(cat_) -> void:
	cat = cat_


## HelpUI.open(help_id, context): shows the topic (focus on its list entry). Writes nothing; the host
## gives the read-only tutorial view (for 已阅读), its blocked text and the saved progress.
func open(help_id: String, context_: Dictionary, v: Dictionary, blocked_: String, progress_: Dictionary) -> void:
	context = context_.duplicate(true)
	progress = progress_.duplicate(true)
	result.text = ""
	result.visible = false
	view = v.duplicate(true)
	blocked = blocked_
	_fit()
	visible = true
	show_topic(help_id if help_id in TITLES else "H01")


## Closes the panel; the host returns the focus to the source (or a safe place) on closed.
func return_to_source() -> void:
	if visible:
		visible = false
		closed.emit()


func close() -> void:
	return_to_source()


func restore_focus() -> void:
	topic_buttons[topic].grab_focus()


func show_result(t: String) -> void:
	result.text = t
	result.visible = t != ""


## Only the UI: another topic of the same panel (no submit, no seen_help).
func show_topic(hid: String) -> void:
	topic = hid
	for k in topic_buttons:
		topic_buttons[k].button_pressed = k == hid
		_topic_skin(topic_buttons[k], get_theme_default_font_size() / 16.0, k == hid)
	topic_title.text = hid + " " + TITLES[hid]
	R3.cjk_text(body, BODIES[hid] + _progress_text(hid))
	body_scroll.scroll_vertical = 0
	_build_anchors()
	refresh(view, blocked)
	topic_buttons[hid].grab_focus()


## H14: the build version and saved local progress (read-only).
func _progress_text(hid: String) -> String:
	if hid != "H14":
		return ""
	var ver := str(ProjectSettings.get_setting("application/config/version", "0.1.1")).strip_edges()
	var out := "" if ver.is_empty() else ("\n当前版本：V%s。" % ver)
	if progress.is_empty():
		return out
	return out + "\n本地进度（已保存）：成就 %d／%d · 教程完成 %d／%d · 已阅读帮助 %d／%d。" % [progress["achievements"].size(),
		Progress.ACH_IDS.size(), progress["tutorials"].size(), Progress.TUT_IDS.size(),
		view.get("seen_help", []).size() if view.get("ok", false) else 0, Progress.HELP_IDS.size()]


## The anchors of this topic for the context (a device anchor only with a context device).
func anchors_for(hid: String) -> Array:
	var out: Array = []
	var f: String = context.get("fid", "F01")
	var id: int = context.get("device_id", 0)
	for a in ANCHORS[hid]:
		if "{id}" in a and id == 0:
			continue
		out.append(a.replace("{f}", f).replace("{id}", str(id)))
	return out


static func anchor_label(a: String) -> String:
	var p := a.split("/")
	if a.begins_with("ops.field/"):
		return "运营页 · %s %s" % [p[1], {"flow": "实时流向", "cash": "现金明细", "risk": "风险设备"}.get(p[2], p[2])]
	if a.begins_with("devices/"):
		return "设备页 · %s #%s %s" % [p[1], p[2], {"select": "详情", "upgrade": "升级", "repair": "维修", "sell": "出售"}.get(p[3], p[3])]
	if a.begins_with("research.node/"):
		return "研究页 · " + p[1]
	if a.begins_with("region.field/"):
		return "区域页 · " + p[1]
	if a.begins_with("layout/"):
		return "布局 · " + {"save": "保存图纸", "apply": "应用到游戏", "confirm": "应用确认"}.get(p[1], p[1])
	if a.begins_with("settings/"):
		return "设置 · %s（%s）" % [{"ui_scale": "界面缩放", "theme": "主题", "keys": "快捷键", "motion": "减弱动态", "save": "保存设置"}.get(p[1], p[1]),
			"本版本会话内" if p[1] in ["ui_scale", "theme"] else "本版本未接入"]
	return a


## Why a 定位 found nothing (NOT_FOUND; nothing else is selected or opened instead).
const ANCHOR_WHY := {"NO_WORLD": "没有可用的存档", "ANCHOR_UNKNOWN": "不是已知的帮助定位（%s）",
	"FIELD_UNKNOWN": "没有场地 %s", "FIELD_NOT_ENABLED": "%s 尚未启用，运营页还没有它的经营数据",
	"TECH_UNKNOWN": "没有科技节点 %s", "DEVICE_GONE": "设备 #%s 已不存在（不会改为选中其它设备）",
	"DEVICE_OTHER_FIELD": "设备 #%s 不在 %s（不会跨场定位）",
	"DEVICE_FILTERED": "设备 #%s 被设备页当前筛选隐藏；可在设备页点“清除筛选”后再定位",
	"NO_REPAIR": "设备 #%s 不是发电设备，没有维修入口",
	"NO_APPLY_CONFIRM": "当前没有打开的布局应用确认；先在布局里点“应用到游戏…”查看报价（帮助不会替你打开或确认）",
	"SETTINGS_NOT_WIRED": "设置页本版本未接入该项（%s）", "NOT_ON_PAGE": "页面上没有 %s"}


## The result line of a request_anchor result r for anchor a.
static func anchor_result_text(a: String, r: Dictionary) -> String:
	if r["ok"]:
		if r.get("deferred", false):
			return "已记下定位“%s”（只保留最后一次）：关闭帮助和下面的窗口后重新检查再定位，不会执行任何操作" % anchor_label(a)
		return "已定位：" + anchor_label(a)
	var e: Dictionary = r["reasons"][0]
	var why: String = ANCHOR_WHY.get(e.get("why", ""), "未知原因")
	if "%s" in why:
		var arg = e.get("arg")
		why = why % (arg if arg is Array else [arg])
	return "未找到定位目标：" + why


func _build_anchors() -> void:
	for b in anchor_buttons:
		anchors_box.remove_child(b)
		b.queue_free()
	anchor_buttons = []
	var list := anchors_for(topic)
	for a in list:
		var b := _button(anchors_box, "Anchor_%d" % anchor_buttons.size(), "定位：" + anchor_label(a), anchor_requested.emit.bind(a))
		b.set_meta("anchor", a)
		_secondary(b, get_theme_default_font_size() / 16.0)
		anchor_buttons.append(b)
	_fit_footer()
	var notes: PackedStringArray = []
	if NO_ANCHOR.has(topic):
		notes.append(NO_ANCHOR[topic])
	for a in ANCHORS[topic]:
		if "{id}" in a and context.get("device_id", 0) == 0:
			notes.append(NEED_DEVICE)
			break
	anchor_note.text = "\n".join(notes)
	anchor_note.visible = not notes.is_empty()


## The reason T1a gives for seen_help(topic) on this view ("" when it would change something); a dry run.
func reason(hid: String) -> String:
	if not view.get("ok", false):
		return Reasons.tutorial_join(cat, view.get("reasons", []))
	var t := {"completed": view["completed"].duplicate(), "skipped": view["skipped"].duplicate(),
		"seen_help": view["seen_help"].duplicate(), "guided": view["guided"], "resume_id": view["resume_id"]}
	var why := Progress.tutorial_action(t, "seen_help", hid)
	return "" if why.is_empty() else Reasons.join(cat, why)


func refresh(v: Dictionary, blocked_: String) -> void:
	view = v.duplicate(true)
	blocked = blocked_
	var read: bool = view.get("ok", false) and topic in view["seen_help"]
	seen_label.text = ("已确认阅读（只表示阅读确认，不代表完成维修、研究等操作）" if read else "未确认阅读：读完后可点“标记已阅读”（打开或浏览帮助不会自动记录）")
	var why := blocked if blocked != "" else reason(topic)
	seen_btn.disabled = why != ""
	seen_btn.tooltip_text = why
	R3.cjk_text(body, BODIES[topic] + _progress_text(topic))
	apply_symbols()


func apply_symbols() -> void:
	var art = preload("res://src/formal/ui/ui_art.gd")
	var s := get_theme_default_font_size() / 16.0
	var available: bool = view.get("ok", false)
	art.label_icon(seen_label, ("check" if topic in view["seen_help"] else "help") if available else "", s)
