class_name HitFlashComponent2D
extends Node

@export var health: Health
@export var flash_color: Color = Color.WHITE
@export var duration: float = 0.08
@export var sprites: Array[Sprite2D]

var original_colors: Array[Color]

func _ready() -> void:
	for sprite in sprites:
		original_colors.append(sprite.self_modulate)
	health.connect("damaged", on_damaged)

func play() -> void:
	if sprites.is_empty():
		return
	for sprite in sprites:
		sprite.self_modulate = flash_color
	await get_tree().create_timer(duration).timeout
	for index in sprites.size():
		sprites[index].self_modulate = original_colors[index]

func on_damaged(entity: Node, type: HealthActionType.Enum, amount: int, incrementer: int, multiplier: float, applied: int) -> void:
	play()
