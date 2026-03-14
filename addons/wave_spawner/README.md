# Wave Spawner

A simple node-based wave spawner addon for Godot 4.

## Installation

Copy the `addons/wave_spawner/` folder into your project's `addons/` directory, then enable it under **Project → Project Settings → Plugins**.

## Nodes & Resources

| Type | Description |
|---|---|
| `WaveSpawner` | The main node. Add it to your scene. |
| `WaveData` | Resource that defines a single wave. |
| `SpawnEntry` | Resource that defines what to spawn and how. |

## Setup

1. Add a `WaveSpawner` node to your scene.
2. Create `WaveData` resources and assign them to the **Waves** array.
3. For each `WaveData`, create `SpawnEntry` resources in its **Entries** array.
4. Each `SpawnEntry` takes a `PackedScene`, a `count`, and a `spawn_interval` (seconds between spawns).
5. Optionally add `Marker2D` nodes to your scene and reference their paths in **Spawn Points**. If left empty, the spawner's own position is used. Multiple points are picked at random.

## Signals

| Signal | Description |
|---|---|
| `wave_started(wave_index)` | Emitted when a wave begins spawning. |
| `wave_completed(wave_index)` | Emitted when a wave finishes spawning all entries. |
| `all_waves_completed` | Emitted when every wave has finished. |

## Starting a wave sequence

Enable **Auto Start** in the inspector to begin on `_ready`, or call `start()` manually:

```gdscript
$WaveSpawner.start()

$WaveSpawner.wave_started.connect(func(index): print("Wave %d started" % index))
$WaveSpawner.all_waves_completed.connect(func(): print("All done!"))
```

## Notes

- Entries within a wave are processed **sequentially** — the next entry begins after the previous one finishes all its spawns.
- Waves also run **sequentially**, separated by each wave's `delay_before_wave`.
- Spawned instances are added as children of the `WaveSpawner`'s parent node.
- This is a 2D addon. For 3D, swap `Node2D` with `Node3D` and `Vector2` with `Vector3` in `wave_spawner.gd`.
