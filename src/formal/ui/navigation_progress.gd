extends RefCounted

const Store = preload("res://src/formal/save/world_store.gd")
const PAGES := ["build", "research", "operations", "devices"]
const PREFS := "navigation-progress.txt"

# Optional presentation flags belong to the save root. They grant no technology.
static func restore(root_path: String) -> Dictionary:
	var pages := {"region": true}
	if root_path.is_empty() or Store.member_kind(root_path, PREFS) != "plain":
		return pages
	var file := FileAccess.open(root_path.path_join(PREFS), FileAccess.READ)
	if file == null or file.get_length() > 64:
		return pages
	for page in file.get_as_text().split("\n", false):
		if page in PAGES:
			pages[page] = true
	return pages


static func remember(store, pages: Dictionary) -> void:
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
	for page in PAGES:
		if pages.has(page):
			lines.append(page)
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


# All direct prerequisites must already be completed or researchable. Deeper
# descendants stay hidden even when one of several parents has been completed.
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
