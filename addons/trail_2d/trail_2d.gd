class_name TrailComponent2D
extends Line2D

@export var max_points: int = 10
@export var min_distance: float = 2.0

var tracked_node: Node2D

func _ready() -> void:
	tracked_node = get_parent() as Node2D
	top_level = true
	clear_points()

func _process(_delta: float) -> void:
	if not tracked_node:
		return

	var current_position := tracked_node.global_position

	if points.is_empty() or current_position.distance_to(points[0]) >= min_distance:
		add_point(current_position, 0)

	if get_point_count() > max_points:
		remove_point(get_point_count() - 1)
