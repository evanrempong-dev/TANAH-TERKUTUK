extends SceneTree
## Ambil screenshot scene utama untuk verifikasi visual blockout.
## godot --path . --resolution 1280x720 -s res://tests/screenshot.gd -- /path/keluar.png


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path := args[0] if args.size() > 0 else "user://screenshot.png"
	var main := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 90:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var err := image.save_png(out_path)
	print("Screenshot tersimpan: ", out_path, " err=", err)
	quit(0 if err == OK else 1)
