extends Node2D
## A few flies over something that smells. Each keeps to its own small loop, crawls about on
## the rubbish now and then, and none of it is worked out while nobody is near.

const CELL := Vector2i(6, 4)
const NEAR := 280.0

## The two frames in the lane's sheet, wings up and wings down.
@export var sheet: Texture2D
@export var frames: Array[Rect2] = []
@export_range(1, 5) var count: int = 3
## Half the width and height of the space they keep to.
@export var reach := Vector2(16, 7)

var _time := 0.0


func _ready() -> void:
	for i in count:
		var fly := Sprite2D.new()
		fly.texture = sheet
		fly.region_enabled = true
		fly.region_rect = frames[0]
		add_child(fly)
	_place()


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera and absf(camera.get_screen_center_position().x - global_position.x) > NEAR:
		return
	_time += delta
	_place()


func _place() -> void:
	for i in get_child_count():
		var fly := get_child(i) as Sprite2D
		var t := _time * (1.0 + i * 0.23) + i * 2.1
		# One part in four of the time it sits still.
		var sits := fmod(t, 8.0) > 6.0
		var at := Vector2(sin(t * 1.7) * reach.x * cos(t * 0.6), sin(t * 2.9 + i) * reach.y - reach.y)
		if sits:
			var down := t - fmod(t, 8.0) + 6.0
			at = Vector2(sin(down * 1.7) * reach.x * cos(down * 0.6), 1.0)
		fly.position = at.round()
		fly.region_rect = frames[0 if sits or int(_time * 24.0 + i) % 2 == 0 else 1]
