class_name DamageNumberComponent2D
extends Node2D

@export var health: Health
@export var font_size: int = 16
@export var float_distance: float = 40.0
@export var duration: float = 0.8
@export var color: Color = Color.WHITE

func _ready() -> void:
	health.connect("damaged", on_damaged)

func play(amount: int) -> void:
	var label := Label.new()
	label.text = str(amount)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var spawn_position := global_position
	get_tree().root.add_child(label)
	label.global_position = spawn_position

	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position", spawn_position + Vector2.UP * float_distance, duration)
	tween.tween_property(label, "modulate:a", 0.0, duration)
	tween.chain().tween_callback(label.queue_free)


func on_damaged(entity: Node, type: HealthActionType.Enum, amount: int, incrementer: int, multiplier: float, applied: int) -> void:
	play(amount)
