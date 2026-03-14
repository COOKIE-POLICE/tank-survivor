extends Timer
class_name LifetimeComponent

@export var entity: Node

func _ready() -> void:
	timeout.connect(_on_timeout)

func _on_timeout() -> void:
	get_parent().call_deferred("queue_free")
