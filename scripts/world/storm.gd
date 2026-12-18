extends Node2D
## A thunderstorm over one stretch of an area: its own sky and cloud roof, driving rain, fog,
## drops bursting on wet asphalt, and lightning with thunder following it. Sleeps until its
## parent is shown. Presentation only; the weather node still says that it is raining.

const SHEET := "res://assets/environments/murkala/exports/badai"
const AUDIO := "res://assets/audio/murkala/"
const FLOOR := 192.0
const SPLASHES := 90
const SPLASH_TIME := 0.42

var strikes := 0

var _slices := {}
var _started := false
var _time := 0.0
var _until := 1.4
var _flash := 0.0
var _materials: Array[ShaderMaterial] = []
var _covers: Array[ColorRect] = []
var _glare: ColorRect
var _bolt: Sprite2D
var _drops: PackedVector3Array = []
var _random := RandomNumberGenerator.new()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not _started:
		_start()
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var centre := camera.get_screen_center_position()
	var left := floorf(centre.x - 260.0)
	for i in _covers.size():
		_covers[i].position.x = left
		_materials[i].set_shader_parameter(&"scroll", left)
	_glare.position.x = left

	_until -= delta
	if _until <= 0.0:
		_strike()
	_flash = move_toward(_flash, 0.0, delta * 2.6)
	# A strike stutters before it dies.
	var shown := _flash * (0.55 + 0.45 * absf(sin(_flash * 17.0)))
	for material in _materials:
		material.set_shader_parameter(&"flash", shown)
	_glare.color.a = shown * 0.5
	_bolt.modulate.a = clampf(shown * 1.6, 0.0, 1.0)

	for i in _drops.size():
		var drop := _drops[i]
		drop.z += delta
		if drop.z >= SPLASH_TIME:
			drop = Vector3(left + _random.randf() * 520.0, _random.randf_range(FLOOR + 3.0, 240.0), _random.randf() * -0.3)
		_drops[i] = drop
	queue_redraw()


func _draw() -> void:
	for drop in _drops:
		if drop.z < 0.0:
			continue
		var frame := mini(4, int(drop.z / SPLASH_TIME * 5.0))
		var art: AtlasTexture = _slices["cipratan_%d" % frame]
		# Nearer drops burst larger.
		var size := Vector2(22, 14) * (0.75 + (drop.y - FLOOR) / 70.0)
		draw_texture_rect(art, Rect2(Vector2(drop.x - size.x / 2.0, drop.y - size.y * 0.72).floor(), size.floor()), false, Color(1, 1, 1, 0.85))


func _start() -> void:
	_started = true
	z_index = 3
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHEET + ".json"))
	var sheet := load(SHEET + ".png") as Texture2D
	for slice: Dictionary in data["meta"]["slices"]:
		var box: Dictionary = slice["keys"][0]["bounds"]
		var piece := AtlasTexture.new()
		piece.atlas = sheet
		piece.region = Rect2(box["x"], box["y"], box["w"], box["h"])
		_slices[slice["name"]] = piece

	var background := get_parent().get_parent().get_node("Background")
	for swap: Array in [["Sky", "langit"], ["Clouds", "awan"]]:
		var layer := background.get_node(swap[0]) as CanvasItem
		layer.modulate = Color.WHITE
		(layer.get_node("Art") as Sprite2D).texture = _slices[swap[1]]
	(background.get_node("Far") as CanvasItem).modulate = Color(0.42, 0.46, 0.58)
	(background.get_node("Mid") as CanvasItem).modulate = Color(0.68, 0.71, 0.82)

	_bolt = Sprite2D.new()
	_bolt.name = "Petir"
	_bolt.centered = false
	_bolt.modulate.a = 0.0
	background.add_child(_bolt)
	background.move_child(_bolt, background.get_node("Far").get_index())

	_cover("KabutJauh", "volumetric_fog", Rect2(0, 70, 520, 140), -7, {"density": 0.55, "speed": 6.0})
	_cover("KabutDepan", "volumetric_fog", Rect2(0, 130, 520, 110), 1, {"density": 0.42, "speed": 15.0})
	_cover("Hujan", "rain_sheet", Rect2(0, -10, 520, 260), 2, {})

	var shine := ColorRect.new()
	shine.name = "AspalBasah"
	shine.position = Vector2(0, FLOOR + 12.0)
	shine.size = Vector2(1600, 240.0 - FLOOR - 12.0)
	shine.z_index = -1
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mirror := ShaderMaterial.new()
	mirror.shader = load("res://shaders/environment/water_reflection.gdshader") as Shader
	for key: Array in [["size", shine.size], ["puddle", false], ["gap", 14.0], ["squeeze", 2.6], ["strength", 0.42], ["ripple", 1.6], ["rain", 1.0], ["sky_share", 0.3], ["sky", Color(0.34, 0.4, 0.52)]]:
		mirror.set_shader_parameter(key[0], key[1])
	shine.material = mirror
	add_child(shine)

	_glare = ColorRect.new()
	_glare.name = "Kilat"
	_glare.position.y = -20.0
	_glare.size = Vector2(520, 280)
	_glare.z_index = 3
	_glare.color = Color(0.78, 0.76, 1.0, 0.0)
	_glare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glare.material = add
	add_child(_glare)

	for i in SPLASHES:
		_drops.append(Vector3(0, 0, SPLASH_TIME + 1.0))


func _cover(node_name: String, shader: String, rect: Rect2, depth: int, values: Dictionary) -> void:
	var cover := ColorRect.new()
	cover.name = node_name
	cover.position = rect.position
	cover.size = rect.size
	cover.z_index = depth
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/weather/%s.gdshader" % shader) as Shader
	material.set_shader_parameter(&"size", rect.size)
	for key: String in values:
		material.set_shader_parameter(key, values[key])
	cover.material = material
	add_child(cover)
	_covers.append(cover)
	_materials.append(material)


func _strike() -> void:
	strikes += 1
	_until = _random.randf_range(3.5, 8.0)
	_flash = 1.0
	var camera := get_viewport().get_camera_2d()
	_bolt.texture = _slices["petir_%d" % _random.randi_range(0, 2)]
	_bolt.flip_h = _random.randf() < 0.5
	_bolt.position = Vector2(camera.get_screen_center_position().x + _random.randf_range(-190.0, 110.0), -8.0)
	var thunder := AudioStreamPlayer.new()
	thunder.stream = load(AUDIO + "petir_%d.wav" % _random.randi_range(0, 2)) as AudioStream
	thunder.volume_db = -5.0
	add_child(thunder)
	thunder.finished.connect(thunder.queue_free)
	get_tree().create_timer(_random.randf_range(0.25, 0.9), false).timeout.connect(thunder.play)
