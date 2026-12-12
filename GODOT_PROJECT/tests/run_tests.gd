extends SceneTree
## Uji otomatis Prototype 0.1 tahap fondasi + blockout.
## Jalankan: godot --headless --path . -s res://tests/run_tests.gd
## Kode keluar 0 = semua lulus.

var _failures: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		print("LULUS: ", label)
	else:
		_failures.append(label)
		printerr("GAGAL: ", label)


func _run() -> void:
	var packed := load("res://scenes/main/main.tscn") as PackedScene
	_check(packed != null, "scene utama termuat")
	if packed == null:
		_finish()
		return
	var main := packed.instantiate()
	root.add_child(main)
	await physics_frame
	await physics_frame

	var player := get_first_node_in_group("player") as CharacterBody3D
	_check(player != null, "player Arka ada di scene")
	_check(player != null and player.get_node_or_null("CameraYaw/CameraPitch/SpringArm/Camera") != null,
		"kamera third-person ada")

	var buildings := get_nodes_in_group("buildings")
	_check(buildings.size() == 5, "lima bangunan blockout Wanasetra ada (ditemukan %d)" % buildings.size())

	# Player harus mendarat di tanah, bukan jatuh menembus.
	for i in 30:
		await physics_frame
	_check(player.is_on_floor(), "player berdiri di tanah")
	_check(player.global_position.y > -0.5 and player.global_position.y < 0.5,
		"posisi vertikal player wajar (y=%.2f)" % player.global_position.y)

	# FR-01: gerak maju mengubah posisi.
	var start := player.global_position
	Input.action_press("move_forward")
	for i in 60:
		await physics_frame
	Input.action_release("move_forward")
	var walked := player.global_position.distance_to(start)
	_check(walked > 1.5, "player berjalan maju (jarak %.2f m dalam 1 detik)" % walked)

	# Lari harus lebih cepat dari jalan.
	for i in 30:
		await physics_frame
	start = player.global_position
	Input.action_press("move_forward")
	Input.action_press("run")
	for i in 60:
		await physics_frame
	Input.action_release("move_forward")
	Input.action_release("run")
	var ran := player.global_position.distance_to(start)
	_check(ran > walked * 1.3, "lari lebih cepat dari jalan (lari %.2f m vs jalan %.2f m)" % [ran, walked])

	# Joystick sentuh menggerakkan player (FR-03) lewat jalur yang sama dengan HUD.
	for i in 30:
		await physics_frame
	start = player.global_position
	player.set("joystick_vector", Vector2(0, -1))
	for i in 60:
		await physics_frame
	player.set("joystick_vector", Vector2.ZERO)
	var joy_walked := player.global_position.distance_to(start)
	_check(joy_walked > 1.5, "joystick virtual menggerakkan player (jarak %.2f m)" % joy_walked)

	# Arka: model manusia rigged CC0 + AnimationPlayer idle/walk/run.
	var arka := player.get_node_or_null("Body/ArkaModel")
	_check(arka != null, "model manusia Arka (CC0) terpasang")
	var anim := arka.get_node_or_null("AnimationPlayer") as AnimationPlayer if arka else null
	_check(anim != null and anim.get_animation_list().size() >= 20,
		"animasi Arka tersedia (%d klip)" % (anim.get_animation_list().size() if anim else 0))
	_check(anim != null and anim.is_playing(), "animasi Arka sedang berjalan")

	# FR-04: objek interaktif pertama (koper Kakek) memunculkan prompt & pesan.
	var interactables := get_nodes_in_group("interactables")
	_check(interactables.size() >= 1, "objek interaktif ada (%d)" % interactables.size())
	if interactables.size() >= 1:
		var item := interactables[0] as Node3D
		player.global_position = item.global_position + Vector3(1.2, 0.2, 0)
		player.velocity = Vector3.ZERO
		for i in 10:
			await process_frame
		var hud := main.get_node("HUD")
		_check(String(hud.get("_prompt_label").text).contains("Koper"),
			"prompt interaksi muncul di dekat koper")
		hud.call("_on_interact_pressed")
		_check(String(hud.get("_toast_label").text).contains("keturunan terakhir"),
			"memeriksa koper menampilkan pesan investigasi")

	# Integrasi sistem inti: bukti koper tercatat, NPC + titik bukti ada, save/load jalan.
	var gs := root.get_node_or_null("GameState")
	_check(gs != null, "GameState autoload aktif")
	if gs:
		_check(gs.evidence.count() >= 1, "bukti koper tercatat di jurnal (%d)" % gs.evidence.count())
		_check(gs.inventory.has_item("buku_catatan"), "item buku catatan masuk inventory")
		_check(gs.current_objective().contains("Satria"), "objektif maju ke Satria: " + gs.current_objective())
		_check(gs.save_game(player.global_position), "save progres berhasil")
		_check(not gs.load_game().is_empty(), "load progres berhasil")
	_check(main.find_child("NPC_Satria", true, false) != null, "NPC Satria Wiranata ada")
	var evidence_spots := 0
	for node in get_nodes_in_group("interactables"):
		if String(node.get("evidence_id")) != "":
			evidence_spots += 1
	_check(evidence_spots >= 6, "titik bukti investigasi ada (%d)" % evidence_spots)

	_finish()


func _finish() -> void:
	if _failures.is_empty():
		print("SEMUA UJI LULUS")
		quit(0)
	else:
		printerr("UJI GAGAL: ", _failures)
		quit(1)
