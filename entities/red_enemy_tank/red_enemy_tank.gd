extends CharacterBody2D

var shoot_cooldown = Cooldown.new(1.0)
var switch_patrol_point_cooldown = Cooldown.new(5.0)
@export var experience_reward: int = 10


func _on_attack_state_state_physics_processing(delta: float) -> void:
	var target: Node2D = %AttackRangeComponent2D.get_player()
	if not target:
		return
	%BarrelPivotInterpolatedLookAtComponent2D.set_target(target)
	%TankBodyInterpolatedLookAtComponent.set_target(target)
	if shoot_cooldown.ready():
		%AudioStreamPlayer2D.play()
		%InstantiationComponent.instantiate()
		shoot_cooldown.start()

func _physics_process(delta: float) -> void:
	switch_patrol_point_cooldown.tick(delta)
	shoot_cooldown.tick(delta)
	if %AttackRangeComponent2D.get_player():
		%StateChart.send_event("to_attack_state")
	else:
		%StateChart.send_event("to_chase_state")


func _on_attack_state_state_exited() -> void:
	%BarrelPivotInterpolatedLookAtComponent2D.clear_target()
	%TankBodyInterpolatedLookAtComponent.clear_target()
	%TankNavigationComponent2D.clear_target()


func _on_chase_state_state_physics_processing(delta: float) -> void:
	var target : Node2D = get_tree().get_first_node_in_group("player")
	if not target:
		return
	%TankNavigationComponent2D.set_target(target)
	%BarrelPivotInterpolatedLookAtComponent2D.set_target(target)
	%TankBodyInterpolatedLookAtComponent.set_target(target)



func _on_chase_state_state_exited() -> void:
	%BarrelPivotInterpolatedLookAtComponent2D.clear_target()
	%TankBodyInterpolatedLookAtComponent.clear_target()
	%TankNavigationComponent2D.clear_target()
