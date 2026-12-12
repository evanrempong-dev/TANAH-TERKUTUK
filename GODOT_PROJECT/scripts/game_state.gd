extends Node
## GameState — integrasi sistem inti Codex (bukti, inventory, quest, save)
## oleh Lead Developer. Autoload tunggal; HUD membaca sinyal dari sini.

signal objective_updated(text: String)
signal evidence_collected(title: String, total: int)
signal toast_requested(text: String)

var evidence := EvidenceLog.new()
var inventory := Inventory.new()
var quest := QuestLog.new()
var saver := SaveSystem.new()
var _talked_satria := false

const OBJECTIVES := [
	"Periksa koper tua Kakek di beranda Rumah Kakek",
	"Bicara dengan Satria Wiranata di depan Balai Desa",
	"Kumpulkan bukti di desa (target 6 bukti)",
	"Prototype 0.1: penutup chapter menyusul",
]


func _ready() -> void:
	quest.start_quest("kasus_wanasetra", "Hilangnya Penduduk Wanasetra", OBJECTIVES)
	quest.objective_changed.connect(func(text: String) -> void: objective_updated.emit(text))


func current_objective() -> String:
	var text := quest.current_objective()
	return text if text != "" else "Jelajahi Wanasetra"


func collect_evidence(id: String, title: String, description: String, source: String) -> bool:
	if not evidence.add_evidence(id, title, description, source):
		return false
	evidence_collected.emit(title, evidence.count())
	toast_requested.emit("Bukti tercatat: %s (%d/10)" % [title, evidence.count()])
	_check_progress(id)
	return true


func add_item(id: String, item_name: String, description: String) -> void:
	if inventory.add_item(id, item_name, description):
		toast_requested.emit("Item didapat: " + item_name)


func on_dialogue_finished(dialogue_path: String) -> void:
	if dialogue_path.ends_with("satria.json") and not _talked_satria:
		_talked_satria = true
		if quest.current_objective() == OBJECTIVES[1]:
			quest.advance()


func _check_progress(id: String) -> void:
	if id == "koper_kakek" and quest.current_objective() == OBJECTIVES[0]:
		quest.advance()
	elif evidence.count() >= 6 and quest.current_objective() == OBJECTIVES[2]:
		quest.advance()
		toast_requested.emit("Bukti cukup. Wanasetra menyimpan sesuatu yang lebih tua dari desa ini.")


func save_game(player_pos: Vector3) -> bool:
	return saver.save_game({
		"evidence": evidence.to_dict(),
		"inventory": inventory.to_dict(),
		"quest": quest.to_dict(),
		"talked_satria": _talked_satria,
		"player_pos": [player_pos.x, player_pos.y, player_pos.z],
	})


func load_game() -> Dictionary:
	var state := saver.load_game()
	if state.is_empty():
		return {}
	evidence.from_dict(state.get("evidence", {}))
	inventory.from_dict(state.get("inventory", {}))
	quest.from_dict(state.get("quest", {}))
	_talked_satria = bool(state.get("talked_satria", false))
	objective_updated.emit(current_objective())
	return state
