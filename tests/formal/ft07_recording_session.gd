extends "res://src/formal/session/session.gd"
## E02 v0.2.1 test observer. All business calls still execute the real Session.
## Language binding errors before entry into a typed method are outside this observer.
const TRACE_LIMIT := 4096  # entry, exit and drain records combined, per case
const OBSERVED_METHODS := ["submit", "layout_issue_nonce", "layout_drop_nonce", "layout_apply", "sell_issue_nonce", "sell_drop_nonce", "sell_apply", "new_round", "retry", "takeover"]

var request_trace: Array = []
var observer_errors: Array = []
var _record_counts: Dictionary = {}
var _request_stack: Array = []
var _call_serial := 0
var _drain_serial := 0
var _context := {"case_id":"setup", "event_id":"setup", "origin":"setup"}
var _drain_context: Dictionary = {}
var _accepted_requests: Dictionary = {}  # only live queue ids, removed after the real drain
var _close_baseline: Dictionary = {}


func observe_event(case_id: String, event_id: String, origin: String = "ui") -> void:
	if not _request_stack.is_empty() or not _drain_context.is_empty():
		_observer_error("event changed during a request/drain")
	if case_id.is_empty() or event_id.is_empty() or not origin in ["ui", "setup", "calibration"]:
		_observer_error("unbound event or invalid source")
	_context = {"case_id":case_id, "event_id":event_id, "origin":origin}


## Read-only close baseline, captured synchronously after a real QUEUED acceptance.
func observe_existing_queue(close_case_id: String) -> Dictionary:
	_close_baseline = {"case_id":close_case_id, "queue_id_counter":_queue_id, "items":{}}
	for entry in _queue:
		var identity := _queue_identity(entry)
		_close_baseline["items"][str(entry["id"])] = identity
		if not _accepted_requests.has(str(entry["id"])):
			_observer_error("close baseline has no observed acceptance")
	return _close_baseline.duplicate(true)


func observer_health() -> Dictionary:
	var open_calls: Dictionary = {}
	for row in request_trace:
		if str(row.get("case_id","")).is_empty() or str(row.get("event_id","")).is_empty():
			_observer_error("trace record missing case/event binding")
		if row["phase"] == "entry":
			open_calls[row["call_serial"]] = true
			if not row.get("origin","") in ["setup","calibration","ui","queue"]: _observer_error("unknown request source")
			if row.get("origin")=="queue" and (row.get("queue_id")==null or row.get("accepted_root_id")==null): _observer_error("queue request has no accepted identity")
		elif row["phase"] == "exit":
			if not open_calls.has(row["call_serial"]): _observer_error("exit without entry")
			open_calls.erase(row["call_serial"])
	if not open_calls.is_empty() or not _request_stack.is_empty() or not _drain_context.is_empty():
		_observer_error("missing exit or unfinished drain")
	return {"ok":observer_errors.is_empty(), "errors":observer_errors.duplicate(true), "counts":_record_counts.duplicate(true), "methods":OBSERVED_METHODS}


func submit(cmd: String, a: Array) -> Dictionary:
	var call := _record_enter("submit", {"cmd":cmd, "args":a})
	var result: Dictionary = super.submit(cmd, a)
	_record_exit(call, result)
	return result


func layout_issue_nonce(field, items, shown_qk) -> Dictionary:
	var call := _record_enter("layout_issue_nonce", {"field":field, "items_count":items.size() if items is Array else null, "quote_key":shown_qk})
	var result: Dictionary = super.layout_issue_nonce(field, items, shown_qk)
	_record_exit(call, result)
	return result


func layout_drop_nonce(n) -> Dictionary:
	var call := _record_enter("layout_drop_nonce", {"nonce":n})
	var result: Dictionary = super.layout_drop_nonce(n)
	_record_exit(call, result)
	return result


func layout_apply(field, n, qk) -> Dictionary:
	var call := _record_enter("layout_apply", {"field":field, "nonce":n, "quote_key":qk})
	var result: Dictionary = super.layout_apply(field, n, qk)
	_record_exit(call, result)
	return result


func sell_issue_nonce(fid, device_id, shown_qk) -> Dictionary:
	var call := _record_enter("sell_issue_nonce", {"field":fid, "device_id":device_id, "quote_key":shown_qk})
	var result: Dictionary = super.sell_issue_nonce(fid, device_id, shown_qk)
	_record_exit(call, result)
	return result


func sell_drop_nonce(nonce) -> Dictionary:
	var call := _record_enter("sell_drop_nonce", {"nonce":nonce})
	var result: Dictionary = super.sell_drop_nonce(nonce)
	_record_exit(call, result)
	return result


func sell_apply(fid, device_id, nonce, confirmed_qk) -> Dictionary:
	var call := _record_enter("sell_apply", {"field":fid, "device_id":device_id, "nonce":nonce, "quote_key":confirmed_qk})
	var result: Dictionary = super.sell_apply(fid, device_id, nonce, confirmed_qk)
	_record_exit(call, result)
	return result


func new_round() -> Dictionary:
	var call := _record_enter("new_round", {})
	var result: Dictionary = super.new_round()
	_record_exit(call, result)
	return result


func retry() -> Dictionary:
	var call := _record_enter("retry", {})
	var result: Dictionary = super.retry()
	_record_exit(call, result)
	return result


func takeover(args: PackedStringArray) -> void:
	var call := _record_enter("takeover", {"arg_count":args.size()})
	super.takeover(args)
	_record_exit(call, null)


## No await, no pop, no take, no modification of any Session business field.
func _run_queued() -> void:
	var previous := _drain_context
	_drain_context = _peek_drain_context()
	super._run_queued()
	_finish_drain()
	_drain_context = previous


func _observer_error(message_text: String) -> void:
	if observer_errors.size() < 64:
		observer_errors.append({"case_id":_context["case_id"], "event_id":_context["event_id"], "error":message_text})


func _bounded(value, depth: int = 0):
	match typeof(value):
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT: return value
		TYPE_STRING:
			return value if value.length() <= 256 else {"type":"String", "length":value.length(), "prefix":value.left(64)}
		TYPE_ARRAY:
			if depth >= 2: return {"type":"Array", "size":value.size()}
			var head: Array = []
			for i in mini(value.size(), 8): head.append(_bounded(value[i], depth+1))
			return {"type":"Array", "size":value.size(), "head":head}
		TYPE_DICTIONARY:
			if depth >= 2: return {"type":"Dictionary", "size":value.size()}
			var result: Dictionary = {}
			for key_value in value:
				if result.size() >= 16: break
				if key_value is String: result[key_value.left(64)] = _bounded(value[key_value], depth+1)
			return result
	return {"type":typeof(value)}


func _append_record(row: Dictionary) -> void:
	var case_id: String = row["case_id"]
	var count: int = _record_counts.get(case_id, 0)
	if count >= TRACE_LIMIT:
		_observer_error("trace overflow: " + case_id)
		return  # observer fails; business execution still proceeds unchanged
	_record_counts[case_id] = count+1
	request_trace.append(row)


func _record_enter(method: String, arguments: Dictionary) -> Dictionary:
	_call_serial += 1
	var queue_root: bool = not _drain_context.is_empty() and _request_stack.size() == _drain_context["stack_depth"]
	var parent: Dictionary = {} if _request_stack.is_empty() or queue_root else _request_stack.back()
	var root_id: int = _call_serial if parent.is_empty() else parent["root_id"]
	var source: Dictionary = _drain_context if queue_root else (_context if parent.is_empty() else parent)
	var call := {"case_id":source["case_id"], "event_id":source["event_id"], "call_serial":_call_serial,
		"root_id":root_id, "depth":0 if parent.is_empty() else parent["depth"]+1,
		"origin":source["origin"], "queue_id":source.get("queue_id", null),
		"accepted_root_id":source.get("accepted_root_id", null), "method":method, "args_summary":_bounded(arguments), "phase":"entry"}
	if call["event_id"] == "": _observer_error("request has no event")
	if queue_root:
		_drain_context["executed_root_id"] = root_id
		call["drain_id"] = _drain_context["drain_id"]
		call["close_case_id"] = _drain_context["close_case_id"]
		call["accepted_event_id"] = _drain_context["accepted_event_id"]
	elif not parent.is_empty() and parent.has("drain_id"):
		for key_name in ["drain_id", "close_case_id", "accepted_event_id"]: call[key_name] = parent[key_name]
	_request_stack.append(call)
	_append_record(call.duplicate(true))
	return call


func _record_exit(call: Dictionary, result) -> void:
	var row: Dictionary = call.duplicate(true)
	row["phase"] = "exit"
	row["result_summary"] = _result_summary(result)
	if result is Dictionary and result.has("queued"):
		var key_id := str(result["queued"])
		var found := false
		for entry in _queue:
			if entry["id"] != result["queued"]: continue
			var identity := _queue_identity(entry)
			var accepted := {"identity":identity, "accepted_root_id":call["root_id"], "accepted_event_id":call["event_id"], "case_id":call["case_id"]}
			if _accepted_requests.has(key_id) and _accepted_requests[key_id] != accepted: _observer_error("queue acceptance identity changed")
			_accepted_requests[key_id] = accepted
			found = true
			row["queued_identity"] = identity
		if not found: _observer_error("QUEUED returned without its real queue item")
	_append_record(row)
	if _request_stack.is_empty() or _request_stack.back()["call_serial"] != call["call_serial"]:
		_observer_error("request stack mismatch")
	else: _request_stack.pop_back()


func _result_summary(result) -> Dictionary:
	if result == null: return {"return_type":"void"}
	var summary := {"ok":result.get("ok", null), "reason_codes":[], "queued":result.get("queued", null)}
	for reason in result.get("reasons", []): summary["reason_codes"].append(reason.get("code", ""))
	for key_name in ["nonce", "replayed", "receipt"]:
		if not result.has(key_name): continue
		if key_name == "receipt" and result[key_name] is Dictionary:
			var receipt: Dictionary = result[key_name]
			summary[key_name] = {"nonce":receipt.get("nonce"), "field":receipt.get("field"), "quote_key":receipt.get("quote_key"), "seq":receipt.get("seq")}
		else: summary[key_name] = _bounded(result[key_name])
	return summary


func _queue_identity(entry: Dictionary) -> Dictionary:
	var identity := {"queue_id":entry.get("id"), "kind":entry.get("kind"), "cmd":_bounded(entry.get("cmd")), "args_summary":_bounded(entry.get("a"))}
	if entry.get("kind") == "layout_apply":
		identity["field"] = _bounded(entry.get("field"))
		identity["nonce"] = _bounded(entry.get("n"))
		identity["quote_key"] = _bounded(entry.get("qk"))
		var issued: Dictionary = layout_issued.get(entry.get("n"), {})
		identity["intent_hash"] = issued.get("intent_hash")
		identity["device_id"] = issued.get("single_sale", {}).get("device_id")
	return identity


func _peek_drain_context() -> Dictionary:
	_drain_serial += 1
	var identity: Dictionary = _queue_identity(_queue[0]) if not _queue.is_empty() else {}
	var accepted: Dictionary = _accepted_requests.get(str(identity.get("queue_id")), {})
	if accepted.is_empty() or accepted.get("identity") != identity: _observer_error("drain has no matching observed acceptance")
	if not _request_stack.is_empty(): _observer_error("drain unexpectedly nested in a public call")
	var close_case_id: String = _close_baseline.get("case_id", "")
	if not close_case_id.is_empty() and _close_baseline["items"].get(str(identity.get("queue_id"))) != identity:
		_observer_error("drain does not match the pre-existing close baseline")
	var context := {"case_id":close_case_id if close_case_id!="" else accepted.get("case_id", _context["case_id"]),
		"event_id":"drain/%d/%s" % [_drain_serial, str(identity.get("queue_id"))], "origin":"queue",
		"queue_id":identity.get("queue_id"), "accepted_root_id":accepted.get("accepted_root_id"),
		"accepted_event_id":accepted.get("accepted_event_id"), "close_case_id":close_case_id,
		"drain_id":_drain_serial, "stack_depth":_request_stack.size(), "executed_root_id":null, "identity":identity}
	_append_record({"case_id":context["case_id"], "event_id":context["event_id"], "phase":"drain_peek", "drain":context.duplicate(true)})
	return context


func _finish_drain() -> void:
	var result: Dictionary = {}
	for row in _queue_results:
		if row["id"] == _drain_context["queue_id"]: result = _result_summary(row["result"])
	if result.is_empty() or _drain_context["executed_root_id"] == null: _observer_error("drain missing its public call or original result")
	_append_record({"case_id":_drain_context["case_id"], "event_id":_drain_context["event_id"], "phase":"drain_return", "drain":_drain_context.duplicate(true), "result_summary":result})
	_accepted_requests.erase(str(_drain_context["queue_id"]))
