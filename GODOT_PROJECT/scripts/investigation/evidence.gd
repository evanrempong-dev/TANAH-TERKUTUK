class_name EvidenceLog
extends RefCounted
## Jurnal bukti investigasi (FR-05). Menyimpan bukti unik beserta asal-usulnya.

signal evidence_added(id: String)

var _evidence: Dictionary = {}  # id -> {id, title, description, source}


func add_evidence(id: String, title: String, description: String, source: String) -> bool:
	if id.is_empty() or _evidence.has(id):
		return false
	_evidence[id] = {
		"id": id,
		"title": title,
		"description": description,
		"source": source,
	}
	evidence_added.emit(id)
	return true


func has_evidence(id: String) -> bool:
	return _evidence.has(id)


func count() -> int:
	return _evidence.size()


func get_all() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _evidence.values():
		result.append((entry as Dictionary).duplicate())
	return result


func to_dict() -> Dictionary:
	return {"evidence": get_all()}


func from_dict(data: Dictionary) -> void:
	_evidence.clear()
	for entry in data.get("evidence", []):
		if entry is Dictionary and entry.has("id"):
			_evidence[String(entry["id"])] = {
				"id": String(entry["id"]),
				"title": String(entry.get("title", "")),
				"description": String(entry.get("description", "")),
				"source": String(entry.get("source", "")),
			}
