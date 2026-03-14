extends Label

@export var wave_spawner: WaveSpawner
@export var animation_player: AnimationPlayer

func _ready() -> void:
	wave_spawner.wave_started.connect(on_wave_started)

func on_wave_started(wave_index: int) -> void:
	animation_player.play("start_wave")
	text = "Wave %s Started" %  wave_index
