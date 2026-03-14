extends Node
class_name TankEnemyComponent

@export var movement_speed: float = 100
@export var patrol_radius: float = 300
@export var entity: Node
@export var attack_range_component_2d: AttackRangeComponent2D
@export var navigation_agent: NavigationAgent2D

const NEEDLE_SHELL = preload("res://entities/needle_shell/needle_shell.tscn")

var patrol_origin: Vector2

func _ready() -> void:
	patrol_origin = entity.global_position
	navigation_agent.velocity_computed.connect(Callable(_on_velocity_computed))

func set_movement_target(movement_target: Vector2):
	navigation_agent.set_target_position(movement_target)

func _physics_process(delta):
	if NavigationServer2D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return
	if navigation_agent.is_navigation_finished():
		return

	var next_path_position: Vector2 = navigation_agent.get_next_path_position()
	var direction_to_target: Vector2 = entity.global_position.direction_to(next_path_position)
	var angle_to_target = entity.global_position.angle_to_point(next_path_position)
	var angle_difference = wrapf(angle_to_target - entity.rotation, -PI, PI)
	var turn_speed = 2.0
	entity.rotation += clamp(angle_difference, -turn_speed * delta, turn_speed * delta)
	var forward_speed = 0.0
	if abs(angle_difference) < deg_to_rad(45):
		forward_speed = movement_speed
	
	var velocity_vector = Vector2.RIGHT.rotated(entity.rotation) * forward_speed
	entity.velocity = velocity_vector
	entity.move_and_slide()

func _on_velocity_computed(safe_velocity: Vector2):
	entity.velocity = safe_velocity
	entity.move_and_slide()

func look_at(target_global_position: Vector2):
	entity.look_at(target_global_position)

func look_at_player() -> void:
	if attack_range_component_2d.get_player():
		look_at(attack_range_component_2d.get_player().global_position)

func has_player() -> bool:
	return attack_range_component_2d.get_player() != null

func shoot() -> void:
	if attack_range_component_2d.get_player():
		var needle_shell = NEEDLE_SHELL.instantiate()
		needle_shell.global_position = %ShellSpawnPosition.global_position
		needle_shell.global_rotation = %ShellSpawnPosition.global_rotation
		get_tree().current_scene.add_child(needle_shell)

func set_target_position_near_player() -> void:
	if attack_range_component_2d.get_player():
		var target_position = Vector2(
			attack_range_component_2d.get_player().global_position.x + randf_range(-200, 200),
			attack_range_component_2d.get_player().global_position.y + randf_range(-200, 200)
		)
		set_movement_target(target_position)

func patrol() -> void:
	if attack_range_component_2d.get_player():
		return
	if not navigation_agent.is_navigation_finished():
		return

	var patrol_target = patrol_origin + Vector2(
		randf_range(-patrol_radius, patrol_radius),
		randf_range(-patrol_radius, patrol_radius)
	)
	set_movement_target(patrol_target)
