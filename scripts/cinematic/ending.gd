extends CanvasLayer
## Everything after the last scene in the courtyard: the white light, the words over it, the
## credit roll and the last screen. All text is in resources/ending/ending.json. It only
## shows; whoever starts it has already brought the story to rest.

signal state_changed(state: State)
signal finished

enum State { IDLE, WHITE, NARRATION, CREDITS, THANKS }

const DATA := "res://resources/ending/ending.json"
const LIGHT := "res://assets/effects/boss/cahaya_putih"
const MUSIC := "res://assets/audio/murkala/ending.wav"
const MENU := "res://scenes/menu/main_menu.tscn"
const SCREEN := Vector2(426, 240)
const INK := Color(0.17, 0.14, 0.2)
const WHITE := Color(0.95, 0.94, 0.96)
const SOFT := Color(0.64, 0.63, 0.68)
const GOLD := Color("f2c45a")
const FONT_SIZE := 10
## Width of the soft edge the narration is written behind.
const EDGE := 30.0
## Pixels a second the credits climb, and how much faster while a key is held.
const CLIMB := 19.0
const HASTE := 5.0
## Seconds on the last screen before it offers the way out.
const LINGER := 9.0
## And how long after that before Raka is out in the world again.
const ONWARD := 8.0

var state := State.IDLE
## Shortens every wait; 1 for play, larger in tests.
var pace := 1.0
var roll: Control
var narrated: Array[String] = []

var _data: Dictionary
var _paper: ColorRect
var _music: AudioStreamPlayer
var _reveal: Shader
var _skip := false
var _may_leave := false


func _ready() -> void:
	layer = 30
	_data = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	_reveal = Shader.new()
	_reveal.code = """shader_type canvas_item;
uniform float shown = 0.0;
varying float at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x; }
void fragment() { COLOR.a *= clamp((shown - at) / 30.0, 0.0, 1.0); }
"""


## `focus` is where on the screen the light begins: between the two of them.
func start(focus: Vector2) -> void:
	if state != State.IDLE:
		return
	await _white_light(focus)
	await _narration()
	await _credits()
	await _thanks()


func _input(event: InputEvent) -> void:
	if state == State.IDLE:
		return
	if event.is_action_pressed(&"cancel"):
		# Nothing opens over the ending; on the last screen it is the way out.
		get_viewport().set_input_as_handled()
		if _may_leave:
			get_tree().change_scene_to_file(MENU)
	elif event.is_action_pressed(&"dialogue_advance"):
		_skip = true


func _enter(next: State) -> void:
	state = next
	_skip = false
	state_changed.emit(state)


func _white_light(focus: Vector2) -> void:
	_enter(State.WHITE)
	# Silence first.
	await _wait(1.6)
	var bloom := _sheet_sprite(LIGHT)
	bloom.position = focus
	bloom.scale = Vector2.ONE * 0.3
	bloom.modulate.a = 0.0
	add_child(bloom)
	for i in 7:
		var ray := Polygon2D.new()
		ray.polygon = PackedVector2Array([Vector2.ZERO, Vector2(420, -12), Vector2(420, 12)])
		ray.color = Color(1, 1, 1, 0.0)
		ray.position = focus
		ray.rotation = TAU * i / 7.0
		add_child(ray)
		ray.create_tween().tween_property(ray, "color:a", 0.16, 3.0 / pace).set_delay(1.0 / pace)
		ray.create_tween().tween_property(ray, "rotation", ray.rotation + 0.5, 7.0 / pace)
	_motes(focus, Color(1, 1, 1, 0.85), 40, Vector2(120, 60))
	_paper = ColorRect.new()
	_paper.size = SCREEN
	_paper.color = Color(1, 1, 1, 0)
	add_child(_paper)
	var rise := create_tween().set_parallel()
	rise.tween_property(bloom, "modulate:a", 1.0, 2.0 / pace)
	rise.tween_property(bloom, "scale", Vector2.ONE * 3.4, 6.5 / pace).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	rise.tween_property(_paper, "color:a", 1.0, 5.0 / pace).set_delay(2.0 / pace).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await rise.finished
	for child in get_children():
		if child != _paper:
			child.queue_free()
	await _wait(1.2)


## Each line is written out from left to right behind a soft edge, and leaves whole.
func _narration() -> void:
	_enter(State.NARRATION)
	for text: String in _data.narration:
		narrated.append(text)
		var lines := _plain(text).split("\n")
		var page := Control.new()
		add_child(page)
		var y := 120.0 - lines.size() * 8.0
		for line in lines:
			var label := _label(line, 1, INK, Rect2(3, y, 420, 14), page)
			var wide := label.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
			var reveal := ShaderMaterial.new()
			reveal.shader = _reveal
			reveal.set_shader_parameter("shown", 213.0 - wide / 2.0)
			label.material = reveal
			y += 17.0
			var write := create_tween()
			write.tween_method(func(at: float) -> void: reveal.set_shader_parameter("shown", at),
					213.0 - wide / 2.0, 213.0 + wide / 2.0 + EDGE, maxf(wide / 110.0, 0.8) / pace)
			await write.finished
		page.create_tween().tween_property(page, "position:y", -3.0, 6.0 / pace).from(2.0)
		_skip = false
		# Long enough to read it twice without hurry; a press moves on.
		var left := 2.0 + text.length() * 0.045
		while left > 0.0 and not _skip:
			await get_tree().process_frame
			left -= get_process_delta_time() * pace
		var go := page.create_tween()
		go.tween_property(page, "modulate:a", 0.0, 0.9 / pace).set_trans(Tween.TRANS_SINE)
		await go.finished
		page.queue_free()
		await _wait(0.35)


func _credits() -> void:
	var dark := create_tween()
	dark.tween_property(_paper, "color", Color(0, 0, 0, 1), 3.0 / pace)
	await dark.finished
	_enter(State.CREDITS)
	_music = AudioStreamPlayer.new()
	_music.stream = preload("res://scripts/world/area_audio.gd").looped(load(MUSIC))
	_music.volume_db = -30.0
	add_child(_music)
	_music.play()
	_music.create_tween().tween_property(_music, "volume_db", -8.0, 3.0)
	_motes(Vector2(213, 250), Color(0.7, 0.7, 0.8, 0.3), 24, Vector2(213, 4))
	roll = Control.new()
	roll.position.y = SCREEN.y + 8.0
	add_child(roll)
	var y := 0.0
	y = _line(_data.title, 2, GOLD, y) + 30.0
	y = _line(_data.tagline, 1, SOFT, y) + 4.0
	y = _line(_data.studio, 1, WHITE, y) + 30.0
	y = _line(_data.creator_label, 1, SOFT, y) + 6.0
	y = _line(_data.creator, 2, WHITE, y) + 50.0
	for section: Dictionary in _data.sections:
		y = _line(String(section.heading).to_upper(), 1, GOLD, y) + 14.0
		for role: Array in section.get("roles", []):
			y = _line(role[0], 1, SOFT, y) + 2.0
			y = _line(role[1], 1, WHITE, y) + 12.0
		for name: String in section.get("names", []):
			y = _line(name, 1, WHITE, y) + 6.0
		y += 34.0
	# Soft edges, so lines come and go instead of being cut.
	for edge: Array in [[0.0, 1.0, 0.0], [190.0, 0.0, 1.0]]:
		var shade := GradientTexture2D.new()
		shade.gradient = Gradient.new()
		shade.gradient.colors = PackedColorArray([Color(0, 0, 0, edge[1]), Color(0, 0, 0, edge[2])])
		shade.fill_to = Vector2(0, 1)
		shade.width = 4
		shade.height = 50
		var fade := TextureRect.new()
		fade.texture = shade
		fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fade.position.y = edge[0]
		fade.size = Vector2(SCREEN.x, 50)
		add_child(fade)
	var end := -y - 10.0
	while roll.position.y > end:
		await get_tree().process_frame
		var haste := HASTE if Input.is_action_pressed(&"dialogue_advance") else 1.0
		roll.position.y -= CLIMB * haste * pace * get_process_delta_time()
	roll.queue_free()


func _thanks() -> void:
	await _wait(1.2)
	_enter(State.THANKS)
	var y := 34.0
	for entry: Array in _data.thanks:
		var style: String = entry[1]
		var big := 2 if style == "title" else 1
		var colour: Color = {"big": WHITE, "title": GOLD, "soft": SOFT}[style]
		var label := _label(entry[0], big, colour, Rect2(13, y, 400, 14))
		y += 34.0 if style != "soft" else 22.0
		label.modulate.a = 0.0
		label.create_tween().tween_property(label, "modulate:a", 1.0, 1.6 / pace)
		await _wait(0.9)
	finished.emit()
	await _wait(LINGER)
	_may_leave = true
	_music.create_tween().tween_property(_music, "volume_db", -20.0, 4.0)
	var hint := _label("E - jelajahi dunia      Esc - menu utama", 1, Color(SOFT, 0.7), Rect2(13, 224, 400, 12))
	hint.modulate.a = 0.0
	hint.create_tween().tween_property(hint, "modulate:a", 1.0, 1.5 / pace)
	# Left alone, the world opens by itself.
	_skip = false
	var left := ONWARD
	while left > 0.0 and not _skip:
		await get_tree().process_frame
		left -= get_process_delta_time() * pace
	var quiet := create_tween()
	quiet.tween_property(_music, "volume_db", -50.0, 1.2 / pace)
	await quiet.finished
	var world := get_tree().get_first_node_in_group(&"world")
	if world:
		world.call_deferred(&"start_free_roam")


## Adds one centred line to the roll and returns where the next begins.
func _line(text: String, big: int, colour: Color, y: float) -> float:
	var label := _label(text, big, colour, Rect2(13, y, 400, 0), roll)
	return y + label.get_line_count() * (FONT_SIZE + 3.0) * big


## The game's own pixel font, `big` whole times its size, centred in `rect`.
func _label(text: String, big: int, colour: Color, rect: Rect2, parent: Node = null) -> Label:
	var label := PixelStyle.text(Label.new(), colour, false)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = _plain(text)
	label.scale = Vector2.ONE * big
	label.position = rect.position
	label.size = Vector2(rect.size.x / big, rect.size.y)
	(parent if parent else self).add_child(label)
	return label


## The pixel font has no long dash and no times sign.
func _plain(text: String) -> String:
	return text.replace("\u2014", "-").replace("\u00d7", "x")


func _motes(at: Vector2, colour: Color, amount: int, spread: Vector2) -> void:
	var motes := CPUParticles2D.new()
	motes.position = at
	motes.amount = amount
	motes.lifetime = 7.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = spread
	motes.direction = Vector2.UP
	motes.spread = 25.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 4.0
	motes.initial_velocity_max = 14.0
	motes.color = colour
	add_child(motes)


func _sheet_sprite(path: String) -> AnimatedSprite2D:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			path.get_base_dir() + "/boss_vfx.json"))[path.get_file()]
	var sheet := load(path + ".png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", meta.fps)
	var cell := Vector2(meta.cell[0], meta.cell[1])
	for i in int(meta.frames):
		var cut := AtlasTexture.new()
		cut.atlas = sheet
		cut.region = Rect2(Vector2(i % int(meta.columns), i / int(meta.columns)) * cell, cell)
		frames.add_frame(&"default", cut)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.play(&"default")
	return sprite


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / pace, false).timeout
