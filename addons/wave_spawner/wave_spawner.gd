@tool
class_name WaveSpawner
extends Node2D


signal wave_started(wave_index: int)
signal wave_completed(wave_index: int)
signal all_waves_completed

@export_group("Waves")
@export var waves: Array[WaveData] = []
@export var auto_start: bool = false

@export_group("Spawn Points")
@export var spawn_points: Array[NodePath] = []

var current_wave_index: int = -1


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if auto_start:
		start()


func start() -> void:
	current_wave_index = -1
	run_all_waves()


func run_all_waves() -> void:
	for wave_index in waves.size():
		current_wave_index = wave_index
		await run_wave(waves[wave_index])
	all_waves_completed.emit()


func run_wave(wave: WaveData) -> void:
	if wave.delay_before_wave > 0.0:
		await get_tree().create_timer(wave.delay_before_wave).timeout
	wave_started.emit(current_wave_index)
	for entry in wave.entries:
		await run_entry(entry)
	wave_completed.emit(current_wave_index)


func run_entry(entry: SpawnEntry) -> void:
	for spawn_index in entry.count:
		await get_tree().create_timer(entry.spawn_interval).timeout
		instantiate_scene(entry.scene)


func instantiate_scene(scene: PackedScene) -> void:
	if scene == null:
		push_error("WaveSpawner: SpawnEntry has no scene assigned.")
		return
	if spawn_points.is_empty():
		push_error("WaveSpawner: No spawn points assigned.")
		return
	var instance := scene.instantiate()
	get_parent().add_child(instance)
	if instance is Node2D:
		instance.global_position = pick_spawn_position()


func pick_spawn_position() -> Vector2:
	var random_path := spawn_points[randi() % spawn_points.size()]
	var spawn_point := get_node_or_null(random_path)
	if spawn_point == null or not spawn_point is Marker2D:
		push_error("WaveSpawner: Spawn point path does not resolve to a Marker2D.")
		return Vector2.ZERO
	return (spawn_point as Marker2D).global_position
