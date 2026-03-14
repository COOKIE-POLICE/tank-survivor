class_name Cooldown
extends RefCounted

var duration: float
var time_left: float = 0.0

func _init(cooldown_duration: float):
	duration = cooldown_duration

func start() -> void:
	time_left = duration

func tick(delta: float) -> void:
	if time_left > 0:
		time_left -= delta

func ready() -> bool:
	return time_left <= 0
