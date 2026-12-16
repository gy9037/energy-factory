extends RefCounted
## Persistent UI presentation & task-reward milestones stored alongside the save root.
## Never alters World schema-1 keys or grants tech directly.

const Store = preload("res://src/formal/save/world_store.gd")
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
	for raw_line in file.get_as_text().split("\n", false):
		var line := raw_line.strip_edges()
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
	return st


static func remember(store, st: Dictionary) -> void:
	if not store or not store._lock_is_mine():
		return
	var target: String = store.root.path_join(PREFS)
	var pending: String = target + ".pending"
	if Store.member_kind(store.root, PREFS) not in ["plain", "absent"] or Store.member_kind(store.root, PREFS + ".pending") not in ["plain", "absent"]:
		return
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if file == null:
		return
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
	file.store_string("\n".join(lines))
	file.flush()
	var written := file.get_error() == OK
	file.close()
	if written and store._lock_is_mine():
		DirAccess.rename_absolute(pending, target)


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
