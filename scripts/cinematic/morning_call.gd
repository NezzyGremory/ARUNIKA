extends CanvasLayer
## The morning after the market. The screen goes black, the clock jumps to five the next morning,
## and Raka wakes: he fell asleep at his desk, the computer still on and running, its light across
## the keyboard. The picture opens like an eye, the camera goes round his room to the screen, then
## the phone on the desk rings, comic-book loud, and his hand finds it. It is Fillya, already waiting
## at the alun-alun for the car-free day.
## It lives under the world, because the market it starts in is gone by then. Started with
## `play(world)`; Esc skips, Space or E goes on. Ends at the alun-alun, where alun_story.gd
## takes over.

const SCREEN := Vector2(426, 240)
const ART := "res://assets/cinematic/"
const SOUND := "res://assets/audio/desa_pendek/"
const UPPER := "res://scenes/areas/raka_house/upper_floor.tscn"
const SQUARE := "res://scenes/areas/alun_alun/aloen_aloen_arunika.tscn"
const BAR := 22.0
const WAKE_HOUR := 5
const BED_X := 74.0
const DONE := &"morning_call_done"
const MIDDLE := Vector2(213, 116)
## Letters a second while somebody speaks, and the least time a line stays up after it is all there.
const TYPE_SPEED := 22.0
const LINGER := 1.6
## Where things lie on the desk shot.
const HEAD_REST := Vector2(96, 138)
const PHONE_REST := Vector2(236, 170)

const TITLE := "Keesokan paginya"
const MURMUR := "Hmm... siapa sih pagi-pagi begini..."
## [who, picture of Fillya (0 plain, 1 smiling, 3 surprised), what is said]
const CALL := [
	["fillya", 0, "Raka! Udah bangun belum?"],
	["raka", -1, "Fil...? Ini jam berapa...?"],
	["fillya", 3, "Jam lima pagi! Aku udah di alun-alun dari tadi, lho."],
	["raka", -1, "Hah? Alun-alun...? Ngapain sepagi ini?"],
	["fillya", 1, "CFD, dong! Katanya mau ikut. Cepetan, nanti keburu rame!"],
	["raka", -1, "...Iya, iya. Tunggu, gue ke sana."],
	["fillya", 1, "Awas ketiduran lagi, ya! Aku tunggu!"],
]

var _skip := false
var _time := 0.0
var _ringing := false
var _shake := 0.0
var _world: Node
var _tweens: Array[Tween] = []

var _stage: Control
var _room: Node2D
var _room_screen: Sprite2D
var _room_flicker: Sprite2D
var _desk: Node2D
var _desk_screen: Sprite2D
var _desk_light: Sprite2D
var _head: Sprite2D
var _head_hair: Sprite2D
var _phone: Sprite2D
var _burst: Node2D
var _noise: Array[Label] = []
var _face_shot: Node2D
var _face: Sprite2D
var _hair: Sprite2D
var _face_light: Sprite2D
var _held: Sprite2D
var _ui: Node2D
var _lids: ColorRect
var _flash: ColorRect
var _cover: ColorRect
var _title: Label
var _banner: PanelContainer
var _banner_text: Label
var _ring: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _music: AudioStreamPlayer
var _bubble: Control
var _portrait: Control


func _ready() -> void:
	layer = 20
	_build()


func _process(delta: float) -> void:
	_time += delta
	if Input.is_action_just_pressed("cancel"):
		_skip = true
	# The code on the screens keeps running, and the screen light never quite holds still.
	var frame := int(_time * 6.0) % 4
	_room_screen.region_rect.position.x = 160.0 * frame
	_desk_screen.region_rect.position.x = 160.0 * frame
	var flicker := 0.5 + 0.5 * sin(_time * 13.0) * sin(_time * 4.7)
	_room_flicker.modulate.a = 0.35 + 0.25 * flicker
	_desk_light.modulate.a = 0.35 + 0.25 * flicker
	var hair_frame := SCREEN.x * (int(_time * 4.0) % 4)
	_head_hair.region_rect.position.x = hair_frame
	_hair.region_rect.position.x = hair_frame
	var breath := roundf(sin(_time * 1.8) * 1.2)
	_head.position.y = HEAD_REST.y + breath
	_head_hair.position.y = HEAD_REST.y + breath
	if _ringing:
		_phone.position = PHONE_REST + (Vector2(2, 1) if int(_time * 22.0) % 2 == 0 else Vector2(-2, -1))
		_burst.visible = int(_time * 10.0) % 2 == 0
		for i in _noise.size():
			_noise[i].visible = int(_time * 5.0 + float(i)) % 2 == 0
	_shake = maxf(0.0, _shake - delta * 14.0)
	_stage.position = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake).round()


## Runs the whole scene. Not to be awaited by anything that is freed with the area.
func play(world: Node) -> void:
	_world = world
	world.call("hold", true)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	await _fade(_cover, 1.0, 0.7)
	_title.text = TITLE + "\n05.00"
	await _fade_label(_title, 1.0, 1.0)
	# Behind the black: his room, five in the morning.
	await world.call("change_area", UPPER, &"Start")
	var clock := world.get_node("WorldTime")
	clock.call("set_time", WAKE_HOUR, 0)
	clock.call("pause")
	player.position.x = BED_X
	for flag: StringName in [&"bell_rung", &"mbg_done", &"bike_at_school"]:
		world.call("clear_flag", flag)
	_tick()
	await _beat(2.4)
	await _fade_label(_title, 0.0, 0.8)

	# 1. Black, then an eye opening: a smear of blue light, the room slowly sharpening.
	_show(_room)
	_view(_room, Vector2(90, 100), 1.7)
	_ambience.play()
	_music.play()
	_fade_music(-13.0, 6.0)
	_lids.visible = true
	_set_lids(0.0, 7.0)
	await _fade(_cover, 0.0, 0.3)
	await _beat(1.2)
	for step: Array in [[0.16, 6.0, 0.9], [0.02, 6.5, 0.55], [0.32, 5.0, 1.1], [0.06, 5.5, 0.6], [0.62, 3.2, 1.2]]:
		await _tween_lids(step[0], step[1], step[2])
		await _beat(0.35)
	# 2. The camera drifts across his room: the window, the books, the board, and the computer.
	_pan(_room, Vector2(90, 100), 1.7, Vector2(190, 100), 1.7, 5.0)
	_tween().tween_method(_lids_open, 0.62, 1.1, 2.4)
	_tween().tween_method(_lids_blur, 3.2, 0.0, 3.0)
	await _beat(5.2)
	_pan(_room, Vector2(190, 100), 1.7, Vector2(290, 124), 2.4, 4.6)
	await _beat(4.8)
	_lids.visible = false
	await _beat(1.6)

	# 3. The phone on the desk lights up and rings, loud, like a page in a comic.
	_phone.region_rect.position.x = 64.0
	_phone.position = PHONE_REST
	await _dissolve(_desk)
	_ringing = true
	_ring.play()
	await _fade_music(-22.0, 0.8)
	_banner_text.text = "Fillya  -  Panggilan masuk"
	_banner.visible = true
	_place_banner()
	_pan(_desk, Vector2(213, 120), 1.0, Vector2(213, 124), 1.08, 9.0)
	await _beat(7.0)
	# 4. The ring dies away on its own and the picture melts into his face.
	_ringing = false
	_phone.position = PHONE_REST
	_burst.visible = false
	for noise in _noise:
		noise.visible = false
	_banner.visible = false
	_ring.stop()
	await _fade_music(-24.0, 1.0)

	# 5. His face, in a white shirt, half asleep, the phone in his fingers.
	await _dissolve(_face_shot)
	await _fade_music(-13.0, 2.5)
	_face_set(1)
	await _beat(1.4)
	await _say("raka", -1, MURMUR)
	_face_set(2)
	await _beat(0.9)
	# He answers.
	_face_light.modulate.a = 0.7
	await _beat(1.0)

	for part: Array in CALL:
		await _say(part[0], part[1], part[2])
	_face_light.modulate.a = 0.0
	await _beat(1.2)

	# 6. The call over, and on to where she is waiting.
	_fade_music(-60.0, 1.6)
	await _fade(_cover, 1.0, 1.2)
	_face_shot.visible = false
	_ambience.stop()
	_music.stop()
	world.call("set_flag", DONE)
	_title.text = "Aloen Aloen Arunika"
	await _fade_label(_title, 1.0, 0.8)
	await _beat(1.2)
	# Let go of him before the square loads: its own scene holds him for Fillya's first words.
	world.call("hold", false)
	clock.call("resume")
	await world.call("change_area", SQUARE, &"FromVillage")
	await _fade_label(_title, 0.0, 0.6)
	await _fade(_cover, 0.0, 1.4)
	queue_free()


# --- the shots ------------------------------------------------------------------

func _show(scene: Node2D) -> void:
	for other: Node2D in [_room, _desk, _face_shot]:
		other.visible = other == scene


func _view(scene: Node2D, focus: Vector2, zoom: float) -> void:
	scene.scale = Vector2(zoom, zoom)
	scene.position = MIDDLE - focus * zoom


func _pan(scene: Node2D, from: Vector2, from_zoom: float, to: Vector2, to_zoom: float, seconds: float) -> void:
	_view(scene, from, from_zoom)
	var move := _tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(scene, "scale", Vector2(to_zoom, to_zoom), seconds)
	move.tween_property(scene, "position", MIDDLE - to * to_zoom, seconds)


## A slow dissolve through black: no jolt, no flash.
func _dissolve(next: Node2D) -> void:
	await _fade(_cover, 1.0, 0.7)
	_show(next)
	await _fade(_cover, 0.0, 0.9)


func _fade_music(db: float, seconds: float) -> void:
	if _skip:
		_music.volume_db = db
		return
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(_music, "volume_db", db, seconds)
	await tween.finished


## A hard cut, hidden in one white frame and a jolt of the picture.
func _flash_cut(next: Node2D, jolt: float) -> void:
	_flash.color.a = 0.9
	_show(next)
	_shake = jolt
	if not _skip:
		var fade := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		fade.tween_property(_flash, "color:a", 0.0, 0.35)


func _set_lids(open: float, blur: float) -> void:
	_lids_open(open)
	_lids_blur(blur)


func _lids_open(value: float) -> void:
	(_lids.material as ShaderMaterial).set_shader_parameter("open", value)


func _lids_blur(value: float) -> void:
	(_lids.material as ShaderMaterial).set_shader_parameter("blur", value)


func _tween_lids(open: float, blur: float, seconds: float) -> void:
	if _skip:
		_set_lids(open, blur)
		return
	var material := _lids.material as ShaderMaterial
	var tween := _tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(material, "shader_parameter/open", open, seconds)
	tween.tween_property(material, "shader_parameter/blur", blur, seconds)
	await tween.finished


func _face_set(frame: int) -> void:
	_face.region_rect.position.x = SCREEN.x * frame


func _tick() -> void:
	var clock := AudioStreamPlayer.new()
	clock.stream = load(SOUND + "clock.wav") as AudioStream
	clock.volume_db = -14.0
	add_child(clock)
	clock.play()


func _tween() -> Tween:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tweens.append(tween)
	return tween


# --- people speak in balloons -------------------------------------------------

## A line in a comic balloon, written out letter by letter, then kept up for as long as it takes to
## read. Space brings the rest of it at once, and then moves on.
func _say(who: String, picture: int, text: String) -> void:
	if _skip:
		return
	_clear_bubble()
	var fillya := who == "fillya"
	var at := Vector2(100, 30) if fillya else Vector2(18, 164)
	var tail := Vector2(310, 112) if fillya else Vector2(150, 150)
	_bubble = _make_bubble(text, at, tail, fillya)
	_ui.add_child(_bubble)
	var label := _bubble.get_node("Panel/Text") as Label
	if fillya:
		_show_portrait(picture)
	var letters := 0.0
	var waited := 0.0
	while not _skip:
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		if letters < text.length():
			letters += dt * TYPE_SPEED
			label.visible_characters = int(letters)
			if Input.is_action_just_pressed("dialogue_advance"):
				letters = text.length()
				label.visible_characters = -1
		else:
			label.visible_characters = -1
			waited += dt
			if waited > 0.5 and Input.is_action_just_pressed("dialogue_advance"):
				break
			if waited > LINGER + float(text.length()) * 0.05:
				break
	_clear_bubble()


func _clear_bubble() -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if _portrait:
		_portrait.visible = false


func _make_bubble(text: String, at: Vector2, tail: Vector2, loud: bool) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.name = "Panel"
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fbf8ee")
	style.set_border_width_all(2)
	style.border_color = PixelStyle.INK
	style.set_corner_radius_all(3 if loud else 7)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.position = at
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := PixelStyle.text(Label.new(), PixelStyle.INK, false)
	label.name = "Text"
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(176, 0)
	label.visible_characters = 0
	panel.add_child(label)
	# The tail: a black triangle behind a cream one, from the balloon's edge toward who speaks.
	var lines := ceilf(float(text.length()) / 30.0)
	var size := Vector2(192, 14.0 + 11.0 * lines)
	var base := Vector2(clampf(tail.x, at.x + 20.0, at.x + size.x - 20.0), at.y + size.y - 1.0)
	var ink := Polygon2D.new()
	ink.polygon = PackedVector2Array([base + Vector2(-9, -2), base + Vector2(10, -2), tail + Vector2(0, 1)])
	ink.color = PixelStyle.INK
	holder.add_child(ink)
	var cream := Polygon2D.new()
	cream.polygon = PackedVector2Array([base + Vector2(-6, -1), base + Vector2(7, -1), tail])
	cream.color = Color("fbf8ee")
	holder.add_child(cream)
	holder.add_child(panel)
	return holder


func _show_portrait(frame: int) -> void:
	var picture := _portrait.get_node("Picture") as TextureRect
	(picture.texture as AtlasTexture).region = Rect2(frame * 72, 0, 72, 72)
	_portrait.visible = true


func _place_banner() -> void:
	await get_tree().process_frame
	_banner.position = Vector2((SCREEN.x - _banner.size.x) / 2.0, BAR + 4.0)


func _beat(seconds: float) -> void:
	var waited := 0.0
	while waited < seconds and not _skip:
		await get_tree().physics_frame
		waited += get_physics_process_delta_time()


func _fade(rect: ColorRect, alpha: float, seconds: float) -> void:
	if _skip:
		rect.color.a = alpha
		return
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(rect, "color:a", alpha, seconds)
	await tween.finished


func _fade_label(label: Label, alpha: float, seconds: float) -> void:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(label, "modulate:a", alpha, seconds)
	await tween.finished


# --- building the picture ---------------------------------------------------

func _build() -> void:
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.size = SCREEN
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	var clip := Control.new()
	clip.size = SCREEN
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(clip)

	# His room, wide: the desk, the screen's light and the code running.
	_room = _scene(clip, "Room")
	_room.add_child(_picture("bangun_kamar"))
	_room_screen = _strip("bangun_layar", Vector2(160, 110))
	_room_screen.position = Vector2(270, 88)
	_room_screen.scale = Vector2(0.475, 0.418)
	_room.add_child(_room_screen)
	_room_flicker = _lamp(Vector2(310, 130), 150.0, Color(0.3, 0.55, 0.75))
	_room.add_child(_room_flicker)

	# The desk, close: his head on the desk, the phone beside it, the keyboard lit.
	_desk = _scene(clip, "Desk")
	_desk.add_child(_picture("bangun_meja"))
	_desk_screen = _strip("bangun_layar", Vector2(160, 110))
	_desk_screen.position = Vector2(250, 20)
	_desk_screen.scale = Vector2(1.1375, 1.109)
	_desk.add_child(_desk_screen)
	_head = _strip("closeup_raka_kaos", SCREEN)
	_head.centered = true
	_head.rotation_degrees = 90.0
	_head.position = HEAD_REST
	_desk.add_child(_head)
	_head_hair = _strip("closeup_hair", SCREEN)
	_head_hair.centered = true
	_head_hair.rotation_degrees = 90.0
	_head_hair.position = HEAD_REST
	_desk.add_child(_head_hair)
	_phone = _strip("bangun_hp", Vector2(64, 40))
	_phone.position = PHONE_REST
	_desk.add_child(_phone)
	_desk_light = _lamp(Vector2(330, 120), 230.0, Color(0.3, 0.55, 0.75))
	_desk.add_child(_desk_light)
	_build_burst()

	# His face, half asleep, and the phone in his hand.
	_face_shot = _scene(clip, "Face")
	_face_shot.add_child(_quad([Vector2(0, 0), Vector2(426, 0), Vector2(426, 240), Vector2(0, 240)], Color("1a2150")))
	_face_shot.add_child(_quad([Vector2(250, 0), Vector2(426, 0), Vector2(426, 240), Vector2(150, 240)], Color("232c66")))
	_face = _strip("closeup_raka_kaos", SCREEN)
	_face.position = Vector2(-30, 0)
	_face_shot.add_child(_face)
	_hair = _strip("closeup_hair", SCREEN)
	_hair.position = Vector2(-30, 0)
	_face_shot.add_child(_hair)
	_held = _picture("bangun_hp_pegang")
	_held.position = Vector2(282, 52)
	_face_shot.add_child(_held)
	_face_light = _lamp(Vector2(300, 120), 190.0, Color(0.3, 0.6, 0.85))
	_face_light.modulate.a = 0.0
	_face_shot.add_child(_face_light)

	_ui = Node2D.new()
	_ui.name = "Balloons"
	_stage.add_child(_ui)
	_build_portrait()
	_build_banner()

	_lids = ColorRect.new()
	_lids.size = SCREEN
	_lids.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := ShaderMaterial.new()
	shader.shader = load("res://shaders/lighting/eyelids.gdshader") as Shader
	_lids.material = shader
	_lids.visible = false
	add_child(_lids)
	_flash = _block(Rect2(Vector2.ZERO, SCREEN), Color(1, 1, 1, 0))
	add_child(_flash)
	_cover = _block(Rect2(Vector2.ZERO, SCREEN), Color(0, 0, 0, 0))
	add_child(_cover)
	add_child(_block(Rect2(0, 0, SCREEN.x, BAR), Color.BLACK))
	add_child(_block(Rect2(0, SCREEN.y - BAR, SCREEN.x, BAR), Color.BLACK))
	_title = PixelStyle.text(Label.new(), PixelStyle.CREAM)
	_title.position = Vector2(0, 92)
	_title.size = Vector2(SCREEN.x, 50)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.modulate.a = 0.0
	add_child(_title)
	var hint := PixelStyle.text(Label.new(), Color("9a93a8"))
	hint.text = "Spasi: lanjut   Esc: lewati"
	hint.position = Vector2(200, 5)
	hint.size = Vector2(220, 12)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(hint)
	_ring = AudioStreamPlayer.new()
	_ring.stream = _ringtone()
	_ring.volume_db = -7.0
	add_child(_ring)
	_ambience = AudioStreamPlayer.new()
	var wav := (load(SOUND + "morning.wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = int(wav.get_length() * wav.mix_rate)
	_ambience.stream = wav
	_ambience.volume_db = -24.0
	add_child(_ambience)
	_music = AudioStreamPlayer.new()
	var calm := (load(SOUND + "music_syahdu.wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	calm.loop_mode = AudioStreamWAV.LOOP_FORWARD
	calm.loop_end = int(calm.get_length() * calm.mix_rate)
	_music.stream = calm
	_music.volume_db = -60.0
	add_child(_music)
	_room.visible = false
	_desk.visible = false
	_face_shot.visible = false


## Speed lines round the phone, and the sound of it written large, as a comic would.
func _build_burst() -> void:
	_burst = Node2D.new()
	_burst.name = "Burst"
	_burst.position = PHONE_REST + Vector2(32, 20)
	_burst.visible = false
	_desk.add_child(_burst)
	for i in 14:
		var angle := TAU * float(i) / 14.0 + 0.1
		var spoke := Line2D.new()
		spoke.width = 2.0
		spoke.default_color = Color("fff6c8") if i % 2 == 0 else Color("7fd8ff")
		var near := 40.0 + float((i * 7) % 5) * 3.0
		var out := near + 18.0 + float((i * 5) % 4) * 4.0
		spoke.points = PackedVector2Array([Vector2(cos(angle), sin(angle)) * near, Vector2(cos(angle), sin(angle)) * out])
		_burst.add_child(spoke)
	for spec: Array in [["DRRRT!", Vector2(246, 120), -7.0, 2.4], ["KRIIING!", Vector2(262, 76), 6.0, 2.0]]:
		var noise := PixelStyle.text(Label.new(), Color("ffe066"), false)
		noise.text = spec[0]
		noise.add_theme_color_override("font_outline_color", PixelStyle.INK)
		noise.add_theme_constant_override("outline_size", 4)
		noise.position = spec[1]
		noise.rotation_degrees = spec[2]
		noise.scale = Vector2(spec[3], spec[3])
		noise.visible = false
		_desk.add_child(noise)
		_noise.append(noise)


func _build_portrait() -> void:
	_portrait = Control.new()
	_portrait.name = "Portrait"
	_portrait.visible = false
	_portrait.position = Vector2(14, 28)
	_ui.add_child(_portrait)
	var back := ColorRect.new()
	back.color = PixelStyle.INK
	back.position = Vector2(-2, -2)
	back.size = Vector2(80, 80)
	_portrait.add_child(back)
	var cell := AtlasTexture.new()
	cell.atlas = load("res://assets/characters/fillya/exports/fillya_potret.png") as Texture2D
	cell.region = Rect2(0, 0, 72, 72)
	var picture := PixelStyle.picture(cell, Rect2(2, 2, 72, 72))
	picture.name = "Picture"
	_portrait.add_child(picture)
	var plate := ColorRect.new()
	plate.color = PixelStyle.GOLD
	plate.position = Vector2(-2, 78)
	plate.size = Vector2(80, 13)
	_portrait.add_child(plate)
	var tag := PixelStyle.text(Label.new(), PixelStyle.INK, false)
	tag.text = "Fillya"
	tag.position = Vector2(-2, 79)
	tag.size = Vector2(80, 12)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_portrait.add_child(tag)


func _build_banner() -> void:
	_banner = PanelContainer.new()
	_banner.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(8, 3, 8, 4)))
	_banner.visible = false
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_text = PixelStyle.text(Label.new())
	_banner_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_child(_banner_text)
	add_child(_banner)


# --- small pieces -------------------------------------------------------------

## A tone of beeps, made here: two short pairs and a pause, looping.
func _ringtone() -> AudioStreamWAV:
	var rate := 22050
	var pattern := [[1175.0, 0.11], [0.0, 0.07], [1568.0, 0.11], [0.0, 0.07], [1175.0, 0.11], [0.0, 0.07], [1568.0, 0.11], [0.0, 0.8]]
	var total := 0
	for part: Array in pattern:
		total += int(rate * float(part[1]))
	var data := PackedByteArray()
	data.resize(total * 2)
	var at := 0
	for part: Array in pattern:
		var count := int(rate * float(part[1]))
		for i in count:
			var value := 0.0
			if float(part[0]) > 0.0:
				var envelope := minf(1.0, minf(float(i) / 200.0, float(count - i) / 300.0))
				value = sin(TAU * float(part[0]) * float(i) / float(rate)) * 0.32 * envelope
			data.encode_s16(at * 2, int(value * 32767.0))
			at += 1
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = total
	return stream


## A soft round light, added over the picture.
func _lamp(centre: Vector2, radius: float, colour: Color) -> Sprite2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([Color(colour, 1.0), Color(colour, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 128
	texture.height = 128
	var lamp := Sprite2D.new()
	lamp.texture = texture
	lamp.position = centre
	lamp.scale = Vector2(radius, radius) / 64.0
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lamp.material = add
	return lamp


func _scene(parent: Node, scene_name: String) -> Node2D:
	var scene := Node2D.new()
	scene.name = scene_name
	parent.add_child(scene)
	return scene


func _picture(file: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(ART + file + ".png") as Texture2D
	sprite.centered = false
	return sprite


## A picture of frames side by side: the sprite shows one, region_rect.position.x moves along.
func _strip(file: String, cell: Vector2) -> Sprite2D:
	var sprite := _picture(file)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2.ZERO, cell)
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
