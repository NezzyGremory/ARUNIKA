extends Node2D
## Up the misty slope with Fillya, who is afraid; Raka only walks. They find nothing, say so, and
## then the air tears open and Murkala steps out, takes Fillya and is gone. Raka breaks
## down, and the air tears open again and drags him in. Runs once,
## when the slope is entered with "mbah_done" and not yet "kabut_done". Ends there for now.

const START := &"mbah_done"
const DONE := &"kabut_done"
const BEYOND := "res://scenes/areas/fantasi/hutan_fantasi.tscn"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const SHEET := preload("res://assets/characters/murkala/exports/murkala.png")
const EFFECTS := "res://assets/effects/particlefx/%s.png"
const SHEET_EFFECT := preload("res://scripts/world/sheet_effect.gd")
const THUNDER: Array[AudioStream] = [
	preload("res://assets/audio/murkala/petir_0.wav"),
	preload("res://assets/audio/murkala/petir_1.wav"),
	preload("res://assets/audio/murkala/petir_2.wav"),
]
const ACTING := {
	"raka_frames": preload("res://resources/characters/raka_adegan_frames.tres"),
	"raka_santai_frames": preload("res://resources/characters/raka_adegan_santai_frames.tres"),
}
const FLOOR := 192.0
const FRAME := Vector2i(100, 124)
## How big Murkala stands against his picture.
const BODY := 0.85
const TALK_AT := 650.0
const STOP_AT := 1500.0
const BEHIND := 30.0
const SLACK := 7.0
const HURRY := 70.0
const KNEEL := {
	"raka_frames": preload("res://assets/characters/raka/exports/raka_lutut_sheet.png"),
	"raka_santai_frames": preload("res://assets/characters/raka/exports/raka_lutut_santai_sheet.png"),
}

const WORRY := [
	"fillya | scared | Rak... kabutnya makin tebal. Aku nggak bisa lihat jalan di depan.",
	"raka | | Jalan aja terus. Tinggal ikuti setapaknya.",
	"fillya | scared | Kamu kok santai banget sih? Dari tadi rasanya ada yang ngeliatin kita.",
	"raka | | Paling cuma burung gagak, Fil. Ayo.",
]
const NOTHING := [
	"pause | 1.0",
	"raka | | ...",
	"raka | | Sudah sejauh ini, dan nggak ada tanda-tanda apa pun.",
	"raka_batin | | Kenapa kayak hutan basah biasa? Mana makhluknya?",
	"raka | | Jangan-jangan... Mbah Surya cuma ngarang cerita?",
	"fillya | confused | Jangan ngomong gitu, Rak. Kita udah naik jauh banget...",
	"pause | 0.8",
]
const SHOCK := [
	"fillya | surprised | Rak... itu apa?!",
]
const SCREAM := [
	"fillya | scared | KYAAAA! RAKAAA! TOLONG!!",
	"raka | | FILLYA!!",
]
const GRIEF := [
	"raka | | ...Aku yang ngajak dia ke sini.",
	"raka | | Ini salahku. Semuanya salahku!",
]

var running := false

var _world: Node
var _player: Player
var _fillya: Node2D
var _dialogue: Node
var _checked := false
var _following := false
var _moving := false
var _talked := false
var _own_frames: SpriteFrames
var _murkala: Sprite2D
var _frame := 0.0
var _light: PointLight2D
var _float := 0.0
var _lunge := false
var _body: Node2D
var _glow: Node2D
var _layer: CanvasLayer
var _veil: ColorRect
## Where Raka's picture sits on him, to put it back after the tear has pulled it about.
var _sprite_y := 0.0
var _thunder := AudioStreamPlayer.new()


func _process(delta: float) -> void:
	if not _checked:
		_world = get_tree().get_first_node_in_group(&"world")
		_player = get_tree().get_first_node_in_group(&"player") as Player
		if _world == null or _player == null or bool(_world.get("is_transitioning")):
			return
		_checked = true
		if _world.call("has_flag", START) and not _world.call("has_flag", DONE):
			_begin()
		return
	if _light:
		_light.energy = _body.open * (1.5 + 0.5 * sin(_float * 11.0) + 0.3 * sin(_float * 23.0))
		_light.position = _body.position
		_float += delta
	if _murkala and _murkala.visible:
		_float += delta
		_murkala.offset.y = -FRAME.y - (0.0 if _lunge else 2.5 * (0.5 + 0.5 * sin(_float * 2.0)))
		for eye in _murkala.get_children():
			if eye.name.begins_with("Mata"):
				(eye as Sprite2D).modulate.a = 0.7 + 0.3 * sin(_float * 9.0 + eye.get_index())
				var side := -1.0 if eye.name.ends_with("-1") else 1.0
				eye.position.x = (side * 3.0 - 6.0) * (-1.0 if _murkala.flip_h else 1.0) + (5.0 if _lunge else 0.0) * (-1.0 if _murkala.flip_h else 1.0)
		_frame += delta * (12.0 if _lunge else 10.0)
		var first := 8 if _lunge else 0
		var count := 4 if _lunge else 8
		_murkala.region_rect = Rect2(Vector2i((first + int(_frame) % count) * FRAME.x, 0), FRAME)
	if not _following or running:
		return
	if not _talked and _player.position.x >= TALK_AT:
		_talked = true
		_worry()
		return
	if _player.position.x >= STOP_AT:
		_encounter()
		return
	if _dialogue.call("is_playing"):
		return
	_follow(delta)


func _begin() -> void:
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(_player.position.x - BEHIND, FLOOR)
	_fillya.call("direct", true)
	var talk := _fillya.get_node_or_null("Talk") as Interactable
	if talk:
		talk.enabled = false
	_dialogue = Node.new()
	_dialogue.name = "Dialogue"
	_dialogue.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	add_child(_dialogue)
	_dialogue.set("speakers", {"fillya": {"name": "Fillya", "node": _fillya, "bust": true}})
	_thunder.bus = &"Master"
	_thunder.volume_db = -4.0
	add_child(_thunder)
	_following = true


## She keeps a little behind him, and runs if he gets far ahead.
func _follow(delta: float) -> void:
	var target := _player.position.x - _player.facing * BEHIND
	var gap := target - _fillya.position.x
	if absf(gap) > (SLACK if _moving else SLACK * 2.5):
		_moving = true
	elif absf(gap) < 1.0:
		_moving = false
	if _moving:
		var running_now := absf(gap) > HURRY
		var pace := 108.0 if running_now else clampf(absf(gap) * 3.0, 34.0, 62.0)
		_fillya.position.x = move_toward(_fillya.position.x, target, pace * delta)
		_fillya.call("face", _fillya.position.x + signf(gap))
		var sprite := _fillya.get_node("Sprite") as AnimatedSprite2D
		if running_now and sprite.sprite_frames.has_animation(&"run"):
			_fillya.call("act", &"run")
		else:
			_fillya.call("act", &"walk", pace / 42.0)
	else:
		_fillya.call("face", _player.position.x)
		_fillya.call("act", &"idle")


func _worry() -> void:
	_world.call("hold", true)
	_fillya.call("face", _player.position.x)
	_fillya.call("act", &"idle")
	await _say(WORRY)
	_world.call("hold", false)


func _say(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _encounter() -> void:
	running = true
	_world.call("hold", true)
	_fillya.call("direct", true)
	_act_out(true)
	_fillya.call("face", _player.position.x)
	_fillya.call("act", &"scared")
	await _say(NOTHING)
	# She steps up beside him, close, looking about.
	_fillya.call("go_to", _player.position.x + 26.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	var here := _player.position.x
	var gate := here + 150.0
	_build_effects(gate)
	_look(gate - here, 0.9)
	await _wait(0.9)
	# The air goes dark and turns, and a tear opens in it.
	_sound(0)
	_shake(0.6, 2.0)
	_fx("smoke", _body.position + Vector2(0, 30), 1.2, false)
	await _wait(0.8)
	_fx("spark", _body.position, 2.2)
	await _tween_open(1.0, 1.0)
	_fx("explosion", _body.position, 0.9)
	_startle()
	_fillya.call("act", &"scared")
	await _wait(0.5)
	await _say(SHOCK)
	# Murkala steps out of it, black and crimson, lightning crawling off him.
	_murkala.visible = true
	_murkala.modulate.a = 0.0
	var rise := create_tween().set_parallel()
	rise.tween_property(_murkala, "modulate:a", 1.0, 0.7)
	rise.tween_property(_murkala, "scale:y", BODY, 0.9).from(BODY * 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_flash(Color(0.8, 0.1, 0.2, 0.55), 0.5)
	_fx("explosion", Vector2(gate, FLOOR - 40.0), 1.1)
	_fx("smoke", Vector2(gate, FLOOR - 10.0), 1.4)
	_sound(1)
	_shake(0.7, 2.5)
	for i in 3:
		_bolt(Vector2(gate, FLOOR - 94.0), Vector2(gate + randf_range(-70.0, 70.0), FLOOR))
		await _wait(0.18)
	if rise.is_running():
		await rise.finished
	await _wait(0.8)
	# In a blink: he is on her, and the two of them are going.
	_lunge = true
	_murkala.flip_h = true
	_sound(2)
	_flash(Color(0.95, 0.9, 1.0, 0.85), 0.25)
	_bolt(Vector2(gate, FLOOR - 50.0), Vector2(_fillya.position.x, FLOOR - 30.0))
	_fx("spark", Vector2(_fillya.position.x, FLOOR - 30.0), 1.8)
	var dash := create_tween()
	dash.tween_property(_murkala, "position:x", _fillya.position.x + 14.0 - FRAME.x / 2.0 * 0.0, 0.14)
	await dash.finished
	_fillya.call("act", &"scared")
	var carry := create_tween().set_parallel()
	carry.tween_property(_fillya, "position:y", FLOOR - 16.0, 0.25)
	carry.tween_property(_fillya, "position:x", _fillya.position.x + 34.0, 0.5)
	carry.tween_property(_murkala, "position:x", _murkala.position.x + 34.0, 0.5)
	await _say(SCREAM)
	if carry.is_running():
		await carry.finished
	_flash(Color(0.05, 0.0, 0.08, 0.9), 0.4)
	_sound(1)
	_shake(0.5, 3.0)
	_burst(_fillya.position + Vector2(0, -20))
	_fx("explosion", _fillya.position + Vector2(0, -28), 2.0)
	_fx("smoke", _fillya.position + Vector2(0, -10), 2.4, false)
	_murkala.visible = false
	_fillya.visible = false
	_fillya.queue_free()
	await _tween_open(0.0, 0.5)
	_aura(false)
	await _wait(1.1)
	# He starts after them and there is only mist.
	await _world.call("walk_player", _player.position.x + 22.0, 90.0)
	_raka_acts(&"melongo")
	await _wait(0.9)
	await _kneel()
	await _say(GRIEF)
	await _taken()
	await _end()


## He is thrown back: a jolt up, a stagger away from it with the head snapping back, the
## whole picture punched in for a moment and the light going white.
func _startle() -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var camera := _player.get_node("Camera2D") as Camera2D
	_raka_acts(&"kaget")
	_flash(Color(1.0, 0.95, 1.0, 0.8), 0.35)
	_shake(0.9, 3.5)
	var zoom := camera.zoom
	var punch := create_tween()
	punch.tween_property(camera, "zoom", zoom * 1.14, 0.12).set_ease(Tween.EASE_OUT)
	punch.tween_property(camera, "zoom", zoom, 1.1).set_trans(Tween.TRANS_SINE)
	var hop := create_tween()
	hop.tween_property(sprite, "position:y", sprite.position.y - 7.0, 0.1).set_ease(Tween.EASE_OUT)
	hop.parallel().tween_property(sprite, "scale", Vector2(0.88, 1.14), 0.1)
	hop.tween_property(sprite, "position:y", sprite.position.y, 0.18).set_ease(Tween.EASE_IN)
	hop.parallel().tween_property(sprite, "scale", Vector2(1.12, 0.9), 0.18)
	hop.tween_property(sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var back := create_tween()
	back.tween_property(_player, "position:x", _player.position.x - 16.0, 0.34).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	var lean := create_tween()
	lean.tween_property(sprite, "rotation", -0.16, 0.12)
	lean.tween_property(sprite, "rotation", 0.0, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Lends Raka the frames he acts with in the clothes he wears, and gives them back.
func _act_out(on: bool) -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	if on and _own_frames == null:
		_own_frames = sprite.sprite_frames
		var outfit := _own_frames.resource_path.get_file().get_basename()
		var acting := (ACTING.get(outfit, _own_frames) as SpriteFrames).duplicate() as SpriteFrames
		if KNEEL.has(outfit):
			_add_kneel(acting, KNEEL[outfit])
		sprite.sprite_frames = acting
	elif not on and _own_frames:
		sprite.sprite_frames = _own_frames
		_own_frames = null
	sprite.play(&"idle")


## His kneeling comes on a strip of its own: three frames down, four of him slumped.
func _add_kneel(frames: SpriteFrames, strip: Texture2D) -> void:
	for animation in [[&"turun", 0, 3, 9.0, false], [&"lutut", 3, 4, 2.6, true]]:
		frames.add_animation(animation[0])
		frames.set_animation_speed(animation[0], animation[3])
		frames.set_animation_loop(animation[0], animation[4])
		for i in animation[2]:
			var cut := AtlasTexture.new()
			cut.atlas = strip
			cut.region = Rect2((animation[1] + i) * 48, 0, 48, 64)
			frames.add_frame(animation[0], cut)


func _raka_acts(animation: StringName) -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	if sprite.sprite_frames.has_animation(animation):
		sprite.play(animation)


func _kneel() -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_shake(0.3, 1.5)
	sprite.play(&"turun")
	create_tween().tween_property(_player.get_node("Camera2D"), "offset:y", 10.0, 1.2).set_trans(Tween.TRANS_SINE)
	await sprite.animation_finished
	sprite.play(&"lutut")
	await _wait(1.4)


func _look(shift: float, seconds: float) -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	create_tween().tween_property(camera, "offset:x", shift * 0.6, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _shake(seconds: float, strength: float) -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	var base := camera.offset
	var shake := create_tween()
	var steps := int(seconds / 0.05)
	for i in steps:
		var fade := 1.0 - float(i) / steps
		shake.tween_property(camera, "offset", base + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade, 0.05)
	shake.tween_property(camera, "offset", base, 0.05)


func _sound(index: int) -> void:
	_thunder.stream = THUNDER[index % THUNDER.size()]
	_thunder.play()


## A sheet effect from assets/effects/particlefx, placed in the world.
func _sheet(file: String, grid: Vector2, frames: int, size: float, at: Vector2, loop: bool, additive: bool, slit: bool = false) -> Node2D:
	var node := Sprite2D.new()
	node.texture = load(EFFECTS % file)
	node.set_script(SHEET_EFFECT)
	node.set("columns", int(grid.x))
	node.set("rows", int(grid.y))
	node.set("count", frames)
	node.set("full", size)
	node.set("loop", loop)
	node.set("additive", additive)
	node.set("slit", slit)
	node.set("free_when_done", not loop)
	node.position = at
	node.z_index = 3
	add_child(node)
	return node


## The effects, made when the portal is about to open and left in place after.
func _build_effects(gate: float) -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 14
	add_child(_layer)
	_veil = ColorRect.new()
	_veil.size = Vector2(426, 240)
	_veil.color = Color(1, 1, 1, 0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_veil)
	_body = _sheet("dimensional-rift-red-sheet", Vector2(9, 8), 72, 0.42, Vector2(gate + 30.0, FLOOR - 62.0), true, false, true)
	_body.name = "Portal"
	_body.set("open", 0.0)
	_glow = _body
	_light = PointLight2D.new()
	_light.name = "Cahaya"
	var spill := GradientTexture2D.new()
	spill.gradient = Gradient.new()
	spill.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	spill.fill = GradientTexture2D.FILL_RADIAL
	spill.fill_from = Vector2(0.5, 0.5)
	spill.fill_to = Vector2(1.0, 0.5)
	spill.width = 256
	spill.height = 256
	_light.texture = spill
	_light.color = Color(1.0, 0.15, 0.3)
	_light.energy = 0.0
	_light.texture_scale = 1.6
	_light.position = _body.position
	add_child(_light)
	_murkala = Sprite2D.new()
	_murkala.name = "Murkala"
	_murkala.texture = SHEET
	_murkala.region_enabled = true
	_murkala.region_rect = Rect2(Vector2.ZERO, FRAME)
	_murkala.centered = false
	_murkala.scale = Vector2.ONE * BODY
	_murkala.offset = Vector2(-FRAME.x / 2.0, -FRAME.y)
	_murkala.position = Vector2(gate, FLOOR)
	_murkala.z_index = 2
	_murkala.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_murkala.visible = false
	add_child(_murkala)
	for side in [-1.0, 1.0]:
		var eye := Sprite2D.new()
		eye.name = "Mata%d" % int(side)
		var gradient := GradientTexture2D.new()
		gradient.gradient = Gradient.new()
		gradient.gradient.colors = PackedColorArray([Color(1.0, 0.25, 0.35, 1.0), Color(1.0, 0.1, 0.2, 0.0)])
		gradient.fill = GradientTexture2D.FILL_RADIAL
		gradient.fill_from = Vector2(0.5, 0.5)
		gradient.fill_to = Vector2(1.0, 0.5)
		gradient.width = 9
		gradient.height = 9
		eye.texture = gradient
		eye.position = Vector2(side * 3.0 - 6.0, 15.0 - FRAME.y)
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		eye.material = add
		_murkala.add_child(eye)
	_aura(true)


func _tween_open(to: float, seconds: float) -> void:
	var open := create_tween().set_parallel()
	open.tween_property(_body, "open", to, seconds)
	open.tween_property(_glow, "open", to, seconds)
	await open.finished


## Black and red smoke coming off him, while he is there.
func _aura(on: bool) -> void:
	var old := _murkala.get_node_or_null("Aura")
	if old:
		old.queue_free()
	if not on:
		return
	var holder := Node2D.new()
	holder.name = "Aura"
	holder.show_behind_parent = true
	_murkala.add_child(holder)
	holder.position = Vector2(0, -FRAME.y / 2.0)
	# Low fog he stands in, rolling out across the ground in both directions.
	_smoke(holder, Vector2(0, FRAME.y / 2.0 - 4.0), Vector2(60, 5), 44, 4.2, Vector2(0, 0), 14.0, Vector2(0.9, 2.0), Color(0.2, 0.12, 0.34, 0.4), false, 180.0)
	_smoke(holder, Vector2(0, FRAME.y / 2.0 - 8.0), Vector2(46, 6), 28, 3.4, Vector2(0, -3), 9.0, Vector2(0.7, 1.5), Color(0.05, 0.03, 0.1, 0.5), false, 180.0)
	# Dark smoke rising off the shoulders and the hem, and a long drag of it trailing back.
	_smoke(holder, Vector2(0, 10.0), Vector2(26, 34), 30, 2.8, Vector2(0, -9), 12.0, Vector2(0.5, 1.5), Color(0.04, 0.02, 0.08, 0.55), false, 25.0)
	_smoke(holder, Vector2(-30.0, 30.0), Vector2(8, 28), 22, 2.6, Vector2(-14, -4), 9.0, Vector2(0.4, 1.3), Color(0.12, 0.06, 0.22, 0.45), false, 20.0)
	# Red glow in the smoke and the odd ember going up.
	_smoke(holder, Vector2(0, 14.0), Vector2(24, 30), 26, 2.2, Vector2(0, -12), 10.0, Vector2(0.35, 1.0), Color(0.95, 0.08, 0.22, 0.2), true, 30.0)
	_smoke(holder, Vector2(0, 6.0), Vector2(22, 36), 18, 1.6, Vector2(0, -18), 14.0, Vector2(0.1, 0.22), Color(1.0, 0.35, 0.4, 0.9), true, 40.0)


## A soft round puff to build smoke from.
func _puff() -> Texture2D:
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	soft.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 48
	soft.height = 48
	return soft


## One layer of smoke: it fades in, swells as it climbs and thins out, turning slowly. It stays
## where it was made, so it is left behind by whatever moves.
func _smoke(parent: Node, at: Vector2, extents: Vector2, amount: int, life: float, drift: Vector2, speed: float, size: Vector2, colour: Color, glow: bool, spread: float, one_shot: bool = false) -> CPUParticles2D:
	var smoke := CPUParticles2D.new()
	smoke.texture = _puff()
	smoke.position = at
	smoke.amount = amount
	smoke.lifetime = life
	smoke.local_coords = false
	smoke.one_shot = one_shot
	smoke.explosiveness = 0.9 if one_shot else 0.0
	smoke.randomness = 0.8
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	smoke.emission_rect_extents = extents
	smoke.direction = Vector2(0, -1)
	smoke.spread = spread
	smoke.gravity = drift
	smoke.initial_velocity_min = speed * 0.3
	smoke.initial_velocity_max = speed
	smoke.angular_velocity_min = -25.0
	smoke.angular_velocity_max = 25.0
	smoke.scale_amount_min = size.x
	smoke.scale_amount_max = size.y
	var swell := Curve.new()
	swell.add_point(Vector2(0.0, 0.45))
	swell.add_point(Vector2(0.55, 1.0))
	swell.add_point(Vector2(1.0, 1.25))
	smoke.scale_amount_curve = swell
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(colour, 0.0), colour, Color(colour, colour.a * 0.55), Color(colour, 0.0)])
	smoke.color_ramp = ramp
	if glow:
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		smoke.material = add
	parent.add_child(smoke)
	smoke.emitting = true
	return smoke


## One of the shader effects of addons/vfx_2d (VFX 2D Free, CC BY 4.0), in Murkala's colours.
func _fx(effect: String, at: Vector2, scale: float = 1.0, crimson: bool = true) -> void:
	var options := {
		"size": Vector2(128, 128) * scale * 0.5,
		"color_core": Color(1.0, 0.85, 0.95) if crimson else Color(0.9, 0.85, 1.0),
		"color_mid": Color(0.95, 0.1, 0.28) if crimson else Color(0.55, 0.35, 0.95),
		"color_edge": Color(0.16, 0.02, 0.14) if crimson else Color(0.08, 0.04, 0.2),
		"pixel_size": 1,
	}
	var node := VFX2D.spawn(self, effect, at, options)
	node.z_index = 7


## Black and red smoke thrown out where something goes.
func _burst(at: Vector2) -> void:
	for red in [false, true]:
		var puff := CPUParticles2D.new()
		puff.one_shot = true
		puff.explosiveness = 1.0
		puff.amount = 60
		puff.lifetime = 1.2
		puff.spread = 180.0
		puff.initial_velocity_min = 20.0
		puff.initial_velocity_max = 70.0
		puff.gravity = Vector2(0, -10)
		puff.scale_amount_min = 1.5
		puff.scale_amount_max = 4.0
		puff.color = Color(0.9, 0.1, 0.25, 0.8) if red else Color(0.08, 0.04, 0.14, 0.9)
		puff.position = at
		puff.z_index = 5
		if red:
			var add := CanvasItemMaterial.new()
			add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			puff.material = add
		add_child(puff)
		puff.emitting = true
		get_tree().create_timer(2.0).timeout.connect(puff.queue_free)


func _flash(colour: Color, seconds: float) -> void:
	_veil.color = colour
	create_tween().tween_property(_veil, "color:a", 0.0, seconds)


## A crooked bolt from one point to another, red around white, gone in a moment.
func _bolt(from: Vector2, to: Vector2, thick: float = 1.0) -> void:
	for pass_index in 2:
		var line := Line2D.new()
		var points := PackedVector2Array()
		var steps := 9
		for i in steps + 1:
			var f := float(i) / steps
			var kink := Vector2(randf_range(-7, 7), randf_range(-5, 5)) if i > 0 and i < steps else Vector2.ZERO
			points.append(from.lerp(to, f) + kink)
		line.points = points
		line.width = (3.0 if pass_index == 0 else 1.0) * thick
		line.default_color = Color(0.95, 0.1, 0.25, 0.8) if pass_index == 0 else Color(1.0, 0.95, 1.0)
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		line.material = add
		line.z_index = 6
		add_child(line)
		var fade := create_tween()
		fade.tween_property(line, "modulate:a", 0.0, 0.22)
		fade.tween_callback(line.queue_free)


## The keris, flung to the ground ahead of him.
## With nothing to warn him the air tears open and takes him: dragged along the ground and up
## into it, stretched thin as he goes, and where he was there is only a burst of smoke.
func _taken() -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_sprite_y = sprite.position.y
	var camera := _player.get_node("Camera2D") as Camera2D
	create_tween().tween_property(camera, "offset:y", 0.0, 0.5)
	var holder := Node2D.new()
	holder.position = _body.position
	holder.z_index = 4
	add_child(holder)
	var inward := _smoke(holder, Vector2.ZERO, Vector2(34, 54), 46, 1.7, Vector2.ZERO, 6.0, Vector2(0.4, 1.1), Color(0.3, 0.12, 0.45, 0.4), false, 180.0)
	inward.radial_accel_min = -42.0
	inward.radial_accel_max = -26.0
	inward.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	inward.emission_sphere_radius = 46.0
	_smoke(holder, Vector2(0, 44.0), Vector2(46, 4), 30, 3.2, Vector2.ZERO, 12.0, Vector2(0.8, 1.8), Color(0.12, 0.06, 0.2, 0.4), false, 180.0)
	_smoke(holder, Vector2.ZERO, Vector2(10, 40), 22, 2.0, Vector2(0, -8), 10.0, Vector2(0.3, 0.8), Color(0.95, 0.1, 0.25, 0.22), true, 40.0)
	_sound(0)
	_shake(0.9, 2.5)
	await _tween_open(1.0, 0.9)
	_sound(1)
	_shake(0.8, 3.5)
	var pull := create_tween().set_parallel()
	pull.tween_property(_player, "position:x", _body.position.x, 0.75).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	pull.tween_property(sprite, "position:y", sprite.position.y - 34.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pull.tween_property(sprite, "scale", Vector2(0.3, 1.5), 0.75).set_ease(Tween.EASE_IN)
	pull.tween_property(sprite, "rotation", -0.7, 0.75)
	pull.tween_property(sprite, "modulate:a", 0.0, 0.75).set_ease(Tween.EASE_IN)
	await pull.finished
	sprite.visible = false
	_flash(Color(1.0, 0.9, 1.0, 0.85), 0.5)
	_shake(0.8, 4.5)
	_fx("explosion", _body.position, 1.1)
	_fx("smoke", _body.position + Vector2(0, 20), 1.4, false)
	_smoke(holder, Vector2.ZERO, Vector2(14, 30), 60, 1.8, Vector2(0, -10), 45.0, Vector2(0.5, 1.5), Color(0.2, 0.08, 0.35, 0.5), false, 180.0, true)
	await _wait(1.2)


## Black, and the other side: Raka is given back as he was and the forest beyond the tear is
## loaded; fantasi_arrival.gd takes him from there.
func _end() -> void:
	_flash(Color(0.0, 0.0, 0.0, 1.0), 0.01)
	_veil.color = Color(0, 0, 0, 0)
	await create_tween().tween_property(_veil, "color:a", 1.0, 1.6).finished
	_world.call("set_flag", DONE)
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_act_out(false)
	sprite.visible = true
	sprite.scale = Vector2.ONE
	sprite.rotation = 0.0
	sprite.position.y = _sprite_y
	sprite.modulate = Color.WHITE
	var camera := _player.get_node("Camera2D") as Camera2D
	camera.offset = Vector2.ZERO
	await _wait(0.6)
	_world.call("change_area", BEYOND, &"Datang")
