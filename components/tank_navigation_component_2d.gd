extends Node
class_name NavigationComponent2D

@export var movement_speed: float = 100
@export var navigation_agent: NavigationAgent2D
@export var entity: Node

func _ready() -> void:
	navigation_agent.velocity_computed.connect(Callable(self, "_on_velocity_computed"))

func set_target(target: Node2D) -> void:
	navigation_agent.set_target_position(target.global_position)

func clear_target() -> void:
	navigation_agent.set_target_position(entity.global_position)

func _physics_process(delta: float) -> void:
	if NavigationServer2D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return
	if navigation_agent.is_navigation_finished():
		entity.velocity = Vector2.ZERO
		return

	var next_position = navigation_agent.get_next_path_position()
	var direction = entity.global_position.direction_to(next_position)
	entity.velocity = direction * movement_speed
	entity.move_and_slide()

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	entity.velocity = safe_velocity
	entity.move_and_slide()
