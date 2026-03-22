extends ProgressBar

@onready var value_label: Label = $ValueLabel


func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return

	if player.has_signal("health_updated"):
		player.health_updated.connect(_on_health_updated)

	_sync_from_player(player)


func _sync_from_player(player: Node) -> void:
	var health := player.get_node_or_null("Health") as Health
	if health == null:
		return

	_on_health_updated(health.current, health.max)


func _on_health_updated(current_health: int, max_health: int) -> void:
	max_value = max(max_health, 1)
	value = clamp(current_health, 0, max_health)
	value_label.text = "HP %d/%d" % [current_health, max_health]
