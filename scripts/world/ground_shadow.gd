extends Sprite2D
## A small oval shadow at a character's feet. It stays on the ground while they jump: its
## scale shrinks and its opacity fades with height. Attach as a child of the character body
## (Player or NPC). The shadow draws below everything on z_index -1.

## The Y position that counts as ground: the character's feet when standing.
const SQUASH := Vector2(1.0, 0.35)
## How high the character can jump before the shadow vanishes.
const MAX_HEIGHT := 100.0

@export var shadow_scale := Vector2(14.0, 14.0)
@export var shadow_color := Color(0.0, 0.0, 0.1, 0.4)

var _ground_y := 0.0
var _body: CharacterBody2D
## Lights near enough to push the shadow: how far it is slid and stretched away from the
## nearest one, and how much darker it grows under a bright light.
const LEAN := 0.16
const MAX_SLIDE := 9.0
var _lean := Vector3(0.0, 1.0, 1.0)
var _wait := 0.0


func _ready() -> void:
	z_index = -1
	z_as_relative = false
	centered = true
	_body = get_parent() as CharacterBody2D
	var img := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	for y in 7:
		for x in 7:
			var dx := (x - 3.0) / 3.0
			var dy := (y - 3.0) / 3.0
			var d := dx * dx + dy * dy
			if d <= 1.0:
				img.set_pixel(x, y, Color(1, 1, 1, 1.0 - d * d))
	texture = ImageTexture.create_from_image(img)
	modulate = shadow_color
	scale = shadow_scale * SQUASH / 7.0


func _process(delta: float) -> void:
	if _body == null:
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = 0.12
		_find_light()
	if _body.is_on_floor():
		_ground_y = _body.global_position.y
	var height := maxf(0.0, _ground_y - _body.global_position.y)
	var fade := 1.0 - clampf(height / MAX_HEIGHT, 0.0, 1.0)
	var shrink := lerpf(1.0, 0.6, clampf(height / MAX_HEIGHT, 0.0, 1.0))
	global_position = Vector2(_body.global_position.x + _lean.x, _ground_y)
	scale = shadow_scale * SQUASH * shrink * Vector2(_lean.y, 1.0) / 7.0
	modulate.a = minf(shadow_color.a * _lean.z, 0.75) * fade


## Where the nearest burning light is decides which way the shadow falls: away from it, longer
## the closer it stands, darker the brighter it is. With none near, a plain oval underfoot.
func _find_light() -> void:
	var best := 1e9
	var target := Vector3(0.0, 1.0, 1.0)
	var here := _body.global_position
	for node in get_tree().get_nodes_in_group(&"local_light"):
		var lamp := node as PointLight2D
		if lamp == null or not lamp.enabled:
			continue
		var reach: float = lamp.get("radius")
		var dx := here.x - lamp.global_position.x
		var d := Vector2(dx, here.y - lamp.global_position.y).length()
		if d < reach and d < best:
			best = d
			var near := 1.0 - d / reach
			target = Vector3(clampf(signf(dx) * minf(absf(dx) * LEAN, MAX_SLIDE) * near * 2.0, -MAX_SLIDE, MAX_SLIDE),
					1.0 + near * 0.9, 1.0 + near * lamp.energy * 0.5)
	_lean = _lean.lerp(target, 0.35)
