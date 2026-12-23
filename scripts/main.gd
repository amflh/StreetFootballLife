extends Node3D

const JOYSTICK_SCRIPT = preload("res://scripts/joystick.gd")
var player: CharacterBody3D
var ball: RigidBody3D
var camera: Camera3D
var joystick: Control
var status_label: Label
var move_vector := Vector2.ZERO
var kick_wait := 0.0
var score := 0

func _ready() -> void:
	randomize()
	_build_lighting()
	_build_city()
	_build_pitch()
	_build_player()
	_build_ball()
	_build_camera()
	_build_interface()

func _process(delta: float) -> void:
	if camera and player:
		var target := player.global_position + Vector3(0, 5.2, 8.2)
		camera.global_position = camera.global_position.lerp(target, min(delta * 4.5, 1.0))
		camera.look_at(player.global_position + Vector3(0, 1.0, -1.0), Vector3.UP)
	if kick_wait > 0.0:
		kick_wait -= delta
	if joystick:
		move_vector = joystick.get("movement")

func _physics_process(delta: float) -> void:
	if not player:
		return
	var direction := Vector3(move_vector.x, 0, move_vector.y)
	var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard.length() > 0.12:
		direction = Vector3(keyboard.x, 0, keyboard.y)
	if direction.length() > 1.0:
		direction = direction.normalized()
	player.velocity.x = direction.x * 5.4
	player.velocity.z = direction.z * 5.4
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	if direction.length() > 0.12:
		var look_target := player.global_position + direction
		player.look_at(Vector3(look_target.x, player.global_position.y, look_target.z), Vector3.UP)

func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.34, 0.52)
	sky_material.sky_horizon_color = Color(0.68, 0.78, 0.84)
	sky_material.ground_bottom_color = Color(0.12, 0.15, 0.13)
	sky_material.ground_horizon_color = Color(0.42, 0.48, 0.43)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.72, 0.78)
	environment.ambient_light_energy = 0.65
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_city() -> void:
	var ground_mat := _material(Color(0.16, 0.18, 0.19))
	_add_box(Vector3(0, -0.35, 0), Vector3(150, 0.5, 150), ground_mat)
	var road_mat := _material(Color(0.095, 0.105, 0.115))
	_add_box(Vector3(0, -0.08, 0), Vector3(150, 0.08, 12), road_mat)
	_add_box(Vector3(0, -0.08, 0), Vector3(12, 0.08, 150), road_mat)
	var sidewalk_mat := _material(Color(0.38, 0.39, 0.37))
	for side in [-1, 1]:
		_add_box(Vector3(side * 8.0, 0.02, 0), Vector3(2.0, 0.16, 150), sidewalk_mat)
		_add_box(Vector3(0, 0.02, side * 8.0), Vector3(150, 0.16, 2.0), sidewalk_mat)
	var dash_mat := _material(Color(0.82, 0.79, 0.62))
	for i in range(-12, 13):
		_add_box(Vector3(i * 5.0, -0.015, 0), Vector3(2.2, 0.025, 0.13), dash_mat)
		_add_box(Vector3(0, -0.015, i * 5.0), Vector3(0.13, 0.025, 2.2), dash_mat)
	var building_colors := [
		Color(0.49, 0.48, 0.43), Color(0.34, 0.40, 0.43),
		Color(0.58, 0.52, 0.43), Color(0.39, 0.43, 0.39)
	]
	for x in [-1, 1]:
		for z in [-1, 1]:
			for i in range(3):
				var px: float = float(x) * (19.0 + float(i) * 17.0)
				var pz: float = float(z) * (19.0 + float((i + 1) % 3) * 17.0)
				var height := randf_range(9.0, 17.0)
				var width := randf_range(10.0, 14.0)
				var depth := randf_range(10.0, 14.0)
				_add_box(Vector3(px, height * 0.5, pz), Vector3(width, height, depth), _material(building_colors[randi() % building_colors.size()]))
				_add_windows(px, pz, width, depth, height)

func _add_windows(px: float, pz: float, width: float, depth: float, height: float) -> void:
	var glass := _material(Color(0.16, 0.24, 0.29))
	for floor_index in range(1, int(height / 2.5)):
		for side in [-1, 1]:
			_add_box(Vector3(px + side * width * 0.27, floor_index * 2.3, pz - depth * 0.5 - 0.015), Vector3(1.1, 0.85, 0.04), glass)
			_add_box(Vector3(px - width * 0.5 - 0.015, floor_index * 2.3, pz + side * depth * 0.27), Vector3(0.04, 0.85, 1.1), glass)

func _build_pitch() -> void:
	var turf := _material(Color(0.12, 0.34, 0.19))
	_add_box(Vector3(0, 0.08, -25), Vector3(25, 0.18, 17), turf)
	var line_mat := _material(Color(0.91, 0.92, 0.84))
	_add_box(Vector3(0, 0.18, -16.55), Vector3(24, 0.025, 0.12), line_mat)
	_add_box(Vector3(0, 0.18, -33.45), Vector3(24, 0.025, 0.12), line_mat)
	_add_box(Vector3(-12, 0.18, -25), Vector3(0.12, 0.025, 17), line_mat)
	_add_box(Vector3(12, 0.18, -25), Vector3(0.12, 0.025, 17), line_mat)
	_add_box(Vector3(0, 0.19, -25), Vector3(0.12, 0.025, 17), line_mat)
	_add_box(Vector3(0, 0.19, -25), Vector3(5, 0.025, 0.12), line_mat)
	var goal_mat := _material(Color(0.87, 0.88, 0.85))
	for goal_z in [-33.0, -17.0]:
		for x in [-3.0, 3.0]:
			_add_box(Vector3(x, 1.0, goal_z), Vector3(0.12, 2.0, 0.12), goal_mat)
		_add_box(Vector3(0, 2.0, goal_z), Vector3(6.0, 0.12, 0.12), goal_mat)
	var fence_mat := _material(Color(0.24, 0.28, 0.28))
	for x in range(-12, 13, 2):
		_add_box(Vector3(float(x), 1.1, -34.0), Vector3(0.06, 2.2, 0.06), fence_mat)
		_add_box(Vector3(float(x), 1.1, -16.0), Vector3(0.06, 2.2, 0.06), fence_mat)
	_add_box(Vector3(0, 2.15, -34.0), Vector3(24, 0.06, 0.06), fence_mat)
	_add_box(Vector3(0, 2.15, -16.0), Vector3(24, 0.06, 0.06), fence_mat)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.1, -10.5)
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)

	# A readable, simple low-poly footballer rather than a single capsule.
	var skin := _material(Color(0.69, 0.46, 0.32))
	var shirt := _material(Color(0.88, 0.89, 0.91))
	var shorts := _material(Color(0.12, 0.14, 0.17))
	var socks := _material(Color(0.88, 0.89, 0.91))
	var shoes := _material(Color(0.08, 0.09, 0.1))
	var hair := _material(Color(0.12, 0.09, 0.07))

	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.34
	torso_mesh.height = 1.02
	torso.mesh = torso_mesh
	torso.position.y = 1.12
	torso.material_override = shirt
	player.add_child(torso)

	var shorts_mesh := BoxMesh.new()
	shorts_mesh.size = Vector3(0.62, 0.36, 0.38)
	_add_player_part(shorts_mesh, Vector3(0, 0.55, 0), shorts)

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	_add_player_part(head_mesh, Vector3(0, 1.88, 0), skin)
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.225
	hair_mesh.height = 0.20
	_add_player_part(hair_mesh, Vector3(0, 2.02, 0), hair)

	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.105
	arm_mesh.height = 0.72
	var left_arm := MeshInstance3D.new()
	left_arm.mesh = arm_mesh
	left_arm.position = Vector3(-0.43, 1.13, 0)
	left_arm.rotation.z = -0.12
	left_arm.material_override = shirt
	player.add_child(left_arm)
	var right_arm := MeshInstance3D.new()
	right_arm.mesh = arm_mesh
	right_arm.position = Vector3(0.43, 1.13, 0)
	right_arm.rotation.z = 0.12
	right_arm.material_override = shirt
	player.add_child(right_arm)

	var leg_mesh := CapsuleMesh.new()
	leg_mesh.radius = 0.13
	leg_mesh.height = 0.72
	for side in [-1, 1]:
		var leg := MeshInstance3D.new()
		leg.mesh = leg_mesh
		leg.position = Vector3(float(side) * 0.18, 0.19, 0)
		leg.material_override = socks
		player.add_child(leg)
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.22, 0.12, 0.36)
		var shoe := MeshInstance3D.new()
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(float(side) * 0.18, -0.10, -0.07)
		shoe.material_override = shoes
		player.add_child(shoe)

func _add_player_part(mesh: Mesh, pos: Vector3, mat: Material) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = mat
	player.add_child(part)

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.name = "Football"
	ball.position = Vector3(0.0, 0.65, -12.0)
	ball.mass = 0.45
	ball.linear_damp = 0.65
	ball.angular_damp = 0.8
	add_child(ball)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.34
	collision.shape = sphere
	ball.add_child(collision)
	var visual := MeshInstance3D.new()
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = 0.34
	sphere_mesh.height = 0.68
	visual.mesh = sphere_mesh
	visual.material_override = _material(Color(0.92, 0.92, 0.88))
	ball.add_child(visual)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	camera.position = Vector3(0, 5.2, 8.2)
	add_child(camera)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	status_label = Label.new()
	status_label.text = "STREET FOOTBALL LIFE   •   MIASTO 01"
	status_label.position = Vector2(24, 20)
	status_label.add_theme_font_size_override("font_size", 19)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(status_label)
	var hint := Label.new()
	hint.text = "Podejdź do piłki i naciśnij KOPNIJ"
	hint.position = Vector2(24, 48)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.88, 0.9, 0.91))
	root.add_child(hint)
	joystick = Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 25
	joystick.offset_top = -175
	joystick.offset_right = 175
	joystick.offset_bottom = -25
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(joystick)
	var kick := Button.new()
	kick.text = "KOPNIJ"
	kick.anchor_left = 1.0
	kick.anchor_top = 1.0
	kick.anchor_right = 1.0
	kick.anchor_bottom = 1.0
	kick.offset_left = -158
	kick.offset_top = -122
	kick.offset_right = -28
	kick.offset_bottom = -28
	kick.add_theme_font_size_override("font_size", 19)
	kick.add_theme_color_override("font_color", Color(0.08, 0.09, 0.1))
	kick.add_theme_color_override("font_hover_color", Color(0.08, 0.09, 0.1))
	kick.add_theme_stylebox_override("normal", _button_style(Color(0.9, 0.91, 0.92)))
	kick.add_theme_stylebox_override("hover", _button_style(Color(1, 1, 1)))
	kick.add_theme_stylebox_override("pressed", _button_style(Color(0.68, 0.7, 0.72)))
	kick.pressed.connect(_kick_ball)
	root.add_child(kick)

func _kick_ball() -> void:
	if kick_wait > 0.0 or not ball or not player:
		return
	var to_ball := ball.global_position - player.global_position
	if to_ball.length() > 3.8:
		status_label.text = "PODEJDŹ BLIŻEJ DO PIŁKI"
		return
	var direction := -player.global_transform.basis.z
	direction.y = 0.18
	ball.apply_central_impulse(direction.normalized() * 7.5 + Vector3.UP * 1.1)
	kick_wait = 0.45
	status_label.text = "DOBRE ZAGRANIE!"

func _add_box(pos: Vector3, dimensions: Vector3, mat: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	instance.mesh = box
	instance.position = pos
	instance.material_override = mat
	add_child(instance)
	var static_body := StaticBody3D.new()
	static_body.position = pos
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	static_body.add_child(shape_node)
	add_child(static_body)
	return instance

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	return mat

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 24
	style.corner_radius_top_right = 24
	style.corner_radius_bottom_left = 24
	style.corner_radius_bottom_right = 24
	style.content_margin_left = 12
	style.content_margin_right = 12
	return style
