extends Node
class_name DeathComponent

@export var health: Health
@export var entity: Node

func _ready() -> void:
	health.died.connect(on_died)

func on_died(entity: Node) -> void:
	entity.queue_free()
