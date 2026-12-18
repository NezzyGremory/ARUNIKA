extends Node2D
## The courtyard where Raka finds Fillya shut in the birdcage and Murkala waiting. No weapons
## and no blows: what changes is how everything carries itself. The first time it is played
## out; afterwards the courtyard is simply already in that state.

signal encounter_started
signal encounter_ended

const SEEN := &"kastil_bertemu"
## Set by boss_fight.gd once it is over: the courtyard is then only a ruin.
const OVER := &"murkala_tamat"
const ARRIVED := &"kastil_tiba"
const SCORE := preload("res://scripts/cinematic/scene_score.gd")
const DIALOGUE := preload("res://scripts/dialogue/dialogue_player.gd")
const AURA := preload("res://scripts/vfx/supernatural_aura.gd")
const BARRIER := preload("res://scripts/vfx/crimson_barrier.gd")
const MURKALA := preload("res://assets/characters/murkala/exports/murkala.png")
const TOMBAK := preload("res://assets/characters/murkala/exports/tombak.png")
## Where his hand is on the spear picture, and where that hand is from his feet.
const SPEAR_GRIP := Vector2(9, 74)
const SPEAR_HAND := Vector2(-27, -54)
const PINGSAN := preload("res://assets/characters/fillya/exports/fillya_pingsan.png")
const THUNDER := preload("res://assets/audio/murkala/petir_1.wav")
const WASPADA := {
	"raka_frames": "res://assets/characters/raka/exports/raka_waspada_sheet",
	"raka_santai_frames": "res://assets/characters/raka/exports/raka_waspada_santai_sheet",
}

const FLOOR := 216.0
const CAGE_X := 590.0
const MURKALA_X := 682.0
const MURKALA_SIZE := Vector2i(100, 124)
## Where he stops short, and the two walls that close the courtyard once it has begun.
const NOTICE_AT := 372.0
const WALLS: Array[float] = [318.0, 822.0]
## On his guard he is quicker, and takes a moment to get there.
const GUARD_WALK := 70.0
const GUARD_RUN := 176.0
const GUARD_PICK_UP := 720.0
const LOCOMOTION := {&"idle": true, &"walk": true, &"run": true}

var active := false
var running := false
## The camera leans toward him while this holds; the boss fight takes it back to end things.
var framing := true
## While above zero he reaches out, on his other frames.
var _reaching := 0.0
var murkala: Sprite2D
var spear: Sprite2D
## Set once boss_duel.gd moves him and his spear.
var boss_drives := false
var fillya: Sprite2D
var aura: Node2D
var murkala_aura: Node2D
var barriers: Array[Node2D] = []

var _area: Node
var _world: Node
var _player: Player
var _sprite: AnimatedSprite2D
var _camera: Camera2D
var _dialogue: Node
var _score: Node
var _own_frames: SpriteFrames
var _own_speeds: Vector3
var _started := false
var _time := 0.0
var _pulse_in := 3.0
var _last_facing := 1
## The player's visuals have changed the animation by the time we hear of a new state.
var _last_state := Player.State.IDLE
var _ran := false
var _ghost_in := 0.0
var _rest: Array = []


func _ready() -> void:
	_area = get_parent()
	_score = SCORE.new()
	add_child(_score)
	_dialogue = Node.new()
	_dialogue.name = "Percakapan"
	_dialogue.set_script(DIALOGUE)
	add_child(_dialogue)


func _process(delta: float) -> void:
	_time += delta
	_reaching = maxf(_reaching - delta, 0.0)
	_hover()
	_trail(delta)
	if not _started:
		_begin()
		return
	if active:
		_stir(delta)
	if running:
		return
	if not active and _player.position.x >= NOTICE_AT and not _world.call("has_flag", SEEN):
		_meet()


func _begin() -> void:
	_world = get_tree().get_first_node_in_group(&"world")
	_player = get_tree().get_first_node_in_group(&"player") as Player
	if _world == null or _player == null or bool(_world.get("is_transitioning")):
		return
	_started = true
	# The courtyard is built after its children are in; he has to be drawn over it.
	_area.move_child(self, -1)
	_sprite = _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_camera = _player.get_node("Camera2D") as Camera2D
	for light: PointLight2D in _area.get("lights"):
		_rest.append(float(light.get("strength")))
	_place_fillya()
	# It is over: only the ruin and her, still asleep.
	if _world.call("has_flag", OVER):
		return
	if _world.call("has_flag", SEEN):
		_show_murkala(1.0)
		activate()
		return
	_score.call("play", &"gelisah", -18.0)
	if not _world.call("has_flag", ARRIVED):
		_arrive()


func _arrive() -> void:
	running = true
	_world.call("set_flag", ARRIVED)
	_world.call("hold", true)
	await _wait(0.8)
	await _say([
		"raka_batin | | Reruntuhan kastil... langitnya merah.",
		"raka | | FILLYA!",
		"raka_batin | | Nggak ada jawaban. Aku harus terus cari.",
	])
	_world.call("hold", false)
	running = false


## The cinematic: quiet, a pause, the camera finds the cage, the fires answer, he is there.
func _meet() -> void:
	running = true
	_world.call("set_flag", SEEN)
	_world.call("hold", true)
	_world.call("face_player", CAGE_X)
	_score.call("play", &"", 0.0, 1.2)
	await _wait(1.1)
	# The place first, then her.
	await _look(-70.0, 1.4)
	await _wait(0.7)
	await _look(CAGE_X - _player.position.x, 2.2)
	await _wait(0.6)
	await _say([
		"raka | | ...Sangkar besi.",
		"raka | | Fillya?! Fil! Bangun, ini aku!",
		"raka_batin | | Dia nggak bergerak.",
	])
	_surge(1.0)
	await _wait(0.9)
	_score.call("play", &"badai", -10.0, 0.6)
	_thunder()
	await _look(MURKALA_X - _player.position.x, 0.9)
	_show_murkala(0.0)
	var rise := create_tween().set_parallel()
	rise.tween_property(murkala, "modulate:a", 1.0, 1.1)
	rise.tween_property(murkala, "scale:y", 1.0, 1.1).from(0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await rise.finished
	_pulse()
	gesture(0.8)
	await _wait(1.0)
	await _look(150.0, 0.8)
	await _say([
		"raka | | ...Murkala.",
		"raka_batin | | Keris dari Mbah Surya masih di tanganku. Aku nggak akan mundur.",
	])
	activate()
	_world.call("mission", "Bebaskan Fillya", "Murkala menjaga sangkarnya.")
	_world.call("hold", false)
	running = false


func _look(offset: float, seconds: float) -> void:
	var pan := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan.tween_property(_camera, "offset:x", offset, seconds)
	await pan.finished


## Raka on his guard, the courtyard awake and closed.
func activate() -> void:
	if active:
		return
	active = true
	_guard(true)
	_surge(1.0)
	aura = AURA.new()
	aura.set("intensity", 0.22)
	_player.add_child(aura)
	# His glow and its motes stay behind him: nothing over his face.
	aura.show_behind_parent = true
	(aura.get_node("EnergyParticles") as CanvasItem).z_index = 0
	_player.move_child(aura, 0)
	aura.call("set_active", true, 0.8)
	for x in WALLS:
		var wall := BARRIER.new()
		wall.position = Vector2(x, FLOOR)
		add_child(wall)
		barriers.append(wall)
	encounter_started.emit()


## Back to ordinary exploring: his own frames and speeds, the walls down, the fires settled.
func end_encounter() -> void:
	if not active:
		return
	active = false
	_guard(false)
	_surge(0.0)
	aura.call("set_active", false, 0.6)
	get_tree().create_timer(0.7, false).timeout.connect(aura.queue_free)
	aura = null
	for wall in barriers:
		wall.queue_free()
	barriers.clear()
	if murkala:
		murkala.visible = false
		murkala_aura.call("set_active", false, 0.0)
	_score.call("play", &"", 0.0, 2.0)
	create_tween().tween_property(_camera, "offset:x", 0.0, 1.0)
	encounter_ended.emit()


func _guard(on: bool) -> void:
	if on:
		_own_frames = _sprite.sprite_frames
		_own_speeds = Vector3(_player.walk_speed, _player.run_speed, _player.acceleration)
		var outfit := _own_frames.resource_path.get_file().get_basename()
		_player.walk_speed = GUARD_WALK
		_player.run_speed = GUARD_RUN
		_player.acceleration = GUARD_PICK_UP
		if WASPADA.has(outfit):
			_sprite.sprite_frames = _guard_frames(WASPADA[outfit], _own_frames)
		_last_facing = _player.facing
		_last_state = _player.state
		_player.state_changed.connect(_on_state_changed)
		_player.facing_changed.connect(_on_facing_changed)
		_sprite.animation_finished.connect(_on_animation_finished)
	else:
		_player.walk_speed = _own_speeds.x
		_player.run_speed = _own_speeds.y
		_player.acceleration = _own_speeds.z
		_sprite.sprite_frames = _own_frames
		_player.state_changed.disconnect(_on_state_changed)
		_player.facing_changed.disconnect(_on_facing_changed)
		_sprite.animation_finished.disconnect(_on_animation_finished)
	_sprite.play(&"idle")


## Flat out he leaves himself behind: fading shapes of him, and dust off his heels.
func _trail(delta: float) -> void:
	if _own_frames == null or _sprite.sprite_frames == _own_frames:
		return
	if _player.state != Player.State.RUN or not _player.is_physics_processing():
		_ghost_in = 0.0
		return
	_ghost_in -= delta
	if _ghost_in > 0.0:
		return
	_ghost_in = 0.055
	var lit := CanvasItemMaterial.new()
	lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var ghost := Sprite2D.new()
	ghost.name = "Bayang"
	ghost.texture = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	ghost.flip_h = _sprite.flip_h
	ghost.position = _player.position + _sprite.position + _sprite.offset
	ghost.modulate = Color(1.0, 0.75, 0.3, 0.8)
	# Alight, or the red of the courtyard swallows them.
	var glow := CanvasItemMaterial.new()
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ghost.material = glow
	_area.add_child(ghost)
	_area.move_child(ghost, -2)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.34)
	fade.tween_callback(ghost.queue_free)
	# Lines of speed left hanging where he has been.
	for i in 2:
		var streak := ColorRect.new()
		streak.name = "Garis"
		streak.material = glow
		streak.color = Color(1.0, 0.9, 0.65, 0.75)
		streak.size = Vector2(randf_range(14.0, 30.0), 1)
		streak.position = (_player.position + Vector2(-_player.facing * 12.0 - (streak.size.x if _player.facing > 0 else 0.0),
				randf_range(-34.0, -8.0))).round()
		_area.add_child(streak)
		var gone := streak.create_tween()
		gone.tween_property(streak, "modulate:a", 0.0, 0.2)
		gone.tween_callback(streak.queue_free)
	var dust := CPUParticles2D.new()
	dust.position = _player.position + Vector2(-8.0 * _player.facing, -2.0)
	dust.material = lit
	dust.one_shot = true
	dust.explosiveness = 0.9
	dust.amount = 6
	dust.lifetime = 0.35
	dust.direction = Vector2(-_player.facing, -0.35)
	dust.spread = 25.0
	dust.gravity = Vector2(0, 30)
	dust.initial_velocity_min = 25.0
	dust.initial_velocity_max = 70.0
	dust.scale_amount_min = 1.0
	dust.scale_amount_max = 2.0
	dust.color = Color(0.85, 0.66, 0.6, 0.8)
	_area.add_child(dust)
	dust.emitting = true
	dust.finished.connect(dust.queue_free)


## His guarded frames under the same names as his own, so the player's visuals need not know.
## Stepping faster than at ease takes quicker frames, by as much, or his feet would slide.
func _guard_frames(path: String, own: SpriteFrames) -> SpriteFrames:
	var frames := own.duplicate() as SpriteFrames
	var sheet := load(path + ".png") as Texture2D
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path + ".json"))
	for tag: Dictionary in data.meta.frameTags:
		var name := StringName(tag.name)
		if not frames.has_animation(name):
			frames.add_animation(name)
		frames.clear(name)
		var from := int(tag.from)
		var first: float = data.frames[from].duration
		var seconds: float = first / 1000.0
		var fps := 1.0 / seconds
		if name == &"walk":
			fps = own.get_animation_speed(&"walk") * GUARD_WALK / _own_speeds.x
		elif name == &"run":
			fps = own.get_animation_speed(&"run") * GUARD_RUN / _own_speeds.y
		frames.set_animation_speed(name, fps)
		frames.set_animation_loop(name, LOCOMOTION.has(name))
		for i in range(from, int(tag.to) + 1):
			var cut := AtlasTexture.new()
			cut.atlas = sheet
			cut.region = Rect2((i) * 48, 0, 48, 64)
			# A held pose stays held and a fast swing fast: each frame keeps its own share of time.
			frames.add_frame(name, cut, float(data.frames[i].duration) / first)
	return frames


## Setting off and pulling up get frames of their own, over the plain change of state.
func _on_state_changed(state: Player.State) -> void:
	if state == Player.State.RUN and _last_state == Player.State.IDLE:
		_sprite.play(&"start")
	elif state == Player.State.IDLE and _ran:
		_sprite.play(&"stop")
	# Slowing down passes through walking, so the run is remembered until he stands.
	if state == Player.State.RUN:
		_ran = true
	elif state == Player.State.IDLE:
		_ran = false
	_last_state = state


func _on_facing_changed(direction: int) -> void:
	if direction != _last_facing and _player.is_on_floor() and _sprite.animation in [&"walk", &"run"]:
		_sprite.play(&"turn")
	_last_facing = direction


func _on_animation_finished() -> void:
	if _sprite.animation in [&"start", &"stop", &"turn"]:
		_sprite.play({Player.State.IDLE: &"idle", Player.State.WALK: &"walk",
				Player.State.RUN: &"run", Player.State.JUMP: &"jump",
				Player.State.FALL: &"fall"}[_player.state])


## 0 the courtyard as found, 1 with him in it: taller, faster fires, brighter pools of light,
## and everything behind them darker.
func _surge(amount: float) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_area.get("veil"), "color:a", 0.34 * amount, 1.2)
	var flames: Array = _area.get("flames")
	for flame: AnimatedSprite2D in flames:
		flame.speed_scale = 1.0 + 0.6 * amount
		tween.tween_property(flame, "scale", Vector2(1.0, 1.0 + 0.16 * amount), 0.8)
	for ember: AnimatedSprite2D in _area.get("embers"):
		ember.speed_scale = 1.0 + 1.4 * amount
	var lights: Array = _area.get("lights")
	for i in lights.size():
		tween.tween_property(lights[i], "strength", _rest[i] * (1.0 + 0.35 * amount), 1.0)
		lights[i].set("variation", 0.16 + 0.2 * amount)


## Every few seconds his presence pushes out: a ring, dust off the floor, the cloth swinging.
func _stir(delta: float) -> void:
	_pulse_in -= delta
	if _pulse_in <= 0.0:
		_pulse_in = 3.6
		_pulse()
	# The view leans his way, so both of them stay in the picture.
	if not running and framing:
		var lean := clampf((murkala.position.x - _player.position.x) * 0.5, -110.0, 148.0)
		_camera.offset.x = roundf(move_toward(_camera.offset.x, lean, 60.0 * delta))


func _pulse() -> void:
	var from := Vector2(MURKALA_X, FLOOR - 58.0)
	var ring := Line2D.new()
	for i in 33:
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * 24.0)
	ring.width = 1.0
	ring.default_color = Color(0.86, 0.14, 0.28, 0.75)
	ring.position = from
	add_child(ring)
	var out := ring.create_tween().set_parallel()
	out.tween_property(ring, "scale", Vector2(7.0, 5.0), 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	out.tween_property(ring, "modulate:a", 0.0, 1.1)
	out.chain().tween_callback(ring.queue_free)
	for banner: Node in _area.get("banners"):
		banner.call("gust", -26.0)
	for x in [-150.0, -70.0, 10.0, 70.0]:
		_dust(Vector2(MURKALA_X + x, FLOOR - 1.0))


func _dust(at: Vector2) -> void:
	var puff := CPUParticles2D.new()
	puff.position = at
	puff.one_shot = true
	puff.explosiveness = 0.9
	puff.amount = 7
	puff.lifetime = 0.9
	puff.direction = Vector2(-1, -0.6)
	puff.spread = 35.0
	puff.gravity = Vector2(0, 26)
	puff.initial_velocity_min = 8.0
	puff.initial_velocity_max = 26.0
	puff.color = Color(0.62, 0.34, 0.36, 0.7)
	puff.z_index = 1
	add_child(puff)
	puff.emitting = true
	puff.finished.connect(puff.queue_free)


func _place_fillya() -> void:
	fillya = Sprite2D.new()
	fillya.name = "Fillya"
	fillya.texture = PINGSAN
	fillya.hframes = 2
	var front := _area.get("cage_front") as Sprite2D
	# Thinner bars while someone is behind them, or she is lost in the iron.
	front.self_modulate.a = 0.7
	fillya.position = Vector2(CAGE_X, front.position.y + 126.0 - PINGSAN.get_height() / 2.0)
	# Out of the dark, so she can be made out between the bars.
	var pale := CanvasItemMaterial.new()
	pale.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	fillya.material = pale
	# A faint cold light where she lies, so the eye finds her.
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.colors = PackedColorArray([Color(0.62, 0.55, 0.95, 0.5), Color(0.62, 0.55, 0.95, 0.0)])
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 84
	soft.height = 44
	var glow := Sprite2D.new()
	glow.texture = soft
	glow.position = fillya.position
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow.material = add
	_area.add_child(glow)
	_area.move_child(glow, front.get_index())
	_area.add_child(fillya)
	_area.move_child(fillya, front.get_index())


func _show_murkala(alpha: float) -> void:
	murkala = Sprite2D.new()
	murkala.name = "Murkala"
	murkala.texture = MURKALA
	murkala.region_enabled = true
	murkala.region_rect = Rect2(Vector2.ZERO, MURKALA_SIZE)
	murkala.offset = Vector2(0, -MURKALA_SIZE.y / 2.0)
	murkala.flip_h = true
	murkala.position = Vector2(MURKALA_X, FLOOR - 6.0)
	murkala.modulate.a = alpha
	# He keeps his own pale colours in the red dark, so his outline stands out.
	var lit := CanvasItemMaterial.new()
	lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	murkala.material = lit
	add_child(murkala)
	for side in [-1.0, 1.0]:
		var eye := ColorRect.new()
		eye.name = "Mata%d" % int(side)
		eye.color = Color(1.0, 0.22, 0.3)
		eye.size = Vector2(2, 1)
		eye.position = Vector2(side * 3.0 + 5.0, 15.0 - MURKALA_SIZE.y)
		eye.material = lit
		murkala.add_child(eye)
	# His spear, a thing of its own so his sheet stays as it was; it goes where he goes.
	spear = Sprite2D.new()
	spear.name = "Tombak"
	spear.texture = TOMBAK
	spear.centered = false
	spear.offset = -SPEAR_GRIP
	spear.position = SPEAR_HAND
	spear.material = lit
	murkala.add_child(spear)
	murkala_aura = AURA.new()
	murkala_aura.set("palette", 1)
	murkala_aura.set("intensity", 0.8)
	murkala_aura.scale = Vector2(1.4, 1.5)
	murkala_aura.position = Vector2(0, -10)
	murkala.add_child(murkala_aura)
	# Behind him, like Raka's: his mask and sash stay clean.
	murkala_aura.show_behind_parent = true
	(murkala_aura.get_node("EnergyParticles") as CanvasItem).z_index = 0
	murkala_aura.call("set_active", true, 1.0)


## He never touches the ground: a slow rise and fall on whole pixels, hair and hem stirring.
func _hover() -> void:
	if fillya:
		fillya.frame = int(_time / 1.6) % 2
	if murkala and murkala.visible:
		murkala.offset.y = -MURKALA_SIZE.y / 2.0 - roundf(2.0 + 2.0 * sin(_time * 1.6))
		# Frames 8 to 11 are the lunge.
		var at := 8 + int(_time * 10.0) % 4 if _reaching > 0.0 else int(_time * 8.0) % 8
		murkala.region_rect.position.x = float(at * MURKALA_SIZE.x)
		# It rides his hover, and tips at Raka when he reaches out.
		if not boss_drives:
			spear.position.y = SPEAR_HAND.y - roundf(2.0 + 2.0 * sin(_time * 1.6))
			spear.rotation = move_toward(spear.rotation, -0.75 if _reaching > 0.0 else 0.0, 0.06)


func gesture(seconds: float) -> void:
	_reaching = seconds


func _thunder() -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = THUNDER
	sound.bus = &"SFX"
	sound.volume_db = -6.0
	add_child(sound)
	sound.play()
	sound.finished.connect(sound.queue_free)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _say(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)


## Leaving the courtyard gives him back the way he was.
func _exit_tree() -> void:
	if active and is_instance_valid(_player):
		_guard(false)
		if aura:
			aura.queue_free()
		_camera.offset.x = 0.0
