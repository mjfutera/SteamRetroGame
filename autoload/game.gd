extends Node
## Minimal global game state for the test playground: score tracking and a
## couple of signals wiring coins/enemy/HUD together without hard references.

signal score_changed(score: int)
signal game_won
signal player_hit

var score := 0
var total_coins := 0


func register_coin() -> void:
	total_coins += 1


func collect_coin() -> void:
	score += 1
	score_changed.emit(score)
	if total_coins > 0 and score >= total_coins:
		game_won.emit()
