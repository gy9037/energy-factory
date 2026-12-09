extends Control
# P5 region view (区域选择图), v5 direction drawn live. The landscape is decoration only;
# each site footprint and its buildings are projected from the real field data. Entering a
# site never pays anything; activation of field B is a separate explicit button.
const View=preload("res://src/p5_view.gd")
const CW:=30.0
const CH:=15.0
# Purely visual terrain props: [file, fx, fy, height].
const PROPS:=[["vegetation-tree",0.05,0.30,64],["vegetation-tree",0.36,0.22,56],["vegetation-shrubs",0.13,0.86,40],
	["rock-cluster-b",0.31,0.80,44],["vegetation-tree",0.58,0.26,60],["vegetation-grove",0.90,0.30,70],
	["rock-cluster-a",0.95,0.70,44],["vegetation-shrubs",0.60,0.88,36],["rock-cluster-c",0.70,0.20,36]]

var ui
var cards:Array=[]
var card_title:Array=[]
var card_state:Array=[]
var card_sum:Array=[]
var card_btn:Array=[]
var alert_card:PanelContainer
var alert_title:Label
var alert_text:Label
var hover_site:=-1
var sig:=""

func _init()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP

func setup(owner_ui)->void:
	ui=owner_ui
	for fi in range(2):
		var card:=PanelContainer.new();card.theme_type_variation="MapCard";card.name="EntryCard%s"%["A","B"][fi]
		var row:=HBoxContainer.new();row.add_theme_constant_override("separation",16);card.add_child(row)
		var col:=VBoxContainer.new();col.add_theme_constant_override("separation",2);col.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(col)
		var t:=Label.new();t.theme_type_variation="PanelTitle";t.text=View.field_name(fi).replace("场地","场地 ");col.add_child(t)
		var s:=Label.new();s.theme_type_variation="MutedLabel";col.add_child(s)
		var m:=Label.new();m.theme_type_variation="AuxLabel";col.add_child(m)
		var b:=Button.new();b.theme_type_variation="PrimaryButton";b.custom_minimum_size=Vector2(112,36);b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var index:=fi;b.pressed.connect(func():ui.site_action(index))
		row.add_child(b)
		add_child(card);cards.append(card);card_title.append(t);card_state.append(s);card_sum.append(m);card_btn.append(b)
	alert_card=PanelContainer.new();alert_card.theme_type_variation="WarnCard";alert_card.name="RegionAlert"
	var v:=VBoxContainer.new();alert_card.add_child(v)
	alert_title=Label.new();alert_title.theme_type_variation="WarnTitle";v.add_child(alert_title)
	alert_text=Label.new();alert_text.theme_type_variation="AuxLabel";alert_text.text="进入对应场地查看与处理";v.add_child(alert_text)
	add_child(alert_card)
	resized.connect(arrange)

func scale_k()->float:return clampf(minf(size.x/1280.0,size.y/720.0),0.75,1.35)

# Screen centre of each site footprint (visual placement only).
func site_center(fi:int)->Vector2:
	var top:float=ui.content_top() if ui else 96.0
	var h:=size.y-top
	return Vector2(size.x*(0.26 if fi==0 else 0.72),top+h*(0.40 if fi==0 else 0.44))

func project(fi:int,x:float,y:float)->Vector2:
	var k:=scale_k();var r:=float(View.rows(fi))
	var o:=site_center(fi)-Vector2((3.0-r/2)*CW*k,(3.0+r/2)*CH*k)
	return o+Vector2((x-y)*CW*k,(x+y)*CH*k)

func footprint(fi:int)->PackedVector2Array:
	var r:=View.rows(fi)
	return PackedVector2Array([project(fi,0,0),project(fi,6,0),project(fi,6,r),project(fi,0,r)])

func arrange()->void:
	if ui==null:return
	var k:=scale_k()
	for fi in range(2):
		var card:PanelContainer=cards[fi]
		card.size=Vector2(300,0);card.reset_size()
		var poly:=footprint(fi)
		var bottom:=poly[2].y
		var x:=poly[3].x-40*k if fi==0 else poly[2].x-card.size.x+40*k
		card.position=Vector2(clampf(x,12,size.x-card.size.x-12),minf(bottom+24*k,size.y-card.size.y-36))
	alert_card.reset_size()
	alert_card.position=Vector2(size.x-alert_card.size.x-ui.page_margin(),ui.content_top())
	queue_redraw()

func sync()->void:
	var g:Dictionary=ui.game();var alerts:Array=ui.current_alerts()
	var per:=[0,0];var worst:=["",""]
	for a in alerts:
		if a.field>=0:
			per[a.field]+=1
			if worst[a.field]=="":worst[a.field]=a.title
	for fi in range(2):
		var on:bool=fi==0 or g.active_b
		var n:int=g.core.fields[fi].buildings.size()
		var st:String="已启用" if on else ("可启用" if g.eligible_b else "未解锁")
		card_state[fi].text="6 × %d · %s"%[View.rows(fi),st]
		card_sum[fi].text=("设备 %d · 告警 %d"%[n,per[fi]]) if on else ("启用需 %s 金币"%ui.cost_text("activate") if g.eligible_b else "需研究场地B科技")
		var b:Button=card_btn[fi]
		if on:b.text="进入场地";b.disabled=false;b.tooltip_text=""
		else:
			var gate:Dictionary=ui.dry({"action":"activate"})
			b.text="启用场地 B";b.disabled=not gate.ok or ui.locked()
			b.tooltip_text="花费 %s 金币启用场地B；场地A继续运行"%ui.cost_text("activate") if gate.ok else ui.reason_text(gate.get("reason",""),{"action":"activate"})
	var lines:=[]
	for a in alerts:
		if a.field<0:lines.append(a.title)
	for fi in range(2):
		if worst[fi]!="":lines.append("%s %s"%[["A","B"][fi],worst[fi]])
	alert_card.visible=not lines.is_empty()
	if alert_card.visible:
		var danger:=false
		for a in alerts:danger=danger or a.tone=="danger"
		alert_card.theme_type_variation="DangerCard" if danger else "WarnCard"
		alert_title.theme_type_variation="DangerTitle" if danger else "WarnTitle"
		alert_title.text="△ 场地告警："+" / ".join(lines)
	var key:=str(ui.th.mode,hover_site,g.active_b,g.eligible_b,g.expanded)
	for fi in range(2):
		for b in g.core.fields[fi].buildings:key+="|%d%s%d%d%s"%[b.id,b.kind,b.x,b.y,View.status(g,fi,b).tl]
	if key!=sig:sig=key;arrange()

func site_at(p:Vector2)->int:
	for fi in range(2):
		if Geometry2D.is_point_in_polygon(p,footprint(fi)):return fi
	return -1

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseMotion:
		var s:=site_at(event.position)
		if s!=hover_site:
			hover_site=s;sig="";queue_redraw()
			mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if s>=0 and ui.site_open(s) else Control.CURSOR_ARROW
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var s:=site_at(event.position)
		if s>=0 and ui.site_open(s):ui.enter_field(s);accept_event()

func _band(points:PackedVector2Array,width:float,color:Color)->void:
	draw_polyline(points,color,width,true)

func _wave(y:float,amp:float,phase:float)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for i in range(33):
		var x:=size.x*i/32.0
		pts.append(Vector2(x,y+sin(i/32.0*TAU*1.2+phase)*amp))
	return pts

func _draw()->void:
	if ui==null:return
	var th=ui.th;var g:Dictionary=ui.game();var k:=scale_k()
	draw_rect(Rect2(Vector2.ZERO,size),th.ter("outside"))
	# Continuous slope bands across the whole map (decoration).
	var light:Color=th.ter("slopeLight");var dark:Color=th.ter("slopeDark")
	_band(_wave(size.y*0.30,22,0.4),70*k,Color(light,.75))
	_band(_wave(size.y*0.33,22,0.4),6*k,Color(dark,.55))
	_band(_wave(size.y*0.86,18,2.1),80*k,Color(light,.7))
	_band(_wave(size.y*0.89,18,2.1),6*k,Color(dark,.5))
	# River valley from top to bottom.
	var river:=PackedVector2Array()
	for i in range(25):
		var t:=i/24.0
		river.append(Vector2(size.x*(0.49+0.035*sin(t*TAU*1.1+0.6)-0.03*t),size.y*t))
	draw_polyline(river,th.ter("bank"),70*k,true)
	draw_polyline(river,th.ter("water"),40*k,true)
	draw_polyline(river,Color(th.c("panel"),.35),2,true)
	for p in PROPS:
		var tex:Texture2D=th.terrain(p[0]);var h:float=p[3]*k
		var s:=Vector2(tex.get_width()*h/tex.get_height(),h)
		draw_texture_rect(tex,Rect2(Vector2(size.x*p[1],ui.content_top()+(size.y-ui.content_top())*p[2])-s/2,s),false)
	for fi in range(2):_draw_site(th,g,fi,k)

func _draw_site(th,g:Dictionary,fi:int,k:float)->void:
	var on:bool=fi==0 or g.active_b
	var poly:=footprint(fi)
	var patch:Color=th.ter("patch");patch.a=0.85 if on else 0.45
	draw_colored_polygon(poly,patch)
	var edge:Color=th.c("accent") if hover_site==fi and on else th.mat("side")
	edge.a=0.9 if hover_site==fi and on else 0.5
	var closed:=poly.duplicate();closed.append(poly[0])
	for i in range(4):draw_dashed_line(closed[i],closed[i+1],edge,1.5 if hover_site!=fi else 2.5,6.0,true)
	if fi==1:
		var rock:Texture2D=th.terrain("center-rock-soil-2x2")
		var c:=project(1,3,3);var s:=Vector2(84,96)*k
		draw_texture_rect(rock,Rect2(c-Vector2(s.x/2,s.y*0.62),s),false,Color(1,1,1,1.0 if on else 0.55))
	if not on:return
	var list:Array=g.core.fields[fi].buildings.duplicate()
	list.sort_custom(func(a,b):return int(a.x)+int(a.y)<int(b.x)+int(b.y) if int(a.x)+int(a.y)!=int(b.x)+int(b.y) else int(a.x)<int(b.x))
	for b in list:
		var c:=project(fi,int(b.x)+0.5,int(b.y)+0.5);var s:=46.0*k
		var r:=Rect2(c-Vector2(s/2,s*0.78),Vector2(s,s))
		draw_texture_rect(th.building(b.kind),r,false)
		var st:=View.status(g,fi,b)
		if st.tl!="":draw_texture_rect(th.overlay(st.tl),r,false)
		if st.hot:draw_texture_rect(th.overlay("overheat"),r,false)
