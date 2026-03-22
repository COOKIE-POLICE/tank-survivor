extends Button

@export_file("*.tscn") var fallback_main_menu_scene_path := "res://graphical_user_interface/maaacks_menus_template/scenes/menus/main_menu/main_menu_with_animations.tscn"


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	get_tree().paused = false

	var target_scene_path := fallback_main_menu_scene_path
	var app_config := get_node_or_null("/root/AppConfig")
	if app_config != null:
		var configured_path = app_config.get("main_menu_scene_path")
		if configured_path is String and not configured_path.is_empty():
			target_scene_path = configured_path

	var scene_loader := get_node_or_null("/root/SceneLoader")
	if scene_loader != null and scene_loader.has_method("load_scene"):
		scene_loader.load_scene(target_scene_path)
		return

	get_tree().change_scene_to_file(target_scene_path)
