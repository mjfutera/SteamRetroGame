extends Node3D
## Procedurally builds a 3D maze (recursive-backtracker) and drops a
## first-person player + a glowing goal marker in it. Everything is
## generated at runtime — no level-design assets needed for this test.

const MazeGenerator := preload("res://scenes/maze/maze_generator.gd")
const PlayerScene := preload("res://scenes/player3d/player_fp.tscn")
const SettingsPanelScene := preload("res://scenes/ui/settings_panel.tscn")
const VirtualPadScene := preload("res://scenes/ui/virtual_pad.tscn")

@export var columns := 9
@export var rows := 9
@export var cell_size := 4.0
@export var wall_height := 3.0
@export var wall_thickness := 0.2
@export_range(0.0, 1.0) var decoration_chance := 0.2

const GRAFFITI_WORDS := ["ZIX", "KAOS", "FLOW", "RATZ", "NEON", "GLTCH", "VIBE", "OXID"]
const LOREM_LINES := [
	"Lorem ipsum dolor sit amet",
	"consectetur adipiscing elit",
	"sed do eiusmod tempor",
	"incididunt ut labore",
	"ut enim ad minim veniam",
	"quis nostrud exercitation",
]

var _win_label: Label


func _ready() -> void:
	randomize()
	_setup_environment()
	var cells := MazeGenerator.generate(columns, rows)
	_build_floor()
	_build_walls(cells)
	_spawn_player()
	_spawn_goal()
	_build_hud()


func _setup_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)


func _build_floor() -> void:
	var width := columns * cell_size
	var depth := rows * cell_size

	var body := StaticBody3D.new()
	body.position = Vector3(width / 2.0, 0.0, depth / 2.0)
	add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	mesh_instance.mesh = plane
	mesh_instance.material_override = _make_material(Color(0.25, 0.22, 0.2))
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, 0.2, depth)
	collision.position = Vector3(0, -0.1, 0)
	collision.shape = shape
	body.add_child(collision)


func _build_walls(cells: Array) -> void:
	var walls_root := Node3D.new()
	walls_root.name = "Walls"
	add_child(walls_root)

	var wall_material := _make_material(Color(0.55, 0.57, 0.6))
	for y in rows:
		for x in columns:
			var cell: Dictionary = cells[y][x]
			if cell["n"]:
				_make_wall(
					walls_root,
					Vector3((x + 0.5) * cell_size, wall_height / 2.0, y * cell_size),
					Vector3(cell_size, wall_height, wall_thickness),
					wall_material
				)
			if cell["w"]:
				_make_wall(
					walls_root,
					Vector3(x * cell_size, wall_height / 2.0, (y + 0.5) * cell_size),
					Vector3(wall_thickness, wall_height, cell_size),
					wall_material
				)
			if x == columns - 1 and cell["e"]:
				_make_wall(
					walls_root,
					Vector3((x + 1) * cell_size, wall_height / 2.0, (y + 0.5) * cell_size),
					Vector3(wall_thickness, wall_height, cell_size),
					wall_material
				)
			if y == rows - 1 and cell["s"]:
				_make_wall(
					walls_root,
					Vector3((x + 0.5) * cell_size, wall_height / 2.0, (y + 1) * cell_size),
					Vector3(cell_size, wall_height, wall_thickness),
					wall_material
				)


func _make_wall(parent: Node3D, pos: Vector3, size: Vector3, material: StandardMaterial3D) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	_maybe_decorate_wall(parent, pos, size)


func _maybe_decorate_wall(parent: Node3D, center: Vector3, size: Vector3) -> void:
	if randf() > decoration_chance:
		return

	# A wall is thin along exactly one horizontal axis; that axis has the two
	# faces a decoration can sit on.
	var thin_axis_is_z := size.z < size.x
	var face_sign := 1.0 if randf() < 0.5 else -1.0
	var normal: Vector3
	var offset: Vector3
	if thin_axis_is_z:
		normal = Vector3(0, 0, face_sign)
		offset = Vector3(0, 0, face_sign * (size.z / 2.0 + 0.02))
	else:
		normal = Vector3(face_sign, 0, 0)
		offset = Vector3(face_sign, 0, 0) * (size.x / 2.0 + 0.02)

	var label := Label3D.new()
	var label_pos := center + offset
	label_pos.y = wall_height * 0.5 + randf_range(-0.4, 0.4)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.double_sided = true
	label.pixel_size = 0.01

	var is_graffiti := randf() < 0.5
	if is_graffiti:
		# Spray-tag style graffiti: short word, bright color, slight tilt.
		label.text = GRAFFITI_WORDS[randi() % GRAFFITI_WORDS.size()]
		label.modulate = Color(randf(), randf(), randf()).lightened(0.3)
		label.font_size = 56
	else:
		# Deadpan lorem-ipsum "poster" text.
		label.text = LOREM_LINES[randi() % LOREM_LINES.size()]
		label.modulate = Color(0.92, 0.92, 0.88)
		label.font_size = 26

	# Set position + orientation together via look_at_from_position: plain
	# look_at() needs the node already in the tree to read a valid global
	# transform, which it isn't yet here (this was the bug behind walls
	# looking rotated 90 degrees into the wall instead of flat against it).
	label.look_at_from_position(label_pos, label_pos - normal, Vector3.UP)
	if is_graffiti:
		label.rotate_object_local(Vector3.FORWARD, randf_range(-0.15, 0.15))

	parent.add_child(label)


func _make_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat


func _spawn_player() -> void:
	var player := PlayerScene.instantiate()
	player.position = Vector3(cell_size * 0.5, 0.0, cell_size * 0.5)
	add_child(player)


func _spawn_goal() -> void:
	var area := Area3D.new()
	area.position = Vector3((columns - 0.5) * cell_size, 1.0, (rows - 0.5) * cell_size)
	add_child(area)

	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh_instance.mesh = sphere
	var mat := _make_material(Color(1.0, 0.85, 0.2))
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.2)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.8
	collision.shape = shape
	area.add_child(collision)

	area.body_entered.connect(_on_goal_reached)


func _on_goal_reached(body: Node3D) -> void:
	if body.is_in_group("player") and _win_label:
		_win_label.visible = true


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	_win_label = Label.new()
	_win_label.text = "Dotarles do celu! :)"
	_win_label.visible = false
	_win_label.anchor_left = 0.5
	_win_label.anchor_right = 0.5
	_win_label.anchor_top = 0.5
	_win_label.anchor_bottom = 0.5
	_win_label.offset_left = -120
	_win_label.offset_right = 120
	_win_label.offset_top = -20
	_win_label.offset_bottom = 20
	_win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(_win_label)

	var settings_panel := SettingsPanelScene.instantiate()
	canvas.add_child(settings_panel)

	var settings_button := Button.new()
	settings_button.text = "Ustawienia"
	settings_button.anchor_left = 1.0
	settings_button.anchor_right = 1.0
	settings_button.offset_left = -130.0
	settings_button.offset_right = -10.0
	settings_button.offset_top = 10.0
	settings_button.offset_bottom = 34.0
	settings_button.pressed.connect(settings_panel.open)
	canvas.add_child(settings_button)

	var virtual_pad := VirtualPadScene.instantiate()
	virtual_pad.visible = Settings.virtual_pad_enabled
	Settings.virtual_pad_changed.connect(func(enabled: bool) -> void: virtual_pad.visible = enabled)
	add_child(virtual_pad)
