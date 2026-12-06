extends CharacterBody2D
## Placeholder top-down controller. Swap for platformer gravity/jump logic
## (see the godot-2d-movement skill) once the genre is decided.

@export var speed := 140.0

var _start_position := Vector2.ZERO


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	add_to_group("player")
	_start_position = global_position
	Game.player_hit.connect(_on_player_hit)


func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down") * speed
	move_and_slide()


func _on_player_hit() -> void:
	global_position = _start_position
