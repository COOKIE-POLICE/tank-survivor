@tool
class_name WaveData
extends Resource


@export var entries: Array[SpawnEntry] = []
@export_range(0.0, 60.0, 0.1, "suffix:s") var delay_before_wave: float = 0.0
