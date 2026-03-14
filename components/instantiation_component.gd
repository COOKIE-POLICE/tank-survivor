extends Node
class_name InstantiationComponent

@export var scene_to_instantiate: PackedScene
@export var spawn_point: Node

func instantiate() -> Node:
	if scene_to_instantiate == null or spawn_point == null:
		return null
	
	var instance = scene_to_instantiate.instantiate()
	instance.global_position = spawn_point.global_position
	instance.global_rotation = spawn_point.global_rotation
	get_tree().current_scene.add_child(instance)
	return instance
