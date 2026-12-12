extends SceneTree
## Profiling scene Wanasetra: jumlah node, mesh, lampu, label, draw call.
## godot --headless --path . -s res://tests/profile_scene.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var main := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 30:
		await process_frame
	var counts := {"node": 0, "mesh": 0, "omni": 0, "label3d": 0, "collision": 0, "shadow_caster": 0}
	_walk(main, counts)
	print("PROFIL node=%d mesh_instance=%d omni_light=%d label3d=%d collision_shape=%d shadow_caster=%d" % [
		counts.node, counts.mesh, counts.omni, counts.label3d, counts.collision, counts.shadow_caster])
	print("PROFIL draw_calls=%d objek_tergambar=%d primitif=%d" % [
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	quit(0)


func _walk(node: Node, counts: Dictionary) -> void:
	counts.node += 1
	if node is MeshInstance3D:
		counts.mesh += 1
		if (node as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			counts.shadow_caster += 1
	elif node is OmniLight3D:
		counts.omni += 1
	elif node is Label3D:
		counts.label3d += 1
	elif node is CollisionShape3D:
		counts.collision += 1
	for child in node.get_children():
		_walk(child, counts)
