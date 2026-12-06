extends CanvasLayer

@onready var score_label: Label = $ScoreLabel
@onready var win_label: Label = $WinLabel


func _ready() -> void:
	Game.score_changed.connect(_on_score_changed)
	Game.game_won.connect(_on_game_won)
	_on_score_changed(Game.score)


func _on_score_changed(score: int) -> void:
	score_label.text = "Coins: %d / %d" % [score, Game.total_coins]


func _on_game_won() -> void:
	win_label.visible = true
