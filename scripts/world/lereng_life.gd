extends Node2D
## What lives on the misty slope: crows that
## startle off the rocks and cross the sky in flocks, and eyes that shine in the dark of the
## bushes and go out when someone comes close. Presentation only.

const CROW_NEAR := 104.0
const EYES_NEAR := 64.0
const EYES_FAR := 330.0
## Where a sprite's picture lies against its position.
const CROW_SIT_AT := Vector2(-11, -20)
const CROW_FLY_AT := Vector2(-10, -8)

const EYE_COLOURS := [Color(1.0, 0.78, 0.2), Color(0.85, 1.0, 0.35), Color(1.0, 0.32, 0.22), Color(1.0, 0.78, 0.2)]

## diam, kedip, kiri, kanan, terbang_a, terbang_b
@export var crow_fly: Array[Texture2D] = []
@export var crow_sit: Texture2D
@export var rocks: PackedVector2Array = PackedVector2Array()
@export var eye_spots: PackedVector2Array = PackedVector2Array()
@export var caw: AudioStream
## Hoots of an owl somewhere out in the trees. Never seen.
@export var hoots: Array[AudioStream] = []

var _random := RandomNumberGenerator.new()
var _player: Node2D
var _crows: Array[Dictionary] = []
var _flock_wait := 6.0
var _hoot_wait := 7.0
var _eye_alpha := PackedFloat32Array()
var _eye_blink := PackedFloat32Array()
var _eye_colour: Array[Color] = []
var _time := 0.0


func _ready() -> void:
	_random.seed = 77
	_player = get_tree().get_first_node_in_group(&"player") as Node2D
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = add
	for i in eye_spots.size():
		_eye_alpha.append(0.0)
		_eye_blink.append(_random.randf_range(1.0, 4.0))
		_eye_colour.append(EYE_COLOURS[_random.randi() % EYE_COLOURS.size()])
	for seat in rocks:
		var bird := _crow(seat)
		bird.sprite.texture = crow_sit
		bird.sprite.offset = CROW_SIT_AT
		bird.sprite.flip_h = _random.randf() < 0.5
		bird[&"state"] = &"sit"


func _process(delta: float) -> void:
	_time += delta
	_crows_step(delta)
	_eyes_step(delta)
	_hoot_step(delta)
	queue_redraw()


func _draw() -> void:
	for i in eye_spots.size():
		var a := _eye_alpha[i]
		if a < 0.03 or _eye_blink[i] < 0.0:
			continue
		var colour := _eye_colour[i]
		var pulse := 0.85 + 0.15 * sin(_time * 2.1 + float(i))
		for side in [-1.0, 1.0]:
			var at: Vector2 = eye_spots[i] + Vector2(side * 2.5, 0.0)
			draw_rect(Rect2(at + Vector2(-3, -2.5), Vector2(6, 5)), Color(colour, a * 0.16 * pulse))
			draw_rect(Rect2(at + Vector2(-1.5, -1), Vector2(3, 2)), Color(colour, a * 0.55 * pulse))
			draw_rect(Rect2(at + Vector2(-1, -1), Vector2(2, 1)), Color(1, 1, 0.85, a * pulse))


func _crow(at: Vector2) -> Dictionary:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.z_index = 5
	sprite.position = at
	add_child(sprite)
	var bird := {&"sprite": sprite, &"state": &"fly", &"vel": Vector2.ZERO, &"time": _random.randf() * 3.0, &"seat": at, &"bob": _random.randf() * 6.0, &"wait": 0.0}
	_crows.append(bird)
	return bird


func _crows_step(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	var centre := camera.get_screen_center_position() if camera else Vector2.ZERO
	for bird in _crows.duplicate():
		var sprite := bird.sprite as Sprite2D
		match bird[&"state"]:
			&"sit":
				if _player and _player.global_position.distance_to(sprite.global_position) < CROW_NEAR:
					bird[&"state"] = &"fly"
					bird[&"vel"] = Vector2(_random.randf_range(40.0, 70.0) * (1.0 if _random.randf() < 0.5 else -1.0), _random.randf_range(-62.0, -38.0))
					sprite.offset = CROW_FLY_AT
					_sound(caw, sprite.global_position, _random.randf_range(0.85, 1.2), -7.0)
			&"fly":
				bird[&"time"] += delta
				sprite.texture = crow_fly[int(bird[&"time"] * 11.0) % crow_fly.size()]
				var vel: Vector2 = bird[&"vel"]
				sprite.flip_h = vel.x < 0.0
				sprite.offset = CROW_FLY_AT
				sprite.position += vel * delta + Vector2(0.0, sin(bird[&"time"] * 3.0 + float(bird[&"bob"])) * 14.0 * delta)
				if absf(sprite.global_position.x - centre.x) > 620.0 or sprite.global_position.y < -120.0:
					if bird[&"seat"] != Vector2.ZERO and bird[&"wait"] == 0.0:
						bird[&"state"] = &"gone"
						bird[&"wait"] = _random.randf_range(40.0, 70.0)
						sprite.visible = false
					else:
						_crows.erase(bird)
						sprite.queue_free()
			&"gone":
				bird[&"wait"] -= delta
				if bird[&"wait"] < 0.0 and _player and absf(_player.global_position.x - bird[&"seat"].x) > 240.0:
					sprite.position = bird[&"seat"]
					sprite.texture = crow_sit
					sprite.offset = CROW_SIT_AT
					sprite.visible = true
					bird[&"state"] = &"sit"
					bird[&"wait"] = 0.0
	_flock_wait -= delta
	if _flock_wait < 0.0 and camera and not crow_fly.is_empty():
		_flock_wait = _random.randf_range(14.0, 26.0)
		var way := 1.0 if _random.randf() < 0.5 else -1.0
		var height := _random.randf_range(30.0, 90.0)
		var first := centre.x - way * 300.0
		for i in _random.randi_range(3, 7):
			var bird := _crow(Vector2(first - way * float(i) * _random.randf_range(14.0, 26.0), height + _random.randf_range(-16.0, 16.0)))
			bird[&"seat"] = Vector2.ZERO
			bird[&"vel"] = Vector2(way * _random.randf_range(52.0, 78.0), _random.randf_range(-6.0, 5.0))
		_sound(caw, Vector2(first, height), _random.randf_range(0.8, 1.1), -8.0)
		get_tree().create_timer(0.7).timeout.connect(func() -> void: _sound(caw, Vector2(first + way * 120.0, height), _random.randf_range(0.9, 1.25), -11.0))


func _eyes_step(delta: float) -> void:
	if _player == null:
		return
	for i in eye_spots.size():
		var gap := absf(_player.global_position.x - eye_spots[i].x)
		var want := 0.0
		if gap < EYES_FAR and gap > EYES_NEAR:
			want = clampf((EYES_FAR - gap) / 140.0, 0.0, 1.0)
		_eye_alpha[i] = move_toward(_eye_alpha[i], want, delta * (2.4 if want < _eye_alpha[i] else 0.9))
		_eye_blink[i] -= delta
		if _eye_blink[i] < -0.13:
			_eye_blink[i] = _random.randf_range(1.8, 5.0)


func _hoot_step(delta: float) -> void:
	_hoot_wait -= delta
	if _hoot_wait > 0.0 or _player == null or hoots.is_empty():
		return
	_hoot_wait = _random.randf_range(14.0, 28.0)
	var side := 1.0 if _random.randf() < 0.5 else -1.0
	_sound(hoots[_random.randi() % hoots.size()], _player.global_position + Vector2(side * _random.randf_range(200.0, 420.0), -90.0), 1.0, 2.0)


func _sound(stream: AudioStream, at: Vector2, pitch: float, volume: float) -> void:
	if stream == null:
		return
	var voice := AudioStreamPlayer2D.new()
	voice.stream = stream
	voice.pitch_scale = pitch
	voice.volume_db = volume
	voice.max_distance = 800.0
	voice.bus = &"SFX"
	add_child(voice)
	voice.global_position = at
	voice.finished.connect(voice.queue_free)
	voice.play()
