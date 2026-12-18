extends Node2D
## A cat asleep on the rock, moved by parts so it is smooth: the body swells with each breath,
## the head rides on it, and every so often an ear flicks or the tail sweeps.

const ART := "res://assets/ui/menu/exports/kucing_"

@export var breath_time := 3.8
@export var stir_every := Vector2(3.0, 7.0)

var _body: Sprite2D
var _head: Node2D
var _ear: Sprite2D
var _tail: Sprite2D
var _time := 0.0
var _breath := 0.0
var _stir_in := 2.0
var _stir_from := -100.0
var _stir_ear := true
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	_body = _part(self, "badan", Vector2(17, 16), Vector2(-17, -16))
	_head = Node2D.new()
	_head.name = "Kepala"
	add_child(_head)
	_ear = _part(_head, "telinga", Vector2(5, 2), Vector2(-3.5, -6))
	_part(_head, "kepala", Vector2.ZERO, Vector2.ZERO)
	_tail = _part(self, "ekor", Vector2(3, 13), Vector2(-2, -4))


## Which pose it is in, coarsely. Changes as long as it breathes.
func frame_id() -> int:
	return roundi(_breath * 8.0)


func _process(delta: float) -> void:
	_time += delta
	# It lies on the foreground layer, and drifts with it.
	var ground := get_node_or_null("../Background/Depan") as Node2D
	if ground:
		position = ground.position + Vector2(116, 189)
	_breath = 0.5 - 0.5 * cos(_time * TAU / breath_time)
	_body.scale = Vector2(1.0 + 0.015 * _breath, 1.0 + 0.075 * _breath)
	_head.position = Vector2(22, 2.3 - 1.0 * _breath)
	_head.rotation = -0.025 * _breath
	_stir_in -= delta
	if _stir_in <= 0.0:
		_stir_in = _random.randf_range(stir_every.x, stir_every.y)
		_stir_from = _time
		_stir_ear = _random.randf() < 0.5
	var since := _time - _stir_from
	var ear := 0.0
	var tail := 0.03 * sin(_time * 0.9)
	if _stir_ear and since < 0.9:
		ear = sin(since * 17.0) * 0.45 * (1.0 - since / 0.9)
	elif not _stir_ear and since < 2.6:
		tail += -0.42 * sin(since * 3.6) * sin(since / 2.6 * PI)
	_ear.rotation = ear
	_tail.rotation = tail


func _part(parent: Node, file: String, at: Vector2, offset: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = file.capitalize()
	sprite.texture = load(ART + file + ".png") as Texture2D
	sprite.centered = false
	sprite.position = at
	sprite.offset = offset
	parent.add_child(sprite)
	return sprite
