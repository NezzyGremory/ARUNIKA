extends Node2D
## The end of the story, in the courtyard, after castle_encounter.gd has Murkala stand up.
## Keris against spear, in real time (boss_duel.gd). Once his hold is worn down the finishing
## art is offered: one press of E, from anywhere, ends it. She does not wake; ending.gd takes over.

signal phase_changed(phase: Phase)
signal finished

enum Phase { WAITING, INTRODUCTION, ESCALATION, CLIMAX, RESOLUTION, DONE }

const DONE_FLAG := &"murkala_tamat"
const UI := preload("res://scripts/ui/boss_ui.gd")
const DUEL := preload("res://scripts/cinematic/boss_duel.gd")
const VFX := "res://assets/effects/boss/"
const ENDING := preload("res://scripts/cinematic/ending.gd")
const GATE := preload("res://assets/effects/boss/gerbang.png")
## Frames a second, and where in a frame the blades meet, from its middle.
const GATE_FPS := 24.0
const GATE_MEET := Vector2(64, -3)
const GATE_SHEET := "res://assets/effects/boss/sheet_vfx.json"
const PETIR := preload("res://assets/audio/murkala/petir_2.wav")
const FLOOR := 216.0
const CAGE_X := 590.0
## The finishing art is offered once his hold is down to this.
const CLIMAX_AT := 40.0
## Cuts after that still bite, but only E ends him.
const LAST_HOLD := 8.0
const GOLD := Color("ffd45a")
const CRIMSON := Color("ff5a70")

var phase := Phase.WAITING
var nalar := 100.0
var pengaruh := 100.0
var ui: CanvasLayer
var ripples: Array[Node2D] = []
var ending: CanvasLayer
var duel: Node2D
## Tests set this to have him stop throwing things.
var quiet := false

var _meeting: Node
var _area: Node
var _world: Node
var _player: Player
var _meta := {}
## Set once E may be pressed to finish him.
var finisher_ready := false
var _prompt: CanvasLayer
var _hurt_for := 0.0


func _ready() -> void:
	_area = get_parent()
	_meeting = _area.get_node("Pertemuan")
	_meta = JSON.parse_string(FileAccess.get_file_as_string(VFX + "boss_vfx.json"))
	DUEL.ensure_actions()
	_meeting.connect(&"encounter_started", _on_met)
	_meeting.connect(&"encounter_ended", _on_ended)


func _on_met() -> void:
	if phase != Phase.WAITING:
		return
	_world = get_tree().get_first_node_in_group(&"world")
	_player = get_tree().get_first_node_in_group(&"player") as Player
	# Drawn after the courtyard and after him.
	_area.move_child(self, -1)
	_introduce()


## Left before it was over: everything of his is put away.
func _on_ended() -> void:
	if phase == Phase.RESOLUTION or phase == Phase.DONE:
		return
	_clear()
	_end_duel()
	phase = Phase.WAITING
	if ui:
		ui.queue_free()
		ui = null
	_drop_prompt()
	_hud(true)


func _introduce() -> void:
	_enter_phase(Phase.INTRODUCTION)
	_world.call("hold", true)
	ui = UI.new()
	add_child(ui)
	_hud(false)
	var murkala := _meeting.get("murkala") as Node2D
	_meeting.get("_score").call("play", &"boss", -9.0, 1.0)
	_fx("portal_merah", murkala.position + Vector2(0, -52), 1.0, -1)
	_sound()
	await ui.call("title_card", "MURKALA", "THE FORGOTTEN PRISONER", 3.0)
	if phase != Phase.INTRODUCTION:
		return
	nalar = 100.0
	pengaruh = 100.0
	ui.call("set_value", &"nalar", nalar)
	ui.call("set_value", &"pengaruh", pengaruh)
	ui.call("show_bars", true)
	_escalate()


func _escalate() -> void:
	_enter_phase(Phase.ESCALATION)
	_meeting.call("gesture", 0.6)
	_fx("ledakan_merah", _murkala_at(), 1.0)
	_sound()
	duel = DUEL.new()
	add_child(duel)
	duel.call("setup", self, _meeting, _player)
	_sfx("auman", -3.0)
	ui.call("set_phase", 2, "Eskalasi")
	ui.call("set_state", "Tombak terangkat")
	ui.call("hint", "Klik kanan: tebas   Klik kiri: tangkis   Alt+A/D: guling   Spasi: lompat\nQ: jurus, saat bar emas penuh")
	_world.call("hold", false)


func _climax() -> void:
	_enter_phase(Phase.CLIMAX)
	duel.call("rest")
	_clear()
	_world.call("hold", true)
	_meeting.get("_score").call("play", &"boss_klimaks", -8.0, 0.8)
	_sound()
	_sfx("auman", -1.0)
	_flash(Color(0.7, 0.04, 0.16, 0.7), 0.8)
	_meeting.call("gesture", 2.4)
	var murkala := _meeting.get("murkala") as Node2D
	var swell := create_tween()
	swell.tween_property(murkala, "scale", Vector2(1.18, 1.18), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	swell.tween_property(murkala, "scale", Vector2(1.08, 1.08), 1.2)
	_fx("portal_merah", _murkala_at() + Vector2(0, -6), 1.5, -1)
	for x in [-34.0, 34.0]:
		_fx("api_arwah", Vector2((_meeting.get("murkala") as Node2D).position.x + x, FLOOR - 62.0), 1.0, -1)
	ui.call("set_phase", 3, "Klimaks")
	ui.call("set_state", "Ia membalik salah")
	ui.call("hint", "")
	await _say([
		"raka_batin | | \"Ini salahmu. Kamu yang membawanya naik.\"",
		"raka_batin | | ...Iya. Aku yang ngajak dia. Ini salahku.",
		"raka_batin | | Mbah bilang: kalau sampai di sini, jangan percaya kepalamu sendirian.",
		"raka_batin | | Tanya dia yang berdiri di sampingmu.",
	])
	if phase != Phase.CLIMAX:
		return
	ui.call("set_state", "")
	_world.call("hold", false)
	# Not the press that closed the last line.
	await _wait(0.3)
	while Input.is_action_pressed(&"interact"):
		await get_tree().process_frame
	if phase != Phase.CLIMAX:
		return
	_offer()
	finisher_ready = true


## A small notice, there until it is answered.
func _offer() -> void:
	_drop_prompt()
	_prompt = CanvasLayer.new()
	_prompt.layer = 7
	var label := PixelStyle.text(Label.new(), GOLD)
	label.text = "Tekan E"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(426, 12)
	label.position = Vector2(0, 48)
	_prompt.add_child(label)
	add_child(_prompt)
	var beat := label.create_tween().set_loops()
	beat.tween_property(label, "modulate:a", 0.45, 0.5)
	beat.tween_property(label, "modulate:a", 1.0, 0.5)
	_sfx("jurus", -8.0)


func _drop_prompt() -> void:
	finisher_ready = false
	if _prompt:
		_prompt.queue_free()
		_prompt = null


func _process(delta: float) -> void:
	if phase != Phase.ESCALATION and phase != Phase.CLIMAX:
		return
	# A cut or a roll holds him too, and the fight goes on through it.
	if ui == null or duel == null or not (_player.is_physics_processing() or duel.get("acting") != &""):
		return
	_hurt_for = maxf(_hurt_for - delta, 0.0)
	_move_ripples(delta)
	if phase != Phase.ESCALATION and phase != Phase.CLIMAX:
		return
	duel.call("tick", delta, quiet, phase == Phase.CLIMAX)
	if phase != Phase.ESCALATION and phase != Phase.CLIMAX:
		return
	ui.call("set_value", &"napas", float(duel.get("breath")))
	# In the doubt the art will not answer him either.
	ui.call("set_value", &"jurus", float(duel.get("energy")) if phase == Phase.ESCALATION else 0.0)
	if phase == Phase.CLIMAX and finisher_ready and _player.is_on_floor() and Input.is_action_just_pressed(&"interact"):
		_resolve()


## Raka's blade on him. False when it does not bite.
func hit_murkala(amount: float, at: Vector2) -> bool:
	if phase != Phase.ESCALATION and phase != Phase.CLIMAX:
		return false
	_spark(at, GOLD)
	_shake(0.16, 2.5)
	pengaruh = maxf(pengaruh - amount, CLIMAX_AT if phase == Phase.ESCALATION else LAST_HOLD)
	ui.call("set_value", &"pengaruh", pengaruh)
	if phase == Phase.ESCALATION and pengaruh <= CLIMAX_AT:
		_climax()
	return true


## What gets through to him, from boss_duel.gd.
func struck(amount: float) -> void:
	_hurt(amount)


func parried() -> void:
	ui.call("set_state", "Tepis! Dia terbuka")
	_shake(0.2, 3.0)
	_flash(Color(1.0, 0.95, 0.8, 0.35), 0.25)
	await _wait(1.5)
	if ui and (phase == Phase.ESCALATION or phase == Phase.CLIMAX):
		ui.call("set_state", "Tombak terangkat" if phase == Phase.ESCALATION else "")


func _end_duel() -> void:
	if duel == null:
		return
	duel.call("rest")
	duel.queue_free()
	duel = null
	_meeting.set("boss_drives", false)


## A ripple runs along the floor from under him, both ways. A jump clears it.
func _send_ripple() -> void:
	var from := (_meeting.get("murkala") as Node2D).position.x
	for way in [-1.0, 1.0]:
		add_ripple(from, way)


func add_ripple(from: float, way: float) -> Node2D:
	var ripple := Node2D.new()
	ripple.position = Vector2(from, FLOOR)
	ripple.z_index = 2
	ripple.set_meta(&"way", way)
	var crest := Polygon2D.new()
	crest.polygon = PackedVector2Array([Vector2(-9, 0), Vector2(-4, -7), Vector2(0, -13), Vector2(3, -6), Vector2(9, 0)])
	crest.color = Color(0.93, 0.12, 0.28, 0.85)
	ripple.add_child(crest)
	add_child(ripple)
	ripples.append(ripple)
	return ripple


func _move_ripples(delta: float) -> void:
	for ripple: Node2D in ripples.duplicate():
		ripple.position.x += float(ripple.get_meta(&"way")) * 92.0 * delta
		if absf(ripple.position.x - _player.position.x) < 8.0 and _player.position.y > FLOOR - 11.0:
			var from := ripple.position.x - float(ripple.get_meta(&"way")) * 20.0
			ripples.erase(ripple)
			ripple.queue_free()
			duel.call("blow", 12.0, from)
			if phase != Phase.ESCALATION and phase != Phase.CLIMAX:
				return
		elif ripple.position.x < 322.0 or ripple.position.x > 818.0:
			ripples.erase(ripple)
			ripple.queue_free()


func _hurt(amount: float) -> void:
	if _hurt_for > 0.0:
		return
	_hurt_for = 0.45
	nalar = maxf(nalar - amount, 0.0)
	ui.call("set_value", &"nalar", nalar)
	_shake(0.2, 2.0)
	var sprite := _player.get_node("AnimatedSprite2D") as CanvasItem
	var blink := create_tween()
	blink.tween_property(sprite, "modulate", Color(1.8, 0.5, 0.6), 0.06)
	blink.tween_property(sprite, "modulate", Color.WHITE, 0.3)
	if nalar <= 0.0:
		_lose_hold()


## Not the end: his mind is turned for a moment, he comes back to it, and the phase goes on.
func _lose_hold() -> void:
	duel.call("rest")
	_clear()
	_flash(Color(0.03, 0.0, 0.02, 0.97), 3.0)
	_sfx("runtuh", -2.0)
	ui.call("title_card", "NALARMU RUNTUH", "Tarik napas. Bangkit lagi.", 1.8, Color("7a1020"))
	nalar = 100.0
	ui.call("set_value", &"nalar", nalar)
	ui.call("set_value", &"napas", 100.0)
	if phase == Phase.ESCALATION:
		pengaruh = 100.0
		ui.call("set_value", &"pengaruh", pengaruh)
	# Time to stand up before he comes again.
	duel.set("_foe_timer", 2.6)


func _resolve() -> void:
	_drop_prompt()
	_enter_phase(Phase.RESOLUTION)
	_end_duel()
	_clear()
	_meeting.set("framing", false)
	_world.call("hold", true)
	_meeting.get("_score").call("play", &"harapan", -9.0, 2.0)
	ui.call("hint", "")
	ui.call("set_state", "")
	var murkala := _meeting.get("murkala") as Node2D
	var camera := _player.get_node("Camera2D") as Camera2D
	_fx("sinar_surya", _player.position + Vector2(0, -26), 0.8, -1, 2.4)
	await _strike(murkala, camera)
	await _aftermath(camera)


## The golden gates open behind Raka and their blades meet at `target`. `way` is which side
## of him the target is.
func gate(target: Vector2, way: int, size: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = "Gerbang"
	sprite.texture = GATE
	sprite.hframes = 8
	sprite.vframes = 5
	sprite.flip_h = way < 0
	sprite.scale = Vector2.ONE * size
	sprite.position = (target - GATE_MEET * Vector2(way, 1) * size).round()
	sprite.z_index = 3
	# Light on light: it glows over whatever is behind it.
	var lit := CanvasItemMaterial.new()
	lit.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sprite.material = lit
	add_child(sprite)
	var last := 32
	var run := sprite.create_tween()
	run.tween_property(sprite, "frame", last, last / GATE_FPS)
	run.tween_property(sprite, "modulate:a", 0.0, 0.2)
	run.tween_callback(sprite.queue_free)
	return sprite


## One of the duel's drawn bursts, as big as is asked, glowing over everything.
func _blast(effect: String, at: Vector2, size: float, frames: int, across: int, fps: float) -> void:
	var sprite := Sprite2D.new()
	sprite.name = "Ledakan"
	sprite.texture = load(VFX + effect + ".png")
	sprite.hframes = across
	sprite.vframes = ceili(frames / float(across))
	sprite.position = at.round()
	sprite.scale = Vector2.ONE * size
	sprite.z_index = 5
	var lit := CanvasItemMaterial.new()
	lit.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sprite.material = lit
	add_child(sprite)
	var run := sprite.create_tween()
	run.tween_property(sprite, "frame", frames - 1, (frames - 1) / fps)
	run.tween_property(sprite, "modulate:a", 0.0, 0.15)
	run.tween_callback(sprite.queue_free)


## Seconds from the gates opening to the blades meeting.
func gate_impact() -> float:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GATE_SHEET))
	return float(data.gerbang_impact) / GATE_FPS


## The last of it: his finishing art, drawn out of the keris, and light from above.
func _strike(murkala: Node2D, camera: Camera2D) -> void:
	score_stop()
	var side := signf(_player.position.x - murkala.position.x)
	if side == 0.0:
		side = -1.0
	# He gives himself room first; with the wall at his back, from the other side.
	var mark := murkala.position.x + 130.0 * side
	if mark < DUEL.ARENA.x or mark > DUEL.ARENA.y:
		side = -side
		mark = murkala.position.x + 130.0 * side
	create_tween().tween_property(camera, "offset:x", 0.0, 0.6)
	await _world.call("walk_player", mark, 150.0)
	_world.call("face_player", murkala.position.x)
	create_tween().tween_property(camera, "offset:x", -60.0 * side, 0.8).set_trans(Tween.TRANS_SINE)
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	if sprite.sprite_frames.has_animation(&"jurus"):
		sprite.play(&"jurus")
	_sfx("jurus", 0.0)
	await _wait(0.45)
	gate(murkala.position + Vector2(0, -42), int(-side), 1.25)
	await _wait(gate_impact())
	_flash(Color(1.0, 0.92, 0.6, 0.95), 0.6)
	_blast("hantam", murkala.position + Vector2(0, -50), 1.8, 16, 4, 24.0)
	_fx("pilar_emas", Vector2(murkala.position.x, FLOOR - 108.0), 1.0, 4)
	_sfx("hantam", 1.0)
	_shake(0.8, 5.0)
	ui.call("set_value", &"pengaruh", 0.0)
	await _wait(0.9)
	var gone := create_tween().set_parallel()
	gone.tween_property(murkala, "modulate", Color(3.0, 2.4, 1.2, 0.0), 1.8)
	gone.tween_property(murkala, "scale", Vector2(0.4, 1.5), 1.8).set_ease(Tween.EASE_IN)
	# He comes apart in bursts, quicker and wider, and then all at once.
	for i in 14:
		var at := murkala.position + Vector2(randf_range(-30, 30), randf_range(-100, -10))
		_spark(at, GOLD)
		_blast("hantam", at, 0.5 + i * 0.055, 16, 4, 30.0)
		if i % 3 == 0:
			_sfx("kena", 0.0)
			_shake(0.2, 3.0)
		await _wait(0.13 - i * 0.004)
	var heart := murkala.position + Vector2(0, -52)
	murkala.visible = false
	_sfx("hantam", 3.0)
	_sfx("banting", 3.0)
	_shake(1.4, 8.0)
	_flash(Color(1.0, 0.98, 0.9, 1.0), 1.5)
	_blast("hantam", heart, 3.0, 16, 4, 16.0)
	_blast("tepis", heart, 4.0, 7, 7, 14.0)
	_blast("banting", Vector2(heart.x, FLOOR - 70.0), 2.6, 8, 8, 14.0)
	_fx("ledakan_merah", heart, 3.0, 4)
	_fx("pilar_emas", Vector2(heart.x - 50.0, FLOOR - 108.0), 0.8, 4)
	_fx("pilar_emas", Vector2(heart.x + 50.0, FLOOR - 108.0), 0.8, 4)
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0)
		_blast("hantam", heart + way * Vector2(80, 45), 1.0, 16, 4, 22.0)
		_spark(heart + way * Vector2(50, 30), GOLD if i % 2 else CRIMSON)
	await _wait(1.3)
	sprite.play(&"idle")
	_sfx("runtuh", -4.0)
	await ui.call("title_card", "MURKALA RUNTUH", "Sangkarnya tidak bersuara lagi.", 2.0, Color("d6a042"))


## Scene A, and the way into the ending: he is gone, what he made goes with him, the red
## draws back and the courtyard is quiet. Fillya lies where she is; nobody speaks.
func _aftermath(camera: Camera2D) -> void:
	ui.call("show_bars", false)
	_meeting.call("end_encounter")
	_world.call("hold", true)
	for child in get_children():
		if child is AnimatedSprite2D:
			child.create_tween().tween_property(child, "modulate:a", 0.0, 1.5)
	var night: Resource = (_area.get("profile") as Resource).get("night")
	var clear := create_tween().set_parallel()
	clear.tween_property(night, "ambient", Color(0.8, 0.76, 0.92), 6.0)
	clear.tween_property(night, "vignette", 0.25, 6.0)
	clear.tween_property(night, "saturation", 0.82, 6.0)
	for light: PointLight2D in _area.get("lights"):
		create_tween().tween_property(light, "strength", float(light.get("strength")) * 0.4, 4.0)
	for flame: AnimatedSprite2D in _area.get("flames"):
		create_tween().tween_property(flame, "speed_scale", 0.6, 4.0)
	await _wait(1.2)
	# A look along the empty courtyard.
	var look := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	look.tween_property(camera, "offset:x", CAGE_X + 130.0 - _player.position.x, 2.6)
	look.tween_interval(0.8)
	await look.finished
	await _world.call("walk_player", CAGE_X - 66.0, 34.0)
	_world.call("face_player", CAGE_X)
	var both := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	both.tween_property(camera, "offset:x", CAGE_X - 30.0 - _player.position.x, 2.0)
	await both.finished
	await _wait(1.5)
	_world.call("set_flag", DONE_FLAG)
	ui.queue_free()
	ui = null
	_enter_phase(Phase.DONE)
	ending = ENDING.new()
	ending.name = "Penutup"
	add_child(ending)
	var between_them := Vector2((_player.position.x + CAGE_X) / 2.0, FLOOR - 40.0)
	ending.call("start", get_viewport().get_canvas_transform() * between_them)
	finished.emit()


func score_stop() -> void:
	_meeting.get("_score").call("play", &"", 0.0, 1.0)


func _enter_phase(next: Phase) -> void:
	phase = next
	phase_changed.emit(phase)
	if next == Phase.INTRODUCTION and ui:
		ui.call("set_phase", 1, "Pertemuan")


func _clear() -> void:
	for thing: Node in ripples:
		thing.queue_free()
	ripples.clear()


## The clock and key card make way for the boss bars.
func _hud(on: bool) -> void:
	if _world:
		(_world.get("_hud") as CanvasLayer).visible = on


func _murkala_at() -> Vector2:
	return (_meeting.get("murkala") as Node2D).position + Vector2(0, -56)


## One of the library effects. It takes itself away when it has played, or after `seconds`.
func _fx(effect: String, at: Vector2, size: float = 1.0, depth: int = 3, seconds: float = 0.0) -> AnimatedSprite2D:
	var meta: Dictionary = _meta[effect]
	var sheet := load(VFX + effect + ".png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", meta.fps)
	frames.set_animation_loop(&"default", meta.loop)
	var cell := Vector2(meta.cell[0], meta.cell[1])
	for i in int(meta.frames):
		var cut := AtlasTexture.new()
		cut.atlas = sheet
		cut.region = Rect2(Vector2(i % int(meta.columns), i / int(meta.columns)) * cell, cell)
		frames.add_frame(&"default", cut)
	var sprite := AnimatedSprite2D.new()
	sprite.name = effect
	sprite.sprite_frames = frames
	sprite.position = at.round()
	sprite.scale = Vector2.ONE * size
	sprite.z_index = depth
	var lit := CanvasItemMaterial.new()
	lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sprite.material = lit
	add_child(sprite)
	sprite.play(&"default")
	var life := seconds
	if life <= 0.0:
		life = float(meta.frames) / float(meta.fps) if not meta.loop else 3.6
	var fade := sprite.create_tween()
	fade.tween_interval(maxf(life - 0.5, 0.0))
	fade.tween_property(sprite, "modulate:a", 0.0, 0.5)
	fade.tween_callback(sprite.queue_free)
	return sprite


func _spark(at: Vector2, colour: Color) -> void:
	var bits := CPUParticles2D.new()
	bits.position = at
	bits.z_index = 4
	bits.one_shot = true
	bits.explosiveness = 0.95
	bits.amount = 18
	bits.lifetime = 0.55
	bits.spread = 180.0
	bits.gravity = Vector2(0, -12)
	bits.initial_velocity_min = 14.0
	bits.initial_velocity_max = 90.0
	bits.scale_amount_min = 1.0
	bits.scale_amount_max = 2.0
	bits.color = colour
	add_child(bits)
	bits.emitting = true
	bits.finished.connect(bits.queue_free)


func _flash(colour: Color, seconds: float) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	var rect := ColorRect.new()
	rect.size = Vector2(426, 240)
	rect.color = colour
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	add_child(layer)
	var tween := rect.create_tween()
	tween.tween_property(rect, "color:a", 0.0, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(layer.queue_free)


func _shake(seconds: float, strength: float) -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	var shake := create_tween()
	var steps := int(seconds / 0.04)
	for i in steps:
		var fall := 1.0 - float(i) / steps
		shake.tween_property(camera, "offset:y", randf_range(-1, 1) * strength * fall, 0.04)
	shake.tween_property(camera, "offset:y", 0.0, 0.04)


func _sound() -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = PETIR
	sound.bus = &"SFX"
	sound.volume_db = -5.0
	add_child(sound)
	sound.play()
	sound.finished.connect(sound.queue_free)


func _sfx(which: String, volume: float) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = load("res://assets/audio/murkala/%s.wav" % which)
	sound.bus = &"SFX"
	sound.volume_db = volume
	add_child(sound)
	sound.play()
	sound.finished.connect(sound.queue_free)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _say(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	ui.visible = false
	await (_meeting.get("_dialogue") as Node).call("play", data)
	if ui:
		ui.visible = true


func _exit_tree() -> void:
	if ui and is_instance_valid(_world):
		_hud(true)
