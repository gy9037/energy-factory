extends RefCounted
## Persistent UI presentation & task-reward milestones stored alongside the save root.
## Never alters World schema-1 keys or grants tech directly.

const Store = preload("res://src/formal/save/world_store.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const PAGES := ["region", "build", "research", "devices", "operations"]
const PREFS := "navigation-progress.txt"
const MAX_READ_BYTES := 262144


static func _parse_recovered_key(key: String) -> Dictionary:
	var parts := key.split(":", false)
	if parts.size() == 3 and parts[1] == "recovered" and parts[0].length() <= 15 and parts[2].length() <= 15 and parts[0].is_valid_int() and parts[2].is_valid_int():
		var did := int(parts[0])
		var end_t := int(parts[2])
		if did > 0 and end_t >= 0:
			return {"ok": true, "did": did, "end_t": end_t}
	return {"ok": false}


static func compact_maint_dismissed(dismissed: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var max_rec: Dictionary = {}
	for raw_k in dismissed.keys():
		var k := str(raw_k)
		if k.is_empty():
			continue
		var parsed := _parse_recovered_key(k)
		if bool(parsed.get("ok", false)):
			var did: int = int(parsed["did"])
			var end_t: int = int(parsed["end_t"])
			if not max_rec.has(did) or end_t > int(max_rec[did]):
				max_rec[did] = end_t
		else:
			out[k] = true
	for did in max_rec.keys():
		out["%d:recovered:%d" % [int(did), int(max_rec[did])]] = true
	return out


static func is_maint_dismissed(dismissed: Dictionary, key: String) -> bool:
	if key.is_empty() or dismissed.is_empty():
		return false
	if dismissed.has(key):
		return true
	var target := _parse_recovered_key(key)
	if not bool(target.get("ok", false)):
		return false
	var t_did: int = int(target["did"])
	var t_end: int = int(target["end_t"])
	for raw_k in dismissed.keys():
		var p := _parse_recovered_key(str(raw_k))
		if bool(p.get("ok", false)) and int(p["did"]) == t_did and int(p["end_t"]) >= t_end:
			return true
	return false


static func default_state() -> Dictionary:
	return {
		"pages": {"region": true, "build": true},
		"guide_skipped": false,
		"onboarding_started": false,
		"onboarding_done": false,
		"devices_visited": false,
		"offline_settled": false,
		"claimed": {},
		"maint_dismissed": {},
		"maint_pending": {},
		"tracked_goal": "",
		"handoff_sig": "",
		"handoff_done": false,
		"nav_valid": false,
	}


static func exists(root_path: String) -> bool:
	return not root_path.is_empty() and Store.member_kind(root_path, PREFS) == "plain"


static func restore(root_path: String) -> Dictionary:
	var st := default_state()
	if root_path.is_empty() or Store.member_kind(root_path, PREFS) != "plain":
		return st
	var file := FileAccess.open(root_path.path_join(PREFS), FileAccess.READ)
	if file == null or file.get_length() > MAX_READ_BYTES:
		return st
	var all_valid := true
	var non_empty := 0
	for raw_line in file.get_as_text().split("\n", false):
		var line := raw_line.strip_edges()
		if line.is_empty():
			continue
		non_empty += 1
		if line in PAGES:
			st["pages"][line] = true
		elif line == "guide_skipped":
			st["guide_skipped"] = true
		elif line == "onboarding_started":
			st["onboarding_started"] = true
		elif line == "onboarding_done":
			st["onboarding_done"] = true
		elif line == "devices_visited":
			st["devices_visited"] = true
		elif line == "offline_settled":
			st["offline_settled"] = true
		elif line == "handoff_done":
			st["handoff_done"] = true
		elif line.begins_with("tracked_goal:"):
			var tg := line.substr(13)
			if tg != "":
				st["tracked_goal"] = tg
			else:
				all_valid = false
		elif line.begins_with("handoff_sig:"):
			var hs := line.substr(12)
			if hs != "":
				st["handoff_sig"] = hs
			else:
				all_valid = false
		elif line.begins_with("claimed:"):
			var tid := line.substr(8)
			if tid != "":
				st["claimed"][tid] = true
			else:
				all_valid = false
		elif line.begins_with("maint_dismissed:"):
			var mk := line.substr(16)
			if mk != "":
				st["maint_dismissed"][mk] = true
			else:
				all_valid = false
		elif line.begins_with("maint_pending:"):
			var mp := line.substr(14).split(":", false)
			if mp.size() == 3 and mp[0].is_valid_int() and mp[1].is_valid_int() and mp[2].is_valid_int():
				var pdid := int(mp[0])
				var pth := int(mp[1])
				var pend := int(mp[2])
				if pdid > 0 and (pth == 0 or pth == 1) and pend >= 0:
					st["maint_pending"][pdid] = {"thermal": pth == 1, "end_t": pend}
				else:
					all_valid = false
			else:
				all_valid = false
		else:
			all_valid = false
	st["maint_dismissed"] = compact_maint_dismissed(st["maint_dismissed"])
	st["nav_valid"] = all_valid and non_empty > 0
	return st


static func remember(store, st: Dictionary) -> Dictionary:
	if not store or not store._lock_is_mine():
		return {"ok": false, "error": "lock_not_held"}
	var target: String = store.root.path_join(PREFS)
	var pending: String = target + ".pending"
	var k_target: String = Store.member_kind(store.root, PREFS)
	var k_pending: String = Store.member_kind(store.root, PREFS + ".pending")
	if k_target not in ["plain", "absent"] or k_pending not in ["plain", "absent"]:
		return {"ok": false, "error": "invalid_member_kind:%s/%s" % [k_target, k_pending]}
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "open_failed:%d" % FileAccess.get_open_error()}
	var lines: PackedStringArray = []
	var pages: Dictionary = st.get("pages", {})
	for page in PAGES:
		if pages.has(page):
			lines.append(page)
	if st.get("guide_skipped", false):
		lines.append("guide_skipped")
	if st.get("onboarding_started", false):
		lines.append("onboarding_started")
	if st.get("onboarding_done", false):
		lines.append("onboarding_done")
	if st.get("devices_visited", false):
		lines.append("devices_visited")
	if st.get("offline_settled", false):
		lines.append("offline_settled")
	if st.get("handoff_done", false):
		lines.append("handoff_done")
	var tracked_goal := str(st.get("tracked_goal", "")).strip_edges()
	if not tracked_goal.is_empty():
		lines.append("tracked_goal:" + tracked_goal)
	var handoff_sig := str(st.get("handoff_sig", "")).strip_edges()
	if not handoff_sig.is_empty():
		lines.append("handoff_sig:" + handoff_sig)
	var claimed_keys: Array = st.get("claimed", {}).keys()
	claimed_keys.sort()
	for tid in claimed_keys:
		lines.append("claimed:" + str(tid))
	var compacted_md := compact_maint_dismissed(st.get("maint_dismissed", {}))
	st["maint_dismissed"] = compacted_md
	var maint_keys: Array = compacted_md.keys()
	maint_keys.sort()
	for mk in maint_keys:
		lines.append("maint_dismissed:" + str(mk))
	var mp_map: Dictionary = st.get("maint_pending", {})
	var mp_ids: Array[int] = []
	for k in mp_map.keys():
		mp_ids.append(int(k))
	mp_ids.sort()
	for pdid in mp_ids:
		var ent: Dictionary = mp_map.get(pdid, mp_map.get(str(pdid), {}))
		if ent.is_empty():
			continue
		lines.append("maint_pending:%d:%d:%d" % [pdid, 1 if bool(ent.get("thermal", false)) else 0, int(ent.get("end_t", 0))])
	var nav_text := "\n".join(lines)
	var nav_bytes := nav_text.to_utf8_buffer()
	file.store_buffer(nav_bytes)
	file.flush()
	var f_err := file.get_error()
	file.close()
	if f_err != OK:
		return {"ok": false, "error": "write_error:%d" % f_err}
	if not store._lock_is_mine():
		return {"ok": false, "error": "lock_lost"}
	var rn_err := DirAccess.rename_absolute(pending, target)
	if rn_err != OK:
		return {"ok": false, "error": "rename_failed:%d" % rn_err}
	var nav_ctx := HashingContext.new()
	nav_ctx.start(HashingContext.HASH_SHA256)
	nav_ctx.update(nav_bytes)
	var nav_sha := nav_ctx.finish().hex_encode()
	SaveRoot.mark_web_nav_written(target, PREFS, nav_bytes.size(), nav_sha)
	return {"ok": true, "error": ""}


static func prerequisites_met(node: Dictionary, researched: Array) -> bool:
	for prerequisite in node["prereqs"]:
		if prerequisite not in researched:
			return false
	return true


## Only show research nodes whose direct prerequisites are already researched or immediately researchable.
static func research_visible(cat, researched: Array, node_id: String) -> bool:
	if not cat.nodes.has(node_id):
		return false
	for prerequisite in cat.nodes[node_id]["prereqs"]:
		if prerequisite not in researched and not prerequisites_met(cat.nodes[prerequisite], researched):
			return false
	return true


static func next_build_stage(cat, researched: Array) -> int:
	var next_stage := 0
	for kind in cat.kind_order:
		var unlock: String = cat.kinds[kind]["unlock"]
		var stage: int = cat.nodes[unlock]["stage"]
		if unlock not in researched and (next_stage == 0 or stage < next_stage):
			next_stage = stage
	return next_stage
