extends CharacterBody3D
## First-person walker for the maze test. Reuses the same move_* actions as
## the 2D playground (move_up/move_down now mean forward/back), plus mouse
## and gamepad right-stick look.

@export var speed := 4.5
@export var gravity := 18.0
@export var jump_velocity := 6.0
@export var mouse_sensitivity := 0.0025
@export var gamepad_look_sensitivity := 2.5

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _pitch := 0.0


func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.current = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - event.screen_relative.y * mouse_sensitivity, deg_to_rad(-80.0), deg_to_rad(80.0))
		head.rotation.x = _pitch

	if event.is_action_pressed("pause"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Gamepad right stick look (mouse handles keyboard+mouse players above).
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look != Vector2.ZERO:
		rotate_y(-look.x * gamepad_look_sensitivity * delta)
		_pitch = clampf(_pitch - look.y * gamepad_look_sensitivity * delta, deg_to_rad(-80.0), deg_to_rad(80.0))
		head.rotation.x = _pitch

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("action_primary"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed

	move_and_slide()
