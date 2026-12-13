extends Node2D
## Light traffic: each child goes its own way at its "pace" meta and comes round again.
## One pace a lane, so nothing drives through anything.

@export var width: float = 1280.0

const MARGIN := 90.0


func _process(delta: float) -> void:
	for car: Node2D in get_children():
		car.position.x = wrapf(car.position.x + float(car.get_meta(&"pace")) * delta, -MARGIN, width + MARGIN)
