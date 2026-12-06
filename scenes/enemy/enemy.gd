extends Area2D
## Simple horizontal patrol. On touching the player it doesn't end the run —
## this is a test scene, not a finished game — it just teleports the player
## back to their start position.

@export var patrol_distance := 60.0
@export var speed := 50.0

var _start_x := 0.0
var _direction := 1.0


func _ready() -> void:
	_start_x = position.x
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position.x += _direction * speed * delta
	if abs(position.x - _start_x) >= patrol_distance:
		_direction *= -1.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Game.player_hit.emit()
