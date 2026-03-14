@tool
extends Node
class_name AnimatedSpriteOneShotComponent

@export var animated_sprite_2d: AnimatedSprite2D
@export var animation: String = "default"

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	animated_sprite_2d.play(animation)
	animated_sprite_2d.animation_finished.connect(on_animation_finished)

func on_animation_finished() -> void:
	animated_sprite_2d.queue_free()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings = []
	if animated_sprite_2d == null:
		warnings.append("%s requires an AnimatedSprite2D" % get_script().get_global_name())
	return warnings

func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_POST_SAVE:
		update_configuration_warnings()
