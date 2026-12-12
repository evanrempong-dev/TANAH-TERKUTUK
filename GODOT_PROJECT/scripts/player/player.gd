class_name Player
extends CharacterBody3D
## Arka Pradipta — third-person controller (FR-01, FR-02, FR-03).
## Tahap Fondasi: gerak jalan/lari, kamera yaw+pitch, input keyboard + joystick sentuh.
## Model masih placeholder blockout; diganti aset karakter pada tahap visual.

const WALK_SPEED := 3.2
const RUN_SPEED := 5.6
const ACCELERATION := 14.0
const TURN_SPEED := 10.0
const CAMERA_SENSITIVITY := 0.005
const PITCH_MIN := deg_to_rad(-35.0)
const PITCH_MAX := deg_to_rad(55.0)

## Diisi HUD dari joystick virtual. x = kanan, y = bawah (konvensi layar).
var joystick_vector := Vector2.ZERO
## Diisi HUD dari tombol LARI sentuh (tahan).
var touch_running := false

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _walk_phase := 0.0
var _camera_dragging := false
var _camera_touch_index := -1

@onready var _body: Node3D = $Body
@onready var _camera_yaw: Node3D = $CameraYaw
@onready var _camera_pitch: Node3D = $CameraYaw/CameraPitch


var _anim: AnimationPlayer
var _current_anim := ""

func _ready() -> void:
	add_to_group("player")
	if not _build_arka_model():
		_build_body()


## Arka dari model manusia rigged CC0 (Quaternius Hoodie Character,
## assets/characters/arka/CREDITS.md) + ransel prosedural concept art.
## Animasi Idle/Walk/Run mengikuti kecepatan gerak.
func _build_arka_model() -> bool:
	var packed := load("res://assets/characters/arka/hoodie_character.glb") as PackedScene
	if packed == null:
		return false
	var model := packed.instantiate() as Node3D
	model.name = "ArkaModel"
	model.scale = Vector3.ONE * 1.0
	_body.add_child(model)
	_anim = model.get_node_or_null("AnimationPlayer") as AnimationPlayer
	# Ransel cokelat di punggung (+z menghadap kamera third-person).
	_part(_body, _box_mesh(Vector3(0.34, 0.46, 0.18)), Vector3(0, 1.28, 0.24), Color(0.30, 0.21, 0.13))
	_part(_body, _box_mesh(Vector3(0.26, 0.18, 0.07)), Vector3(0, 1.10, 0.35), Color(0.22, 0.16, 0.10))
	_play_anim("Idle")
	return true


func _play_anim(short_name: String) -> void:
	if _anim == null or _current_anim == short_name:
		return
	for anim_name in _anim.get_animation_list():
		if anim_name.ends_with("|" + short_name):
			_current_anim = short_name
			_anim.play(anim_name, 0.25)
			return


## Tubuh Arka dibangun prosedural dari primitive mesh mengikuti concept art:
## jaket gelap, kaus abu, kargo zaitun, bot cokelat, ransel, rambut hitam acak.
## Placeholder terarah sampai model karakter final tersedia.
func _build_body() -> void:
	var jacket := Color(0.13, 0.15, 0.19)
	var shirt := Color(0.42, 0.43, 0.45)
	var cargo := Color(0.30, 0.32, 0.22)
	var skin := Color(0.68, 0.50, 0.38)
	var hair := Color(0.05, 0.05, 0.06)
	var leather := Color(0.30, 0.21, 0.13)

	# Torso jaket + kaus di dada.
	_part(_body, _capsule(0.21, 0.72), Vector3(0, 1.18, 0), jacket)
	_part(_body, _box_mesh(Vector3(0.24, 0.46, 0.10)), Vector3(0, 1.20, -0.17), shirt)
	# Kepala + rambut.
	_part(_body, _sphere(0.155), Vector3(0, 1.72, 0), skin)
	var hair_mesh := _part(_body, _sphere(0.165), Vector3(0, 1.79, 0.03), hair)
	hair_mesh.scale = Vector3(1.05, 0.82, 1.05)
	# Ransel di punggung (sisi +z, menghadap kamera).
	_part(_body, _box_mesh(Vector3(0.40, 0.54, 0.22)), Vector3(0, 1.22, 0.27), leather)
	_part(_body, _box_mesh(Vector3(0.30, 0.20, 0.08)), Vector3(0, 1.02, 0.40), leather.darkened(0.25))
	# Wajah: mata, hidung, telinga, alis — dibaca dari kamera dekat.
	for eye_x in [-0.055, 0.055]:
		_part(_body, _sphere(0.018), Vector3(eye_x, 1.74, -0.145), Color(0.08, 0.06, 0.05))
		_part(_body, _box_mesh(Vector3(0.055, 0.012, 0.02)), Vector3(eye_x, 1.79, -0.145), hair)
	_part(_body, _box_mesh(Vector3(0.035, 0.07, 0.04)), Vector3(0, 1.69, -0.155), skin.darkened(0.12))
	for ear_x in [-0.155, 0.155]:
		_part(_body, _sphere(0.035), Vector3(ear_x, 1.72, 0), skin)
	# Jambul rambut acak khas Arka.
	for i in 5:
		var tuft := _part(_body, _box_mesh(Vector3(0.07, 0.16, 0.05)),
			Vector3(-0.10 + i * 0.05, 1.93, -0.06 + (i % 2) * 0.05), hair)
		tuft.rotation = Vector3(deg_to_rad(-18.0), 0, deg_to_rad(-14.0 + i * 7.0))
	# Kerah jaket, ritsleting, saku dada, ikat pinggang, saku kargo.
	_part(_body, _box_mesh(Vector3(0.30, 0.10, 0.26)), Vector3(0, 1.52, 0), jacket.darkened(0.2))
	_part(_body, _box_mesh(Vector3(0.035, 0.52, 0.03)), Vector3(0, 1.22, -0.225), Color(0.55, 0.56, 0.58))
	for pocket_x in [-0.14, 0.14]:
		_part(_body, _box_mesh(Vector3(0.11, 0.13, 0.04)), Vector3(pocket_x, 1.32, -0.20), jacket.lightened(0.12))
	_part(_body, _box_mesh(Vector3(0.40, 0.09, 0.34)), Vector3(0, 0.92, 0), leather.darkened(0.3))
	# Tali ransel menyilang bahu.
	for strap_x in [-0.15, 0.15]:
		var strap := _part(_body, _box_mesh(Vector3(0.07, 0.52, 0.03)),
			Vector3(strap_x, 1.26, -0.21), leather)
		strap.rotation.z = deg_to_rad(6.0 if strap_x < 0 else -6.0)
	# Lengan: pivot bahu agar bisa berayun saat jalan.
	_arm_l = _limb(Vector3(-0.30, 1.46, 0), jacket, skin)
	_arm_r = _limb(Vector3(0.30, 1.46, 0), jacket, skin)
	# Kaki kargo + bot: pivot pinggul.
	_leg_l = _leg(Vector3(-0.13, 0.92, 0), cargo, leather)
	_leg_r = _leg(Vector3(0.13, 0.92, 0), cargo, leather)


func _limb(shoulder: Vector3, sleeve: Color, skin: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = shoulder
	_body.add_child(pivot)
	_part(pivot, _capsule(0.085, 0.62), Vector3(0, -0.30, 0), sleeve)
	_part(pivot, _sphere(0.075), Vector3(0, -0.66, 0), skin)
	return pivot


func _leg(hip: Vector3, cargo: Color, leather: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = hip
	_body.add_child(pivot)
	_part(pivot, _capsule(0.105, 0.80), Vector3(0, -0.40, 0), cargo)
	_part(pivot, _box_mesh(Vector3(0.15, 0.11, 0.30)), Vector3(0, -0.86, -0.05), leather)
	return pivot


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh.material = mat
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	parent.add_child(instance)
	return instance


func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh


func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh


func _box_mesh(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


func _unhandled_input(event: InputEvent) -> void:
	# Geser kamera: drag mouse (desktop uji) atau drag sentuh di sisi kanan layar.
	# Joystick & tombol HUD menangani sentuhnya sendiri lewat Control, jadi
	# sentuhan yang sampai ke sini adalah area kamera.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_camera_dragging = event.pressed
	elif event is InputEventMouseMotion and _camera_dragging:
		_rotate_camera(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed and _camera_touch_index == -1:
			_camera_touch_index = event.index
		elif not event.pressed and event.index == _camera_touch_index:
			_camera_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _camera_touch_index:
		_rotate_camera(event.relative)


func _rotate_camera(relative: Vector2) -> void:
	_camera_yaw.rotate_y(-relative.x * CAMERA_SENSITIVITY)
	_camera_pitch.rotation.x = clampf(
		_camera_pitch.rotation.x - relative.y * CAMERA_SENSITIVITY,
		PITCH_MIN, PITCH_MAX
	)


func _physics_process(delta: float) -> void:
	var input_dir := _read_input_direction()
	var is_running := Input.is_action_pressed("run") or touch_running
	var speed := RUN_SPEED if is_running else WALK_SPEED

	# Arah gerak relatif terhadap arah hadap kamera (sumbu yaw saja).
	var forward := -_camera_yaw.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := _camera_yaw.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var wish_dir := (right * input_dir.x - forward * input_dir.y)
	if wish_dir.length() > 1.0:
		wish_dir = wish_dir.normalized()

	var target_velocity := wish_dir * speed * clampf(input_dir.length(), 0.0, 1.0)
	velocity.x = move_toward(velocity.x, target_velocity.x, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, ACCELERATION * delta)

	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= _gravity * delta

	move_and_slide()

	# Badan Arka menghadap arah gerak, bukan arah kamera.
	if wish_dir.length() > 0.05:
		var target_yaw := atan2(-wish_dir.x, -wish_dir.z)
		_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, TURN_SPEED * delta)
	_animate_limbs(delta)


func _read_input_direction() -> Vector2:
	var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if keyboard.length() > 0.05:
		return keyboard
	return joystick_vector


## Ayunan lengan/kaki prosedural mengikuti kecepatan gerak.
func _animate_limbs(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if _anim:
		if horizontal_speed < 0.25:
			_play_anim("Idle")
		elif horizontal_speed < 4.2:
			_play_anim("Walk")
		else:
			_play_anim("Run")
		return
	if horizontal_speed > 0.2:
		_walk_phase += delta * horizontal_speed * 2.6
	var swing := sin(_walk_phase) * clampf(horizontal_speed / RUN_SPEED, 0.0, 1.0) * 0.75
	_body.position.y = absf(sin(_walk_phase)) * 0.045 * clampf(horizontal_speed / RUN_SPEED, 0.0, 1.0)
	_body.rotation.x = clampf(horizontal_speed / RUN_SPEED, 0.0, 1.0) * 0.10
	if _arm_l:
		_arm_l.rotation.x = swing
		_arm_r.rotation.x = -swing
		_leg_l.rotation.x = -swing
		_leg_r.rotation.x = swing
