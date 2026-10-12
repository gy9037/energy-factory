extends Control
# P5 field map: fixed logical cells (96x72) on one ground. Terrain art is decoration only
# (mouse_filter=IGNORE, never inside a buildable cell); hit, focus and buildability come
# from the cell controls and the real model.
const View=preload("res://src/p5_view.gd")
const Cell=preload("res://src/p5_cell.gd")
const LABEL_W:=22.0
const LABEL_H:=18.0
const PAD:=14.0
const ICON:=Rect2(20,2,56,56)
const PILL:=Rect2(22,55,52,15)
const BAR:=Rect2(24,50,48,4)
# Light motion (D1): a thin ring inset 7 px, drawn before the icon, frames, overlays and the
# status label, so it can only show through empty pixels and never covers information.
const RING_INSET:=7.0
const PULSE_HOT:=1.2
const PULSE_REPAIR:=2.0
const STATIC_ALPHA:=0.75
# Decoration slots: [terrain file, zone, fraction along zone]. Purely visual.
const DECOR:=[["vegetation-grove","left",0.08],["rock-cluster-a","left",0.42],["vegetation-shrubs","left",0.72],
	["vegetation-tree","top",0.12],["rock-cluster-b","top",0.55],["vegetation-shrubs","bottom",0.2],
	["rock-cluster-c","bottom",0.62],["vegetation-tree","bottom",0.9]]

var ui
var cells:Array=[]
var decor:Array=[]
var river:TextureRect
var center_rock:TextureRect
var top:Control
var origin:=Vector2.ZERO
var hover_cell=null
var sb:={}
var pulsing:Array=[]
var anim_t:=0.0

func _init()->void:
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_PASS

func setup(owner_ui)->void:
	ui=owner_ui
	river=_decor_rect("river-bank",TextureRect.STRETCH_SCALE)
	for d in DECOR:decor.append(_decor_rect(d[0],TextureRect.STRETCH_KEEP_ASPECT_CENTERED))
	center_rock=_decor_rect("center-rock-soil-2x2",TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	for y in range(6):
		for x in range(6):
			var c:=Cell.new();c.map=self;c.gx=x;c.gy=y;c.size=View.CELL;c.name="Cell_%d_%d"%[x,y]
			add_child(c);cells.append(c)
	for c in cells:
		c.focus_neighbor_left=c.get_path_to(cell(maxi(c.gx-1,0),c.gy))
		c.focus_neighbor_right=c.get_path_to(cell(mini(c.gx+1,5),c.gy))
		c.focus_neighbor_top=c.get_path_to(cell(c.gx,maxi(c.gy-1,0)))
		c.focus_neighbor_bottom=c.get_path_to(cell(c.gx,mini(c.gy+1,5)))
	top=Control.new();top.name="TopLayer";top.mouse_filter=Control.MOUSE_FILTER_IGNORE
	top.draw.connect(draw_top);add_child(top)
	retheme()
	resized.connect(arrange)

func _decor_rect(file:String,stretch:int)->TextureRect:
	var t:=TextureRect.new();t.name="Decor_"+file;t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.stretch_mode=stretch;t.set_meta("terrain",file)
	add_child(t);return t

func cell(x:int,y:int):return cells[y*6+x]
func rows()->int:return View.rows(ui.field)
func grid_rect()->Rect2:return Rect2(origin,Vector2(6*View.CELL.x,rows()*View.CELL.y))
func min_size()->Vector2:return Vector2(6*View.CELL.x+LABEL_W+2*PAD,rows()*View.CELL.y+LABEL_H+2*PAD)
func cell_rect(x:int,y:int)->Rect2:return Rect2(origin+Vector2(x*View.CELL.x,y*View.CELL.y),View.CELL)

func retheme()->void:
	var th=ui.th
	for t in decor+[river,center_rock]:t.texture=th.terrain(t.get_meta("terrain"))
	var ground:StyleBoxFlat=th.box(th.mat("ground"),th.c("line"),0,10,Vector4.ZERO)
	var line:Color=th.mat("gridLine");line.a=th.mat_value("gridOpacity")
	var soft:Color=th.c("soft");var accent:Color=th.c("accent")
	sb={"ground":ground,
		"grid":_frame(Color(0,0,0,0),line,1,6),
		"hover":_frame(Color(soft,.45),Color(accent,.7),1,6),
		# Opaque border (F5): its colour no longer depends on the grass texture under it.
		"valid":_frame(Color(soft,.3),accent,1,6),
		"sel_bg":_frame(Color(soft,.78),Color(0,0,0,0),0,6),
		"sel":_frame(Color(0,0,0,0),accent,2,6),
		"heat":_frame(Color(0,0,0,0),th.c("danger"),2,4),
		"ok":_frame(Color(0,0,0,0),accent,2,6),
		"bad":_frame(Color(th.c("danger"),.08),th.c("danger"),2,6),
		"pill":_frame(th.c("panel"),Color(0,0,0,0),0,4),
		"ring":_frame(Color(0,0,0,0),Color.WHITE,2,4),
		"bubble":_frame(th.c("panel"),th.c("line"),1,6),
		"block":_frame(Color(th.c("panel"),.88),th.c("line"),1,4),
		"focus":th.focus_ring()}
	for c in cells:c.sig=""
	queue_redraw();top.queue_redraw()

func _frame(bg:Color,border:Color,width:int,radius:int)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=border;s.set_border_width_all(width);s.set_corner_radius_all(radius)
	s.draw_center=bg.a>0;s.anti_aliasing=true
	return s

func arrange()->void:
	if ui==null:return
	var n:=rows();var gsize:=Vector2(6*View.CELL.x,n*View.CELL.y)
	origin=Vector2(round((size.x-gsize.x-LABEL_W)/2+LABEL_W),round(maxf(PAD+LABEL_H,(size.y-gsize.y-LABEL_H)/2+LABEL_H)))
	for c in cells:
		c.visible=c.gy<n;c.position=origin+Vector2(c.gx*View.CELL.x,c.gy*View.CELL.y);c.size=View.CELL
	top.position=Vector2.ZERO;top.size=size
	var g:=Rect2(origin-Vector2(LABEL_W,LABEL_H),gsize+Vector2(LABEL_W,LABEL_H))
	var zones:={"left":Rect2(6,8,g.position.x-14,size.y-16),"right":Rect2(g.end.x+8,0,size.x-g.end.x-8,size.y),
		"top":Rect2(g.position.x,6,gsize.x+LABEL_W,g.position.y-12),"bottom":Rect2(g.position.x,g.end.y+6,gsize.x+LABEL_W,size.y-g.end.y-12)}
	var rz:Rect2=zones.right
	river.visible=rz.size.x>=56
	river.position=Vector2(rz.position.x+4,0);river.size=Vector2(minf(rz.size.x-8,150),size.y)
	for i in range(DECOR.size()):
		var t:TextureRect=decor[i];var z:Rect2=zones[DECOR[i][1]];var f:float=DECOR[i][2]
		var tex:Vector2=t.texture.get_size() if t.texture else Vector2(100,80)
		var horizontal:bool=DECOR[i][1] in ["top","bottom"]
		var limit:float=minf(z.size.y,96.0) if horizontal else minf(z.size.x,120.0)
		var s:Vector2=tex*(limit/(tex.y if horizontal else tex.x))
		if horizontal and s.x>z.size.x*0.3:s*=z.size.x*0.3/s.x
		t.size=s
		t.position=z.position+(Vector2((z.size.x-s.x)*f,(z.size.y-s.y)/2) if horizontal else Vector2((z.size.x-s.x)/2,(z.size.y-s.y)*f))
		t.visible=s.x>=28 and s.y>=24
	center_rock.visible=ui.field==1
	var block:=cell_rect(2,2).merge(cell_rect(3,3))
	center_rock.position=block.position+Vector2(8,6);center_rock.size=block.size-Vector2(16,12)
	queue_redraw();top.queue_redraw()

# Called from the UI refresh; repaints only cells whose visible data changed.
func sync()->void:
	var g:Dictionary=ui.game();var hints:Dictionary=ui.mode_hints()
	pulsing=[]
	for c in cells:
		if not c.visible:continue
		var b:=View.building_at(g,ui.field,c.gx,c.gy)
		var s:=View.status(g,ui.field,b) if not b.is_empty() else {}
		var h:Dictionary=hints.get(Vector2i(c.gx,c.gy),{})
		var rep:Dictionary=s.get("repair",{})
		if pulse_period(s)>0:pulsing.append(c)
		var key:="%d|%s|%s|%s|%s|%s|%s|%d|%s|%s|%s"%[ui.field,View.mask(g,ui.field,c.gx,c.gy),b.get("kind",""),b.get("id",""),s.get("label",""),
			s.get("tl",""),s.get("hot",false),rep.get("left",-1),b.has("id") and int(b.id)==ui.selected,h.get("ok",false),c==hover_cell]
		key+="|%s|%d|%s|%s"%[ui.th.mode,ui.move_id,b.get("damage",""),ui.motion]
		if key!=c.sig:
			c.sig=key;c.queue_redraw()
			c.tooltip_text=_tooltip(g,c,b,s)
	top.queue_redraw()

# Which cells pulse: active risk (overheat on a device that is not already heat-broken, which
# has its own static danger frame) or an active repair. 0 = no ring.
func pulse_period(s:Dictionary)->float:
	if s.is_empty():return 0.0
	if s.hot and s.tl!="heat_broken":return PULSE_HOT
	if not s.repair.is_empty():return PULSE_REPAIR
	return 0.0

# Ring alpha. The no-motion path (ui.motion=false) is a fixed alpha with no per-frame redraw.
func pulse_alpha(period:float)->float:
	if not ui.motion:return STATIC_ALPHA
	return 0.3+0.6*(0.5+0.5*sin(TAU*anim_t/period))

# Animation clock lives here (not in the session loop): it only repaints pulsing cells while
# motion is on and the field is shown. Nothing here touches game state.
func _process(dt:float)->void:
	if ui==null or not ui.motion or not is_visible_in_tree() or pulsing.is_empty():return
	anim_t=fmod(anim_t+dt,60.0);tick_anim()

func tick_anim()->void:
	for c in pulsing:c.queue_redraw()

func _tooltip(g:Dictionary,c,b:Dictionary,s:Dictionary)->String:
	var at:=View.coord(c.gx,c.gy)
	if b.is_empty():
		match View.mask(g,ui.field,c.gx,c.gy):
			"blocked":return at+" · 不可建（场地原有禁建格）"
			"locked":return at+" · 需扩建场地A后可建"
		return at+" · 空位"
	var text:="%s · %s #%d · %s"%[at,View.NAMES[b.kind],int(b.id),s.detail]
	var ri:=View.repair_info(g,ui.field,b)
	if not ri.is_empty():text+=" · 剩余 %d / %d 秒"%[ri.left,ri.total]
	if s.risk!="":text+="\n"+s.risk
	return text

func set_hover(c,on:bool)->void:
	if on:hover_cell=c
	elif hover_cell==c:hover_cell=null
	ui.on_target_changed()
	sync()

func focus_moved(_c)->void:
	ui.on_target_changed()
	top.queue_redraw()

func activate(x:int,y:int)->void:ui.activate_cell(x,y)

# Cell that a build/move preview snaps to: pointer first, else keyboard focus.
func target():
	if hover_cell!=null and hover_cell.visible:return hover_cell
	if not is_inside_tree():return null
	var f:Control=get_viewport().gui_get_focus_owner()
	if f!=null and f in cells:return f
	return null

func _draw()->void:
	var th=ui.th
	draw_style_box(sb.ground,Rect2(Vector2.ZERO,size))
	var tile:Texture2D=th.terrain("ground-grass-soil-tile")
	draw_texture_rect(tile,Rect2(Vector2(10,10),size-Vector2(20,20)),true,Color(1,1,1,.55))
	var font:=get_theme_font("font","Label");var ink:Color=th.c("ink")
	for x in range(6):
		draw_string(font,origin+Vector2(x*View.CELL.x,-5),View.COLS[x],HORIZONTAL_ALIGNMENT_CENTER,View.CELL.x,12,ink)
	for y in range(rows()):
		draw_string(font,origin+Vector2(-LABEL_W,y*View.CELL.y+View.CELL.y/2+5),str(y+1),HORIZONTAL_ALIGNMENT_CENTER,LABEL_W-4,12,ink)
	if ui.field==1:
		var block:=cell_rect(2,2).merge(cell_rect(3,3)).grow(-3)
		var soil:Color=th.ter("rockShadow");soil.a=.55
		draw_style_box(_frame(soil,Color(0,0,0,0),0,10),block)

func draw_cell(c)->void:
	var th=ui.th;var g:Dictionary=ui.game();var fi:int=ui.field
	var r:=Rect2(Vector2.ZERO,View.CELL)
	var m:=View.mask(g,fi,c.gx,c.gy)
	if m=="blocked":
		if c==hover_cell:c.draw_style_box(sb.grid,r.grow(-1))
		return
	if m=="locked":
		var hatch:Color=th.mat("side");hatch.a=.16
		for i in range(-4,9):
			var a:=Vector2(i*14,0);var b:=a+Vector2(72,72)
			var clip:=_clip_segment(a,b,r.grow(-2))
			if clip.size()==2:c.draw_line(clip[0],clip[1],hatch,1.0,true)
		c.draw_style_box(sb.grid,r.grow(-1))
		if c==hover_cell:c.draw_style_box(sb.hover,r.grow(-1))
		return
	var b:=View.building_at(g,fi,c.gx,c.gy)
	var hints:Dictionary=ui.mode_hints();var h:Dictionary=hints.get(Vector2i(c.gx,c.gy),{})
	var selected:bool=not b.is_empty() and int(b.id)==ui.selected
	c.draw_style_box(sb.grid,r.grow(-1))
	if h.get("ok",false):c.draw_style_box(sb.valid,r.grow(-1))
	elif c==hover_cell and hints.is_empty():c.draw_style_box(sb.hover,r.grow(-1))
	if selected:c.draw_style_box(sb.sel_bg,r.grow(-1))
	if b.is_empty():
		var cross:Color=th.c("accent") if h.get("ok",false) else th.mat("side")
		if not h.get("ok",false):cross.a=th.mat_value("anchorOpacity")
		var mid:=r.get_center()
		c.draw_line(mid-Vector2(4,0),mid+Vector2(4,0),cross,1.0,true);c.draw_line(mid-Vector2(0,4),mid+Vector2(0,4),cross,1.0,true)
		return
	var s:=View.status(g,fi,b)
	var period:=pulse_period(s)
	if period>0:
		var ring:StyleBoxFlat=sb.ring
		var col:Color=th.c("warning") if s.hot else th.c("accent");col.a=pulse_alpha(period)
		ring.border_color=col;c.draw_style_box(ring,r.grow(-RING_INSET))
	var alpha:=0.35 if int(b.id)==ui.move_id else 1.0
	c.draw_texture_rect(th.building(b.kind),ICON,false,Color(1,1,1,alpha))
	if b.damage=="heat_broken":c.draw_style_box(sb.heat,r.grow(-4))
	if selected:c.draw_style_box(sb.sel,r.grow(-1))
	if s.tl!="":c.draw_texture_rect(th.overlay(s.tl),ICON,false)
	if s.hot:c.draw_texture_rect(th.overlay("overheat"),ICON,false)
	if s.auto:c.draw_texture_rect(th.overlay("auto_maint"),ICON,false)
	if selected:c.draw_texture_rect(th.overlay("selected"),ICON,false)
	if not s.repair.is_empty():
		var total:int=maxi(1,View.repair_total(g,fi,int(b.id)))
		var done:float=clampf(float(total-int(s.repair.left))/total,0.0,1.0)
		c.draw_rect(BAR,th.c("line"));c.draw_rect(Rect2(BAR.position,Vector2(BAR.size.x*done,BAR.size.y)),th.c("accent"))
	if s.label!="":
		c.draw_style_box(sb.pill,PILL)
		var tone:Color=th.c(s.tone)
		_text(PILL,s.label,12,tone,c)

func _text(rect:Rect2,text:String,font_size:int,color:Color,on:CanvasItem)->void:
	var font:=get_theme_font("font","Label")
	var base:=rect.position.y+(rect.size.y-font.get_height(font_size))/2+font.get_ascent(font_size)
	on.draw_string(font,Vector2(rect.position.x,base),text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,font_size,color)

func _clip_segment(a:Vector2,b:Vector2,r:Rect2)->Array:
	# Liang-Barsky clip of a hatch line to the cell rect.
	var t0:=0.0;var t1:=1.0;var d:=b-a
	for e in [[-d.x,a.x-r.position.x],[d.x,r.end.x-a.x],[-d.y,a.y-r.position.y],[d.y,r.end.y-a.y]]:
		if e[0]==0:
			if e[1]<0:return []
			continue
		var t:float=e[1]/e[0]
		if e[0]<0:t0=maxf(t0,t)
		else:t1=minf(t1,t)
	if t0>t1:return []
	return [a+d*t0,a+d*t1]

func draw_top()->void:
	if ui==null:return
	var th=ui.th;var g:Dictionary=ui.game();var fi:int=ui.field
	for t in tags():_tag(t.rect,t.lines,th.c("ink"))
	var sel:=View.find(g,fi,ui.selected)
	if not sel.is_empty():
		for o in View.cooling_partners(g,fi,sel):
			var from:=cell_rect(int(o.x),int(o.y)).get_center();var to:=cell_rect(int(sel.x),int(sel.y)).get_center()
			if sel.kind=="cooler":
				var tmp:=from;from=to;to=tmp
			var mid:=(from+to)/2;var dir:=(to-from).normalized()
			_arrow(mid-dir*12,mid+dir*12,th.c("accent"))
	var t=target()
	if t!=null and (ui.build_kind!="" or ui.move_id>=0):
		var r:=cell_rect(t.gx,t.gy);var h:Dictionary=ui.cell_hint(t.gx,t.gy)
		var kind:String=ui.build_kind
		if ui.move_id>=0:kind=View.find(g,fi,ui.move_id).get("kind","g1")
		top.draw_texture_rect(th.building(kind),Rect2(r.position+ICON.position,ICON.size),false,Color(1,1,1,.55))
		top.draw_style_box(sb.ok if h.get("ok",false) else sb.bad,r.grow(-1))
		var bub:=bubble()
		if not bub.is_empty():
			top.draw_style_box(sb.bubble,bub.rect)
			_text(bub.rect,bub.text,12,th.c("ink") if bub.ok else th.c("danger"),top)
	var f:Control=get_viewport().gui_get_focus_owner()
	if f!=null and f in cells and f.visible:
		top.draw_style_box(sb.focus,cell_rect(f.gx,f.gy))

# Map tags drawn on the top layer: the A-field expansion notice and the B-field 禁建 block.
func tags()->Array:
	var list:=[]
	if ui.field==0 and not ui.game().expanded:
		var block:=cell_rect(4,0).merge(cell_rect(5,3))
		list.append({"rect":Rect2(block.get_center()-Vector2(52,22),Vector2(104,44)),"lines":["需扩建",ui.cost_text("expand")+" 金币"]})
	if ui.field==1:
		var block:=cell_rect(2,2).merge(cell_rect(3,3))
		list.append({"rect":Rect2(block.position+Vector2(block.size.x/2-32,block.size.y-30),Vector2(64,22)),"lines":["禁建"]})
	return list

# Build/move hint bubble next to the target cell. It may only sit over empty, locked or blocked
# cells or the lower margin: never over another building's cell (icon, status label, repair bar,
# selection frame, cooling arrows), the column letters, or a map tag (D1). If neither side is
# free it is omitted; the same text is always in the build bar.
func bubble()->Dictionary:
	var t=target()
	if t==null or (ui.build_kind=="" and ui.move_id<0):return {}
	var h:Dictionary=ui.cell_hint(t.gx,t.gy);var text:String=h.get("text","")
	if text=="":return {}
	var font:=get_theme_font("font","Label")
	var w:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+16
	var r:=cell_rect(t.gx,t.gy)
	var above:=r.position.y-26;var below:=r.end.y+4
	for y in ([above,below] if t.gy>0 else [below,above]):
		var box:=Rect2(Vector2(clampf(r.get_center().x-w/2,2,size.x-w-2),y),Vector2(w,22))
		if box.position.y<2 or box.end.y>size.y-2:continue
		if bubble_clear(box,t.gx,t.gy):return {"rect":box,"text":text,"ok":h.get("ok",false)}
	return {}

func bubble_clear(box:Rect2,tx:int,ty:int)->bool:
	if box.position.y<origin.y:return false
	for t in tags():
		if t.rect.intersects(box):return false
	for b in ui.game().core.fields[ui.field].buildings:
		if int(b.x)==tx and int(b.y)==ty:continue
		if cell_rect(int(b.x),int(b.y)).intersects(box):return false
	return true

func _tag(box:Rect2,lines:Array,color:Color)->void:
	top.draw_style_box(sb.block,box)
	var h:=box.size.y/lines.size()
	for i in range(lines.size()):
		_text(Rect2(box.position+Vector2(0,i*h),Vector2(box.size.x,h)),lines[i],12,color,top)

func _arrow(a:Vector2,b:Vector2,color:Color)->void:
	var d:=(b-a).normalized();var n:=Vector2(-d.y,d.x)
	top.draw_line(a,b-d*4,color,2.0,true)
	top.draw_colored_polygon(PackedVector2Array([b,b-d*8+n*5,b-d*8-n*5]),color)
