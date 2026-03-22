extends Node2D
@export var speed: float = 600.0
@export var damage: int = 5
var source_node: Node = null

const EXPLOSION = preload("res://visual_effects/explosion_visual_effect/explosion_visual_effect.tscn")
func _ready() -> void:
	if has_node("BasicHitBox2D"):
		%BasicHitBox2D.amount = damage
		for action in %BasicHitBox2D.actions:
			action.amount = damage
	%BasicHitBox2D.action_applied.connect(_on_basic_hit_box_2d_action_applied)

func _on_basic_hit_box_2d_action_applied(hurt_box: HurtBox2D) -> void:
	%BasicHitBox2D.ignore_collisions = true
	if hurt_box != null and hurt_box.health != null and hurt_box.health.is_dead():
		var events := get_node_or_null("/root/GameplayEvents")
		if source_node != null and source_node.is_in_group("player") and events != null:
			events.enemy_killed_by_player.emit(hurt_box.health.entity, source_node)

	var explosion = EXPLOSION.instantiate()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	queue_free()

func _physics_process(delta: float) -> void:
	position += Vector2.RIGHT.rotated(rotation) * speed * delta
