extends Node2D
@export var speed: float = 600.0

const EXPLOSION = preload("res://visual_effects/explosion_visual_effect/explosion_visual_effect.tscn")
func _ready() -> void:
	%BasicHitBox2D.action_applied.connect(_on_basic_hit_box_2d_action_applied)

func _on_basic_hit_box_2d_action_applied(hurt_box: HurtBox2D) -> void:
	%BasicHitBox2D.ignore_collisions = true
	var explosion = EXPLOSION.instantiate()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	queue_free()

func _physics_process(delta: float) -> void:
	position += Vector2.RIGHT.rotated(rotation) * speed * delta
