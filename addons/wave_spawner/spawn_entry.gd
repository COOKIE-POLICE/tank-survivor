@tool
class_name SpawnEntry
extends Resource


@export var scene: PackedScene
@export var count: int = 1
@export_range(0.0, 60.0, 0.1, "suffix:s") var spawn_interval: float = 0.5
