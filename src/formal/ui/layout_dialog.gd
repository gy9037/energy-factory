extends Control
## FT-07 layout dialog (kickoff checklist §1, §3.1, §5.2, §6.2, §7.1, §8): a full-window modal over the
## formal main scene holding a private draft of one field's layout. The draft has its own FieldView,
## MapInput and build menu, and this node is their host (h_*). Draft rows are virtual: items {kind, x, y,
## rot} drawn as fresh L0 devices with slot ids 1..n, so no real device id, heat, life or level is read
## into the draft or a blueprint. Blueprints go through BlueprintStore (only blueprint files are written).
## The world keeps running underneath; the host calls refresh_status() on every session change, so a save
## fault, read-only, catch-up or bankruptcy shows at once even when world.t has not moved. Outside READY
## the draft is kept but cannot be edited, loaded into, saved or applied.
## S6: the difference table is Session.layout_quote of the draft on the published world, made again only
## when the world dictionary or the draft changes (never per frame); B / R / net / balance / estimate and
## the dynamic-refund note stay on screen. Apply takes two explicit steps: "应用到游戏…" freezes the summary
## shown and its quote_key; only Confirm of that summary issues a nonce for that key and applies it, so a
## change in between makes the old click NEEDS_RECONFIRM and never carries a newer key. COINS_SHORT keeps
## that confirmation (I) for an explicit re-confirmation and nothing applies by itself; an edit, load,
## cancel or close drops it. A failed game save leaves the transaction pending (HALTED): the draft stays
## locked, only retry or "close the view" (the transaction stays) remain, and after the commit the receipt
## is found by its nonce and stays shown through the catch-up that follows.

signal closed

const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const BlueprintStore = preload("res://src/formal/save/blueprint_store.gd")
## FT-06 K4e/K4f: the TUT-07 record of a blueprint save (Session.tutorial_bridge status), kept current.
const TUTORIAL_NOTE := {"saved": "；布局教学已记录", "same": "；布局教学已有记录（无需重复）",
	"pending": "；图纸已存，教学记录处理中（记录保存失败，重试保存后才明确）；结果明确后再应用",
	"queued": "；图纸已存，教学记录处理中；结果明确后再应用",
	"unrecorded": "；图纸已存，教学记录未保存／未记录：现在应用不会计入布局教学（TUT-07），可之后重新保存图纸再应用"}
## FT-06 K4f (§5.2 UI serial gate): while the bridge record of this field is not known yet, the guided
## apply confirmation waits; only this tutorial flow is serialised (no economy gate, queue order kept).
const BRIDGE_WAIT := "图纸已存，教学记录处理中；结果明确后再应用"
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const MapInput = preload("res://src/formal/ui/map_input.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const BuildMenu = preload("res://src/formal/ui/build_menu.gd")
const ConfirmDialog = preload("res://src/formal/ui/confirm_dialog.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const SupplyPath = preload("res://src/formal/ui/supply_path.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const LayoutSpec = preload("res://src/formal/ui/layout_spec.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")

const ROTATION_TIP := "角度从原始朝向起，按顺时针计算；按 R 键旋转。"
const STATE_CODE := {"halted": "HALTED", "readonly": "READ_ONLY", "recovering": "RECOVERING", "bankrupt": "BANKRUPT"}
const STATE_COLOR := {"ready": Color("#26323d"), "halted": Color("#7a1f1a"), "readonly": Color("#6b5216"),
	"recovering": Color("#1f4a6b"), "bankrupt": Color("#7a1f1a")}
const OP_ORDER := ["sell", "move", "buy", "keep"]
## R9b (A2-P2-03, R9d2 addendum §3): time-point labels of the frozen confirmation vs the live draft preview.
const BUY_TITLE := "草稿最新预览 · 未应用"
const CONFIRM_HEAD := "本次报价（打开确认时冻结；实际经营继续）"
const CONFIRM_KEEP := "本次确认保留打开时的报价；确认前会重新核对，变化需要重新确认，不会自动应用。"
const OP_TEXT := {"sell": "出售", "move": "移动", "buy": "购买", "keep": "保留"}
const COND_TEXT := {"ok": "正常", "normal_expired": "寿命耗尽", "heat_broken": "热损坏"}
const NOTE_DYN := "退款按执行时寿命结算；当前预览，实际经营继续"
## Why apply is closed outside READY, with the next step.
const NEXT_STEP := {"halted": "保存故障中，请先重试保存", "readonly": "只读，关闭视图后可在主界面接管",
	"recovering": "正在补算，完成后可以应用", "bankrupt": "已破产，关闭视图后可确认开始新一轮"}

var m = null  # the formal main scene (session, notice, retry)
var cat = null
var fid := "F01"
var bp = null  # BlueprintStore on the session's world store
## The draft: legal layout items {kind, x, y, rot}; slot i is drawn as virtual id i + 1.
var items: Array = []
var dirty := false
## Blueprint the draft was last loaded from or saved to (null: none, "保存" makes a new one).
var bp_id = null
var sel := 0
var preview: Dictionary = {}
var preview_reasons: Array = []
var notice := ""
## Draw-only world of the draft view: real land and research, virtual devices.
var dw: Dictionary = {}
var _bought: Array = []
var _all_kinds := {}
var entries: Array = []  # blueprint list rows shown, in list order
var _ask_id := ""
## Quote of the draft on the published world (Session.layout_quote) and the world it was made on.
var quote: Dictionary = {}
var quotes_made := 0
var _q_world = null
var _diff_lines := PackedStringArray()
## The quote frozen into the open apply confirmation ({}: none open).
var _shown: Dictionary = {}
## Display-only snapshot; stock amounts never enter the quote, qk, intent or transaction.
var _shown_lines := PackedStringArray()
## The confirmation kept after COINS_SHORT: {nonce, qk} ({}: none).
var held: Dictionary = {}
## Nonce of the transaction a failed game save left pending, until its commit (or loss) is seen.
var pending_nonce := ""
## P-2 (b): the apply confirmed while a tick job ran, held by the Session: {id, nonce, qk, shown}.
var queued_apply: Dictionary = {}
## Detail of the last apply outcome (receipt, or what changed before NEEDS_RECONFIRM), above the table.
var result_lines := PackedStringArray()
var applying := false

var box: PanelContainer
var title: Label
var close_btn: Button
var status_box: PanelContainer
var status_label: Label
var retry_btn: Button
var dmenu
var dview
var dinput
var side_col: VBoxContainer
## R9b (R9d §1): the left column, the 差额 / 图纸 tabs, the centre tool bar, the fixed bottom action area.
var left_col: VBoxContainer
var lay_tabs: TabContainer
var tab_ops: HBoxContainer
var tab_area: VBoxContainer
var tab_detail_btn: Button
var center_head: VBoxContainer
var center_tools: HBoxContainer
var center_gap: Control
var actions: VBoxContainer
var reason_btn: Button
var fc_title: Label
var fc_tag: Label
var fc_more: Button
var feedback: Label
var buy_head: HBoxContainer
var totals: Label
var apply_btn: Button
var apply_msg: Label
var side_scroll: ScrollContainer
var side: VBoxContainer
var info: Label
var remove_btn: Button
var diff: Label
var bp_list: ItemList
var bp_used: Label
var name_edit: LineEdit
var load_btn: Button
var save_btn: Button
var save_as_btn: Button
var delete_btn: Button
var bp_msg: Label
## FT-06 K4f: the blueprint message of the last save without its tutorial note, and the note shown.
var _bp_base := ""
var _bp_note := ""
var notice_label: Label
var ask
var subtitle: Label
var center: VBoxContainer
var center_title: Label
var center_meta: Label
var mark_caption: Label
var forecast_box: VBoxContainer
var fc_card: PanelContainer
var fc_cells := {}
var fc_grid: GridContainer
var _captions: Array = [""]
var fc_extra: Label
var fc_note: Label
var buy_card: PanelContainer
var buy_title: Label
var buy_rows := {}
var undo_new_btn: Button
## Last forecast (tests): {gen_mE, sold_mE, research_mE, waste_mE, income_uC, phase, priority, paused}.
var forecast: Dictionary = {}
var _fc_key := []
var _draft_ver := 0
var draft_path
var _ui_s := 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.name = "Backdrop"
	dim.color = R3.C_BG  # Full-window modal: the locked 12px outer margin must not reveal status text.
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for s in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		mc.add_theme_constant_override(s, 12)
	add_child(mc)
	box = PanelContainer.new()
	box.name = "Box"
	mc.add_child(box)
	var v := VBoxContainer.new()
	box.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	head.add_theme_constant_override("separation", 12)
	title = Label.new()
	title.name = "Title"
	title.text = "布局草稿"
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	# UI-IMPL-R3 S4 (LAY-01): title + the draft rule line on one row (no extra height); the draft supply
	# path heads the scrolled part of the right column (the fixed totals / apply keep their room).
	subtitle = Label.new()
	subtitle.name = "Subtitle"
	subtitle.text = "草稿预览 · 未应用 · 不扣款 · 经营继续"
	subtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subtitle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	subtitle.clip_text = true
	head.add_child(subtitle)
	close_btn = _button(head, "LayoutClose", "关闭", close_view)
	# UI-IMPL-R3 R9b (R9d §1, LAY-01): left (build cards + 差额 / 图纸 tabs) | centre (toolbar + 75 % map) |
	# right (three fixed core cards: path / forecast / purchase) above one fixed bottom action area (name,
	# 另存为 / 保存图纸 / 检查并应用, feedback). Only the build list, the tab lists and the leftover device notes
	# scroll; the whole modal never scrolls. Widths follow the §1 table (_lay01_widths).
	v.add_theme_constant_override("separation", 8)
	var body := HBoxContainer.new()
	body.name = "DraftBody"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	v.add_child(body)
	left_col = VBoxContainer.new()
	left_col.name = "DraftLeftCol"
	left_col.add_theme_constant_override("separation", 8)
	body.add_child(left_col)
	dmenu = BuildMenu.new()
	dmenu.name = "DraftMenu"
	# UI-IMPL-R3 R5 (LAY-01, AC-R3-02): the R3 two-line building cards (icon, name, price · size · state),
	# draft mode (no coin gate at placement), instead of the old one-line code / C rows.
	dmenu.r3 = true
	dmenu.draft = true
	dmenu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(dmenu)
	# R9g (R9d4 §3): tabs 32 + list + the fixed 32 px 详情 / 载入 / 删除 row, one block (no gap between).
	tab_area = VBoxContainer.new()
	tab_area.name = "DraftTabArea"
	tab_area.add_theme_constant_override("separation", 0)
	left_col.add_child(tab_area)
	lay_tabs = TabContainer.new()
	lay_tabs.name = "DraftTabs"
	tab_area.add_child(lay_tabs)
	var diff_scroll := ScrollContainer.new()
	diff_scroll.name = "差额"
	diff_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lay_tabs.add_child(diff_scroll)
	R3.whole_lines(diff_scroll)  # R9g14b7 (B2): first screen ends on a whole line (12SLOT-draft, LAY-04)
	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_scroll.add_child(dv)
	# R9g14b10 (A1, batch-12 a / decision §16-1): the list no longer starts with the title sentence
	# “差额表（当前预览，实际经营继续；未应用）” — it repeated the page subtitle “草稿预览 · 未应用 · 不扣款 · 经营继续”
	# and the tab title “差额”, and took the whole first screen of the 64 px list at 1280@150. The 详情 dialog keeps
	# its own title “差额表（当前预览，未应用）”.
	totals = Label.new()
	totals.name = "DiffTotals"
	R3.cjk_wrap(totals)
	dv.add_child(totals)
	diff = Label.new()
	diff.tooltip_text = ROTATION_TIP
	diff.name = "DiffTable"
	R3.cjk_wrap(diff)
	dv.add_child(diff)
	var bpv := VBoxContainer.new()
	bpv.name = "图纸"
	lay_tabs.add_child(bpv)
	bp_list = ItemList.new()
	bp_list.name = "BlueprintList"
	bp_list.focus_mode = Control.FOCUS_NONE
	bp_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bp_list.item_selected.connect(_on_pick)
	bpv.add_child(bp_list)
	bp_used = Label.new()
	bp_used.name = "BlueprintUsed"
	bp_used.clip_text = true
	bpv.add_child(bp_used)
	# R9g (R9d §1.2, A3a P1-03): a fixed 32 px row under the tabs — 详情 / 载入 / 删除 for the current entry.
	tab_ops = HBoxContainer.new()
	tab_ops.name = "DraftTabOps"
	tab_ops.add_theme_constant_override("separation", 8)
	tab_area.add_child(tab_ops)
	var pad_l := Control.new()  # 0 wide: with the row's 8 px separation it gives the 8 px side padding
	tab_ops.add_child(pad_l)
	tab_detail_btn = _button(tab_ops, "TabDetail", "详情", _show_tab_detail)
	tab_detail_btn.tooltip_text = "打开完整差额表或所选图纸的详情"
	load_btn = _button(tab_ops, "LoadBlueprint", "载入", _on_load)
	load_btn.tooltip_text = "把“图纸”页签中选中的图纸载入到草稿（未应用）"
	delete_btn = _button(tab_ops, "DeleteBlueprint", "删除", _on_delete)
	delete_btn.tooltip_text = "删除“图纸”页签中选中的图纸（需确认）"
	for b in [tab_detail_btn, load_btn, delete_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
	tab_ops.add_child(Control.new())
	center = VBoxContainer.new()
	center.name = "DraftCenter"
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 8)
	body.add_child(center)
	center_head = VBoxContainer.new()
	center_head.name = "CenterHead"
	center_head.add_theme_constant_override("separation", 4)
	center.add_child(center_head)
	var chd := HBoxContainer.new()
	chd.name = "CenterTools"
	center_head.add_child(chd)
	center_tools = chd
	chd.add_theme_constant_override("separation", 8)  # retain the locked >=8 gap with actual inline-coin width
	center_title = Label.new()
	center_title.name = "CenterTitle"
	chd.add_child(center_title)
	# The ✓ caption shares the tool bar (no extra height).
	mark_caption = Label.new()
	mark_caption.name = "MarkCaption"
	mark_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mark_caption.clip_text = true
	mark_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chd.add_child(mark_caption)
	center_gap = Control.new()
	center_gap.name = "ToolGap"
	center_gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_gap.visible = false
	chd.add_child(center_gap)
	center_meta = preload("res://src/formal/ui/money_label.gd").new()
	center_meta.name = "CenterMeta"
	center_meta.clip_text = true  # reserve the actually drawn coin width, not hidden 金币 glyphs
	chd.add_child(center_meta)
	remove_btn = _button(chd, "RemoveSelected", "移除选中（Delete）", _remove_selected)
	dview = FieldView.new()
	dview.name = "DraftView"
	dview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# R9d §1: the draft map opens at 75 % like the main map (initial land whole; F05 / F06 at 1280 may use the
	# labelled "适配初始地块" zoom, user decision 2026-11-02).
	dview.initial_zi = 0
	dview.coords = "never"
	center.add_child(dview)
	side_col = VBoxContainer.new()
	side_col.name = "DraftSideCol"
	side_col.add_theme_constant_override("separation", 8)
	body.add_child(side_col)
	draft_path = SupplyPath.new()
	draft_path.compact = true
	draft_path.draft_words = true
	draft_path.name = "DraftPath"
	draft_path.title.text = "草稿供电路径"
	draft_path.tooltip_text = "按草稿里的设备判断六个环节是否齐全（不是实际经营结果）"
	side_col.add_child(draft_path)
	# Forecast (LAY-01): planned generation / sale / income of the DRAFT, not settled income.
	forecast_box = VBoxContainer.new()
	forecast_box.name = "Forecast"
	forecast_box.add_theme_constant_override("separation", 0)
	side_col.add_child(forecast_box)
	fc_card = PanelContainer.new()
	fc_card.name = "ForecastCard"
	forecast_box.add_child(fc_card)
	var fcv := VBoxContainer.new()
	fcv.add_theme_constant_override("separation", 0)
	fc_card.add_child(fcv)
	fc_title = Label.new()
	fc_title.name = "Title"
	fc_title.text = "预测产出"
	fcv.add_child(fc_title)
	fc_grid = GridContainer.new()
	fc_grid.name = "Cells"
	fc_grid.columns = 1
	fc_grid.add_theme_constant_override("v_separation", 0)  # R9g: rows carry their own 26 px boxes (R9d4 §3)
	fcv.add_child(fc_grid)
	for k in [["gen", "预计发电"], ["sold", "预计售电"], ["income", "预计收入"]]:
		var cell := HBoxContainer.new()
		cell.name = "Cell_" + k[0]
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fc_grid.add_child(cell)
		var cap := Label.new()
		cap.name = "Caption"
		cap.text = k[1]
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(cap)
		var val := Label.new()
		val.name = "Value"
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		fc_cells[k[0]] = {"cell": cell, "caption": cap, "value": val}
		if k[0] == "income":
			var coin := TextureRect.new()
			coin.name = "Coin"
			coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			cell.add_child(coin)
			fc_cells[k[0]]["coin"] = coin
		cell.add_child(val)
	fc_extra = Label.new()
	fc_extra.name = "ForecastExtra"
	fc_extra.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	fcv.add_child(fc_extra)
	var fnh := HBoxContainer.new()
	fnh.name = "ForecastNoteRow"
	fcv.add_child(fnh)
	fc_tag = Label.new()
	fc_tag.name = "NotSettled"
	fc_tag.text = "零级健康估算 · 非结算"
	fc_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fnh.add_child(fc_tag)
	fc_more = _button(fnh, "ForecastAssumptions", "假设详情", _show_assumptions)
	# The full assumptions (phase, price, priority, what is not counted) stay in this label (detail / tooltip).
	fc_note = Label.new()
	fc_note.name = "ForecastNote"
	fc_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	fc_note.visible = false
	fcv.add_child(fc_note)
	# 采购 (LAY-01; A2-P2-03 labels): counts and money of the current draft quote, with 撤销新增.
	buy_card = PanelContainer.new()
	buy_card.name = "PurchaseCard"
	side_col.add_child(buy_card)
	var bcv := VBoxContainer.new()
	bcv.add_theme_constant_override("separation", 0)
	buy_card.add_child(bcv)
	buy_head = HBoxContainer.new()
	buy_head.name = "TitleRow"
	bcv.add_child(buy_head)
	buy_title = Label.new()
	buy_title.name = "Title"
	buy_title.text = BUY_TITLE
	buy_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy_head.add_child(buy_title)
	for k in [["counts", "计划"], ["have", "当前余额"], ["spend", "采购支出"], ["refund", "出售回收"], ["net", "净支出"], ["balance", "应用后预计余额"]]:
		var rh := HBoxContainer.new()
		rh.name = "Row_" + k[0]
		bcv.add_child(rh)
		var kl := Label.new()
		kl.text = k[1]
		kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rh.add_child(kl)
		var vl := Label.new()
		vl.name = "Value"
		buy_rows[k[0]] = {"row": rh, "key": kl, "value": vl}
		if k[0] != "counts":
			var coin := TextureRect.new()
			coin.name = "Coin"
			coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rh.add_child(coin)
			buy_rows[k[0]]["coin"] = coin
		rh.add_child(vl)
	undo_new_btn = _button(bcv, "UndoNew", "撤销新增", _undo_new)
	undo_new_btn.tooltip_text = "从草稿移除所有新增（购买）的设备；保留和移动的不变；未应用"
	side_scroll = ScrollContainer.new()
	side_scroll.name = "DraftSideScroll"
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(side_scroll)
	side = VBoxContainer.new()
	side.name = "DraftSide"
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_scroll.add_child(side)
	info = Label.new()
	info.tooltip_text = ROTATION_TIP
	info.name = "DraftInfo"
	R3.cjk_wrap(info)  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (12SLOT-draft "Ente / r")
	side.add_child(info)
	# Fixed bottom action area: outside every scroll container (save / apply never scroll away).
	actions = VBoxContainer.new()
	actions.name = "DraftActions"
	actions.add_theme_constant_override("separation", 8)
	v.add_child(actions)
	var ar := HBoxContainer.new()
	ar.name = "ActionRow"
	ar.add_theme_constant_override("separation", 8)
	actions.add_child(ar)
	name_edit = LineEdit.new()
	name_edit.name = "BlueprintName"
	name_edit.placeholder_text = "图纸名称（1–40 字）"
	ar.add_child(name_edit)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ar.add_child(gap)
	save_as_btn = _button(ar, "SaveAsBlueprint", "另存为新图纸", func(): _on_save(true))
	save_btn = _button(ar, "SaveBlueprint", "保存图纸", func(): _on_save(false))
	apply_btn = _button(ar, "ApplyLayout", "检查并应用…", _on_apply)
	apply_btn.tooltip_text = "应用前重新核对资金、占用和当前设备状态；先看报价，再确认"
	var fr := HBoxContainer.new()
	fr.name = "FeedbackRow"
	fr.add_theme_constant_override("separation", 8)
	actions.add_child(fr)
	status_box = PanelContainer.new()
	status_box.name = "LayoutStatus"
	status_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fr.add_child(status_box)
	var sh := HBoxContainer.new()
	status_box.add_child(sh)
	status_label = Label.new()
	status_label.name = "StatusText"
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.visible = false
	sh.add_child(status_label)
	# R9b (R9d §1): one visible feedback line in the fixed bottom row: the most important message as its longest
	# whole first sentence / clause that fits (never cut mid-text), "<type>：详见完整原因" otherwise; the four
	# message labels keep the full texts (hidden holders) for 查看完整原因.
	feedback = Label.new()
	feedback.name = "FeedbackLine"
	feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.resized.connect(_refresh_feedback)
	sh.add_child(feedback)
	retry_btn = _button(sh, "LayoutRetry", "重试保存", func(): m._on_retry())
	for n in ["ApplyMsg", "BlueprintMsg", "DraftNotice"]:
		var l := Label.new()
		l.name = n
		l.visible = false
		fr.add_child(l)
		match n:
			"ApplyMsg": apply_msg = l
			"BlueprintMsg": bp_msg = l
			"DraftNotice": notice_label = l
	reason_btn = _button(fr, "FullReason", "查看完整原因", _show_reasons)
	# R9b (R9d §1.3): the fixed actions and the tabs are keyboard reachable (Tab), never cut by a scroll.
	for c in [close_btn, name_edit, save_as_btn, save_btn, apply_btn, reason_btn, lay_tabs]:
		c.focus_mode = Control.FOCUS_ALL
	ask = ConfirmDialog.new()
	ask.name = "LayoutConfirm"
	add_child(ask)
	ask.confirmed.connect(_on_ask)
	ask.closed.connect(_on_ask_closed)
	# FT-10 H: stable anchors (contract v0.2.1 §6 layout/{save,apply,confirm}) for the help resolver.
	save_btn.set_meta("focus_key", "layout/save")
	apply_btn.set_meta("focus_key", "layout/apply")
	ask.set_meta("focus_key", "layout/confirm")
	dinput = MapInput.new(self)
	dview.input = dinput
	dview.legal_fn = _draft_legal
	dview.toolbar_tag_enabled = true
	dview.toolbar_tag_changed.connect(_refresh_lay01, CONNECT_DEFERRED)
	center.resized.connect(_fit_caption)
	mark_caption.resized.connect(_fit_caption)
	resized.connect(_lay01_widths)
	dview.framed.connect(func(): if visible and m != null: _refresh_lay01())
	dmenu.kind_chosen.connect(_on_kind)
	dmenu.end_requested.connect(func(): dinput.end_build())
	set_ui_scale(1.0)


static func _button(parent: Node, n: String, t: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(f)
	parent.add_child(b)
	return b


func set_ui_scale(s: float) -> void:
	dview.set_ui_scale(s)
	_ui_s = s
	_lay01_widths()
	dmenu.set_ui_scale(s)
	_r3_skin(s)
	if visible and m != null: _refresh_lay01()


## R9d §1 column table [left, right] by window class (1280 / 1920) and UI percent; the centre takes the rest.
const LAY01_COLS := {"1280": {100: [240, 320], 125: [264, 328], 150: [288, 336]},
	"1920": {100: [288, 400], 125: [320, 432], 150: [352, 464]}}


## R9d §1 sizes: columns from the table, header 56, tool bar 32 / 40 / 44, the three right cards 152 / 160 / 200
## (minimum; a real value that needs more grows its card, never clipped), tab area 128 / 224, action area 2 x 40.
func _lay01_widths() -> void:
	if left_col == null:
		return
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)
	var cls := "1920" if vp.x >= 1600 else "1280"
	var pct := 150 if _ui_s >= 1.4 else (125 if _ui_s >= 1.2 else 100)
	var cols: Array = LAY01_COLS[cls][pct]
	left_col.custom_minimum_size = Vector2(cols[0], 0)
	dmenu.spec_width = cols[0]
	side_col.custom_minimum_size = Vector2(cols[1], 0)
	# R9d §1.2: tabs 32 + list (64 / 160) + the fixed 详情 / 载入 / 删除 row 32 = 128 / 224.
	lay_tabs.custom_minimum_size = Vector2(0, 192 if cls == "1920" else 96)
	tab_ops.custom_minimum_size = Vector2(0, 32)
	# R9d §1.2 row boxes: forecast title 28 / rows 26 / note 24; purchase title 28 / rows 24 / 撤销新增 24.
	fc_title.custom_minimum_size.y = 28
	for c in fc_cells.values():
		c["cell"].custom_minimum_size.y = 26
	fc_extra.custom_minimum_size.y = 26
	fc_tag.get_parent().custom_minimum_size.y = 24
	buy_head.custom_minimum_size.y = 28
	for r in buy_rows.values():
		r["row"].custom_minimum_size.y = 24
	undo_new_btn.custom_minimum_size.y = 24
	# Isolated review candidate: narrow 125/150% use a second legend row for both build and move previews.
	var two_rows: bool = cls == "1280" and pct >= 125
	var caption_parent: Node = center_head if two_rows else center_tools
	if mark_caption.get_parent() != caption_parent:
		mark_caption.reparent(caption_parent, false)
		if not two_rows: center_tools.move_child(mark_caption, 1)
	center_gap.visible = two_rows
	center_head.custom_minimum_size = Vector2(0, ({125: 64, 150: 80}[pct] if two_rows else {100: 32, 125: 40, 150: 46}[pct]))
	draft_path.custom_minimum_size = Vector2(0, 152)
	fc_card.custom_minimum_size = Vector2(0, 160)
	buy_card.custom_minimum_size = Vector2(0, 200)
	for c in actions.get_children():
		c.custom_minimum_size = Vector2(0, 40)
	name_edit.custom_minimum_size = Vector2(320, 0)
	save_as_btn.custom_minimum_size = Vector2(180, 0)
	save_btn.custom_minimum_size = Vector2(224, 0)
	apply_btn.custom_minimum_size = Vector2(176, 0)
	lay_cls = cls
	# R9g-4: the prescribed 24px compact rows fit at all percentages; undo stays in its own final row.
	var want: Node = buy_card.get_child(0)
	if undo_new_btn.get_parent() != want:
		undo_new_btn.get_parent().remove_child(undo_new_btn)
		want.add_child(undo_new_btn)


## Window class used by the last _lay01_widths ("1280" / "1920").
var lay_cls := "1280"


## 假设详情: the forecast's full assumptions (phase, price, priority, what is not counted) in a detail layer.
func _show_assumptions() -> void:
	if ask.visible:
		return
	ask.open("info", "预测假设（零级健康估算 · 非结算）", PackedStringArray(fc_note.text.split("\n")), "知道了")


## R9b: the feedback line (see _ready): priority — a non-ready state, the apply message, the blueprint message,
## the notice, the ready state; the longest whole first line / clause that fits, else "<type>：详见完整原因".
func _refresh_feedback() -> void:
	if feedback == null or m == null:
		return
	var ready: bool = m.session.state == "ready"
	var srcs := [["状态", status_label.text, not ready], ["应用", apply_msg.text, true], ["图纸", bp_msg.text, true],
		["提示", notice_label.text, true], ["状态", status_label.text, true]]
	var pick := ["", ""]
	for sr in srcs:
		if sr[2] and String(sr[1]) != "":
			pick = [sr[0], String(sr[1])]
			break
	var full: String = pick[1]
	var cands: Array = [full.get_slice("\n", 0)]
	for sep in ["；", "。", "，"]:
		var c: String = String(cands[0]).get_slice(sep, 0)
		if c != cands[-1]: cands.append(c)
	cands.append("%s：详见完整原因" % pick[0] if full != "" else "")
	var font: Font = feedback.get_theme_font("font")
	var fs: int = feedback.get_theme_font_size("font_size")
	var room: float = feedback.size.x
	var shown: String = cands[-1]
	for c in cands:
		if room <= 0.0 or font.get_string_size(String(c), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room - 1.0:
			shown = String(c)
			break
	feedback.text = shown
	feedback.tooltip_text = full


## 查看完整原因: the full feedback texts of the bottom row (status, apply, blueprint, notice) in a detail layer.
## R9g: 详情 of the left-bottom tabs — the full difference table, or the picked blueprint.
func _show_tab_detail() -> void:
	if ask.visible:
		return
	var lines := PackedStringArray()
	if lay_tabs.current_tab == 0:
		for l in [totals, diff]:
			if l.text != "":
				lines.append_array(l.text.split("\n"))
		ask.open("info", "差额表（当前预览，未应用）", lines if not lines.is_empty() else PackedStringArray(["暂无差额"]), "知道了")
	else:
		var p := _picked()
		if p.is_empty():
			lines.append("先在“图纸”页签中选择一张图纸")
		else:
			lines.append(bp_list.get_item_text(bp_list.get_selected_items()[0]))
		if bp_used.text != "":
			lines.append(bp_used.text)
		ask.open("info", "图纸详情", lines, "知道了")


func _show_reasons() -> void:
	if ask.visible:
		return
	var lines := PackedStringArray()
	for l in [status_label, apply_msg, bp_msg, notice_label]:
		if l.text != "":
			lines.append(l.text)
	ask.open("info", "完整原因", lines if not lines.is_empty() else PackedStringArray(["暂无需要说明的原因"]), "知道了")


## R3 look of the draft modal (LAY-01): dark panel, bold title + muted rule line, secondary buttons,
## gold 应用到游戏…; texts, names and behaviour unchanged.
func _r3_skin(s: float) -> void:
	_ui_s = s
	# Thin padding: at 1280x720 @150 % the draft map keeps its 400 px floor (12slot).
	box.add_theme_stylebox_override("panel", R3.flat(R3.C_BG, Color("#3a4a54"), s, 8, Vector4(0, 0, 0, 0)))
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title.add_theme_font_size_override("font_size", roundi(18 * s))
	title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(subtitle, s, 13)
	for l in [totals, apply_msg, info, diff, bp_used, bp_msg, notice_label]:
		l.add_theme_font_size_override("font_size", roundi(13 * s))
		l.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(bp_used, s, 12)
	# R9g14b10 (A1): the difference list rows on the LAY line box (R9d4.md:128: 24 / 26 / 28 at 100 / 125 / 150 %);
	# font size unchanged, the step between lines = line box (line_spacing = box − font height, may be negative).
	var lay_box := 28 if s >= 1.4 else (26 if s >= 1.2 else 24)
	for l in [totals, diff]:
		var fh: float = l.get_theme_font("font").get_height(l.get_theme_font_size("font_size"))
		l.add_theme_constant_override("line_spacing", lay_box - ceili(fh))
	apply_msg.add_theme_color_override("font_color", R3.C_GOLD)
	for b in [close_btn, retry_btn, remove_btn, load_btn, save_btn, save_as_btn, delete_btn, reason_btn, fc_more]:
		_secondary(b, s)
	_gold(apply_btn, s)
	draft_path.set_skin(s, false)
	draft_path.title.text = "草稿供电路径"
	# R5 (LAY-01) parts.
	for l in [center_title, buy_title, fc_title]:
		l.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		l.add_theme_font_size_override("font_size", roundi(14 * s))
		l.add_theme_color_override("font_color", R3.C_TEXT)
	center_meta.add_theme_font_size_override("font_size", roundi(13 * s))
	center_meta.add_theme_color_override("font_color", R3.C_GOLD)
	mark_caption.add_theme_font_size_override("font_size", roundi(13 * s))
	mark_caption.add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
	fc_card.add_theme_stylebox_override("panel", R3.flat(Color("#16352b"), Color("#3f7a5c"), s, 8, Vector4(8, 1, 8, 1)))
	for c in fc_cells.values():
		c["cell"].add_theme_stylebox_override("panel", R3.flat(Color(0, 0, 0, 0), Color("#2c5a45"), s, 0, Vector4(10, 6, 10, 6)))
		R3.muted(c["caption"], s, 12)
		c["value"].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		c["value"].add_theme_font_size_override("font_size", roundi(15 * s))
		c["value"].add_theme_color_override("font_color", R3.C_TEXT)
	fc_extra.add_theme_font_size_override("font_size", roundi(13 * s))
	fc_extra.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(fc_note, s, 12)
	R3.muted(fc_tag, s, 12)
	# R9b (R9d §1): the core cards' rows keep the specified envelopes (title 28, rows 26 / 24) at 125 / 150 %
	# by a tighter line box — same glyph size (fonts are never reduced), less empty space above / below.
	var reg := get_theme_default_font()
	var bold := R3.bold(reg)
	for l in [fc_title, buy_title]:
		_tighten(l, bold, 14, s)
	for c in fc_cells.values():
		_tighten(c["caption"], reg, 13, s)
		_tighten(c["value"], bold, 13, s)
	_tighten(fc_extra, reg, 13, s)
	_tighten(fc_tag, reg, 12, s)
	for r in buy_rows.values():
		_tighten(r["key"], reg, 13, s)
		_tighten(r["value"], bold, 13, s)
	# R9b (R9d §1): fixed envelopes — the core cards' padding / border do not grow with the UI scale; the bottom
	# action buttons keep 2 px vertical padding on the tighter line box (a 20 px label fits the 40 px row).
	for c in [fc_card, buy_card]:
		var sb: StyleBox = c.get_theme_stylebox("panel").duplicate()
		if sb is StyleBoxFlat: sb.set_border_width_all(1)
		else: sb.border = 1
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		c.add_theme_stylebox_override("panel", sb)
	for b in [save_btn, save_as_btn, apply_btn, retry_btn, reason_btn]:
		for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var st = b.get_theme_stylebox(slot)
			if st is StyleBox:
				var st2: StyleBox = st.duplicate()
				st2.content_margin_top = 2
				st2.content_margin_bottom = 2
				b.add_theme_stylebox_override(slot, st2)
		_tighten(b, bold if b == apply_btn else reg, 14 if b == apply_btn else 13, s)
	for l in [status_label, apply_msg, bp_msg, notice_label, feedback]:
		_tighten(l, reg, 13, s)
	feedback.add_theme_color_override("font_color", R3.C_TEXT)
	_tighten(name_edit, reg, 13, s)
	fc_title.add_theme_color_override("font_color", R3.C_TEXT)
	title.get_parent().custom_minimum_size = Vector2(0, 56)
	buy_card.add_theme_stylebox_override("panel", R3.grad(Color("#1A2A32"), Color("#13222A"), Color("#344C56"), 1.0, 9, Vector4(8, 2, 8, 2)))
	for r in buy_rows.values():
		r["key"].add_theme_font_size_override("font_size", (18 if s >= 1.4 else (16 if s >= 1.2 else 13)))
		r["key"].add_theme_color_override("font_color", R3.C_TEXT)
		_tighten(r["value"], bold, 13, s)
		r["value"].add_theme_font_size_override("font_size", (18 if s >= 1.4 else (16 if s >= 1.2 else 13)))
		r["value"].add_theme_color_override("font_color", R3.C_TEXT)
	# R9g: coin icons of the money rows / the income cell (13 px, as the value text).
	var coin_tex: Texture2D = preload("res://src/formal/ui/ui_art.gd").texture("icon-coins", s)
	for r in buy_rows.values():
		if r.has("coin"):
			r["coin"].texture = coin_tex
			r["coin"].custom_minimum_size = Vector2.ONE * _coin_px(s)
			r["row"].add_theme_constant_override("separation", 4)
	fc_cells["income"]["coin"].texture = coin_tex
	fc_cells["income"]["coin"].custom_minimum_size = Vector2.ONE * _coin_px(s)
	fc_cells["income"]["cell"].add_theme_constant_override("separation", 4)
	# R9d4 §3: the 详情 / 载入 / 删除 row — horizontal padding 8, 8 apart, three equal widths.
	tab_ops.add_theme_constant_override("separation", 8)
	# Fixed 32px tab/header and action rows at every UI percentage.
	lay_tabs.add_theme_font_size_override("font_size", 18 if s >= 1.4 else (16 if s >= 1.2 else 13))
	lay_tabs.get_tab_bar().custom_minimum_size.y = 32
	lay_tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var tab_fs := 18 if s >= 1.4 else (16 if s >= 1.2 else 13)
	# TabBar reserved an additional 1px baseline/border row beyond the old default face's height (31 - h).
	# R9g14b6: with Source Han Sans it reserves none (bar 31 px, tab list 65 instead of 64), so pad to 32 - h.
	var tab_pad := maxi(0, 32 - ceili(lay_tabs.get_theme_font("font").get_height(tab_fs)))
	for slot in ["tab_selected", "tab_unselected", "tab_hovered", "tab_disabled"]:
		var ts: StyleBox = lay_tabs.get_theme_stylebox(slot).duplicate()
		ts.content_margin_top = floori(tab_pad / 2.0); ts.content_margin_bottom = tab_pad - floori(tab_pad / 2.0)
		lay_tabs.add_theme_stylebox_override(slot, ts)
	# TabContainer allocates content from the bar's intrinsic height (ignoring its custom minimum).
	# Reserve the remainder in the panel so the list starts after the actual 32px header.
	var tab_panel := StyleBoxEmpty.new()
	tab_panel.content_margin_top = maxf(0, 32 - lay_tabs.get_tab_bar().get_minimum_size().y)
	lay_tabs.add_theme_stylebox_override("panel", tab_panel)
	for b in [tab_detail_btn, load_btn, delete_btn]:
		R3.pad_y(b, 1)
		_tighten(b, reg, 13, s)
	var status_skin: StyleBox = status_box.get_theme_stylebox("panel").duplicate()
	status_skin.content_margin_top = 2; status_skin.content_margin_bottom = 2
	status_box.add_theme_stylebox_override("panel", status_skin)
	# 撤销新增 / 假设详情 are text links (R9d §1: 24 px rows), applied after every other button skin.
	for b in [undo_new_btn, fc_more]:
		_link(b, s, reg)


## R9d4 §3: money icons 16 / 18 / 20 px at UI 100 / 125 / 150.
static func _coin_px(s: float) -> int:
	return 20 if s >= 1.4 else (18 if s >= 1.2 else 16)


## A font with a tighter line box for size fs: −20 % of fs above and below (the CJK line box ~1.65 fs becomes
## ~1.25 fs, still taller than the glyphs). Glyph size is unchanged — fonts are never reduced (R9d §1).
static func _tight(f: Font, fs := 13) -> Font:
	var fv := FontVariation.new()
	fv.base_font = f
	fv.spacing_top = -roundi(fs * 0.2)
	fv.spacing_bottom = -roundi(fs * 0.2)
	return fv


## R9d4 compact role sizes, with the same glyphs and a tighter line box.
static func _tighten(c: Control, f: Font, base: int, s: float) -> void:
	var roles := {12: [12, 15, 18], 13: [13, 16, 18], 14: [14, 18, 20]}
	var fs: int = roles[base][2 if s >= 1.4 else (1 if s >= 1.2 else 0)]
	c.add_theme_font_override("font", _tight(f, fs))
	c.add_theme_font_size_override("font_size", fs)


## A text-link button (no box padding): 撤销新增 / 假设详情 rows of the right cards (R9d §1: 24 px rows).
static func _link(b: Button, s: float, font: Font) -> void:
	_tighten(b, font, 13, s)
	for slot in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var st := StyleBoxEmpty.new()
		b.add_theme_stylebox_override(slot, st)
	var fo := R3.flat(Color(0, 0, 0, 0), R3.C_GOLD, s, 4, Vector4(0, 0, 0, 0))
	b.add_theme_stylebox_override("focus", fo)
	b.add_theme_color_override("font_color", R3.C_GOLD)
	b.add_theme_color_override("font_hover_color", R3.C_GOLD.lightened(0.2))
	b.add_theme_color_override("font_disabled_color", Color("#77858f"))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT


static func _secondary(b: Button, s: float) -> void:
	var pad := Vector4(10, 5, 10, 5)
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
	b.add_theme_font_size_override("font_size", roundi(13 * s))


static func _gold(b: Button, s: float) -> void:
	R3.primary(b, s, Vector4(12, 2, 12, 2))
	b.add_theme_font_size_override("font_size", 18 if s >= 1.4 else (16 if s >= 1.2 else 14))


func set_art_theme(t: String) -> void:
	dview.set_art_theme(t)
	dmenu.set_art_theme(t)


## Opens the modal with a draft equal to the current layout of main's field (L-07). Nothing is issued.
func open(main) -> void:
	m = main
	if cat != m.cat:
		cat = m.cat
		fid = m.fid
		dview.setup(cat, fid)
		dmenu.setup(cat)
		var nodes: Array = []
		for k in cat.kind_order:
			nodes.append(cat.kinds[k]["unlock"])
		_all_kinds = {"researched": nodes}
	dview.set_art_theme(m.view.art_theme)
	dmenu.set_art_theme(m.view.art_theme)
	dinput.clock = m.input.clock
	bp = m.session.blueprint_store()  # FT-06 K4e: the one owner whose saves the TUT-07 bridge records
	items = _field_items()
	dirty = false
	bp_id = null
	name_edit.text = ""
	bp_msg.text = ""
	_bp_base = ""
	_bp_note = ""
	sel = 0
	dview.selected = 0
	dinput.cursor = GridBasis.NONE
	dinput.cursor_shown = false
	preview = {}
	preview_reasons = []
	dview.set_preview({}, true)
	notice = "草稿已按当前场地布局初始化（预览，未应用）"
	held = {}
	_shown = {}
	_shown_lines = PackedStringArray()
	result_lines = PackedStringArray()
	apply_msg.text = ""
	if pending_nonce != "" and not m.session.layout_pending.is_empty():
		apply_msg.text = "游戏未保存：上次的布局交易等待重试保存；关闭视图不会撤销它"
	if not queued_apply.is_empty():
		apply_msg.text = _queued_text()
	_rebuild()
	_reload_list()
	visible = true
	refresh_status()
	dview.grab_focus()


## §6.2: closing drops the unsaved draft and an open confirmation; saved blueprints stay; a transaction
## pending a save retry stays (the Session refuses to drop it).
func close_view() -> void:
	if not visible:
		return
	ask.close()
	_drop_held()
	_stop_input()
	items = []
	dirty = false
	visible = false
	closed.emit()


func _stop_input() -> void:
	if building_kind() != "":
		dinput.end_build()
	dinput.focus_lost()


## Not while a confirmed apply is held: the draft it was confirmed from stays until it has run.
func can_edit() -> bool:
	return m != null and m.session.state == "ready" and queued_apply.is_empty()


func building_kind() -> String:
	if dinput.st == dinput.BUILD or (dinput.st == dinput.PAN and dinput.pan_back == dinput.BUILD):
		return dinput.build_kind
	return ""


func _field_items() -> Array:
	var raw: Array = []
	for d in m.session.world["devices"]:
		if d["field"] == fid:
			raw.append({"kind": d["kind"], "x": d["x"], "y": d["y"], "rot": d["rot"]})
	return Layout.normalize_intent(cat, fid, raw)["items"]


func _rebuild() -> void:
	var w: Dictionary = m.session.world
	var devs: Array = []
	for i in items.size():
		var it: Dictionary = items[i]
		devs.append(World.new_device(cat, i + 1, it["kind"], fid, it["x"], it["y"], it["rot"]))
	_bought = World.field_rec(w, fid)["expansions_bought"].duplicate()
	dw = {"fields": w["fields"].duplicate(true), "researched": w["researched"].duplicate(), "devices": devs}
	if sel > items.size():
		sel = 0
		dview.selected = 0
	dview.set_world(dw)
	_draft_ver += 1
	dview.marks_version = _draft_ver
	_q_world = null
	_refresh_side()


## Every session change (host _refresh) and every catch-up frame: state, fault and alert text now.
func refresh_status() -> void:
	if not visible:
		return
	var s = m.session
	if s.world.is_empty():
		close_view()
		return
	_check_pending()
	_refresh_bridge_note()
	# The Session ended the kept confirmation (READ_ONLY, BANKRUPT, a model fault, a new round).
	if not held.is_empty() and not s.layout_issued.has(held["nonce"]):
		held = {}
		apply_msg.text = "保留的确认已结束（%s），未执行；可以应用时请重新确认" % s.message
	if World.field_rec(s.world, fid)["expansions_bought"] != _bought:
		_rebuild()
	if not can_edit():
		ask.close()
		_stop_input()
	var t := ""
	match s.state:
		"ready":
			if not queued_apply.is_empty():
				t = "游戏照常经营（%s）；已确认的布局交易排队第 %d 号，评估结束后执行；草稿暂不能修改" % [m.top_save.text, queued_apply["id"]]
			else:
				t = "游戏照常经营（%s）；草稿只是预览，未应用，保存图纸不改变游戏" % m.top_save.text
		"halted":
			if not s.layout_pending.is_empty():
				t = "未应用：保存失败；重试将保存本次交易。%s；时间暂停，草稿暂不能修改。请重试保存，或关闭视图（待保存交易仍保留，不会撤销）" % s.message
			else:
				t = "%s。时间暂停，所有操作已暂停；草稿暂不能修改、图纸暂不能保存，请重试保存或关闭视图" % s.message
		"readonly":
			t = "只读：%s。草稿不能修改，图纸不能保存；关闭视图后可在主界面接管" % s.message
		"recovering":
			t = "%s；草稿暂不能修改，补算完成后可继续编辑" % m.top_save.text
		"bankrupt":
			t = "已破产 · 存档不再推进：草稿不能修改，图纸不能保存；关闭视图后可确认开始新一轮（已存图纸保留）"
		_:
			t = "当前不能修改草稿：%s" % s.message
	if m.notice != "":
		t += "\n经营提示：" + m.notice
	status_label.text = t
	_refresh_feedback()
	status_box.add_theme_stylebox_override("panel", _style(STATE_COLOR.get(s.state, STATE_COLOR["halted"])))
	retry_btn.visible = s.state == "halted"
	_refresh_side()


static func _style(c: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.content_margin_left = 8
	b.content_margin_right = 8
	b.content_margin_top = 2
	b.content_margin_bottom = 2
	return b


func _refresh_side() -> void:
	var editable := can_edit()
	var pick := _picked()
	dview.build_mode = building_kind() != ""
	dview.queue_redraw()
	dmenu.refresh(_all_kinds, editable, building_kind())
	dview.build_kind = building_kind()
	dview.build_rot = dinput.rot
	# R9b (A2-P2-03): the quote first — the 采购 summary card read the previous quote (one refresh behind:
	# 保留 8 / 余额 992 next to the totals' 保留 7 / 992 → 997 of the same draft).
	_quote_now()
	_refresh_lay01()
	if not dw.is_empty() and m != null:
		draft_path.refresh(cat, m.session.eco, dw, fid)
	remove_btn.disabled = not editable or sel == 0
	# R9b: shown only with a selection (Delete still removes it), so the tool bar keeps room for its texts.
	remove_btn.visible = sel != 0
	load_btn.disabled = not editable or pick.get("kind", "") != "valid"
	delete_btn.disabled = not editable or not (pick.get("kind", "") in ["valid", "invalid"])
	save_btn.disabled = not editable
	save_as_btn.disabled = not editable
	save_btn.text = "保存图纸" if bp_id == null else "保存到当前图纸"
	name_edit.editable = editable
	if not m.session.layout_pending.is_empty():
		close_btn.text = "关闭视图（待保存交易仍保留）"
	elif not queued_apply.is_empty():
		close_btn.text = "关闭视图（已排队的交易仍会执行）"
	else:
		close_btn.text = "取消并关闭（丢弃未保存的草稿）" if dirty else "关闭"
	_quote_now()
	var block := _apply_block()
	apply_btn.disabled = block != "" or applying
	apply_btn.text = "检查并应用…" if held.is_empty() else "再次确认应用…"
	R3.cjk_text(totals, _totals_text(block))
	apply_msg.visible = false  # R9b: full text holder; the feedback line shows it
	var dlines := result_lines.duplicate()
	if not dlines.is_empty():
		dlines.append("")
	dlines.append_array(_diff_lines)
	R3.cjk_text(diff, "\n".join(dlines))
	R3.cjk_text(info, _info_text())
	notice_label.text = notice
	_refresh_feedback()


func _info_text() -> String:
	var lines: PackedStringArray = []
	var st: int = dinput.st
	if st == dinput.PAN:
		st = dinput.pan_back
	if not preview.is_empty() and (st == dinput.BUILD or st == dinput.MOVE_PREVIEW or st == dinput.KEY_MOVE):
		var kd: Dictionary = cat.kinds[preview["kind"]]
		lines.append("%s %s · 格锚 %s" % ["放置" if st == dinput.BUILD else "移动", kd["name"], _at(preview)])
		if preview_reasons.is_empty():
			lines.append("可以放入草稿" if st == dinput.BUILD else "可以放下")
		else:
			lines.append("不能放入草稿：" if st == dinput.BUILD else "不能放下（放下会回到原位）：")
			for r in preview_reasons:
				lines.append("· " + Reasons.text(cat, r))
		if st == dinput.BUILD:
			lines.append("左键或 Enter 放置（模式保持）；R 旋转；方向键移动格锚；Esc 或“结束建造”退出")
		elif st == dinput.MOVE_PREVIEW:
			lines.append("松开放下；R 旋转；右键、Esc 或在地图外松开取消")
		else:
			lines.append("方向键移动；R 旋转；Enter 放下；Esc 取消")
	elif sel != 0:
		var it: Dictionary = items[sel - 1]
		lines.append("草稿设备 %s · 格锚 %s" % [cat.kinds[it["kind"]]["name"], _at(it)])
		lines.append("按住拖动移动；M 后方向键移动、Enter 放下；移动时 R 旋转；Delete 移除")
	else:
		lines.append("草稿共 %d 台设备%s" % [items.size(), "（有未保存的编辑）" if dirty else ""])
		# R9g14b8 (W2): "也可用方向键…" (was "或方向键…": "Enter" moved whole to the next line, 2.2 em end at 1920@150).
		lines.append("单击草稿中的设备选中，也可用方向键移动格光标、Enter 选中；左侧选种类放置；中键或 Space+左键平移，滚轮缩放")
	var notes := _notes()
	if not notes.is_empty():
		lines.append("提示（可以保存为图纸，应用前需满足）：")
		for n in notes:
			lines.append("· " + n)
	if not can_edit():
		lines.append("当前不能修改草稿")
	return "\n".join(lines)


## Unbought land and missing research may be planned (§7.2; apply refuses them): listed, not refused.
func _notes() -> PackedStringArray:
	var eids := {}
	var nodes := {}
	for it in items:
		var node: String = cat.kinds[it["kind"]]["unlock"]
		if not (node in dw["researched"]):
			nodes[node] = true
		for c in World.placed_cells(cat, it["kind"], it["x"], it["y"], it["rot"]):
			var l := World.land(cat, dw, fid, c.x, c.y)
			if l["state"] == "unpurchased":
				eids[l["eid"]] = true
	var out: PackedStringArray = []
	var ek: Array = eids.keys()
	ek.sort()
	for e in ek:
		out.append(Reasons.text(cat, {"code": "UNPURCHASED", "arg": e}))
	var nk: Array = nodes.keys()
	nk.sort()
	for n in nk:
		out.append(Reasons.text(cat, {"code": "TECH_MISSING", "arg": n}))
	return out


## Hard reasons (normalize_intent) the draft with slot skip replaced by it (skip -1: it added) would
## break. The draft is always a legal layout (current field, a stored blueprint, or checked edits), so
## every reason concerns it.
func _reasons(skip: int, it: Dictionary) -> Array:
	var cand: Array = []
	for i in items.size():
		if i != skip:
			cand.append(items[i])
	cand.append(it)
	return Layout.normalize_intent(cat, fid, cand)["reasons"]


## R5 (LAY-01): the draft ✓ rule — the draft with this placement added (or the moved slot replaced) is a
## legal layout (Layout.normalize_intent, no coins at placement). FieldView caches it per draft version.
func _draft_legal(kind: String, x: int, y: int, rot: int, self_id: int) -> bool:
	return _reasons(self_id - 1 if self_id > 0 else -1, {"kind": kind, "x": x, "y": y, "rot": rot}).is_empty()


## R5 (LAY-01): the draft forecast — one operating second of the DRAFT layout at the current phase, every
## draft device at L0, healthy (switch on, no repair, empty storage), the field's real priority / pause,
## the current researched rates. Flow.gather / Flow.route only (read-only, no save, no tick); not settled
## income. Cached per draft version / phase / priority / pause / researched.
func _forecast_now() -> Dictionary:
	if m == null or dw.is_empty() or m.session.world.is_empty():
		return {}
	var w: Dictionary = m.session.world
	var eco = m.session.eco
	var ph: int = eco.phase_index(w["t"])
	if ph < 0:
		return {}
	var fr: Dictionary = World.field_rec(w, fid)
	var key := [_draft_ver, ph, fr["priority"], fr["paused"], w["researched"].size(), fid]
	if key == _fc_key:
		return forecast
	_fc_key = key
	var devs: Array = []
	for d in dw["devices"]:
		if d["field"] == fid:
			devs.append(d)
	var g: Dictionary = Flow.gather(eco, eco.rates(w["researched"]), fr, devs, ph)
	var o: Dictionary = Flow.route(g)
	forecast = {"gen_mE": o["p0"] + o["gas"], "sold_mE": o["sold"], "research_mE": o["research"], "waste_mE": o["waste"],
		"income_uC": o["income_uC"], "phase": eco.phases[ph]["name"], "price_mC": eco.phases[ph]["price_mC"][0],
		"priority": fr["priority"], "paused": fr["paused"], "connected": o.get("connected", false)}
	return forecast


static func _e(mE: int) -> String:
	return str(mE / 1000) if mE % 1000 == 0 else String.num(mE / 1000.0, 1)


## R5 (LAY-01): centre head / ✓ caption / forecast and the 采购与余额 rows, from the draft and the quote.
func _refresh_lay01() -> void:
	if m == null:
		return
	var k := building_kind()
	if k != "" and cat.kinds.has(k):
		var kd: Dictionary = cat.kinds[k]
		var sz: Vector2i = kd["size"][dinput.rot]
		center_title.text = kd["name"]
		center_meta.text = "%d×%d · %s 金币" % [sz.x, sz.y, IncomeSummary.coins_int(kd["purchase_C"])]
		# R9g (R9d §1.3): the draft ✓ means "can be planned"; apply checks coins, tech and land.
		_captions = ["✓ 可规划；应用时核对资金、科技与土地。", "✓ 可规划 · 应用时核对条件", "✓ 可规划"]
	else:
		center_title.text = "草稿地图 · %s" % cat.fields[fid]["name"]
		center_meta.text = "%d 台设备" % dw.get("devices", []).size()
		# R9b (user decision 2026-11-02): F05 / F06 at 1280 open at a labelled adapted zoom (real percent); the
		# label always shows, the device count only when both fit the tool bar (never a clipped text).
		if dview.initial_fit_note != "":
			var both: String = center_meta.text + " · " + dview.initial_fit_note
			var font: Font = center_meta.get_theme_font("font")
			var fs: int = center_meta.get_theme_font_size("font_size")
			var room: float = center_head.size.x - center_title.get_combined_minimum_size().x - remove_btn.get_combined_minimum_size().x * float(remove_btn.visible) - 60.0
			center_meta.text = both if font.get_string_size(both, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room else dview.initial_fit_note
		_captions = ["先选建筑，查看可规划位置。", "先选建筑", ""]
	# field_view also shows legal anchors for a moved device. building_kind() intentionally
	# describes only new construction, so it cannot decide the movement legend.
	if not preview.is_empty() and preview.get("self_id", 0) != 0:
		_captions = ["✓ 可规划；应用时核对资金、科技与土地。", "✓ 可规划 · 应用时核对条件", "✓ 可规划"]
	if dview.toolbar_tag != "":
		center_title.text = dview.toolbar_tag
		# This is the same map annotation moved to its specified fallback, not a new enlarged heading.
		center_title.add_theme_font_override("font", dview.get_theme_default_font())
		center_title.add_theme_font_size_override("font_size", dview.LABEL_FS)
	else:
		center_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		center_title.add_theme_font_size_override("font_size", roundi(14 * _ui_s))
	center_meta.custom_minimum_size.x = ceilf(float(center_meta.call("display_width")))
	var f := _forecast_now()
	if f.is_empty():
		for c in fc_cells.values(): c["value"].text = "—"
		fc_extra.text = ""
		fc_note.text = "暂无可用的经营时段，无法预测。"
	else:
		fc_cells["gen"]["value"].text = "%s 电量/秒" % _e(f["gen_mE"])
		fc_cells["sold"]["value"].text = "%s 电量/秒" % _e(f["sold_mE"])
		fc_cells["income"]["value"].text = "%s /秒" % IncomeSummary.coins2(str(f["income_uC"]))  # coin icon before it
		fc_extra.text = "预计科研用电 %s · 弃电 %s 电量/秒" % [_e(f["research_mE"]), _e(f["waste_mE"])]
		var digits: String = str(f["price_mC"]).pad_zeros(4)
		fc_note.text = "%s · 居民电价 %s.%s 金币/电量 · %s%s\n按当前时段与科技、草稿设备零级且健康运行估算；未计未来维修、停机和储能变化。预测不等于结算。" % [
			f["phase"], digits.substr(0, digits.length() - 3), digits.substr(digits.length() - 3),
			"科研优先" if f["priority"] == "research" else "售电优先", " · 本场发电已暂停" if f["paused"] else ""]
	# 采购与余额 from the quote (the same quote as the totals / difference table).
	var n := {"keep": 0, "move": 0, "buy": 0, "sell": 0}
	if not quote.is_empty() and quote.get("ok", false):
		for l in quote["lines"]:
			n[l["op"]] = n.get(l["op"], 0) + 1
		# R9b (A2-P2-03): 计划保留 = the quote's keep lines, as in the confirmation; moves stay separate.
		buy_rows["counts"]["key"].text = "计划"
		buy_rows["counts"]["value"].text = "保留 %d · 新增 %d · 出售 %d%s" % [n["keep"], n["buy"], n["sell"], " · 移动 %d" % n["move"] if n["move"] > 0 else ""]
		# R9g (A3a P1-03): amounts are a coin icon + number (no 金币 word); the wording moves to the key.
		buy_rows["have"]["value"].text = IncomeSummary.coins_int(Dec.coins_floor_C(World.coins_uC(m.session.world)))
		buy_rows["spend"]["value"].text = IncomeSummary.coins_int(quote["buy_C"])
		buy_rows["refund"]["value"].text = IncomeSummary.coins_int(quote["refund_C"])
		buy_rows["net"]["key"].text = "净支出" if quote["net_C"] >= 0 else "净收入"
		buy_rows["net"]["value"].text = IncomeSummary.coins_int(absi(quote["net_C"]))
		var fd: Dictionary = quote["funding"]
		buy_rows["balance"]["key"].text = "应用后预计余额"
		if fd["ok"]:
			buy_rows["balance"]["value"].text = IncomeSummary.coins_int(Dec.coins_floor_C(fd["est_coins_uC"]))
		elif fd["reason"]["code"] == "COINS_SHORT":
			buy_rows["balance"]["key"].text = "资金不足 · 还差"
			buy_rows["balance"]["value"].text = IncomeSummary.coins_int(fd["short_C"])
		else:
			buy_rows["balance"]["value"].text = "—"
	else:
		for r in buy_rows.values(): r["value"].text = "—"
	for rk in buy_rows:
		if buy_rows[rk].has("coin"):
			buy_rows[rk]["coin"].visible = buy_rows[rk]["value"].text != "—"
	fc_cells["income"]["coin"].visible = fc_cells["income"]["value"].text != "—"
	undo_new_btn.disabled = not can_edit() or n["buy"] == 0
	_place_forecast()
	_fit_caption()


## The ✓ caption takes the longest wording that fits the head row whole (never a clipped text); the full
## wording stays in the title's tooltip.
func _fit_caption() -> void:
	if mark_caption == null or _captions.is_empty():
		return
	center_title.tooltip_text = String(_captions[0]) + "。草稿放置不扣款；应用时按报价结算，执行前重新核对。"
	var font: Font = mark_caption.get_theme_font("font")
	var fs: int = mark_caption.get_theme_font_size("font_size")
	var room: float = mark_caption.size.x
	var pick := ""
	for c in _captions:
		if room <= 0.0 or font.get_string_size(String(c), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room + 0.01:
			pick = String(c)
			break
	mark_caption.text = pick
	mark_caption.tooltip_text = center_title.tooltip_text


## The forecast stays under the map while the map keeps at least 300 px of height; in a short window
## (1280x720 at 125 / 150 %) it moves to the top of the scrolled side column instead.
func _place_forecast() -> void:
	# R9b (R9d §1): retired — the forecast card is fixed in the right column (never re-parented or stacked).
	return
	if center == null or forecast_box == null:
		return
	# The map keeps the whole initial land in view at its zoom (D05 "every draft device on screen at open").
	var map_need: float = maxf(300.0, dview.initial_land_height())
	fc_grid.columns = 3
	var need: float = forecast_box.get_combined_minimum_size().y + center_title.get_combined_minimum_size().y \
		+ map_need + 12.0 * _ui_s
	var want_center: bool = center.size.y <= 0.0 or center.size.y >= need
	var parent := forecast_box.get_parent()
	if want_center and parent != center:
		parent.remove_child(forecast_box)
		center.add_child(forecast_box)
	elif not want_center and parent != side:
		parent.remove_child(forecast_box)
		side.add_child(forecast_box)
		side.move_child(forecast_box, 0)
	# In the narrow side column the three figures stack (the column keeps its width).
	fc_grid.columns = 3 if forecast_box.get_parent() == center else 1


## 撤销新增: every draft item the quote buys (op "buy") is removed from the draft; kept and moved rows
## stay. Draft only (nothing is applied).
func _undo_new() -> void:
	if not can_edit() or quote.is_empty() or not quote.get("ok", false):
		return
	var drop: Array = []
	for l in quote["lines"]:
		if l["op"] == "buy":
			drop.append({"kind": l["kind"], "x": l["target"]["x"], "y": l["target"]["y"], "rot": l["target"]["rot"]})
	if drop.is_empty():
		return
	var kept: Array = []
	for it in items:
		var hit := -1
		for i in drop.size():
			var t: Dictionary = drop[i]
			if t["kind"] == it["kind"] and int(t["x"]) == int(it["x"]) and int(t["y"]) == int(it["y"]) and int(t["rot"]) == int(it["rot"]):
				hit = i
				break
		if hit >= 0:
			drop.remove_at(hit)
		else:
			kept.append(it)
	var removed: int = items.size() - kept.size()
	items = kept
	sel = 0
	dview.selected = 0
	dirty = true
	notice = "草稿：已撤销 %d 台新增设备；未应用" % removed
	_edited()
	_rebuild()


func _remove_selected() -> void:
	if not can_edit() or sel == 0 or dinput.st != dinput.IDLE:
		return
	var it: Dictionary = items[sel - 1]
	items.remove_at(sel - 1)
	dirty = true
	sel = 0
	dview.selected = 0
	notice = "草稿：已移除 %s（%s）；未应用" % [cat.kinds[it["kind"]]["name"], _at(it)]
	_edited()
	_rebuild()


## Keys the host did not route elsewhere while the modal is open. Esc never closes the view (and never
## touches a pending transaction); with a confirmation open it only closes that confirmation.
func key_input(ev: InputEventKey) -> bool:
	if ask.visible:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			ask.close()
			return true
		return false
	# R9b (R9d §1.3): while the blueprint name has focus, R / Delete / arrows edit the name, never the map.
	if name_edit.has_focus():
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			name_edit.release_focus()
			return true
		return false
	if ev.pressed and not ev.echo and (ev.keycode == KEY_DELETE or ev.keycode == KEY_BACKSPACE) \
			and dinput.st == dinput.IDLE and sel != 0:
		_remove_selected()
		return true
	return dinput.key(ev.keycode, ev.pressed, ev.echo)


func _on_kind(k: String) -> void:
	dinput.begin_build(k)
	dview.grab_focus()
	_refresh_side()


# ---------------------------------------------------------------- difference table and apply (S6)


## The quote is made again only when the published world (replaced on every tick and commit) or the
## draft (_rebuild) changed.
func _quote_now() -> void:
	var w: Dictionary = m.session.world
	if is_same(w, _q_world):
		return
	_q_world = w
	quote = m.session.layout_quote(fid, items)
	quotes_made += 1
	_diff_lines = _quote_lines(quote)
	_refresh_confirmation_stock()


## "" when the apply confirmation may open, else why not and what to do. A coin shortfall does not close
## it: the confirmation is kept for a re-confirmation after income (§6.2), nothing applies by itself.
func _apply_block() -> String:
	var s = m.session
	if not s.layout_pending.is_empty():
		return "交易待重试保存"
	if bridge_waiting():
		return BRIDGE_WAIT
	if not queued_apply.is_empty():
		return "已确认的交易正在排队，评估结束后执行"
	if s.state != "ready":
		return NEXT_STEP.get(s.state, s.message)
	if quote.is_empty() or not quote["ok"]:
		return "草稿无法报价"
	if not quote["issues"].is_empty():
		return "先解决差额表里列出的问题"
	var f: Dictionary = quote["funding"]
	if not f["ok"] and f["reason"]["code"] != "COINS_SHORT":
		return Reasons.text(cat, f["reason"])
	for l in quote["lines"]:
		if l["op"] != "keep":
			return ""
	return "草稿与当前布局相同，无需应用"


func _totals_text(block: String) -> String:
	var lines := PackedStringArray()
	if quote.is_empty() or not quote["ok"]:
		lines.append("无法报价：" + Reasons.join(cat, quote.get("reasons", [])))
	else:
		lines.append_array(_money_lines(quote))
	lines.append(NOTE_DYN)
	if block != "":
		lines.append("不能应用：" + block)
	return "\n".join(lines)


## §7.1: B / R / net and the balance of the world the quote was made on, with the estimate or the shortfall.
func _money_lines(q: Dictionary, frozen := false) -> PackedStringArray:
	var out := PackedStringArray()
	var net: int = q["net_C"]
	out.append("采购支出 %d 金币 · 出售回收 %d 金币" % [q["buy_C"], q["refund_C"]])  # R9g: no B / R codes
	# R9d4 §7: 净支出 / 净收入 / 净支出 with the non-negative amount (the sign is the word).
	if net >= 0:
		out.append("净支出 %d 金币" % net)
	else:
		out.append("净收入 %d 金币" % -net)
	var have := Dec.coins_floor_C(World.coins_uC(m.session.world))
	var f: Dictionary = q["funding"]
	if f["ok"]:
		out.append(("报价时余额 %d 金币 → 应用后预计余额 %d 金币" if frozen else "余额 %d 金币 → 预计 %d 金币") % [have, Dec.coins_floor_C(f["est_coins_uC"])])
	elif f["reason"]["code"] == "COINS_SHORT":
		out.append("余额 %d 金币：金币不足，还差 %d 金币" % [have, f["short_C"]])
	else:
		out.append("余额 %d 金币：%s" % [have, Reasons.text(cat, f["reason"])])
	return out


func _quote_lines(q: Dictionary, stock_scope := "当前值") -> PackedStringArray:
	var out := PackedStringArray()
	if q.is_empty() or not q["ok"]:
		return out
	var counts := PackedStringArray()
	for op in OP_ORDER:
		counts.append("%s %d" % [OP_TEXT[op], q["lines"].filter(func(l): return l["op"] == op).size()])
	if stock_scope == "本次报价快照":
		# R9b (A2-P2-03): the frozen plan; 保留 K is the plan's keep count, not the device total after applying.
		var plan := PackedStringArray()
		for op in ["keep", "buy", "sell", "move"]:
			var c: int = q["lines"].filter(func(l): return l["op"] == op).size()
			if op != "move" or c > 0:
				plan.append("%s %d" % [{"keep": "保留", "buy": "新增", "sell": "出售", "move": "移动"}[op], c])
		out.append("本次报价计划：" + " · ".join(plan))
	else:
		out.append("合计：" + " · ".join(counts))
	out.append_array(_stock_lines(q, stock_scope))
	out.append_array(_facts(q))
	return out


## Read the published world, never the virtual draft. Keep each sold device's exact integer mE.
func _stock_lines(q: Dictionary, scope: String) -> PackedStringArray:
	var out := PackedStringArray()
	var stocks := {}
	for d in m.session.world["devices"]:
		if d["stock_mE"] != null:
			stocks[d["id"]] = d["stock_mE"]
	for l in q["lines"]:
		if l["op"] == "sell" and cat.kinds[l["kind"]]["role"] == "storage":
			if stocks.has(l["id"]):
				out.append("出售储能 · 设备编号 %d · %s：库存 %d 千分之一电量（%s）" % [l["id"], _kind_name(l["kind"]), stocks[l["id"]], scope])
			else:
				out.append("出售储能 · 设备编号 %d · %s：设备已不在当前布局，请重新确认" % [l["id"], _kind_name(l["kind"])])
	return out


## Refresh only the separate live section. The snapshot text and confirmed quote_key stay frozen.
func _refresh_confirmation_stock() -> void:
	if not ask.visible or _shown.is_empty():
		return
	var live := _stock_lines(_shown, "当前值")
	if live.is_empty():
		return
	var lines := _shown_lines.duplicate()
	lines.append("")
	lines.append("执行前实时预览（当前值，实际经营继续）：")
	lines.append_array(live)
	lines.append("出售时丢弃执行时实际库存；非零数量增减无需再确认，零与非零之间变化需重新确认。")
	ask.info.text = "\n".join(lines)


## Every line (sell, move, buy, keep), then every issue and risk of q, one text each.
func _facts(q: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for op in OP_ORDER:
		for l in q["lines"]:
			if l["op"] == op:
				out.append(_line_text(l))
	for r in q["issues"]:
		out.append("问题：" + Reasons.text(cat, r))
	for r in q["risks"]:
		out.append("风险：" + _device_numbers(Reasons.risk(r)))
	return out


## §8 item 3: operation, real id, level, condition / repair class, source / target and the amount.
static func _device_numbers(t: String) -> String:
	var rx := RegEx.new()
	rx.compile("#([0-9]+)")
	return rx.sub(t, "设备编号 $1", true)

func _line_text(l: Dictionary) -> String:
	# R9g (R9d4 §7): 出售 · 设备编号 7 · 散热风扇 · 等级 0 · 位置 … · 出售回收 … — no kind / B / R / L / # codes.
	var t: String = OP_TEXT[l["op"]] + (" · 设备编号 %d · " % l["id"] if l["id"] != null else " · 新设备 · ")
	t += "%s · 等级 %d" % [_kind_name(l["kind"]), l["level"]]
	if l["condition_class"] != "non_g":
		t += " · " + COND_TEXT.get(l["condition_class"], str(l["condition_class"]))
	if l["repair_class"] != "none":
		t += " · %s中" % Reasons.REPAIR_TEXT.get(l["repair_class"], str(l["repair_class"]))
	match l["op"]:
		"keep":
			t += " · 位置 " + _at(l["from"])
		"move":
			t += " · 位置 %s → %s" % [_at(l["from"]), _at(l["target"])]
		"buy":
			t += " · 位置 %s · 采购支出 %d 金币" % [_at(l["target"]), l["purchase_C"]]
		"sell":
			t += " · 位置 %s · 出售回收 %d 金币" % [_at(l["from"]), l["refund_C"]]
			if l["condition_class"] == "ok":
				t += "（按执行时寿命）"
	return t


## Player name of a building kind (R9d4 §7); an unknown kind says so instead of guessing a name.
func _kind_name(k: String) -> String:
	return String(cat.kinds[k]["name"]) if cat.kinds.has(k) else "未知设备类型（%s）" % k


static func _at(p: Dictionary) -> String:
	return "%s · 朝向 %d°" % [GridBasis.coord(p["x"], p["y"]), int(p["rot"]) * 90]


## Step 1: the summary of the current quote and its quote_key are frozen into the confirmation. Later
## refreshes update the table behind it, never the summary or the key its Confirm carries.
func _on_apply() -> void:
	if ask.visible or applying:
		return
	_quote_now()
	if _apply_block() != "":
		_refresh_side()
		return
	_shown = quote.duplicate(true)
	var lines := PackedStringArray([CONFIRM_HEAD + "：", CONFIRM_KEEP])
	lines.append_array(_money_lines(_shown, true))
	lines.append("退款按执行时寿命结算；出售储能时丢弃执行时实际库存。")
	var f: Dictionary = _shown["funding"]
	if not f["ok"]:
		lines.append("当前金币不足，还差 %d 金币：确认后不会执行，这次确认会保留；收入到账后可再次确认，不会自动执行。" % f["short_C"])
	lines.append("")
	lines.append_array(_quote_lines(_shown, "本次报价快照"))
	_shown_lines = lines.duplicate()
	ask.open("apply", "布局报价 · 二次确认（场地 %s）" % fid, lines, "确认应用", "返回草稿")
	_refresh_confirmation_stock()


## Step 2: Confirm of the frozen summary. Its own key goes to the Session: with the nonce kept after
## COINS_SHORT when that confirmation was for the same key, else with a fresh nonce for it.
func _confirm_apply(shown: Dictionary) -> void:
	if applying:
		return
	if bridge_waiting():
		apply_msg.text = BRIDGE_WAIT
		refresh_status()
		return
	applying = true
	var s = m.session
	var qk: String = shown["quote_key"]
	var n := ""
	if not held.is_empty() and held["qk"] == qk and s.layout_issued.has(held["nonce"]):
		n = held["nonce"]
		held = {}
	else:
		_drop_held()
		var iss: Dictionary = s.layout_issue_nonce(fid, items, qk)
		if not iss["ok"]:
			applying = false
			_not_applied(iss["reasons"], shown, iss["quote"])
			refresh_status()
			return
		n = iss["nonce"]
	var r: Dictionary = s.layout_apply(fid, n, qk)
	applying = false
	if r.has("queued"):
		queued_apply = {"id": r["queued"], "nonce": n, "qk": qk, "shown": shown}
		result_lines = PackedStringArray()
		apply_msg.text = _queued_text()
	elif r["ok"]:
		_applied(r["receipt"], r["replayed"])
	else:
		var codes: Array = r["reasons"].map(func(x): return x["code"])
		if "SAVE_FAILED" in codes and s.layout_pending.get("nonce", "") == n:
			pending_nonce = n
			result_lines = PackedStringArray()
			# The store's reason is in the status bar (kept current across retries); not repeated here.
			apply_msg.text = "游戏未保存：布局交易未应用；重试保存会保存本次交易，关闭视图不会撤销它"
		elif codes == ["COINS_SHORT"] and s.layout_issued.has(n):
			held = {"nonce": n, "qk": qk}
			result_lines = PackedStringArray()
			apply_msg.text = "未执行：金币不足，还差 %d 金币。已保留这次确认：收入到账后点“再次确认应用…”执行；不会自动执行" \
				% r["reasons"][0]["arg"]
		else:
			if s.layout_issued.has(n):
				s.layout_drop_nonce(n)
			_not_applied(r["reasons"], shown, r["quote"])
	refresh_status()


func _not_applied(reasons: Array, shown: Dictionary, newq) -> void:
	var codes: Array = reasons.map(func(x): return x["code"])
	result_lines = PackedStringArray()
	if "NEEDS_RECONFIRM" in codes:
		apply_msg.text = Reasons.text(cat, {"code": "NEEDS_RECONFIRM"}) + "（变化见差额表上方）"
		result_lines.append("与你确认的报价相比：")
		for c in _changes(shown, newq):
			result_lines.append("· " + c)
	elif "SAVE_FAILED" in codes:
		apply_msg.text = "游戏未保存，布局未应用：" + Reasons.join(cat, reasons)
	else:
		apply_msg.text = "未执行：" + Reasons.join(cat, reasons)


func _queued_text() -> String:
	return "已确认并排队（第 %d 号）：正在评估恢复，结束后在最新的游戏状态上重新检查并执行；这次确认不能取消，结果会显示在这里" \
		% queued_apply["id"]


## P-2 (b): the apply held at Confirm has run on the latest world (from row 0), or the state that ended
## the wait refused it. Shown as an immediate apply would be; a COINS_SHORT confirmation is kept only
## while the view is open, else it ends here. Returns the main scene's notice, "" if id is not ours.
func queued_result(id: int, r: Dictionary) -> String:
	if queued_apply.get("id", -1) != id:
		return ""
	var q := queued_apply
	queued_apply = {}
	var s = m.session
	var n: String = q["nonce"]
	var out := ""
	if r["ok"]:
		out = ("布局" + Reasons.replayed(r["receipt"])) if r["replayed"] else "布局已应用到游戏并保存：" + _receipt_text(r["receipt"])
		if visible:
			_applied(r["receipt"], r["replayed"])
	else:
		var codes: Array = r["reasons"].map(func(x): return x["code"])
		if "SAVE_FAILED" in codes and s.layout_pending.get("nonce", "") == n:
			pending_nonce = n
			result_lines = PackedStringArray()
			apply_msg.text = "游戏未保存：布局交易未应用；重试保存会保存本次交易，关闭视图不会撤销它"
			out = "游戏未保存：排队的布局交易未应用；请重试保存"
		elif codes == ["COINS_SHORT"] and visible and s.layout_issued.has(n):
			held = {"nonce": n, "qk": q["qk"]}
			result_lines = PackedStringArray()
			apply_msg.text = "未执行：金币不足，还差 %d 金币。已保留这次确认：收入到账后点“再次确认应用…”执行；不会自动执行" \
				% r["reasons"][0]["arg"]
			out = "布局未执行：金币不足，还差 %d 金币；已保留这次确认" % r["reasons"][0]["arg"]
		else:
			if s.layout_issued.has(n):
				s.layout_drop_nonce(n)
			_not_applied(r["reasons"], q["shown"], r["quote"])
			out = "布局未应用：" + Reasons.join(cat, r["reasons"])
	if visible:
		refresh_status()
	return out


## What differs between the confirmed quote a and the new quote b.
func _changes(a: Dictionary, b) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(b) != TYPE_DICTIONARY or not b.get("ok", false):
		out.append("新的报价不可用：" + (Reasons.join(cat, b["reasons"]) if typeof(b) == TYPE_DICTIONARY else "无"))
		return out
	for k in [["buy_C", "采购支出"], ["refund_C", "出售回收"], ["net_C", "净支出（负数为净收入）"]]:
		if a[k[0]] != b[k[0]]:
			out.append("%s：%d 金币 → %d 金币" % [k[1], a[k[0]], b[k[0]]])
	var fa := _facts(a)
	var fb := _facts(b)
	for t in fb:
		if not (t in fa):
			out.append("现在：" + t)
	for t in fa:
		if not (t in fb):
			out.append("原来：" + t)
	if out.is_empty():
		out.append("设备状态或退款依据已变化")
	return out


func _applied(e: Dictionary, replayed: bool) -> void:
	held = {}
	if replayed:
		apply_msg.text = Reasons.replayed(e)
	else:
		apply_msg.text = "已应用到游戏并保存（第 %d 代）；回执见差额表上方" % m.session.last_saved_seq
	result_lines = PackedStringArray([_receipt_text(e)])
	notice = "布局已应用到游戏；草稿已按新的当前布局重新初始化"
	_reset_draft()


func _receipt_text(e: Dictionary) -> String:
	var res: Dictionary = e["result"]
	var parts := PackedStringArray()
	if not res["sold"].is_empty():
		parts.append("出售 " + Reasons.ids_text(res["sold"]))
	if not res["moved"].is_empty():
		parts.append("移动 " + Reasons.ids_text(res["moved"]))
	if not res["bought"].is_empty():
		parts.append("新建 " + Reasons.ids_text(res["bought"]))
	var net_v: int = Dec.parse(res["net_C"])["v"]
	parts.append(("净支出 %d 金币" % net_v) if net_v >= 0 else ("净收入 %d 金币" % -net_v))  # R9d4 §7
	return "回执（t=%d，场地 %s）：%s" % [e["t"], e["field"], "；".join(parts)]


## A transaction left pending by a failed game save: once memory no longer holds it, its receipt is
## looked up by nonce (a retry committed it) and shown; the catch-up after the retry does not clear it.
func _check_pending() -> void:
	var s = m.session
	if pending_nonce == "" or not s.layout_pending.is_empty():
		return
	var e = null
	for x in s.world["layout_txn_log"]:
		if x["nonce"] == pending_nonce:
			e = x
	pending_nonce = ""
	if e == null:
		result_lines = PackedStringArray()
		apply_msg.text = "布局交易没有保存，未应用：%s" % s.message
		return
	apply_msg.text = "重试成功：布局交易已应用并保存；回执见差额表上方"
	result_lines = PackedStringArray([_receipt_text(e)])
	notice = "布局已应用到游戏；草稿已按新的当前布局重新初始化"
	_reset_draft()


func _reset_draft() -> void:
	if building_kind() == "":
		dinput.focus_lost()
	items = _field_items()
	dirty = false
	sel = 0
	dview.selected = 0
	_rebuild()


## §6.2: an edit, load, cancel or close ends the confirmation kept after COINS_SHORT (memory only).
func _drop_held() -> void:
	if held.is_empty():
		return
	m.session.layout_drop_nonce(held["nonce"])
	held = {}


func _edited() -> void:
	if not held.is_empty():
		_drop_held()
		result_lines = PackedStringArray()
		apply_msg.text = "草稿已修改：保留的确认已取消"


## Back / Esc / a state change closed the apply confirmation without Confirm: it ends here.
func _on_ask_closed() -> void:
	if not _shown.is_empty():
		_shown = {}
		_shown_lines = PackedStringArray()
		var t := "已返回，未执行" if can_edit() else "状态已变化，确认已关闭，未执行"
		if not held.is_empty():
			_drop_held()
			t += "；保留的确认已取消"
		apply_msg.text = t
		if visible:
			_refresh_side()
	if visible:
		dview.grab_focus()


# ---------------------------------------------------------------- blueprints


func _reload_list() -> void:
	var keep = _picked().get("id", bp_id)
	bp_list.clear()
	entries = []
	var r: Dictionary = bp.list(fid)
	if not r["ok"]:
		bp_used.text = "图纸列表读取失败：" + r["error"]
		return
	for e in r["entries"]:
		if e["kind"] == "deleted":
			continue
		if e["kind"] == "valid":
			bp_list.add_item("%s（第 %d 代）" % [e["name"], e["gen"]])
		else:
			bp_list.add_item("［不能载入：%s］%s" % [e["error"], e["name"] if e["name"] != "" else e["id"].substr(0, 8)])
		entries.append(e)
		if e["id"] == keep:
			bp_list.select(entries.size() - 1)
	bp_used.text = "本场地图纸 %d / %d 份" % [r["used"], r["max"]]


func _picked() -> Dictionary:
	var s: PackedInt32Array = bp_list.get_selected_items()
	if s.is_empty() or s[0] >= entries.size():
		return {}
	return entries[s[0]]


func _on_pick(i: int) -> void:
	if i < entries.size() and entries[i]["name"] != "":
		name_edit.text = entries[i]["name"]
	_refresh_side()


## L-07: loading replaces the draft only (never applies); unsaved edits need a confirmation first.
func _on_load() -> void:
	var e := _picked()
	if not can_edit() or e.get("kind", "") != "valid":
		return
	if dirty:
		_ask_id = e["id"]
		ask.open("load", "载入图纸到草稿", PackedStringArray([
			"草稿里有未保存的编辑，载入“%s”会覆盖它们。" % e["name"],
			"载入只改变草稿，不应用到游戏。"]), "覆盖草稿并载入")
		return
	_load(e["id"])


func _load(id: String) -> void:
	var r: Dictionary = bp.read(fid, id)
	if not r["ok"]:
		bp_msg.text = "未载入：" + r["error"]
		_reload_list()
		_refresh_side()
		return
	if building_kind() == "":
		dinput.focus_lost()
	items = r["items"]
	dirty = false
	bp_id = id
	name_edit.text = r["name"]
	sel = 0
	dview.selected = 0
	bp_msg.text = "已载入图纸“%s”（第 %d 代）到草稿；未应用" % [r["name"], r["gen"]]
	notice = "草稿：" + bp_msg.text
	_edited()
	_rebuild()


## Saves the draft as the current blueprint's next generation, or as a new blueprint. A failure keeps
## the draft and its unsaved mark; only blueprint files are written either way.
func _on_save(as_new: bool) -> void:
	if not can_edit():
		return
	# FT-06 K4e: saved through the Session, which also records the TUT-07 save fact (bridge).
	var r: Dictionary = m.session.save_blueprint(fid, null if as_new else bp_id, name_edit.text, items)
	if r["ok"]:
		dirty = false
		bp_id = r["id"]
		name_edit.text = r["name"]
		_bp_base = "图纸已保存：“%s”（第 %d 代）；游戏未改变" % [r["name"], r["gen"]]
		if r["cleanup_warning"] != "":
			_bp_base += "；" + r["cleanup_warning"]
		_bp_note = TUTORIAL_NOTE.get(r.get("tutorial", ""), "")
		bp_msg.text = _bp_base + _bp_note
	else:
		_bp_base = ""
		var err: String = r["error"]
		bp_msg.text = (err if err.begins_with("图纸未保存") else "图纸未保存：" + err) + "；草稿保留"
	_reload_list()
	_refresh_side()


## FT-06 K4f: true while the Session's bridge record for this field is queued or pending (result not
## known); read from Session.tutorial_bridge, never guessed from the UI.
func bridge_waiting() -> bool:
	return m != null and m.session.tutorial_bridge(fid).get("status", "") in ["queued", "pending"]


## The tutorial note of the last save follows the bridge result (queued -> saved, pending -> saved /
## unrecorded), so the dialog never keeps an outdated "处理中".
func _refresh_bridge_note() -> void:
	if _bp_base == "" or bp_msg.text != _bp_base + _bp_note:
		return
	var note: String = TUTORIAL_NOTE.get(m.session.tutorial_bridge(fid).get("status", ""), "")
	if note != _bp_note:
		_bp_note = note
		bp_msg.text = _bp_base + note


func _on_delete() -> void:
	var e := _picked()
	if not can_edit() or not (e.get("kind", "") in ["valid", "invalid"]):
		return
	_ask_id = e["id"]
	ask.open("delete", "删除图纸确认", PackedStringArray([
		"删除“%s”？删除后不能恢复。" % (e["name"] if e["name"] != "" else e["id"].substr(0, 8)),
		"只删除图纸文件，不改变游戏和草稿。"]), "确认删除图纸", "保留图纸")


## Confirm of the open confirmation. A second press after it closed (double click) does nothing.
func _on_ask(tag: String) -> void:
	if not ask.visible:
		return
	if tag == "info":
		ask.close()
		return
	var shown := _shown
	_shown = {}
	_shown_lines = PackedStringArray()
	ask.close()
	if not can_edit():
		_drop_held()
		return
	match tag:
		"apply":
			if not shown.is_empty():
				_confirm_apply(shown)
		"load":
			_load(_ask_id)
		"delete":
			var r: Dictionary = bp.delete(fid, _ask_id)
			if r["ok"]:
				if bp_id == _ask_id:
					bp_id = null
				bp_msg.text = "图纸已删除" + ("；" + r["cleanup_warning"] if r["cleanup_warning"] != "" else "")
			else:
				bp_msg.text = "未删除：" + r["error"]
			_reload_list()
			_refresh_side()


# ---------------------------------------------------------------- MapInput host (draft only)


func h_cell_at(p: Vector2) -> Vector2i:
	return dview.hit_cell(p)


func h_cell_raw(p: Vector2) -> Vector2i:
	return dview.basis.cell_raw(p)


func h_occupant(c: Vector2i) -> int:
	return dview.occ_at(c)


func h_select(id: int) -> void:
	sel = id
	dview.selected = id
	_refresh_side()


func h_device(id: int) -> Dictionary:
	return World.device(dw, id)


func h_selected() -> int:
	return sel


func h_can_edit() -> bool:
	return can_edit()


func h_preview(p: Dictionary) -> void:
	preview = p
	preview_reasons = []
	if not p.is_empty():
		var it := {"kind": p["kind"], "x": p["x"], "y": p["y"], "rot": p["rot"]}
		if p["self_id"] == 0:
			preview_reasons = _reasons(-1, it)
		else:
			var f: Dictionary = p["from"]
			if not (f["x"] == p["x"] and f["y"] == p["y"] and f["rot"] == p["rot"]):
				preview_reasons = _reasons(p["self_id"] - 1, it)
	dview.set_preview(p, preview_reasons.is_empty())
	_refresh_side()


func h_build(kind: String, a: Vector2i, rot: int) -> void:
	if not can_edit():
		return
	var it := {"kind": kind, "x": a.x, "y": a.y, "rot": rot}
	var why := _reasons(-1, it)
	if not why.is_empty():
		notice = "草稿：不能放置 %s：%s" % [kind, Reasons.join(cat, why)]
		_refresh_side()
		return
	items.append(it)
	dirty = true
	notice = "草稿：已放置 %s 于 %s（未应用）" % [kind, _at(it)]
	_edited()
	_rebuild()


func h_move(d: Dictionary, a: Vector2i, rot: int) -> Dictionary:
	if not can_edit():
		return {"ok": false, "reasons": [{"code": STATE_CODE.get(m.session.state, "READ_ONLY"), "arg": null}]}
	var it := {"kind": d["kind"], "x": a.x, "y": a.y, "rot": rot}
	var why := _reasons(d["id"] - 1, it)
	if not why.is_empty():
		return {"ok": false, "reasons": why}
	items[d["id"] - 1] = it
	dirty = true
	notice = "草稿：已移动 %s 到 %s（未应用）" % [cat.kinds[d["kind"]]["name"], _at(it)]
	_edited()
	_rebuild()
	return {"ok": true, "reasons": []}


func h_rejected(reasons: Array) -> void:
	notice = "草稿：未移动，留在原位：" + Reasons.join(cat, reasons)
	_refresh_side()


func h_notice(t: String) -> void:
	notice = "草稿：" + t
	_refresh_side()


func h_pan(d: Vector2) -> void:
	dview.pan_by(d)


func h_zoom(p: Vector2, dir: int) -> bool:
	return dview.zoom_step(p, dir)


func h_build_start_anchor() -> Vector2i:
	if dview.hover != GridBasis.NONE:
		return dview.hover
	var mr: Rect2i = dview.map_rect()
	var c: Vector2i = dview.basis.cell_raw(Vector2(mr.get_center()))
	return Vector2i(clampi(c.x, 0, dview.basis.w - 1), clampi(c.y, 0, dview.basis.h - 1))


func h_build_ended() -> void:
	_refresh_side()


func h_follow() -> void:
	dview.follow()


func h_cursor_ok() -> bool:
	return visible and dview.has_focus()


func h_cursor_clamp(c: Vector2i) -> Vector2i:
	return dview.cursor_clamp(c)
