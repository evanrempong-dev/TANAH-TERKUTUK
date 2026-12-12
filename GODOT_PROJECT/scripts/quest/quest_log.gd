class_name QuestLog
extends RefCounted
## Catatan quest & objektif aktif (FR-08). Satu quest aktif pada satu waktu;
## quest yang selesai tetap tercatat agar status kasus bisa diperiksa.

signal objective_changed(text: String)
signal quest_completed(id: String)

var _quests: Dictionary = {}  # id -> {id, title, objectives:Array, index:int, completed:bool}
var _active_id := ""


func start_quest(id: String, title: String, objectives: Array) -> void:
	var objective_list: Array[String] = []
	for objective in objectives:
		objective_list.append(String(objective))
	_quests[id] = {
		"id": id,
		"title": title,
		"objectives": objective_list,
		"index": 0,
		"completed": objective_list.is_empty(),
	}
	_active_id = id
	objective_changed.emit(current_objective())
	if objective_list.is_empty():
		quest_completed.emit(id)


func current_objective() -> String:
	var quest := _active_quest()
	if quest.is_empty() or quest["completed"]:
		return ""
	var objectives: Array = quest["objectives"]
	var index: int = quest["index"]
	return String(objectives[index]) if index < objectives.size() else ""


## Maju ke objektif berikut. Mengembalikan false bila tidak ada quest aktif
## yang belum selesai. Bila objektif habis, quest ditandai selesai.
func advance() -> bool:
	var quest := _active_quest()
	if quest.is_empty() or quest["completed"]:
		return false
	quest["index"] = int(quest["index"]) + 1
	if int(quest["index"]) >= (quest["objectives"] as Array).size():
		quest["completed"] = true
		objective_changed.emit("")
		quest_completed.emit(String(quest["id"]))
	else:
		objective_changed.emit(current_objective())
	return true


func is_completed(id: String) -> bool:
	return _quests.has(id) and bool(_quests[id]["completed"])


func to_dict() -> Dictionary:
	var quests: Array = []
	for quest in _quests.values():
		quests.append((quest as Dictionary).duplicate(true))
	return {"quests": quests, "active_id": _active_id}


func from_dict(data: Dictionary) -> void:
	_quests.clear()
	for entry in data.get("quests", []):
		if entry is Dictionary and entry.has("id"):
			var objectives: Array[String] = []
			for objective in entry.get("objectives", []):
				objectives.append(String(objective))
			_quests[String(entry["id"])] = {
				"id": String(entry["id"]),
				"title": String(entry.get("title", "")),
				"objectives": objectives,
				"index": int(entry.get("index", 0)),
				"completed": bool(entry.get("completed", false)),
			}
	_active_id = String(data.get("active_id", ""))


func _active_quest() -> Dictionary:
	if _active_id.is_empty() or not _quests.has(_active_id):
		return {}
	return _quests[_active_id]
