extends Sprite2D
## An effect played from a sprite sheet (ParticleFX Studio, free for games), a grid of frames
## read left to right, top to bottom. `open` runs 0 to 1 and may be tweened: it grows the
## effect from a slit and fades it. Presentation only.

@export var columns := 1
@export var rows := 1
@export var count := 1
@export var fps := 30.0
## Scale at open = 1.
@export var full := 1.0
@export var loop := true
@export var additive := false
## Starts as a narrow slit that widens, rather than growing evenly.
@export var slit := false
## Frees itself when a one-shot has played through.
@export var free_when_done := false
@export_range(0.0, 1.0) var open := 1.0:
	set(value):
		open = value
		_apply()

var _time := 0.0


func _ready() -> void:
	hframes = columns
	vframes = rows
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if additive:
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = add
	_apply()


func _process(delta: float) -> void:
	_time += delta
	var at := int(_time * fps)
	if loop:
		frame = at % count
	else:
		frame = mini(at, count - 1)
		if at >= count and free_when_done:
			queue_free()


func _apply() -> void:
	visible = open > 0.01
	var grow := ease(open, 0.4)
	scale = Vector2(full * (0.35 + 0.65 * grow), full * grow) if slit else Vector2.ONE * full * (0.6 + 0.4 * grow)
	modulate.a = clampf(open * 1.6, 0.0, 1.0)
