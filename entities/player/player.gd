extends CharacterBody2D

const NEEDLE_SHELL = preload("res://entities/needle_shell/needle_shell.tscn")

# --- Config ---
const SPEED = 300.0
const TURN_SPEED = 3.0
const RECOIL_FORCE = 120.0
const RECOIL_DECAY = 400.0
const SHOOT_COOLDOWN_TIME = 0.5

# --- State ---
var shoot_cooldown := Cooldown.new(SHOOT_COOLDOWN_TIME)
var recoil_velocity := Vector2.ZERO

func _physics_process(delta: float) -> void:
	shoot_cooldown.tick(delta)

	# --- Tank body rotation ---
	var turn := 0.0
	if Input.is_action_pressed("move_left"):
		turn -= 1.0
	if Input.is_action_pressed("move_right"):
		turn += 1.0
	rotation += turn * TURN_SPEED * delta

	# --- Player movement ---
	var forward := 0.0
	if Input.is_action_pressed("move_up"):
		forward += 1.0
	if Input.is_action_pressed("move_down"):
		forward -= 1.0

	var move_direction := Vector2.RIGHT.rotated(rotation)
	var move_input := move_direction * forward * SPEED

	# --- Recoil decay ---
	recoil_velocity = recoil_velocity.move_toward(Vector2.ZERO, RECOIL_DECAY * delta)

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
	var needle_shell = NEEDLE_SHELL.instantiate()
	needle_shell.global_position = %ShellSpawnPosition.global_position
	needle_shell.global_rotation = %ShellSpawnPosition.global_rotation
	get_tree().current_scene.add_child(needle_shell)

	# --- Recoil based on barrel direction ---
	var barrel_dir := Vector2.RIGHT.rotated(%TankBarrelPivot.global_rotation)
	recoil_velocity += -barrel_dir * RECOIL_FORCE
