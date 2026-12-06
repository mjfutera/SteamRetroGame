extends Area2D


func _ready() -> void:
	Game.register_coin()
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Game.collect_coin()
		queue_free()
