extends ProgressBar

@onready var value_label: Label = $ValueLabel
var player: Node = null


func _ready() -> void:
	value = 0
	max_value = 1
	player = get_tree().get_first_node_in_group("player")
	if player != null and player.has_signal("exp_updated"):
		player.exp_updated.connect(_on_player_exp_updated)
		_on_player_exp_updated(player.current_exp, player.exp_to_next_level, player.level)


func _on_player_exp_updated(current_exp: int, exp_to_next_level: int, level: int) -> void:
	max_value = max(exp_to_next_level, 1)
	value = current_exp
	if value_label != null:
		value_label.text = "LV %d  EXP %d/%d" % [level, current_exp, exp_to_next_level]
