extends SceneTree
## Validator QA aset GLB Meshy per kategori (Milestone B final).
## Aturan: data/validation/glb_rules.json (dapat disesuaikan tanpa ubah kode).
## Jalankan semua intake: godot --headless --path . -s res://tests/validate_glb.gd
## File tertentu: ... -- res://assets/intake_meshy/arka.glb [file lain...]
## Kegagalan satu aset tidak menghentikan pemeriksaan aset lain.
## Kode keluar: 0 = ALL PASS, 1 = ada FAIL, 2 = INTAKE EMPTY, 3 = ERROR konfigurasi.

const RULES_PATH := "res://data/validation/glb_rules.json"
var _rules: Dictionary = {}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var file := FileAccess.open(RULES_PATH, FileAccess.READ)
	if file == null:
		printerr("ERROR KONFIGURASI: file rules tidak ditemukan: ", RULES_PATH)
		quit(3)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary) or not (parsed.get("kategori") is Dictionary):
		printerr("ERROR KONFIGURASI: JSON rules rusak/tidak memiliki objek 'kategori': ", RULES_PATH)
		quit(3)
		return
	_rules = parsed["kategori"]
	for category in ["karakter", "makhluk", "bangunan", "vegetasi", "umum"]:
		var rule: Variant = _rules.get(category)
		if not (rule is Dictionary):
			printerr("ERROR KONFIGURASI: kategori '", category, "' hilang di rules")
			quit(3)
			return
		for key in ["wajib_mesh", "wajib_material", "wajib_skeleton", "animasi_wajib", "tinggi_min", "tinggi_maks", "lebar_maks", "alas_toleransi"]:
			if not rule.has(key):
				printerr("ERROR KONFIGURASI: kunci '", key, "' hilang pada kategori '", category, "'")
				quit(3)
				return
	var paths: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		paths.append(arg)
	if paths.is_empty():
		var dir := DirAccess.open("res://assets/intake_meshy")
		if dir:
			for f in dir.get_files():
				if f.ends_with(".glb"):
					paths.append("res://assets/intake_meshy/" + f)
	if paths.is_empty():
		print("INTAKE EMPTY: tidak ada GLB di assets/intake_meshy/ — BUKAN keberhasilan validasi; menunggu aset Meshy dari Project Owner.")
		quit(2)
		return
	var passed := 0
	for path in paths:
		if await _validate(path):
			passed += 1
	print("RINGKASAN VALIDASI GLB: %s (%d/%d PASS)" % ["ALL PASS" if passed == paths.size() else "ADA FAIL", passed, paths.size()])
	quit(0 if passed == paths.size() else 1)


func _category_for(path: String) -> String:
	var name := path.get_file().to_lower()
	for category in _rules:
		for pattern in _rules[category].get("pola_nama", []):
			if name.contains(String(pattern)):
				return category
	return "umum"


func _validate(path: String) -> bool:
	var category := _category_for(path)
	var rule: Dictionary = _rules.get(category, {})
	var problems: Array[String] = []
	var packed := load(path) as PackedScene
	if packed == null:
		_report(path, category, 0, 0, 0, [], Vector3.ZERO, 0.0,
			["file tidak dapat dimuat sebagai scene GLB"],
			["ekspor ulang dari Meshy sebagai GLB (binary glTF) dengan tekstur tertanam"])
		return false
	var instance := packed.instantiate() as Node3D
	if instance == null:
		_report(path, category, 0, 0, 0, [], Vector3.ZERO, 0.0,
			["root GLB bukan Node3D"], ["ekspor ulang dengan root objek 3D tunggal"])
		return false
	root.add_child(instance)
	await process_frame
	var mesh_nodes := instance.find_children("*", "MeshInstance3D", true, false)
	if instance is MeshInstance3D:
		mesh_nodes.append(instance)
	var meshes: Array[Node] = []
	for node in mesh_nodes:
		var candidate := node as MeshInstance3D
		if candidate.mesh != null and candidate.mesh.get_surface_count() > 0:
			meshes.append(candidate)
	var materials := {}
	var aabb := AABB()
	var first := true
	for node in meshes:
		var mi := node as MeshInstance3D
		if mi.mesh:
			var box := mi.global_transform * mi.mesh.get_aabb()
			aabb = box if first else aabb.merge(box)
			first = false
			for surface in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(surface)
				if mat:
					materials[str(mat.get_instance_id())] = true
	var bones := 0
	for node in instance.find_children("*", "Skeleton3D", true, false):
		bones += (node as Skeleton3D).get_bone_count()
	var anims: Array = []
	var anim_player := instance.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		anims = anim_player.get_animation_list()
	var recommendations: Array[String] = []
	if rule.get("wajib_mesh", true) and meshes.is_empty():
		problems.append("tidak ada geometri mesh (node MeshInstance3D=%d, bergeometri=0)" % mesh_nodes.size())
		recommendations.append("pastikan Meshy mengekspor geometri, bukan scene kosong")
	if rule.get("wajib_material", true) and materials.is_empty():
		problems.append("tidak ada material")
		recommendations.append("aktifkan PBR + tekstur tertanam saat ekspor GLB")
	if rule.get("wajib_skeleton", false) and bones == 0:
		problems.append("skeleton wajib untuk kategori ini tetapi tidak ditemukan")
		recommendations.append("rigging di Meshy atau sediakan model rigged")
	if bones > 0 and not meshes.is_empty():
		var rigged := 0
		for node in meshes:
			var mi := node as MeshInstance3D
			if mi.skin != null and not mi.skeleton.is_empty() and mi.get_node_or_null(mi.skeleton) is Skeleton3D:
				rigged += 1
		if rigged == 0:
			problems.append("Skeleton3D ada (%d tulang) tetapi tidak ada mesh terhubung rig (skin/skeleton path)" % bones)
			recommendations.append("pastikan ekspor GLB menyertakan skinning mesh ke skeleton")
		else:
			print("  RIG: %d/%d mesh terhubung ke Skeleton3D" % [rigged, meshes.size()])
	for needed in rule.get("animasi_wajib", []):
		var found := false
		for anim in anims:
			if String(anim).to_lower().contains(String(needed).to_lower()):
				found = true
		if not found:
			problems.append("animasi wajib hilang: " + String(needed))
			recommendations.append("tambahkan animasi " + String(needed) + " atau retarget di Godot")
	var height := aabb.size.y
	if not meshes.is_empty():
		if height < float(rule.get("tinggi_min", 0.0)) or height > float(rule.get("tinggi_maks", 999.0)):
			problems.append("tinggi %.2f m di luar rentang %.2f-%.2f m" % [height, rule.get("tinggi_min", 0), rule.get("tinggi_maks", 0)])
			recommendations.append("skalakan ke meter dunia nyata sebelum ekspor")
		if maxf(aabb.size.x, aabb.size.z) > float(rule.get("lebar_maks", 999.0)):
			problems.append("lebar %.2f m melebihi batas %.2f m" % [maxf(aabb.size.x, aabb.size.z), rule.get("lebar_maks", 0)])
			recommendations.append("periksa skala unit (cm vs m) saat ekspor")
		if absf(aabb.position.y) > float(rule.get("alas_toleransi", 1.0)):
			problems.append("posisi alas y=%.2f di luar toleransi ±%.2f" % [aabb.position.y, rule.get("alas_toleransi", 0)])
			recommendations.append("atur pivot/origin di dasar objek sebelum ekspor")
	_report(path, category, meshes.size(), materials.size(), bones, anims,
		aabb.size, aabb.position.y, problems, recommendations)
	instance.queue_free()
	await process_frame
	return problems.is_empty()


func _report(path: String, category: String, mesh_count: int, material_count: int,
		bones: int, anims: Array, size: Vector3, base_y: float,
		problems: Array[String], recommendations: Array[String]) -> void:
	var status := "PASS" if problems.is_empty() else "FAIL"
	print("[%s] %s | kategori=%s mesh=%d material=%d tulang=%d animasi=%d %s | dimensi=%.2f x %.2f x %.2f m | alas_y=%.2f" % [
		status, path.get_file(), category, mesh_count, material_count, bones,
		anims.size(), str(anims), size.x, size.y, size.z, base_y])
	for problem in problems:
		print("  ALASAN GAGAL: ", problem)
	for rec in recommendations:
		print("  REKOMENDASI: ", rec)
