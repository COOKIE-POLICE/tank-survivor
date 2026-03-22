extends Button

signal selected(upgrade_id: String)

var upgrade_data: Dictionary = {}


func _ready() -> void:
	pressed.connect(_on_pressed)


func set_upgrade(upgrade: Dictionary) -> void:
	upgrade_data = upgrade
	if has_node("Label"):
		$Label.text = str(upgrade.get("title", "Upgrade"))
	if has_node("Stat"):
		$Stat.text = str(upgrade.get("description", ""))


func _on_pressed() -> void:
	selected.emit(str(upgrade_data.get("id", "")))
