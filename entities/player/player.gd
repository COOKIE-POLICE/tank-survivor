extends CharacterBody2D

signal exp_updated(current_exp: int, exp_to_next_level: int, level: int)
signal health_updated(current_health: int, max_health: int)

const NEEDLE_SHELL = preload("res://entities/needle_shell/needle_shell.tscn")
const CARD_DISPLAY_SCENE = preload("res://graphical_user_interface/card_display.tscn")
const GAME_OVER_SCREEN_SCENE_PATH := "res://graphical_user_interface/game_over_screen.tscn"

# --- Config ---
const BASE_SPEED = 300.0
const BASE_TURN_SPEED = 3.0
const BASE_RECOIL_FORCE = 120.0
const BASE_RECOIL_DECAY = 400.0
const BASE_SHOOT_COOLDOWN_TIME = 0.5
const BASE_PROJECTILE_DAMAGE = 5
const BASE_EXP_TO_NEXT_LEVEL = 30

# --- State ---
var move_speed: float = BASE_SPEED
var turn_speed: float = BASE_TURN_SPEED
var recoil_force: float = BASE_RECOIL_FORCE
var recoil_decay: float = BASE_RECOIL_DECAY
var shoot_cooldown_time: float = BASE_SHOOT_COOLDOWN_TIME
var projectile_damage: int = BASE_PROJECTILE_DAMAGE
var projectile_speed: float = 700.0
var projectiles_per_shot: int = 1
var multishot_spread_degrees: float = 12.0
var exp_gain_multiplier: float = 1.0
var health_regen_per_second: float = 0.35
var damage_resistance_percent: float = 0.0
var life_steal_on_kill: int = 0
var _regen_buffer: float = 0.0

var level: int = 1
var current_exp: int = 0
var exp_to_next_level: int = BASE_EXP_TO_NEXT_LEVEL

var shoot_cooldown := Cooldown.new(BASE_SHOOT_COOLDOWN_TIME)
var recoil_velocity := Vector2.ZERO
var pending_level_up_choices: int = 0
var active_card_display: Control = null
var active_game_over_screen: Control = null
var _mouse_mode_before_level_up: Input.MouseMode = Input.MOUSE_MODE_VISIBLE
var _mouse_mode_before_game_over: Input.MouseMode = Input.MOUSE_MODE_VISIBLE

var available_upgrades: Array[Dictionary] = [
	{
		"id": "move_speed",
		"title": "Engine Upgrade",
		"description": "+40 move speed"
	},
	{
		"id": "fire_rate",
		"title": "Rapid Loader",
		"description": "15% faster fire rate"
	},
	{
		"id": "damage",
		"title": "Armor Piercing",
		"description": "+2 shell damage"
	},
	{
		"id": "turn_speed",
		"title": "Turret Servo",
		"description": "+0.4 turn speed"
	},
	{
		"id": "max_health",
		"title": "Reinforced Hull",
		"description": "+20 max HP (and heal)"
	},
	{
		"id": "multishot",
		"title": "Twin Cannons",
		"description": "+1 projectile per shot"
	},
	{
		"id": "projectile_speed",
		"title": "High Velocity",
		"description": "+120 shell speed"
	},
	{
		"id": "recoil_control",
		"title": "Stabilizers",
		"description": "15% less recoil"
	},
	{
		"id": "exp_boost",
		"title": "Combat Logs",
		"description": "+20% EXP gained"
	},
	{
		"id": "cooldown_mastery",
		"title": "Autoloader",
		"description": "10% faster reload"
	},
	{
		"id": "shell_caliber",
		"title": "Heavy Shells",
		"description": "+3 shell damage"
	},
	{
		"id": "overdrive",
		"title": "Overdrive",
		"description": "+30 speed, +0.3 turn"
	},
	{
		"id": "nano_repair",
		"title": "Nano Repair",
		"description": "+0.75 HP/sec regen"
	},
	{
		"id": "hardened_armor",
		"title": "Hardened Armor",
		"description": "-10% incoming damage"
	},
	{
		"id": "focused_barrel",
		"title": "Focused Barrel",
		"description": "Tighter multishot spread"
	},
	{
		"id": "shock_absorbers",
		"title": "Shock Absorbers",
		"description": "Faster recoil recovery"
	},
	{
		"id": "field_repair",
		"title": "Field Repair",
		"description": "Restore 30 HP instantly"
	},
	{
		"id": "life_steal",
		"title": "Vampiric Rounds",
		"description": "+3 HP on enemy kill"
	}
]


func _ready() -> void:
	var events := get_node_or_null("/root/GameplayEvents")
	if events != null:
		events.enemy_killed_by_player.connect(_on_enemy_killed_by_player)
	var health := get_node_or_null("Health") as Health
	if health != null:
		health.action_applied.connect(_on_health_action_applied)
		health.died.connect(_on_died)
	_emit_exp_updated()
	_emit_health_updated()

func _physics_process(delta: float) -> void:
	shoot_cooldown.tick(delta)
	_process_passive_regen(delta)

	# --- Tank body rotation ---
	var turn := 0.0
	if Input.is_action_pressed("move_left"):
		turn -= 1.0
	if Input.is_action_pressed("move_right"):
		turn += 1.0
	rotation += turn * turn_speed * delta

	# --- Player movement ---
	var forward := 0.0
	if Input.is_action_pressed("move_up"):
		forward += 1.0
	if Input.is_action_pressed("move_down"):
		forward -= 1.0

	var move_direction := Vector2.RIGHT.rotated(rotation)
	var move_input := move_direction * forward * move_speed

	# --- Recoil decay ---
	recoil_velocity = recoil_velocity.move_toward(Vector2.ZERO, recoil_decay * delta)

	# --- Combine input + recoil ---
	velocity = move_input + recoil_velocity
	move_and_slide()

	# --- Barrel rotation ---
	%TankBarrelPivot.look_at(get_global_mouse_position())

	# --- Shooting ---
	if Input.is_action_pressed("shoot") and shoot_cooldown.ready():
		shoot()
		shoot_cooldown.start()


func shoot() -> void:
	%AudioStreamPlayer2D.play()
	%AnimationPlayer.play("muzzle_flash")
	var shell_origin = %ShellSpawnPosition.global_position
	var base_rotation = %ShellSpawnPosition.global_rotation
	var projectile_count := maxi(projectiles_per_shot, 1)
	var center_index := (float(projectile_count) - 1.0) * 0.5

	for i in projectile_count:
		var offset_from_center := float(i) - center_index
		var angle_offset := deg_to_rad(offset_from_center * multishot_spread_degrees)
		var needle_shell = NEEDLE_SHELL.instantiate()
		needle_shell.global_position = shell_origin
		needle_shell.global_rotation = base_rotation + angle_offset
		needle_shell.set("source_node", self)
		needle_shell.set("damage", projectile_damage)
		needle_shell.set("speed", projectile_speed)
		get_tree().current_scene.add_child(needle_shell)

	# --- Recoil based on barrel direction ---
	var barrel_dir := Vector2.RIGHT.rotated(%TankBarrelPivot.global_rotation)
	recoil_velocity += -barrel_dir * recoil_force


func _on_enemy_killed_by_player(enemy: Node, player: Node) -> void:
	if player != self:
		return

	var reward: int = 10
	if enemy != null and enemy.has_method("get"):
		reward = int(enemy.get("experience_reward")) if enemy.get("experience_reward") != null else reward
	reward = maxi(1, int(round(reward * exp_gain_multiplier)))

	if life_steal_on_kill > 0:
		_heal_player(life_steal_on_kill)

	gain_experience(reward)


func gain_experience(amount: int) -> void:
	if amount <= 0:
		return

	current_exp += amount
	while current_exp >= exp_to_next_level:
		current_exp -= exp_to_next_level
		level += 1
		exp_to_next_level = int(round(exp_to_next_level * 1.25))
		pending_level_up_choices += 1

	_emit_exp_updated()

	if pending_level_up_choices > 0 and active_card_display == null:
		_show_next_level_up_choice()


func _show_next_level_up_choice() -> void:
	if pending_level_up_choices <= 0 or active_card_display != null or active_game_over_screen != null:
		return

	active_card_display = CARD_DISPLAY_SCENE.instantiate()
	_set_process_mode_recursive(active_card_display, Node.PROCESS_MODE_ALWAYS)
	_get_level_up_ui_parent().add_child(active_card_display)
	active_card_display.set_level(level)
	active_card_display.set_upgrade_choices(_get_random_upgrade_choices(3))
	active_card_display.connect("upgrade_selected", _on_upgrade_selected)
	_mouse_mode_before_level_up = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


func _get_random_upgrade_choices(count: int) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var pool := available_upgrades.duplicate()
	pool.shuffle()
	var take_count := mini(count, pool.size())
	for i in take_count:
		choices.append(pool[i])
	return choices


func _on_upgrade_selected(upgrade_id: String) -> void:
	if active_game_over_screen != null:
		return

	_apply_upgrade(upgrade_id)
	pending_level_up_choices = maxi(pending_level_up_choices - 1, 0)
	active_card_display = null

	if pending_level_up_choices > 0:
		_show_next_level_up_choice()
	else:
		get_tree().paused = false
		Input.mouse_mode = _mouse_mode_before_level_up


func _apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"move_speed":
			move_speed += 40.0
		"fire_rate":
			shoot_cooldown_time = maxf(0.1, shoot_cooldown_time * 0.85)
			shoot_cooldown = Cooldown.new(shoot_cooldown_time)
		"damage":
			projectile_damage += 2
		"turn_speed":
			turn_speed += 0.4
		"max_health":
			var health := get_node_or_null("Health") as Health
			if health != null:
				health.max += 20
				health.current += 20
				_emit_health_updated()
		"multishot":
			projectiles_per_shot = mini(projectiles_per_shot + 1, 6)
		"projectile_speed":
			projectile_speed += 120.0
		"recoil_control":
			recoil_force = maxf(30.0, recoil_force * 0.85)
		"exp_boost":
			exp_gain_multiplier = minf(exp_gain_multiplier + 0.2, 3.0)
		"cooldown_mastery":
			shoot_cooldown_time = maxf(0.08, shoot_cooldown_time * 0.9)
			shoot_cooldown = Cooldown.new(shoot_cooldown_time)
		"shell_caliber":
			projectile_damage += 3
		"overdrive":
			move_speed += 30.0
			turn_speed += 0.3
		"nano_repair":
			health_regen_per_second += 0.75
		"hardened_armor":
			damage_resistance_percent = minf(damage_resistance_percent + 0.1, 0.6)
		"focused_barrel":
			multishot_spread_degrees = maxf(multishot_spread_degrees - 2.0, 2.0)
		"shock_absorbers":
			recoil_decay += 120.0
		"field_repair":
			_heal_player(30)
		"life_steal":
			life_steal_on_kill = mini(life_steal_on_kill + 3, 30)


func _emit_exp_updated() -> void:
	exp_updated.emit(current_exp, exp_to_next_level, level)


func _on_health_action_applied(action, applied: int) -> void:
	if applied > 0 and action != null and action.affect == Health.Affect.DAMAGE and damage_resistance_percent > 0.0:
		var health := get_node_or_null("Health") as Health
		if health != null and not health.is_dead():
			var prevented := int(floor(float(applied) * damage_resistance_percent))
			if prevented > 0:
				health.heal(prevented)

	_emit_health_updated()


func _process_passive_regen(delta: float) -> void:
	if health_regen_per_second <= 0.0:
		return

	var health := get_node_or_null("Health") as Health
	if health == null or health.is_dead() or health.is_full():
		return

	_regen_buffer += health_regen_per_second * delta
	var heal_amount := int(floor(_regen_buffer))
	if heal_amount <= 0:
		return

	_regen_buffer -= float(heal_amount)
	health.heal(heal_amount)


func _heal_player(amount: int) -> void:
	if amount <= 0:
		return

	var health := get_node_or_null("Health") as Health
	if health == null or health.is_dead():
		return

	health.heal(amount)


func _emit_health_updated() -> void:
	var health := get_node_or_null("Health") as Health
	if health == null:
		return
	health_updated.emit(health.current, health.max)


func _on_died(_entity: Node) -> void:
	if active_game_over_screen != null:
		return

	if active_card_display != null:
		active_card_display.queue_free()
		active_card_display = null

	var game_over_scene := load(GAME_OVER_SCREEN_SCENE_PATH) as PackedScene
	if game_over_scene == null:
		return

	active_game_over_screen = game_over_scene.instantiate()
	_set_process_mode_recursive(active_game_over_screen, Node.PROCESS_MODE_ALWAYS)
	_get_level_up_ui_parent().add_child(active_game_over_screen)
	if active_game_over_screen.has_signal("retry_requested"):
		active_game_over_screen.retry_requested.connect(_on_game_over_retry_requested)

	_mouse_mode_before_game_over = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


func _on_game_over_retry_requested() -> void:
	get_tree().paused = false
	Input.mouse_mode = _mouse_mode_before_game_over
	get_tree().reload_current_scene()


func _set_process_mode_recursive(node: Node, mode: Node.ProcessMode) -> void:
	node.process_mode = mode
	for child in node.get_children():
		_set_process_mode_recursive(child, mode)


func _get_level_up_ui_parent() -> Node:
	var scene := get_tree().current_scene
	if scene == null:
		return self

	for child in scene.get_children():
		if child is CanvasLayer:
			return child

	return scene
