extends Node2D
## The small lights: the lantern's glow and a few motes drifting up through the air.

const MOTES := 16
const FLIES := preload("res://scripts/menu/menu_fireflies.gd")

var _motes: Array[Dictionary] = []
var _glow: ColorRect
var _time := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	_glow = ColorRect.new()
	_glow.name = "CahayaLentera"
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.size = Vector2(150, 140)
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/flame_glow.gdshader") as Shader
	material.set_shader_parameter("tint", Color(1.0, 0.72, 0.32))
	material.set_shader_parameter("strength", 0.42)
	material.set_shader_parameter("flicker", 0.2)
	material.set_shader_parameter("speed", 2.6)
	_glow.material = material
	add_child(_glow)
	var moth := FLIES.new()
	moth.name = "Ngengat"
	moth.count = 0
	moth.moths = 2
	add_child(moth)
	for i in MOTES:
		_motes.append({"at": Vector2(_random.randf() * 426.0, _random.randf_range(90, 236)),
				"phase": _random.randf() * TAU, "rise": _random.randf_range(3.0, 8.0), "beat": _random.randf_range(0.5, 1.3)})


func _process(delta: float) -> void:
	_time += delta
	var meadow := get_node_or_null("../Background/Depan") as Node2D
	if meadow:
		_glow.position = meadow.position + Vector2(88, 116) - _glow.size / 2.0
	for mote in _motes:
		var at: Vector2 = mote["at"]
		at.y -= float(mote["rise"]) * delta
		if at.y < 70.0:
			at = Vector2(_random.randf() * 426.0, 242.0)
		mote["at"] = at
	queue_redraw()


func _draw() -> void:
	for mote in _motes:
		var blink: float = maxf(0.0, sin(_time * float(mote["beat"]) + float(mote["phase"])))
		if blink <= 0.05:
			continue
		var at: Vector2 = (mote["at"] + Vector2(sin(_time * 0.6 + float(mote["phase"])) * 7.0, 0)).floor()
		draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Color(1.0, 0.88, 0.5, 0.14 * blink))
		draw_rect(Rect2(at, Vector2.ONE), Color(1.0, 0.95, 0.7, 0.85 * blink))
