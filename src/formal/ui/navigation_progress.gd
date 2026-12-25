extends RefCounted
## Persistent UI presentation & task-reward milestones stored alongside the save root.
## Never alters World schema-1 keys or grants tech directly.

const Store = preload("res://src/formal/save/world_store.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const PAGES := ["region", "build", "research", "devices", "operations"]
const PREFS := "navigation-progress.txt"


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
		"nav_valid": false,
	}


static func exists(root_path: String) -> bool:
	return not root_path.is_empty() and Store.member_kind(root_path, PREFS) == "plain"


static func restore(root_path: String) -> Dictionary:
	var st := default_state()
	if root_path.is_empty() or Store.member_kind(root_path, PREFS) != "plain":
		return st
	var file := FileAccess.open(root_path.path_join(PREFS), FileAccess.READ)
	if file == null or file.get_length() > 4096:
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
	var claimed_keys: Array = st.get("claimed", {}).keys()
	claimed_keys.sort()
	for tid in claimed_keys:
		lines.append("claimed:" + str(tid))
	var maint_keys: Array = st.get("maint_dismissed", {}).keys()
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
