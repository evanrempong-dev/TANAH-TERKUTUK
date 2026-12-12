class_name SaveSystem
extends RefCounted
## Save/load progres ke JSON di user:// (FR-09).
## File rusak atau versi tidak cocok tidak pernah membuat game crash:
## load_game() mengembalikan {} dan permainan mulai dari awal.

const SAVE_PATH := "user://tanah_terkutuk_save.json"
const SAVE_VERSION := 1


func save_game(state: Dictionary) -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"saved_at": int(Time.get_unix_time_from_system()),
		"state": state,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload))
	file.close()
	return true


func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var json := JSON.new()
	var parse_error := json.parse(file.get_as_text())
	file.close()
	if parse_error != OK:
		return {}
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return {}
	if int(parsed.get("version", -1)) != SAVE_VERSION:
		return {}
	var state: Variant = parsed.get("state", {})
	return state if state is Dictionary else {}


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func delete_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	return DirAccess.remove_absolute(SAVE_PATH) == OK
