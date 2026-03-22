extends Control

signal retry_requested


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _on_retry_button_pressed() -> void:
	retry_requested.emit()
