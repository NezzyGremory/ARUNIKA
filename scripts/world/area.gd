class_name Area
extends Room
## A location the world manager can load on its own.


## The position of the named marker under SpawnPoints, or of the first one.
func spawn_position(spawn_name: StringName) -> Vector2:
	var points := get_node("SpawnPoints")
	var marker := points.get_node_or_null(NodePath(spawn_name)) as Node2D
	if marker == null:
		marker = points.get_child(0)
	return marker.position
