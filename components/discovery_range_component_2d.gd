extends Area2D
class_name DiscoveryRangeComponent2D

@export var player_group: String = "player"

var player: Node

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group(player_group):
			player = body
			return
	player = null

func get_player() -> Node:
	return player
