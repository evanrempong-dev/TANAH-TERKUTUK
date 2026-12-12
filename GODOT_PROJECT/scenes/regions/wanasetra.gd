extends Node3D
## Desa Wanasetra — dibangun prosedural dari primitive mesh + tekstur buatan sendiri
## mengikuti concept art: rumah Jawa beratap genteng, beranda kayu, jalan tanah becek,
## punden, lentera, pohon pisang, hutan berkabut. Semua bangunan/properti besar
## punya collision. Aset modular ini ditingkatkan bertahap, bukan placeholder kotak polos.

const AREA_HALF := 55.0

# nama, posisi, ukuran (lebar, tinggi, dalam), gaya dinding: kayu/plester
const BUILDINGS := [
	["Rumah Kakek", Vector3(-14, 0, -10), Vector3(9, 4.2, 8), "kayu"],
	["Balai Desa", Vector3(14, 0, -12), Vector3(12, 5.0, 9), "plester"],
	["Warung", Vector3(-13, 0, 8), Vector3(7, 3.6, 6), "kayu"],
	["Rumah Kosong", Vector3(15, 0, 10), Vector3(8, 4.0, 7), "kayu"],
	["Puskesmas Tua", Vector3(-15, 0, 26), Vector3(9, 4.2, 7), "plester"],
]

# Tekstur PBR CC0 Poly Haven (diffuse+normal+roughness), lihat assets/textures/pbr/CREDITS.md
const PBR := {
	"wood": [preload("res://assets/textures/pbr/wood_diff.jpg"), preload("res://assets/textures/pbr/wood_nor.jpg"), preload("res://assets/textures/pbr/wood_rough.jpg")],
	"roof": [preload("res://assets/textures/pbr/roof_diff.jpg"), preload("res://assets/textures/pbr/roof_nor.jpg"), preload("res://assets/textures/pbr/roof_rough.jpg")],
	"dirt": [preload("res://assets/textures/pbr/dirt_diff.jpg"), preload("res://assets/textures/pbr/dirt_nor.jpg"), preload("res://assets/textures/pbr/dirt_rough.jpg")],
	"grass": [preload("res://assets/textures/pbr/grass_diff.jpg"), preload("res://assets/textures/pbr/grass_nor.jpg"), preload("res://assets/textures/pbr/grass_rough.jpg")],
	"plaster": [preload("res://assets/textures/pbr/plaster_diff.jpg"), preload("res://assets/textures/pbr/plaster_nor.jpg"), preload("res://assets/textures/pbr/plaster_rough.jpg")],
	"stone": [preload("res://assets/textures/pbr/stone_diff.jpg"), preload("res://assets/textures/pbr/stone_nor.jpg"), preload("res://assets/textures/pbr/stone_rough.jpg")],
}


func _ready() -> void:
	_build_ground_and_road()
	for building in BUILDINGS:
		_build_building(building[0], building[1], building[2], building[3])
	_build_forest()
	_build_props()
	_build_boundary()


func _material(color: Color, texture: Texture2D = null, uv_scale := 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	if texture:
		mat.albedo_texture = texture
		mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return mat


## Material PBR dari set tekstur CC0: diffuse + normal + roughness.
func _pbr(name: String, tint: Color, uv_scale := 1.0) -> StandardMaterial3D:
	var set: Array = PBR[name]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = set[0]
	mat.normal_enabled = true
	mat.normal_texture = set[1]
	mat.roughness_texture = set[2]
	mat.roughness = 1.0
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return mat


## texture: nama set PBR ("wood"/"roof"/...) atau null untuk warna polos.
## shadow hanya untuk objek besar — kunci performa di Mali-G52.
func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color,
		with_collision: bool, texture: String = "", uv_scale := 1.0,
		shadow := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _pbr(texture, color, uv_scale) if texture != "" else _material(color)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	if not shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	if with_collision:
		_add_collision(parent, size, pos)
	return instance


func _add_collision(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.position = pos
	body.add_child(shape)
	parent.add_child(body)


func _build_ground_and_road() -> void:
	_box(self, Vector3(AREA_HALF * 2.0, 1.0, AREA_HALF * 2.0), Vector3(0, -0.5, 0),
		Color(0.55, 0.62, 0.45), true, "grass", 28.0)
	# Jalan tanah utama utara-selatan + gang melintang.
	_box(self, Vector3(7.0, 0.06, AREA_HALF * 2.0), Vector3(0, 0.03, 0),
		Color(0.62, 0.58, 0.52), false, "dirt", 26.0)
	_box(self, Vector3(AREA_HALF * 2.0, 0.06, 4.0), Vector3(0, 0.03, 18),
		Color(0.58, 0.54, 0.49), false, "dirt", 26.0)


func _build_building(building_name: String, pos: Vector3, size: Vector3, wall_style: String) -> void:
	var root := Node3D.new()
	root.name = building_name.replace(" ", "")
	root.position = pos
	root.set_meta("building_name", building_name)
	add_child(root)
	root.add_to_group("buildings")
	var door_side := 1.0 if pos.x < 0.0 else -1.0
	var wall_tex: String = "wood" if wall_style == "kayu" else "plaster"
	var wall_tint := Color(0.95, 0.88, 0.78) if wall_style == "kayu" else Color(0.92, 0.90, 0.85)
	if building_name == "Rumah Kosong":
		wall_tint = Color(0.55, 0.52, 0.48)

	# Fondasi batu + dinding bertekstur.
	_box(root, Vector3(size.x + 0.4, 0.5, size.z + 0.4), Vector3(0, 0.25, 0),
		Color(0.75, 0.73, 0.70), false, "stone", 2.0, true)
	_box(root, size, Vector3(0, size.y * 0.5 + 0.4, 0), wall_tint, true, wall_tex, 2.0, true)

	# Atap genteng prisma + bubungan.
	var roof_mesh := PrismMesh.new()
	roof_mesh.size = Vector3(size.x + 1.6, 2.4, size.z + 1.6)
	roof_mesh.material = _pbr("roof", Color(0.92, 0.82, 0.76), 3.0)
	var roof := MeshInstance3D.new()
	roof.mesh = roof_mesh
	roof.position = Vector3(0, size.y + 1.6, 0)
	root.add_child(roof)
	_box(root, Vector3(size.x + 1.7, 0.18, 0.5), Vector3(0, size.y + 2.85, 0),
		Color(0.40, 0.22, 0.16), false)

	# Beranda kayu di sisi pintu: lantai, tiang, atap miring sederhana.
	var veranda_x := door_side * (size.x * 0.5 + 1.1)
	_box(root, Vector3(2.4, 0.25, size.z * 0.8), Vector3(veranda_x, 0.45, 0),
		Color(0.80, 0.70, 0.58), true, "wood", 2.0)
	for pillar_z in [-size.z * 0.36, 0.0, size.z * 0.36]:
		_box(root, Vector3(0.18, 2.6, 0.18),
			Vector3(door_side * (size.x * 0.5 + 2.1), 1.8, pillar_z),
			Color(0.45, 0.33, 0.22), true, "wood", 1.0)
	var porch_roof := _box(root, Vector3(2.8, 0.12, size.z * 0.9),
		Vector3(veranda_x, 3.25, 0), Color(0.90, 0.80, 0.72), false, "roof", 2.0)
	porch_roof.rotation.z = door_side * deg_to_rad(14.0)

	# Pintu + jendela menyala hangat (kecuali Rumah Kosong yang gelap).
	_box(root, Vector3(0.15, 2.4, 1.3),
		Vector3(door_side * (size.x * 0.5 + 0.05), 1.6, 0),
		Color(0.30, 0.20, 0.13), false, "wood", 1.0)
	for window_z in [-size.z * 0.28, size.z * 0.28]:
		var lit := building_name != "Rumah Kosong"
		var win := _box(root, Vector3(0.12, 1.1, 1.0),
			Vector3(door_side * (size.x * 0.5 + 0.05), 2.3, window_z),
			Color(1.0, 0.72, 0.38) if lit else Color(0.08, 0.09, 0.11), false)
		if lit:
			var mat := win.mesh.material as StandardMaterial3D
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.62, 0.28)
			mat.emission_energy_multiplier = 0.55

	if building_name == "Rumah Kakek":
		# Atap joglo bertingkat (Milestone B, menunggu model Meshy final).
		var upper := PrismMesh.new()
		upper.size = Vector3(size.x * 0.55, 1.7, size.z * 0.55)
		upper.material = _pbr("roof", Color(0.88, 0.76, 0.68), 3.0)
		var upper_instance := MeshInstance3D.new()
		upper_instance.mesh = upper
		upper_instance.position = Vector3(0, size.y + 3.1, 0)
		root.add_child(upper_instance)
		_box(root, Vector3(size.x * 0.55 + 0.2, 0.16, 0.42), Vector3(0, size.y + 4.0, 0), Color(0.38, 0.20, 0.14), false)
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_box(root, Vector3(0.22, 3.4, 0.22), Vector3(sx * (size.x * 0.5 + 0.35), 1.9, sz * (size.z * 0.42)), Color(0.36, 0.25, 0.16), true, "wood", 1.0)
	if building_name == "Warung":
		_build_warung_etalase(root, door_side, size)
	if building_name == "Puskesmas Tua":
		var cross_x := door_side * (size.x * 0.5 + 0.14)
		_box(root, Vector3(0.1, 1.1, 0.34), Vector3(cross_x, 3.6, 0), Color(0.75, 0.12, 0.10), false)
		_box(root, Vector3(0.1, 0.34, 1.1), Vector3(cross_x, 3.6, 0), Color(0.75, 0.12, 0.10), false)

	_build_building_details(root, building_name, size, door_side)


func _build_warung_etalase(root: Node3D, door_side: float, size: Vector3) -> void:
	# Etalase kaca warung dengan barang dagangan warna-warni di beranda.
	var x := door_side * (size.x * 0.5 + 1.6)
	_box(root, Vector3(0.7, 1.0, 3.2), Vector3(x, 1.05, -1.2),
		Color(0.45, 0.33, 0.22), true, "wood", 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 12:
		_box(root, Vector3(0.22, 0.34, 0.22),
			Vector3(x, 1.72, -2.6 + i * 0.26),
			Color.from_hsv(rng.randf(), 0.65, 0.85), false)
	_box(root, Vector3(0.08, 0.7, 3.4), Vector3(x + door_side * 0.4, 2.6, -1.2),
		Color(0.16, 0.35, 0.30), false)


func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1948
	for i in 42:
		var pos: Vector3
		if i < 26:
			pos = Vector3(rng.randf_range(30.0, 50.0), 0, rng.randf_range(-50.0, 50.0))
		else:
			pos = Vector3(rng.randf_range(-50.0, 50.0), 0, rng.randf_range(-50.0, -34.0))
		_build_tree(pos, rng.randf_range(4.5, 7.5), rng)


func _build_tree(pos: Vector3, height: float, rng: RandomNumberGenerator) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.30
	trunk.height = height * 0.5
	trunk.material = _pbr("wood", Color(0.62, 0.52, 0.42), 1.0)
	var trunk_instance := MeshInstance3D.new()
	trunk_instance.mesh = trunk
	trunk_instance.position = pos + Vector3(0, height * 0.25, 0)
	trunk_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trunk_instance)
	# Cabang miring agar siluet pohon tidak seperti permen karet.
	for b in 3:
		var branch := CylinderMesh.new()
		branch.top_radius = 0.05
		branch.bottom_radius = 0.10
		branch.height = height * 0.34
		branch.material = trunk.material
		var branch_instance := MeshInstance3D.new()
		branch_instance.mesh = branch
		branch_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		branch_instance.position = pos + Vector3(0, height * 0.52, 0)
		branch_instance.rotation = Vector3(deg_to_rad(38.0), TAU * b / 3.0, 0)
		branch_instance.translate_object_local(Vector3(0, height * 0.15, 0))
		add_child(branch_instance)
	for j in 3:
		var leaves := SphereMesh.new()
		leaves.radius = rng.randf_range(1.4, 2.2)
		leaves.height = leaves.radius * 2.0
		leaves.material = _material(Color(0.16, 0.30, 0.16).lightened(rng.randf_range(0.0, 0.15)))
		var instance := MeshInstance3D.new()
		instance.mesh = leaves
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.position = pos + Vector3(rng.randf_range(-0.8, 0.8),
			height * 0.5 + leaves.radius * 0.6 + j * 0.7, rng.randf_range(-0.8, 0.8))
		add_child(instance)
	_add_collision(self, Vector3(0.7, height * 0.5, 0.7), pos + Vector3(0, height * 0.25, 0))


func _build_props() -> void:
	_build_hills()
	_build_punden(Vector3(5.5, 0, -2))
	_build_lantern_post(Vector3(-4.5, 0, 4))
	_build_lantern_post(Vector3(4.5, 0, 16))
	_build_lantern_post(Vector3(-4.5, 0, 30))
	_build_gerobak(Vector3(-6.0, 0, 13))
	_build_koper_interactable()
	_build_evidence_spots()
	_build_tropical_vegetation()
	_build_kuntilanak_preparation()
	_build_npc_satria()
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in 8:
		_build_banana_tree(Vector3(rng.randf_range(-26.0, 26.0), 0, rng.randf_range(-28.0, 38.0)), rng)
	for i in 16:
		_build_rock(Vector3(rng.randf_range(-30.0, 30.0), 0, rng.randf_range(-32.0, 42.0)), rng)
	for i in 55:
		_build_grass_tuft(Vector3(rng.randf_range(-34.0, 34.0), 0, rng.randf_range(-36.0, 46.0)), rng)


func _build_punden(pos: Vector3) -> void:
	# Punden: tugu batu bertingkat dengan atap kecil dan sesaji.
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var stone := Color(0.48, 0.46, 0.44)
	_box(root, Vector3(1.5, 0.4, 1.5), Vector3(0, 0.2, 0), stone, true)
	_box(root, Vector3(1.1, 0.9, 1.1), Vector3(0, 0.85, 0), stone, true)
	_box(root, Vector3(0.8, 0.7, 0.8), Vector3(0, 1.65, 0), stone.darkened(0.1), false)
	var roof_mesh := PrismMesh.new()
	roof_mesh.size = Vector3(1.3, 0.6, 1.3)
	roof_mesh.material = _material(Color(0.35, 0.30, 0.28))
	var roof := MeshInstance3D.new()
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 2.3, 0)
	root.add_child(roof)
	_box(root, Vector3(0.5, 0.08, 0.35), Vector3(0, 1.34, 0.62), Color(0.85, 0.75, 0.45), false)


func _build_lantern_post(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_box(root, Vector3(0.16, 2.8, 0.16), Vector3(0, 1.4, 0),
		Color(0.40, 0.30, 0.20), true, "wood", 1.0)
	var lamp := _box(root, Vector3(0.34, 0.44, 0.34), Vector3(0, 2.95, 0),
		Color(1.0, 0.70, 0.36), false)
	var mat := lamp.mesh.material as StandardMaterial3D
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.60, 0.26)
	mat.emission_energy_multiplier = 1.6
	_box(root, Vector3(0.5, 0.08, 0.5), Vector3(0, 3.22, 0), Color(0.20, 0.16, 0.13), false)
	# Cahaya hangat terbatas: hanya 3 lentera agar Redmi 13 tetap 30 FPS.
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.66, 0.34)
	light.light_energy = 0.65
	light.omni_range = 7.0
	light.position = Vector3(0, 2.95, 0)
	root.add_child(light)


func _build_gerobak(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = deg_to_rad(24.0)
	add_child(root)
	_box(root, Vector3(2.2, 0.7, 1.2), Vector3(0, 0.85, 0),
		Color(0.72, 0.58, 0.42), true, "wood", 1.5)
	for side in [-0.68, 0.68]:
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.48
		wheel.bottom_radius = 0.48
		wheel.height = 0.10
		wheel.material = _pbr("wood", Color(0.45, 0.36, 0.28), 1.0)
		var instance := MeshInstance3D.new()
		instance.mesh = wheel
		instance.rotation.x = deg_to_rad(90.0)
		instance.position = Vector3(0.2, 0.48, side)
		root.add_child(instance)
	for side in [-0.45, 0.45]:
		var handle := _box(root, Vector3(1.5, 0.09, 0.09), Vector3(-1.7, 0.65, side),
			Color(0.45, 0.34, 0.23), false, "wood", 1.0)
		handle.rotation.z = deg_to_rad(-10.0)


func _build_banana_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	if absf(pos.x) < 5.0:
		pos.x += 8.0
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.14
	trunk.bottom_radius = 0.22
	trunk.height = 2.8
	trunk.material = _material(Color(0.42, 0.52, 0.30))
	var trunk_instance := MeshInstance3D.new()
	trunk_instance.mesh = trunk
	trunk_instance.position = Vector3(0, 1.4, 0)
	trunk_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(trunk_instance)
	for i in 7:
		var leaf := _box(root, Vector3(0.42, 0.03, 2.0), Vector3(0, 2.95, 0),
			Color(0.24, 0.46, 0.20).lightened(rng.randf_range(0.0, 0.12)), false)
		leaf.rotation.y = TAU * i / 7.0
		leaf.translate_object_local(Vector3(0, 0.25, -1.0))
		leaf.rotation.x = deg_to_rad(-24.0)
	_add_collision(self, Vector3(0.5, 2.8, 0.5), pos + Vector3(0, 1.4, 0))


func _build_rock(pos: Vector3, rng: RandomNumberGenerator) -> void:
	if absf(pos.x) < 4.5:
		pos.x += 7.0
	var rock := SphereMesh.new()
	rock.radius = rng.randf_range(0.35, 0.8)
	rock.height = rock.radius * 2.0
	rock.material = _material(Color(0.46, 0.45, 0.43))
	var instance := MeshInstance3D.new()
	instance.mesh = rock
	instance.scale = Vector3(1.0, 0.62, 0.85)
	instance.rotation.y = rng.randf() * TAU
	instance.position = pos + Vector3(0, rock.radius * 0.35, 0)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _build_grass_tuft(pos: Vector3, rng: RandomNumberGenerator) -> void:
	if absf(pos.x) < 3.8:
		return
	var cone := CylinderMesh.new()
	cone.top_radius = 0.02
	cone.bottom_radius = rng.randf_range(0.22, 0.4)
	cone.height = rng.randf_range(0.5, 0.9)
	cone.material = _material(Color(0.22, 0.38, 0.18).lightened(rng.randf_range(0.0, 0.15)))
	var instance := MeshInstance3D.new()
	instance.mesh = cone
	instance.position = pos + Vector3(0, cone.height * 0.5, 0)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _build_koper_interactable() -> void:
	# Koper tua Kakek di beranda Rumah Kakek: objek interaktif pertama (FR-04).
	var root := Node3D.new()
	root.name = "KoperKakek"
	root.position = Vector3(-8.2, 0.58, -8.0)
	add_child(root)
	_box(root, Vector3(0.78, 0.52, 0.30), Vector3(0, 0.26, 0),
		Color(0.42, 0.30, 0.19), true, "wood", 1.0)
	_box(root, Vector3(0.80, 0.08, 0.32), Vector3(0, 0.52, 0), Color(0.30, 0.21, 0.13), false)
	_box(root, Vector3(0.34, 0.07, 0.07), Vector3(0, 0.62, 0), Color(0.20, 0.14, 0.09), false)
	for strap_x in [-0.24, 0.24]:
		_box(root, Vector3(0.09, 0.54, 0.32), Vector3(strap_x, 0.26, 0), Color(0.22, 0.16, 0.11), false)

	var interactable := Interactable.new()
	interactable.prompt_text = "Periksa Koper Tua Kakek"
	interactable.message = "Koper tua Kakek. Di dalamnya: buku catatan, foto-foto lama, dan peta bertanda merah. \"Jika kau membaca ini, berarti tanah itu telah memanggil keturunan terakhir.\""
	interactable.position = Vector3(0, 0.4, 0)
	interactable.evidence_id = "koper_kakek"
	interactable.evidence_title = "Koper Tua Kakek"
	interactable.item_id = "buku_catatan"
	interactable.item_name = "Buku Catatan"
	root.add_child(interactable)


func _build_boundary() -> void:
	var walls := [
		[Vector3(AREA_HALF * 2.0, 6.0, 1.0), Vector3(0, 3.0, -AREA_HALF)],
		[Vector3(AREA_HALF * 2.0, 6.0, 1.0), Vector3(0, 3.0, AREA_HALF)],
		[Vector3(1.0, 6.0, AREA_HALF * 2.0), Vector3(-AREA_HALF, 3.0, 0)],
		[Vector3(1.0, 6.0, AREA_HALF * 2.0), Vector3(AREA_HALF, 3.0, 0)],
	]
	for wall in walls:
		_add_collision(self, wall[0], wall[1])


## Detail arsitektur: balok sudut, kusen jendela, tangga beranda, papan nama,
## kerusakan Rumah Kosong, interior warung.
func _build_building_details(root: Node3D, building_name: String, size: Vector3, door_side: float) -> void:
	var beam := Color(0.38, 0.28, 0.19)
	# Balok kayu di empat sudut + balok keliling atas dinding.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(root, Vector3(0.24, size.y, 0.24),
				Vector3(sx * size.x * 0.5, size.y * 0.5 + 0.4, sz * size.z * 0.5),
				beam, false, "wood", 1.0)
	_box(root, Vector3(size.x + 0.3, 0.26, size.z + 0.3), Vector3(0, size.y + 0.35, 0),
		beam, false, "wood", 2.0)
	# Kusen + daun jendela kayu di sisi pintu.
	for window_z in [-size.z * 0.28, size.z * 0.28]:
		var fx := door_side * (size.x * 0.5 + 0.10)
		_box(root, Vector3(0.10, 1.3, 0.12), Vector3(fx, 2.3, window_z - 0.56), beam, false, "wood", 1.0)
		_box(root, Vector3(0.10, 1.3, 0.12), Vector3(fx, 2.3, window_z + 0.56), beam, false, "wood", 1.0)
		_box(root, Vector3(0.10, 0.12, 1.24), Vector3(fx, 2.95, window_z), beam, false, "wood", 1.0)
		_box(root, Vector3(0.10, 0.12, 1.24), Vector3(fx, 1.65, window_z), beam, false, "wood", 1.0)
		_box(root, Vector3(0.08, 1.1, 0.07), Vector3(fx, 2.3, window_z), beam, false, "wood", 1.0)
	# Tangga batu ke beranda.
	for i in 3:
		_box(root, Vector3(0.55, 0.16, 1.6),
			Vector3(door_side * (size.x * 0.5 + 2.45 + i * 0.42), 0.42 - i * 0.15, 0),
			Color(0.70, 0.68, 0.65), false, "stone", 1.0)
	# Papan nama kayu di depan bangunan (pengganti label melayang).
	if building_name in ["Warung", "Balai Desa", "Puskesmas Tua"]:
		var sign_x := door_side * (size.x * 0.5 + 2.35)
		_box(root, Vector3(0.12, 1.5, 0.12), Vector3(sign_x, 0.75, -2.2), beam, true, "wood", 1.0)
		_box(root, Vector3(0.08, 0.62, 2.1), Vector3(sign_x, 1.65, -2.2),
			Color(0.55, 0.42, 0.28), false, "wood", 1.0)
		var label := Label3D.new()
		label.text = building_name.to_upper()
		label.font_size = 72
		label.pixel_size = 0.006
		label.position = Vector3(sign_x + door_side * 0.07, 1.65, -2.2)
		label.rotation.y = door_side * PI * 0.5
		label.modulate = Color(0.96, 0.92, 0.82)
		label.outline_size = 8
		root.add_child(label)
	if building_name == "Rumah Kosong":
		# Kerusakan: papan penutup jendela miring, sulur liar, genteng jatuh.
		for i in 3:
			var board := _box(root, Vector3(0.08, 0.22, 1.5),
				Vector3(door_side * (size.x * 0.5 + 0.16), 2.0 + i * 0.34, -size.z * 0.28),
				Color(0.42, 0.34, 0.25), false, "wood", 1.0)
			board.rotation.x = deg_to_rad(-9.0 + i * 7.0)
		for i in 6:
			_box(root, Vector3(0.14, 1.6, 0.14),
				Vector3(door_side * (size.x * 0.5 + 0.12), 1.1, -2.4 + i * 0.95),
				Color(0.20, 0.34, 0.17), false)
		_box(root, Vector3(0.7, 0.12, 0.9),
			Vector3(door_side * (size.x * 0.5 + 2.8), 0.08, 1.8),
			Color(0.80, 0.66, 0.58), false, "roof", 1.0)
	if building_name == "Rumah Kakek":
		# Atap joglo bertingkat (Milestone B, menunggu model Meshy final).
		var upper := PrismMesh.new()
		upper.size = Vector3(size.x * 0.55, 1.7, size.z * 0.55)
		upper.material = _pbr("roof", Color(0.88, 0.76, 0.68), 3.0)
		var upper_instance := MeshInstance3D.new()
		upper_instance.mesh = upper
		upper_instance.position = Vector3(0, size.y + 3.1, 0)
		root.add_child(upper_instance)
		_box(root, Vector3(size.x * 0.55 + 0.2, 0.16, 0.42), Vector3(0, size.y + 4.0, 0), Color(0.38, 0.20, 0.14), false)
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_box(root, Vector3(0.22, 3.4, 0.22), Vector3(sx * (size.x * 0.5 + 0.35), 1.9, sz * (size.z * 0.42)), Color(0.36, 0.25, 0.16), true, "wood", 1.0)
	if building_name == "Warung":
		# Interior warung terlihat dari beranda: rak belakang + meja + bangku.
		_box(root, Vector3(0.5, 2.0, 4.4), Vector3(-door_side * (size.x * 0.5 - 0.6), 1.4, 0),
			Color(0.50, 0.38, 0.26), false, "wood", 1.5)
		for shelf_y in [1.1, 1.7, 2.3]:
			_box(root, Vector3(0.55, 0.07, 4.4),
				Vector3(-door_side * (size.x * 0.5 - 0.6), shelf_y, 0),
				Color(0.42, 0.32, 0.22), false, "wood", 1.5)
		_box(root, Vector3(1.1, 0.09, 1.6), Vector3(door_side * (size.x * 0.5 + 1.1), 0.95, 2.2),
			Color(0.58, 0.45, 0.32), true, "wood", 1.0)
		_box(root, Vector3(0.42, 0.5, 0.42), Vector3(door_side * (size.x * 0.5 + 1.1), 0.68, 3.3),
			Color(0.48, 0.37, 0.26), true, "wood", 1.0)


## Kedalaman visual: pegunungan berkabut di latar + gundukan tanah tepi desa.
func _build_hills() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 7:
		var angle := TAU * i / 7.0 + rng.randf_range(-0.15, 0.15)
		var dist := rng.randf_range(95.0, 135.0)
		var height := rng.randf_range(22.0, 40.0)
		var cone := CylinderMesh.new()
		cone.top_radius = height * 0.16
		cone.bottom_radius = height * 1.15
		cone.height = height
		cone.radial_segments = 24
		cone.material = _material(Color(0.13, 0.18, 0.19))
		var instance := MeshInstance3D.new()
		instance.mesh = cone
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.position = Vector3(cos(angle) * dist, height * 0.32, sin(angle) * dist)
		add_child(instance)
	for i in 14:
		var angle := TAU * i / 14.0
		var mound := SphereMesh.new()
		mound.radius = rng.randf_range(4.0, 7.0)
		mound.height = mound.radius * 2.0
		mound.material = _pbr("grass", Color(0.42, 0.48, 0.36), 6.0)
		var instance := MeshInstance3D.new()
		instance.mesh = mound
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.scale = Vector3(1.0, 0.22, 1.0)
		instance.position = Vector3(cos(angle) * 58.0, -0.4, sin(angle) * 58.0)
		add_child(instance)


## Titik bukti investigasi di lokasi kasus (FR-05): penanda kecil menyala + Interactable.
func _build_evidence_spots() -> void:
	var spots := [
		["catatan_puskesmas", "Catatan Pasien Puskesmas Tua", Vector3(-9.5, 0, 26), "Periksa Catatan Puskesmas", "Daftar pasien lama. Beberapa nama dicoret dengan tinta merah, tanggalnya sama: malam penduduk mulai hilang."],
		["arsip_balai_desa", "Arsip Balai Desa", Vector3(7.5, 0, -12), "Periksa Arsip Balai Desa", "Arsip desa rapi, tapi satu bundel tahun 1948 hilang. Sisa sampulnya bertuliskan nama keluarga Arka."],
		["jejak_rumah_kosong", "Jejak di Rumah Kosong", Vector3(10.5, 0, 10), "Periksa Jejak Rumah Kosong", "Debu tebal, tapi ada jejak kaki baru menuju dinding belakang. Di sana tergantung foto keluarga yang wajahnya digores."],
		["kesaksian_warung", "Kesaksian Pemilik Warung", Vector3(-8.5, 0, 8), "Tanya Pemilik Warung", "Pemilik warung berbisik: yang hilang bukan pergi. Mereka dipanggil namanya tengah malam, lalu berjalan ke hutan."],
		["sesaji_punden", "Sesaji Baru di Punden", Vector3(5.5, 0, 0.5), "Periksa Sesaji Punden", "Sesaji masih segar. Seseorang masih memberi makan sesuatu di punden ini, padahal desa mengaku sudah berhenti."],
	]
	for spot in spots:
		var root := Node3D.new()
		root.name = "Bukti_" + spot[0]
		root.position = spot[2]
		add_child(root)
		var marker := _box(root, Vector3(0.34, 0.5, 0.34), Vector3(0, 0.55, 0), Color(0.9, 0.75, 0.35), false)
		var mat := marker.mesh.material as StandardMaterial3D
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.72, 0.25)
		mat.emission_energy_multiplier = 0.9
		var it := Interactable.new()
		it.prompt_text = spot[3]
		it.message = spot[4]
		it.evidence_id = spot[0]
		it.evidence_title = spot[1]
		it.position = Vector3(0, 0.6, 0)
		root.add_child(it)


## NPC pertama: Satria Wiranata di depan Balai Desa (FR-06), dialog dari data JSON.
func _build_npc_satria() -> void:
	var root := Node3D.new()
	root.name = "NPC_Satria"
	root.position = Vector3(6.0, 0, -6.0)
	root.rotation.y = -0.6
	add_child(root)
	var scene := load("res://assets/characters/arka/hoodie_character.glb") as PackedScene
	if scene:
		var model := scene.instantiate() as Node3D
		model.scale = Vector3.ONE * 0.97
		root.add_child(model)
		var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim and anim.has_animation("Idle"):
			anim.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
			anim.play("Idle")
	var label := Label3D.new()
	label.text = "Satria Wiranata"
	label.position = Vector3(0, 2.15, 0)
	label.font_size = 42
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.95, 0.9, 0.75)
	root.add_child(label)
	var it := Interactable.new()
	it.prompt_text = "Bicara dengan Satria Wiranata"
	it.dialogue_path = "res://data/dialogues/satria.json"
	it.position = Vector3(0, 1.0, 0)
	root.add_child(it)


## Vegetasi tropis Milestone B: kelapa + pakis (pengganti sementara aset Meshy).
func _build_tropical_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for pos in [Vector3(-20, 0, -20), Vector3(21, 0, -18), Vector3(-22, 0, 16), Vector3(20, 0, 24), Vector3(-19, 0, 36), Vector3(23, 0, 2)]:
		_build_palm_tree(pos, rng)
	for i in 16:
		var pos := Vector3(rng.randf_range(-30.0, 30.0), 0, rng.randf_range(-30.0, 44.0))
		if absf(pos.x) < 4.5:
			continue
		_build_fern(pos, rng)


func _build_palm_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var lean := rng.randf_range(-0.10, 0.10)
	for i in 5:
		var seg := CylinderMesh.new()
		seg.top_radius = 0.13
		seg.bottom_radius = 0.17
		seg.height = 1.5
		seg.material = _material(Color(0.45, 0.38, 0.30))
		var inst := MeshInstance3D.new()
		inst.mesh = seg
		inst.position = Vector3(lean * i * 1.5, 0.75 + i * 1.45, 0)
		inst.rotation.z = lean
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(inst)
	var top := Vector3(lean * 7.5, 7.6, 0)
	for i in 7:
		var frond := _box(root, Vector3(0.30, 0.03, 2.9), top, Color(0.20, 0.42, 0.18).lightened(rng.randf_range(0.0, 0.10)), false)
		frond.rotation.y = TAU * i / 7.0
		frond.translate_object_local(Vector3(0, 0.35, -1.45))
		frond.rotation.x = deg_to_rad(-30.0)
	for i in 3:
		var nut := SphereMesh.new()
		nut.radius = 0.16
		nut.height = 0.32
		nut.material = _material(Color(0.35, 0.42, 0.20))
		var nut_inst := MeshInstance3D.new()
		nut_inst.mesh = nut
		nut_inst.position = top + Vector3(0.22 * cos(i * 2.1), -0.25, 0.22 * sin(i * 2.1))
		nut_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(nut_inst)
	_add_collision(self, Vector3(0.55, 7.0, 0.55), pos + Vector3(0, 3.5, 0))


func _build_fern(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	for i in 4:
		var leaf := _box(root, Vector3(0.16, 0.02, 0.85), Vector3(0, 0.28, 0), Color(0.18, 0.40, 0.17).lightened(rng.randf_range(0.0, 0.12)), false)
		leaf.rotation.y = TAU * i / 4.0 + rng.randf_range(-0.2, 0.2)
		leaf.translate_object_local(Vector3(0, 0.12, -0.42))
		leaf.rotation.x = deg_to_rad(-35.0)


## Persiapan model Kuntilanak Milestone B: siluet statis di tepi hutan.
## BUKAN encounter — tanpa AI/trigger, menunggu Milestone A + aset Meshy final.
func _build_kuntilanak_preparation() -> void:
	var root := Node3D.new()
	root.name = "KuntilanakPreparation"
	root.position = Vector3(38.0, 0.35, -26.0)
	root.rotation.y = -2.2
	add_child(root)
	var dress := CylinderMesh.new()
	dress.top_radius = 0.20
	dress.bottom_radius = 0.55
	dress.height = 1.55
	dress.material = _material(Color(0.88, 0.86, 0.80))
	var dress_inst := MeshInstance3D.new()
	dress_inst.mesh = dress
	dress_inst.position = Vector3(0, 0.78, 0)
	dress_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(dress_inst)
	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.36
	head.material = _material(Color(0.82, 0.78, 0.72))
	var head_inst := MeshInstance3D.new()
	head_inst.mesh = head
	head_inst.position = Vector3(0, 1.72, 0)
	head_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(head_inst)
	# Rambut hitam panjang menutup wajah dan punggung.
	_box(root, Vector3(0.34, 1.15, 0.10), Vector3(0, 1.30, -0.16), Color(0.05, 0.05, 0.06), false)
	_box(root, Vector3(0.30, 0.95, 0.08), Vector3(0, 1.38, 0.15), Color(0.05, 0.05, 0.06), false)
	for sx in [-0.30, 0.30]:
		var arm := _box(root, Vector3(0.09, 0.85, 0.09), Vector3(sx, 1.05, 0), Color(0.84, 0.82, 0.76), false)
		arm.rotation.z = sx * 0.35
