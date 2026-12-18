class_name Area
extends Room
## A location the world manager can load on its own.

## An area_profile.gd resource: light through the day, wind, weather and dust. Empty means
## plain and neutral.
@export var profile: Resource
## Earliest hour at which Raka can get here; the clock jumps ahead to it. Negative for any.
@export var arrive_at: float = -1.0
## Title and detail of the mission card shown on the first visit. Empty to leave it as it is.
@export var mission: PackedStringArray = []
## How close the camera stands here. Above 1 for small rooms.
@export var camera_zoom: float = 1.0


## The position of the named marker under SpawnPoints, or of the first one.
func spawn_position(spawn_name: StringName) -> Vector2:
	var points := get_node("SpawnPoints")
	var marker := points.get_node_or_null(NodePath(spawn_name)) as Node2D
	if marker == null:
		marker = points.get_child(0)
	return marker.position
