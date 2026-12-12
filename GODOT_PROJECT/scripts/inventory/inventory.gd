class_name Inventory
extends RefCounted
## Inventaris item penting (FR-07). Setiap item unik berdasarkan id.

signal item_added(id: String)

var _items: Dictionary = {}  # id -> {id, name, description}


func add_item(id: String, item_name: String, description: String) -> bool:
	if id.is_empty() or _items.has(id):
		return false
	_items[id] = {"id": id, "name": item_name, "description": description}
	item_added.emit(id)
	return true


func has_item(id: String) -> bool:
	return _items.has(id)


func get_all() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _items.values():
		result.append((entry as Dictionary).duplicate())
	return result


func to_dict() -> Dictionary:
	return {"items": get_all()}


func from_dict(data: Dictionary) -> void:
	_items.clear()
	for entry in data.get("items", []):
		if entry is Dictionary and entry.has("id"):
			_items[String(entry["id"])] = {
				"id": String(entry["id"]),
				"name": String(entry.get("name", "")),
				"description": String(entry.get("description", "")),
			}
