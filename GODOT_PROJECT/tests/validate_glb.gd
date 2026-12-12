extends SceneTree
## Validator aset GLB Meshy (Milestone B final): muat, ukur AABB, hitung mesh/
## material/animasi/tulang. Jalankan:
## godot --headless --path . -s res://tests/validate_glb.gd -- res://assets/intake_meshy/nama.glb
## Tanpa argumen: memvalidasi semua .glb di assets/intake_meshy/.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var paths: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		paths.append(arg)
	if paths.is_empty():
		var dir := DirAccess.open("res://assets/intake_meshy")
		if dir:
			for file in dir.get_files():
				if file.ends_with(".glb"):
					paths.append("res://assets/intake_meshy/" + file)
	if paths.is_empty():
		print("VALIDASI GLB: tidak ada file di assets/intake_meshy/ — menunggu aset Meshy dari Project Owner.")
		quit(0)
		return
	var failures := 0
	for path in paths:
		if not await _validate(path):
			failures += 1
	print("VALIDASI GLB SELESAI: %d file, %d gagal" % [paths.size(), failures])
	quit(1 if failures > 0 else 0)


func _validate(path: String) -> bool:
	var packed := load(path) as PackedScene
	if packed == null:
		printerr("GAGAL muat: ", path)
		return false
	var instance := packed.instantiate() as Node3D
	root.add_child(instance)
	await process_frame
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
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
					materials[mat.resource_path + str(mat.get_instance_id())] = true
	var skeleton := instance.find_child("*", true, false)
	var bones := 0
	for node in instance.find_children("*", "Skeleton3D", true, false):
		bones += (node as Skeleton3D).get_bone_count()
	var anims: Array = []
	var anim_player := instance.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		anims = anim_player.get_animation_list()
	print("GLB OK: %s | mesh=%d material=%d tulang=%d animasi=%s ukuran=%.2f x %.2f x %.2f m alas_y=%.2f" % [
		path, meshes.size(), materials.size(), bones, str(anims),
		aabb.size.x, aabb.size.y, aabb.size.z, aabb.position.y])
	if meshes.is_empty():
		printerr("GAGAL: tidak ada mesh di ", path)
		instance.queue_free()
		return false
	instance.queue_free()
	return true
