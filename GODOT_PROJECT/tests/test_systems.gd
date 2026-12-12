extends SceneTree
## Uji sistem inti Prototype 0.1: bukti, inventaris, quest, dialog, save.
## godot --headless --path . -s res://tests/test_systems.gd

var _failures: Array[String] = []


func _init() -> void:
	_run()


func _check(condition: bool, label: String) -> void:
	if condition:
		print("LULUS: ", label)
	else:
		_failures.append(label)
		printerr("GAGAL: ", label)


func _run() -> void:
	# --- EvidenceLog ---
	var evidence := EvidenceLog.new()
	var added: Array[String] = []
	evidence.evidence_added.connect(func(id: String) -> void: added.append(id))
	_check(evidence.add_evidence("koper_kakek", "Koper Tua Kakek", "Isi koper warisan.", "Beranda Rumah Kakek"),
		"bukti pertama ditambahkan")
	_check(not evidence.add_evidence("koper_kakek", "Duplikat", "-", "-"),
		"bukti duplikat ditolak")
	_check(evidence.has_evidence("koper_kakek") and evidence.count() == 1 and added == ["koper_kakek"],
		"has_evidence/count/signal bukti benar")
	var evidence_copy := EvidenceLog.new()
	evidence_copy.from_dict(evidence.to_dict())
	_check(evidence_copy.count() == 1 and evidence_copy.get_all()[0]["title"] == "Koper Tua Kakek",
		"bukti roundtrip to_dict/from_dict")

	# --- Inventory ---
	var inventory := Inventory.new()
	var items_added: Array[String] = []
	inventory.item_added.connect(func(id: String) -> void: items_added.append(id))
	_check(inventory.add_item("lentera", "Lentera Minyak", "Cahaya kecil."), "item ditambahkan")
	_check(not inventory.add_item("lentera", "Duplikat", "-"), "item duplikat ditolak")
	_check(inventory.has_item("lentera") and inventory.get_all().size() == 1 and items_added == ["lentera"],
		"has_item/get_all/signal inventaris benar")
	var inventory_copy := Inventory.new()
	inventory_copy.from_dict(inventory.to_dict())
	_check(inventory_copy.has_item("lentera"), "inventaris roundtrip to_dict/from_dict")

	# --- QuestLog ---
	var quest := QuestLog.new()
	var objectives_seen: Array[String] = []
	var completed: Array[String] = []
	quest.objective_changed.connect(func(text: String) -> void: objectives_seen.append(text))
	quest.quest_completed.connect(func(id: String) -> void: completed.append(id))
	_check(quest.current_objective() == "" and not quest.advance(), "tanpa quest aktif objektif kosong")
	quest.start_quest("kasus_wanasetra", "Hilangnya Penduduk Wanasetra",
		["Periksa koper Kakek", "Temui Satria Wiranata"])
	_check(quest.current_objective() == "Periksa koper Kakek", "objektif pertama aktif")
	_check(quest.advance() and quest.current_objective() == "Temui Satria Wiranata",
		"quest maju ke objektif berikut")
	_check(quest.advance() and quest.is_completed("kasus_wanasetra")
		and quest.current_objective() == "" and completed == ["kasus_wanasetra"],
		"quest selesai + signal quest_completed")
	_check(not quest.advance(), "quest selesai tidak bisa dimajukan lagi")
	var quest_copy := QuestLog.new()
	quest_copy.from_dict(quest.to_dict())
	_check(quest_copy.is_completed("kasus_wanasetra"), "quest roundtrip to_dict/from_dict")

	# --- DialogueRunner ---
	var dialogue := DialogueRunner.new()
	var finished_count := [0]
	dialogue.dialogue_finished.connect(func() -> void: finished_count[0] += 1)
	var dialogue_file := FileAccess.open("res://data/dialogues/satria.json", FileAccess.READ)
	_check(dialogue_file != null, "data dialog Satria terbaca")
	dialogue.load_dialogue(JSON.parse_string(dialogue_file.get_as_text()))
	_check(not dialogue.is_finished() and dialogue.current()["speaker"] == "Satria Wiranata",
		"dialog mulai di node awal")
	_check(not dialogue.choose(99), "pilihan dialog tidak valid ditolak")
	_check(dialogue.choose(0) and dialogue.current()["text"].contains("dilarang membicarakannya"),
		"dialog bercabang ke node kakek")
	_check(dialogue.choose(0) and dialogue.current()["choices"].is_empty(),
		"dialog sampai node akhir")
	_check(dialogue.choose(0) and dialogue.is_finished() and dialogue.current().is_empty()
		and finished_count[0] == 1, "dialog selesai + signal dialogue_finished")

	# --- Data JSON kasus & item ---
	var case_data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/cases/kasus_wanasetra.json"))
	_check(case_data.get("bukti", []).size() == 10, "kasus Wanasetra punya 10 bukti")
	var item_data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/items/items.json"))
	_check(item_data.get("items", []).size() == 4, "data item berisi 4 item")

	# --- SaveSystem ---
	var save := SaveSystem.new()
	save.delete_save()
	_check(not save.has_save() and save.load_game().is_empty(), "tanpa save load mengembalikan {}")
	var state := {
		"evidence": evidence.to_dict(),
		"inventory": inventory.to_dict(),
		"quest": quest.to_dict(),
		"player_position": [1.5, 0.0, 34.0],
	}
	_check(save.save_game(state) and save.has_save(), "save_game menulis file")
	var loaded := save.load_game()
	var loaded_evidence := EvidenceLog.new()
	loaded_evidence.from_dict(loaded.get("evidence", {}))
	var loaded_quest := QuestLog.new()
	loaded_quest.from_dict(loaded.get("quest", {}))
	_check(loaded_evidence.has_evidence("koper_kakek")
		and loaded_quest.is_completed("kasus_wanasetra")
		and (loaded.get("player_position", []) as Array).size() == 3,
		"save->load roundtrip sama")
	# File rusak harus mengembalikan {} tanpa crash.
	var corrupt := FileAccess.open(SaveSystem.SAVE_PATH, FileAccess.WRITE)
	corrupt.store_string("{ini bukan json")
	corrupt.close()
	_check(save.load_game().is_empty(), "load file rusak mengembalikan {}")
	_check(save.delete_save() and not save.has_save(), "delete_save menghapus file")

	if _failures.is_empty():
		print("SEMUA UJI SISTEM LULUS")
		quit(0)
	else:
		printerr("UJI SISTEM GAGAL: ", _failures)
		quit(1)
