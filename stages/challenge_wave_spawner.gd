@tool
extends WaveSpawner

@export var red_enemy_scene: PackedScene
@export var green_tree_scene: PackedScene
@export var brown_tree_scene: PackedScene
@export_range(0.1, 1.0, 0.05) var wave_completion_threshold: float = 0.75
@export_range(0.0, 1.0, 0.05) var tree_spawn_chance: float = 0.35
@export_range(0, 8, 1) var max_trees_per_wave: int = 2
@export var offscreen_spawn_margin: float = 96.0

var _current_wave_spawned: Array[Node] = []


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	waves.clear()
	super._ready()


func run_all_waves() -> void:
	var wave_number := maxi(current_wave_index + 2, 1)
	while is_inside_tree():
		current_wave_index = wave_number - 1
		var wave := WaveData.new()
		wave.delay_before_wave = clampf(3.0 - float(wave_number - 1) * 0.0025, 0.25, 3.0)
		wave.entries = _build_entries_for_wave(wave_number)
		await run_wave(wave)
		wave_number += 1


func run_wave(wave: WaveData) -> void:
	if wave.delay_before_wave > 0.0:
		await get_tree().create_timer(wave.delay_before_wave).timeout

	_current_wave_spawned.clear()
	wave_started.emit(current_wave_index)
	_spawn_wave_trees(current_wave_index + 1)

	for entry in wave.entries:
		await run_entry(entry)

	await _wait_for_wave_completion_threshold()
	wave_completed.emit(current_wave_index)


func instantiate_scene(scene: PackedScene) -> void:
	if scene == null:
		push_error("WaveSpawner: SpawnEntry has no scene assigned.")
		return
	if spawn_points.is_empty():
		push_error("WaveSpawner: No spawn points assigned.")
		return

	var instance := scene.instantiate()
	var spawn_global_position := pick_spawn_position()

	if instance is Node2D:
		var instance_2d := instance as Node2D
		var parent_2d := get_parent() as Node2D
		if parent_2d != null:
			instance_2d.position = parent_2d.to_local(spawn_global_position)
		else:
			instance_2d.global_position = spawn_global_position

	get_parent().add_child(instance)
	_current_wave_spawned.append(instance)


func _wait_for_wave_completion_threshold() -> void:
	var total_spawned := _current_wave_spawned.size()
	if total_spawned <= 0:
		return

	var threshold := clampf(wave_completion_threshold, 0.1, 1.0)
	var max_alive_to_advance := int(floor(float(total_spawned) * (1.0 - threshold)))

	while is_inside_tree():
		var alive := _count_alive_spawned()
		if alive <= max_alive_to_advance:
			return
		await get_tree().create_timer(0.25).timeout


func _count_alive_spawned() -> int:
	var alive := 0
	for spawned in _current_wave_spawned:
		if is_instance_valid(spawned) and not spawned.is_queued_for_deletion():
			alive += 1
	return alive


func _build_entries_for_wave(wave_number: int) -> Array[SpawnEntry]:
	var entries: Array[SpawnEntry] = []

	if red_enemy_scene != null:
		var red_entry := SpawnEntry.new()
		red_entry.scene = red_enemy_scene
		red_entry.count = mini(5 + int(pow(float(wave_number), 0.62) * 2.5), 220)
		red_entry.spawn_interval = maxf(0.22, 1.2 - float(wave_number) * 0.001)
		entries.append(red_entry)

	if wave_number % 10 == 0:
		for entry in entries:
			entry.count = mini(int(round(float(entry.count) * 1.35)), 260)
			entry.spawn_interval = maxf(0.16, entry.spawn_interval * 0.85)

	if wave_number % 25 == 0:
		for entry in entries:
			entry.count = mini(int(round(float(entry.count) * 1.55)), 320)
			entry.spawn_interval = maxf(0.12, entry.spawn_interval * 0.8)

	return entries


func _spawn_wave_trees(wave_number: int) -> void:
	if max_trees_per_wave <= 0:
		return
	if randf() > tree_spawn_chance:
		return

	var tree_scenes: Array[PackedScene] = []
	if green_tree_scene != null:
		tree_scenes.append(green_tree_scene)
	if brown_tree_scene != null:
		tree_scenes.append(brown_tree_scene)

	if tree_scenes.is_empty():
		return

	var tree_count := randi_range(1, max_trees_per_wave)
	if wave_number % 20 == 0:
		tree_count += 1

	for i in tree_count:
		_spawn_environment_scene(tree_scenes[randi() % tree_scenes.size()])


func _spawn_environment_scene(scene: PackedScene) -> void:
	if scene == null:
		return

	var instance := scene.instantiate()
	if instance is Node2D:
		var instance_2d := instance as Node2D
		var spawn_global_position := _pick_spawn_position_outside_player_camera()
		var parent_2d := get_parent() as Node2D
		if parent_2d != null:
			instance_2d.position = parent_2d.to_local(spawn_global_position)
		else:
			instance_2d.global_position = spawn_global_position

	get_parent().add_child(instance)


func _pick_spawn_position_outside_player_camera() -> Vector2:
	var points := _get_spawn_points_positions()
	if points.is_empty():
		return pick_spawn_position()

	var camera_rect := _get_player_camera_world_rect().grow(offscreen_spawn_margin)
	if camera_rect.size.x > 0.0 and camera_rect.size.y > 0.0:
		var outside_points: Array[Vector2] = []
		for point in points:
			if not camera_rect.has_point(point):
				outside_points.append(point)
		if not outside_points.is_empty():
			return outside_points[randi() % outside_points.size()]

	return points[randi() % points.size()]


func _get_spawn_points_positions() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for spawn_path in spawn_points:
		var spawn_node := get_node_or_null(spawn_path)
		if spawn_node is Marker2D:
			points.append((spawn_node as Marker2D).global_position)
	return points


func _get_player_camera_world_rect() -> Rect2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var camera: Camera2D = null
	if player != null:
		camera = player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		camera = get_viewport().get_camera_2d()
	if camera == null:
		return Rect2()

	var viewport_size := get_viewport().get_visible_rect().size
	var world_size := viewport_size * camera.zoom
	var center := camera.get_screen_center_position()
	return Rect2(center - world_size * 0.5, world_size)
