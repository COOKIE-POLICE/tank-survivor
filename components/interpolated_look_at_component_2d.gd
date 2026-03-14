extends Node
class_name InterpolatedLookAtComponent2D

@export var entity: Node
@export var turn_speed: float = 5.0
var target: Node2D = null

func set_target(target_node: Node2D) -> void:
	target = target_node

func clear_target() -> void:
	target = null

func _physics_process(delta: float) -> void:
	rotate_toward_target(delta)
func rotate_toward_position(global_position: Vector2, delta: float) -> void:
	var angle_to_target = entity.global_position.angle_to_point(global_position)
	var angle_diff = wrapf(angle_to_target - entity.global_rotation, -PI, PI)
	entity.global_rotation += clamp(angle_diff, -turn_speed * delta, turn_speed * delta)

func rotate_toward_target(delta: float) -> void:
	if target:
		rotate_toward_position(target.global_position, delta)
