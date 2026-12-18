extends StaticBody2D
## A wall of Murkala's making: it stops him, and shows as a few crimson threads climbing.
## Its origin is on the floor.

const HEIGHT := 150.0

var _time := 0.0


func _ready() -> void:
	collision_layer = 1
	var box := RectangleShape2D.new()
	box.size = Vector2(6, HEIGHT)
	var shape := CollisionShape2D.new()
	shape.shape = box
	shape.position.y = -HEIGHT / 2.0
	add_child(shape)
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = glow
	z_index = 1
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.8)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i in 26:
		# Each thread climbs at its own pace and fades toward the top.
		var rise := fposmod(i * 37.0 + _time * (14.0 + i % 5 * 5.0), HEIGHT)
		var x := roundf(sin(_time * 1.7 + i * 2.4) * 3.0) + float(i % 3 - 1) * 2.0
		var fade := 1.0 - rise / HEIGHT
		draw_rect(Rect2(x, -roundf(rise) - 6.0, 1, 5), Color(0.8, 0.08, 0.2, 0.8 * fade))
	draw_rect(Rect2(-5, -1, 11, 1), Color(0.9, 0.15, 0.25, 0.7))
