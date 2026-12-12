class_name DialogueRunner
extends RefCounted
## Penjalan dialog bercabang (FR-06).
## Format data: {"start":"node_id","nodes":{"node_id":
##   {"speaker":"...","text":"...","choices":[{"text":"...","next":"node_id2"}]}}}
## Node tanpa choices adalah node akhir: choose(0) menutup dialog.

signal dialogue_finished

var _nodes: Dictionary = {}
var _current_id := ""
var _finished := true


func load_dialogue(data: Dictionary) -> void:
	_nodes = (data.get("nodes", {}) as Dictionary).duplicate(true)
	_current_id = String(data.get("start", ""))
	_finished = _current_id.is_empty() or not _nodes.has(_current_id)
	if _finished:
		_current_id = ""


func current() -> Dictionary:
	if _finished or not _nodes.has(_current_id):
		return {}
	var node: Dictionary = _nodes[_current_id]
	return {
		"speaker": String(node.get("speaker", "")),
		"text": String(node.get("text", "")),
		"choices": (node.get("choices", []) as Array).duplicate(true),
	}


func choose(index: int) -> bool:
	if _finished or not _nodes.has(_current_id):
		return false
	var choices: Array = _nodes[_current_id].get("choices", [])
	if choices.is_empty():
		# Node akhir: pilihan tunggal implisit untuk menutup dialog.
		if index != 0:
			return false
		_finish()
		return true
	if index < 0 or index >= choices.size():
		return false
	var next_id := String((choices[index] as Dictionary).get("next", ""))
	if next_id.is_empty() or not _nodes.has(next_id):
		_finish()
		return true
	_current_id = next_id
	return true


func is_finished() -> bool:
	return _finished


func _finish() -> void:
	_finished = true
	_current_id = ""
	dialogue_finished.emit()
