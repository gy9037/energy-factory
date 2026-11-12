extends "res://src/p3_model.gd"
const PRICES={"g2":80000,"battery":40000}
static func command(state:Dictionary,cmd:Dictionary)->Dictionary:
	var g:Dictionary=state.game
	var action:String=cmd.get("action","")
	var kind:String=cmd.get("kind","")
	if action=="build" and kind=="lab" and not g.expanded:return {"ok":false,"reason":"先扩建场地A，再建研究室","state":state}
	if action=="research":
		if kind in PRICES:
			if not g.expired.has("auto_unlocked") or g.core.research<PRICES[kind]:return {"ok":false,"reason":"需要自动维护科技和足额研究点","state":state}
			var r:=super.command(state,cmd)
			if r.ok:r.state.game.core.research-=PRICES[kind]-B.TECH[kind]
			return r
		if kind=="field_b" and (not g.expanded or not "g2" in g.core.tech or not "battery" in g.core.tech):return {"ok":false,"reason":"需要扩建、高载和储能科技","state":state}
	return super.command(state,cmd)
