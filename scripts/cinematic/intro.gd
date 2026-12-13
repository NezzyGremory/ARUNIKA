extends CanvasLayer
## The opening, shot like a short film: close on Raka's sleeping face, drawing back and
## aside into the carriage, down into a dream, awake at the announcement, and off the
## train at Arunika. Lines advance by themselves or with dialogue_advance; cancel skips.

signal finished

const SCREEN := Vector2(426, 240)
const ART := "res://assets/cinematic/"
const SOUND := "res://assets/audio/station/"
## Where Raka sits in the carriage picture (top left of his frame).
const SEAT := Vector2(94, 131)
const SEATED := Vector2(120, 162)
## The middle of his face in the close-up picture.
const FACE := Vector2(230, 120)
const MIDDLE := Vector2(213, 116)
const DOOR_X := 65.0
const STAND_X := 120.0
const BAR := 22.0
# Draft lines, meant to be rewritten.
const DREAM_LINES := [
	"\"...Raka.\"",
	"\"Kalau sudah jauh, jangan lupa jalan pulang, ya.\"",
	"Langitnya... kok warnanya gitu, ya?",
]
const ANNOUNCEMENT := "Perhatian. Kereta telah tiba di Stasiun Arunika."
const WAKE_LINE := "Raka: Hah... udah sampai?"
const HOME_LINES := [
	"Nggak berubah ya, kampung halaman gua...",
	"Kangen banget rumah.",
	"Yaudah, balik dulu. Sambil lihat-lihat sekitar sini.",
]

var _skip := false
## How fast the world goes past the windows: 1 while running, 0 once stopped.
var _speed := 1.0
var _time := 0.0
var _scrolls: Array[Dictionary] = []
var _tweens: Array[Tween] = []
var _motes: Array[ColorRect] = []
var _lanterns: Array[Node2D] = []
var _leaves: Node2D

var _stage: Control
var _close: Node2D
var _face: Sprite2D
var _hair: Sprite2D
var _carriage: Node2D
var _front: Sprite2D
var _sleeper: AnimatedSprite2D
var _dream: Node2D
var _layers: Array[Sprite2D] = []
var _walker: AnimatedSprite2D
var _kite: Node2D
var _string: Line2D
var _star: Line2D
var _cover: ColorRect
var _flash: ColorRect
var _line: Label


func _ready() -> void:
	layer = 5
	_build()


func _process(delta: float) -> void:
	_time += delta
	if Input.is_action_just_pressed("cancel"):
		_skip = true
	for scroll: Dictionary in _scrolls:
		var node: Sprite2D = scroll.node
		node.position.x = fposmod(node.position.x - scroll.speed * _speed * delta + SCREEN.x, SCREEN.x * 2.0) - SCREEN.x
	# The rails knock: everything seated rides a pixel up and down.
	var knock := -1.0 if _speed > 0.3 and fmod(_time, 1.2) < 0.09 else 0.0
	var breath := roundf(sin(_time * 2.1) * 1.4)
	_face.position.y = breath + knock
	_hair.position.y = breath + knock
	_hair.region_rect.position.x = SCREEN.x * (int(_time * 5.0) % 4)
	for i in _motes.size():
		var mote := _motes[i]
		mote.position.x = fposmod(mote.position.x - (3.0 + i % 5) * delta, SCREEN.x)
		mote.position.y += sin(_time + i) * 3.0 * delta
		mote.modulate.a = 0.35 + 0.3 * sin(_time * 1.7 + i * 2.0)
	_fall(delta)
	if _dream.visible:
		_live_dream(delta)


func play(world: Node2D) -> void:
	var player := world.get_node("Player") as Player
	var interactor := player.get_node("InteractionArea") as Interactor
	var ui := world.get_node("InteractionUI") as CanvasLayer
	var hud := world.get_node("HUD") as CanvasLayer
	var tutorial := world.get_node("TutorialUI") as CanvasLayer
	var area := world.get_node("Area") as Node
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D

	player.set_physics_process(false)
	interactor.set_physics_process(false)
	hud.visible = false
	tutorial.visible = false
	area.process_mode = Node.PROCESS_MODE_DISABLED
	_walker.sprite_frames = sprite.sprite_frames
	_walker.offset = sprite.position + sprite.offset
	_walker.centered = sprite.centered
	_walker.position = Vector2(236, 0)

	# The stage covers the town completely, so drawing it would only cost time.
	var town: Array[Node] = [area, player, world.get_node("Atmosphere")]
	for part in town:
		part.set("visible", false)
	await _in_the_train()
	for part in town:
		part.set("visible", true)
	await _off_the_train(player, ui, area, sprite)

	ui.call("hide_message")
	for quiet in ["Events", "Chatter", "Travellers"]:
		area.get_node(quiet).process_mode = Node.PROCESS_MODE_INHERIT
	hud.visible = true
	tutorial.visible = true
	hud.call("mission", "Pulang ke rumah", "Keliling stasiun dulu.")
	# A frame later, so the key that closed the last line does not also act.
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.set_physics_process(true)
	interactor.set_physics_process(true)
	finished.emit()
	queue_free()


func _in_the_train() -> void:
	var rumble := _sound("carriage", -10.0, true)
	var music := _sound("music", -16.0, false)
	music.pitch_scale = 0.8
	rumble.play()

	# 1. Close on the sleeping face, then drawing back and drifting aside.
	_shot(_close)
	_look(_close, FACE, 1.75, MIDDLE)
	_fade(_cover, 0.0, 1.4)
	_move(_close, FACE, 1.18, Vector2(244, 118), 3.6, 0.2)
	await _beat(4.0)
	if not _skip:
		_move(_close, FACE, 1.0, FACE, 2.4)
		await _beat(2.0)

	# 2. Across the carriage, the seat backs sliding by close to the lens.
	if not _skip:
		await _fade(_cover, 1.0, 0.35)
		_shot(_carriage)
		_look(_carriage, SEATED, 2.3, Vector2(150, 130))
		_front.position.x = 20.0
		_fade(_cover, 0.0, 0.5)
		_move(_carriage, SEATED, 1.0, SEATED, 5.0)
		_tween().tween_property(_front, "position:x", -150.0, 5.5)
		await _beat(5.4)

	# 3. Back in toward him, and down into the dream.
	if not _skip:
		_move(_carriage, SEATED + Vector2(0, -20), 2.6, MIDDLE, 1.8)
		await _beat(1.2)
		await _fade(_cover, 1.0, 0.6)
		_shot(_dream)
		music.play()
		_tilt(6.5)
		_fade(_cover, 0.0, 1.2)
		_tween().tween_property(_walker, "position:x", 148.0, 9.0).set_delay(1.0)
		_walker.play(&"walk")
		await _beat(3.0)
	for i in DREAM_LINES.size():
		if i == DREAM_LINES.size() - 1 and not _skip:
			# The sky goes wrong.
			_walker.play(&"idle")
			_tween().tween_property(_dream, "modulate", Color(0.6, 1.15, 1.1), 1.4)
			_shoot_star()
		await _say(DREAM_LINES[i], 4.0)

	# 4. The announcement drags him out of it.
	if not _skip:
		_line.visible = false
		music.stop()
		_flash.color.a = 0.95
		_shot(_close)
		_look(_close, FACE, 1.9, MIDDLE)
		_eyes(0)
		_fade(_flash, 0.0, 0.9)
		_sound("announcement", -6.0, false).play()
		_tween().tween_property(self, "_speed", 0.0, 6.0)
		_move(_close, FACE, 1.25, MIDDLE, 3.6)
	await _say(ANNOUNCEMENT, 3.0)
	if not _skip:
		# Eyelids: half, shut again, half, wide.
		for step: Array in [[1, 0.25], [0, 0.18], [1, 0.12], [2, 0.6]]:
			_eyes(step[0])
			await _beat(step[1])
	await _say(WAKE_LINE, 2.4)

	# 5. The whole carriage again, awake, the train standing.
	if not _skip:
		await _fade(_cover, 1.0, 0.25)
		_shot(_carriage)
		_look(_carriage, SEATED, 1.9, MIDDLE)
		_sleeper.play(&"awake")
		_front.position.x = -150.0
		_fade(_cover, 0.0, 0.3)
		_move(_carriage, SEATED, 1.0, SEATED, 2.6)
		var jolt := _tween()
		jolt.tween_property(_sleeper, "position:y", SEAT.y - 5.0, 0.12)
		jolt.tween_property(_sleeper, "position:y", SEAT.y, 0.18)
		await _beat(2.6)

	await _fade(_cover, 1.0, 0.8)
	rumble.stop()
	music.stop()
	_line.visible = false


## Down onto the platform: close on him, then the camera opens up to the town.
func _off_the_train(player: Player, ui: CanvasLayer, area: Node, sprite: AnimatedSprite2D) -> void:
	_stop_tweens()
	# The town keeps still until Raka has had his say.
	area.process_mode = Node.PROCESS_MODE_INHERIT
	for quiet in ["Events", "Chatter", "Travellers"]:
		area.get_node(quiet).process_mode = Node.PROCESS_MODE_DISABLED
	area.get_node("Scenery/train").call("wait_at_platform")
	var camera := player.get_node("Camera2D") as Camera2D
	player.position = Vector2(DOOR_X, 192)
	sprite.flip_h = false
	camera.zoom = Vector2(2.2, 2.2)
	camera.offset = Vector2(0, -28)
	camera.reset_smoothing()
	layer = 1
	_stage.visible = false
	_fade(_cover, 0.0, 1.0)

	if not _skip:
		sprite.play(&"walk")
		var walk := _tween()
		walk.tween_property(player, "position:x", STAND_X, (STAND_X - DOOR_X) / 28.0)
		while walk.is_running() and not _skip:
			await get_tree().physics_frame
		walk.kill()
	sprite.play(&"idle")
	player.position.x = STAND_X
	# Each line has its own framing: [zoom, offset].
	var shots := [
		[Vector2(1.6, 1.6), Vector2(40, -30)],
		[Vector2.ONE, Vector2(230, 0)],
		[Vector2.ONE, Vector2.ZERO],
	]
	for i in HOME_LINES.size():
		if _skip:
			break
		var move := _tween().set_parallel().set_trans(Tween.TRANS_SINE)
		move.tween_property(camera, "zoom", shots[i][0], 2.6)
		move.tween_property(camera, "offset", shots[i][1], 3.2)
		ui.call("show_message", "", HOME_LINES[i])
		await _beat(4.0)
	_stop_tweens()
	camera.zoom = Vector2.ONE
	camera.offset = Vector2.ZERO
	camera.reset_smoothing()


# --- camera ---------------------------------------------------------------

## Shows one of the three staged scenes.
func _shot(scene: Node2D) -> void:
	_stop_tweens()
	for other: Node2D in [_close, _carriage, _dream]:
		other.visible = other == scene


## Puts the point `focus` of the scene at `at` on screen, magnified.
func _look(scene: Node2D, focus: Vector2, zoom: float, at: Vector2) -> void:
	scene.scale = Vector2(zoom, zoom)
	scene.position = at - focus * zoom


func _move(scene: Node2D, focus: Vector2, zoom: float, at: Vector2, seconds: float, delay := 0.0) -> void:
	var move := _tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(scene, "scale", Vector2(zoom, zoom), seconds).set_delay(delay)
	move.tween_property(scene, "position", at - focus * zoom, seconds).set_delay(delay)


func _tween() -> Tween:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tweens.append(tween)
	return tween


func _stop_tweens() -> void:
	for tween in _tweens:
		tween.kill()
	_tweens.clear()


func _eyes(frame: int) -> void:
	_face.region_rect.position.x = SCREEN.x * frame


# --- the dream ------------------------------------------------------------

## The dream camera looks up at the stars and comes down to the hill, each layer at its
## own pace.
func _tilt(seconds: float) -> void:
	var from := [0.0, 20.0, 40.0, 40.0, 60.0]
	var to := [-24.0, -112.0, -130.0, -130.0, -150.0]
	var move := _tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in _layers.size():
		_layers[i].position.y = from[i]
		move.tween_property(_layers[i], "position:y", to[i], seconds)


func _live_dream(delta: float) -> void:
	# The walker keeps to the slope of the hill.
	var x := _walker.position.x
	_walker.position.y = roundf(_ground(x) + _layers[2].position.y)
	_kite.position = Vector2(300 + sin(_time * 0.9) * 14.0, 80 + sin(_time * 1.6) * 7.0)
	_kite.rotation = sin(_time * 1.3) * 0.2
	var hand := _walker.position + Vector2(4, -22)
	var sag := (hand + _kite.position) / 2.0 + Vector2(6, 16)
	_string.points = PackedVector2Array([hand, sag, _kite.position + Vector2(0, 8)])
	for i in _lanterns.size():
		var lantern := _lanterns[i]
		lantern.position.y -= (5.0 + i % 4 * 2.0) * delta
		lantern.position.x += sin(_time * 0.8 + i) * 4.0 * delta
		if lantern.position.y < -10.0:
			lantern.position.y += 270.0


## The height of the dream hill, as drawn by build_layers.lua.
func _ground(x: float) -> float:
	return 342.0 - 50.0 * exp(-pow((x - 120.0) / 95.0, 2)) - 24.0 * exp(-pow((x - 352.0) / 62.0, 2)) \
			- 3.0 * sin(x / 33.0)


func _shade(layer_sprite: Sprite2D, sway: float) -> void:
	var material := ShaderMaterial.new()
	material.shader = load(ART + "dream_shadow.gdshader") as Shader
	material.set_shader_parameter("sway", sway)
	layer_sprite.material = material


## Leaves shaken loose from the three crowns, each starting part of the way down.
func _build_leaves() -> void:
	_leaves = Node2D.new()
	_leaves.name = "Leaves"
	_dream.add_child(_leaves)
	var colours := [Color("c9849c"), Color("8a6a9c"), Color("e6a878"), Color("5a4a80")]
	for i in 44:
		var leaf := _quad([Vector2(-2, 0), Vector2(0, -1), Vector2(2, 0), Vector2(0, 1)], colours[i % 4])
		leaf.position = _crown_point(i) + Vector2(0, (i * 29) % 70)
		_leaves.add_child(leaf)


func _crown_point(i: int) -> Vector2:
	var crowns := [Rect2(128, 224, 96, 30), Rect2(280, 248, 140, 30), Rect2(0, 292, 46, 16)]
	var crown: Rect2 = crowns[[0, 1, 1, 0, 1, 2][i % 6]]
	return crown.position + Vector2((i * 37) % int(crown.size.x), (i * 11) % int(crown.size.y))


func _fall(delta: float) -> void:
	_leaves.position.y = _layers[2].position.y
	for i in _leaves.get_child_count():
		var leaf := _leaves.get_child(i) as Node2D
		leaf.position += Vector2(sin(_time * 1.8 + i) * 16.0 - 5.0, 9.0 + i % 5 * 3.0) * delta
		leaf.rotation = sin(_time * 2.6 + i * 1.7) * 1.2
		if leaf.position.y > _ground(leaf.position.x) + 8.0:
			leaf.position = _crown_point(i)


func _shoot_star() -> void:
	_star.position = Vector2(300, 30)
	_star.modulate.a = 1.0
	var fall := _tween().set_parallel()
	fall.tween_property(_star, "position", Vector2(60, 110), 1.6)
	fall.tween_property(_star, "modulate:a", 0.0, 1.6).set_ease(Tween.EASE_IN)


# --- timing and sound ------------------------------------------------------

func _say(text: String, seconds: float) -> void:
	if _skip:
		return
	_line.text = text
	_line.visible = true
	await _beat(seconds)


## Waits, unless the player presses on or skips.
func _beat(seconds: float) -> void:
	var waited := 0.0
	while waited < seconds and not _skip:
		await get_tree().physics_frame
		waited += get_physics_process_delta_time()
		if waited > 0.4 and Input.is_action_just_pressed("dialogue_advance"):
			return


## Awaiting this waits for the fade; calling it bare lets it run.
func _fade(rect: ColorRect, alpha: float, seconds: float) -> void:
	if _skip:
		rect.color.a = alpha
		return
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(rect, "color:a", alpha, seconds)
	await tween.finished


func _sound(file: String, volume: float, loop: bool) -> AudioStreamPlayer:
	var wav := (load(SOUND + file + ".wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	var player := AudioStreamPlayer.new()
	player.stream = wav
	player.volume_db = volume
	if file == "music":
		player.name = "Music"
	add_child(player, true)
	return player


# --- building the scenes ----------------------------------------------------

func _build() -> void:
	_stage = Control.new()
	_stage.size = SCREEN
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_stage.add_child(_block(Rect2(Vector2.ZERO, SCREEN), Color.BLACK))
	_build_close()
	_build_carriage()
	_build_dream()
	_stage.add_child(_vignette())

	_flash = _block(Rect2(Vector2.ZERO, SCREEN), Color(1, 0.98, 0.92, 0))
	add_child(_flash)
	_cover = _block(Rect2(Vector2.ZERO, SCREEN), Color(0, 0, 0, 1))
	add_child(_cover)
	add_child(_block(Rect2(0, 0, SCREEN.x, BAR), Color.BLACK))
	add_child(_block(Rect2(0, SCREEN.y - BAR - 6, SCREEN.x, BAR + 6), Color.BLACK))

	_line = PixelStyle.text(Label.new())
	_line.name = "Line"
	_line.position = Vector2(20, SCREEN.y - BAR - 5)
	_line.size = Vector2(386, BAR + 4)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.visible = false
	add_child(_line)

	var hint := PixelStyle.text(Label.new(), Color("9a93a8"))
	hint.text = "Spasi: lanjut   Esc: lewati"
	hint.position = Vector2(200, 5)
	hint.size = Vector2(220, 12)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(hint)


func _build_close() -> void:
	_close = _scene("Close")
	_close.add_child(_picture("closeup_bg"))
	# The country goes by in the window.
	var window := Control.new()
	window.position = Vector2(313, 32)
	window.size = Vector2(113, 150)
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_close.add_child(window)
	_view(window, Vector2(-160, -22))
	for x: float in [7.0, 39.0]:
		window.add_child(_quad([Vector2(x, 150), Vector2(x + 23, 0), Vector2(x + 31, 0), Vector2(x + 8, 150)], Color(1, 1, 1, 0.1)))
	_face = _sheet("closeup_raka")
	_close.add_child(_face)
	_hair = _sheet("closeup_hair")
	_close.add_child(_hair)
	# Evening light falling in across him.
	_close.add_child(_quad([Vector2(426, 30), Vector2(426, 110), Vector2(130, 240), Vector2(40, 240)], Color(1, 0.86, 0.55, 0.13)))
	_close.add_child(_quad([Vector2(426, 130), Vector2(426, 165), Vector2(300, 240), Vector2(220, 240)], Color(1, 0.86, 0.55, 0.1)))
	_dust(_close, 26)


func _build_carriage() -> void:
	_carriage = _scene("Carriage")
	_view(_carriage, Vector2.ZERO)
	_carriage.add_child(_picture("carriage"))
	_carriage.add_child(_picture("cabin_detail"))
	_sleeper = AnimatedSprite2D.new()
	_sleeper.centered = false
	_sleeper.position = SEAT
	var sheet := load(ART + "sleeper.png") as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for spec: Array in [[&"sleep", [0, 1], 0.8], [&"awake", [2], 1.0]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[2])
		for n: int in spec[1]:
			var cell := AtlasTexture.new()
			cell.atlas = sheet
			cell.region = Rect2(n * 48, 0, 48, 64)
			frames.add_frame(spec[0], cell)
	_sleeper.sprite_frames = frames
	_sleeper.play(&"sleep")
	_carriage.add_child(_sleeper)
	for x: float in [30.0, 168.0, 306.0]:
		_carriage.add_child(_quad([Vector2(x, 146), Vector2(x + 90, 146), Vector2(x + 50, 236), Vector2(x - 60, 236)], Color(1, 0.88, 0.6, 0.11)))
	_dust(_carriage, 30)
	_front = _picture("cabin_front")
	_carriage.add_child(_front)


func _build_dream() -> void:
	_dream = _scene("Dream")
	for file: String in ["dream_sky", "dream_clouds", "dream_hill", "dream_canopy", "dream_grass"]:
		var sprite := _picture(file)
		sprite.name = file
		_dream.add_child(sprite)
		_layers.append(sprite)
	_shade(_layers[2], 0.0)
	_shade(_layers[3], 1.0)
	_build_leaves()

	_string = Line2D.new()
	_string.width = 1.0
	_string.default_color = Color(1, 0.96, 0.85, 0.7)
	_dream.add_child(_string)
	_kite = Node2D.new()
	_kite.add_child(_quad([Vector2(0, -9), Vector2(7, 0), Vector2(0, 9), Vector2(-7, 0)], Color("ffcf5a")))
	_kite.add_child(_quad([Vector2(0, -9), Vector2(7, 0), Vector2(0, 0)], Color("f2755a")))
	for i in 4:
		var bow := Vector2(-3 - i * 4, 11 + i * 5)
		_kite.add_child(_quad([bow, bow + Vector2(4, -2), bow + Vector2(4, 2)], Color("f2755a")))
	_dream.add_child(_kite)

	# Raka, as a small dark shape on his way up to the house.
	_walker = AnimatedSprite2D.new()
	_walker.flip_h = true
	_walker.modulate = Color(0.08, 0.06, 0.16)
	_dream.add_child(_walker)

	for i in 16:
		var lantern := Node2D.new()
		lantern.position = Vector2(14 + (i * 131) % 400, (i * 67) % 250)
		lantern.add_child(_block(Rect2(-4, -5, 9, 11), Color(1, 0.7, 0.35, 0.18)))
		lantern.add_child(_block(Rect2(-2, -3, 5, 6), Color("ffb45a")))
		lantern.add_child(_block(Rect2(-1, -1, 3, 3), Color("fff0c4")))
		lantern.scale = Vector2.ONE * (1.0 if i % 3 else 2.0)
		_dream.add_child(lantern)
		_lanterns.append(lantern)
	_star = Line2D.new()
	_star.points = PackedVector2Array([Vector2.ZERO, Vector2(34, -11)])
	_star.width = 1.0
	_star.default_color = Color("fff6d8")
	_star.modulate.a = 0.0
	_dream.add_child(_star)


func _scene(scene_name: String) -> Node2D:
	var scene := Node2D.new()
	scene.name = scene_name
	scene.visible = false
	_stage.add_child(scene)
	return scene


## The three layers of countryside, each sliding at its own speed.
func _view(parent: Node, at: Vector2) -> void:
	var holder := Node2D.new()
	holder.position = at
	parent.add_child(holder)
	for spec: Array in [["view_far", 7.0], ["view_mid", 46.0], ["view_near", 190.0]]:
		for i in 2:
			var sprite := _picture(spec[0])
			sprite.position.x = i * SCREEN.x
			holder.add_child(sprite)
			_scrolls.append({"node": sprite, "speed": spec[1]})


## Dust turning in the light.
func _dust(parent: Node2D, count: int) -> void:
	for i in count:
		var mote := _block(Rect2((i * 97) % 426, 40 + (i * 53) % 160, 1, 1), Color("fff0c4"))
		parent.add_child(mote)
		_motes.append(mote)


func _vignette() -> TextureRect:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.05, 0.02, 0.1, 0.0), Color(0.05, 0.02, 0.1, 0.6)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 426
	texture.height = 240
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.48)
	texture.fill_to = Vector2(1.05, 0.48)
	var rect := TextureRect.new()
	rect.texture = texture
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _picture(file: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(ART + file + ".png") as Texture2D
	sprite.centered = false
	return sprite


## A picture whose frames lie side by side, one screen wide each.
func _sheet(file: String) -> Sprite2D:
	var sprite := _picture(file)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2.ZERO, SCREEN)
	return sprite


func _quad(points: Array, colour: Color) -> Polygon2D:
	var quad := Polygon2D.new()
	quad.polygon = PackedVector2Array(points)
	quad.color = colour
	return quad


func _block(rect: Rect2, colour: Color) -> ColorRect:
	var block := ColorRect.new()
	block.position = rect.position
	block.size = rect.size
	block.color = colour
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return block
