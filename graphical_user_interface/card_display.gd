extends Control

signal upgrade_selected(upgrade_id: String)

@onready var level_label: Label = $LevelLabel
@onready var cards_container: HBoxContainer = $HBoxContainer


func _ensure_nodes() -> void:
	if level_label == null:
		level_label = get_node_or_null("LevelLabel") as Label
	if cards_container == null:
		cards_container = get_node_or_null("HBoxContainer") as HBoxContainer


func _ready() -> void:
	_ensure_nodes()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	if level_label:
		level_label.text = "Level Up!"
	if cards_container:
		cards_container.set_anchors_preset(Control.PRESET_CENTER)


func set_level(level: int) -> void:
	_ensure_nodes()
	if level_label:
		level_label.text = "Level %d" % level


func set_upgrade_choices(upgrades: Array[Dictionary]) -> void:
	_ensure_nodes()
	if cards_container == null:
		return
	var cards := cards_container.get_children()
	for card_node in cards:
		if card_node is Button:
			card_node.disabled = true
			card_node.visible = false

	for index in mini(upgrades.size(), cards.size()):
		var card = cards[index]
		if card == null:
			continue
		card.visible = true
		card.disabled = false
		card.call("set_upgrade", upgrades[index])
		if card.has_signal("selected") and not card.is_connected("selected", _on_card_selected):
			card.connect("selected", _on_card_selected)


func _on_card_selected(upgrade_id: String) -> void:
	upgrade_selected.emit(upgrade_id)
	queue_free()
