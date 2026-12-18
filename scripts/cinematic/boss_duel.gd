extends Node2D
## Keris against spear, in real time. boss_fight.gd ticks it and keeps the score; this reads
## Raka's buttons, moves Murkala and judges who was hit.
##
## Raka: `serang` chains three cuts, `tangkis` (held) guards, and raised just before a blow it
## throws the blow back; `guling` rolls the way he pushes (backwards if he pushes nowhere) and
## nothing touches him in the middle of it. All of it spends breath.
## Murkala: a lunge (jump, roll or guard), a sweep, a leaping slam (roll out of its ring) and
## ripples along the floor (jump). Each is announced, and he is open after it.

enum Foe { STALK, WARN, STRIKE, OPEN, STAGGER }

const FLOOR := 216.0
const ARENA := Vector2(392, 790)
const STAND := FLOOR - 6.0
## Cut by cut: when it bites, when it ends, from when the next may follow, what it does.
const COMBO: Array[Dictionary] = [
	{"anim": &"serang", "hit": 0.085, "end": 0.27, "chain": 0.16, "damage": 4.0, "breath": 14.0, "fx": "sabit_turun", "size": 1.0, "sound": "tebas"},
	{"anim": &"serang2", "hit": 0.085, "end": 0.27, "chain": 0.16, "damage": 4.0, "breath": 14.0, "fx": "sabit_naik", "size": 1.0, "sound": "tebas2"},
	{"anim": &"serang3", "hit": 0.14, "end": 0.42, "chain": 0.36, "damage": 8.0, "breath": 20.0, "fx": "sabit_naik", "size": 1.3, "sound": "tebas3"},
]
const REACH := 46.0
const ROLL_LASTS := 0.42
const ROLL_BREATH := 25.0
## Nothing lands between these two moments of a roll.
const ROLL_SAFE := Vector2(0.03, 0.34)
## The finishing art: its gauge fills by hitting, parrying and being hit.
const ART_LASTS := 1.9
const ART_CAST_AT := 0.34
const ART_DAMAGE := 20.0
const PARRY_WITHIN := 0.2
const GUARD_BREATH := 24.0
## Strip art in assets/effects/boss: frames across and frames a second.
const ART := {
	"sabit_turun": [8, 30.0], "sabit_naik": [8, 30.0], "sapu": [7, 26.0], "tusuk": [6, 26.0],
	"tangkis": [5, 24.0], "tepis": [7, 20.0], "luka": [6, 24.0], "banting": [8, 22.0],
	# A grid, four across.
	"hantam": [16, 30.0, 4],
}
const MOVES := {
	&"tusuk": {"warn": 0.58, "strike": 0.24, "open": 0.75, "damage": 16.0},
	&"sapu": {"warn": 0.62, "strike": 0.26, "open": 0.8, "damage": 14.0},
	&"banting": {"warn": 0.9, "strike": 0.16, "open": 1.05, "damage": 22.0},
	&"ombak": {"warn": 0.6, "strike": 0.2, "open": 0.7, "damage": 0.0},
}
const THRUST_REACH := 126.0
const SWEEP_REACH := 74.0
const SLAM_REACH := 50.0

var foe := Foe.STALK
var move: StringName = &""
## What Raka is in the middle of: a cut, a guard, a roll or a stumble.
var acting: StringName = &""
var breath := 100.0
## Which cut of the three, from 0.
var cut := 0
## The finishing art's gauge.
var energy := 0.0

var _boss: Node
var _meeting: Node
var _player: Player
var _sprite: AnimatedSprite2D
var _timer := 0.0
var _lasts := 0.0
var _queued := false
var _landed := false
var _rest := 0.0
var _roll_way := 1.0
var _roll_pending := 0.0
## Which way he faced before Alt went down: the walk it rides on must not turn him.
var _faced := 1
var _ghost_in := 0.0
## Both stop dead for a moment when steel meets.
var _freeze := 0.0
var _foe_timer := 1.6
var _struck := false
var _way := -1.0
var _turns := 0
var _follow: StringName = &""
var _leap_to := 0.0
var _mark: Line2D
var _art_step := 0
var _jolt := 0.0
var _glint: Polygon2D


static func ensure_actions() -> void:
	# Added here, not in project.godot, which the open editor owns.
	for action: Array in [[&"serang", KEY_J, MOUSE_BUTTON_RIGHT], [&"tangkis", KEY_K, MOUSE_BUTTON_LEFT],
			[&"guling", KEY_ALT, MOUSE_BUTTON_NONE], [&"jurus", KEY_Q, MOUSE_BUTTON_MIDDLE]]:
		if InputMap.has_action(action[0]):
			continue
		InputMap.add_action(action[0])
		var key := InputEventKey.new()
		key.physical_keycode = action[1]
		InputMap.action_add_event(action[0], key)
		if action[2] != MOUSE_BUTTON_NONE:
			var click := InputEventMouseButton.new()
			click.button_index = action[2]
			InputMap.action_add_event(action[0], click)


func setup(boss: Node, meeting: Node, player: Player) -> void:
	_boss = boss
	_meeting = meeting
	_player = player
	_sprite = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_meeting.set("boss_drives", true)
	_mark = Line2D.new()
	_mark.width = 2.0
	_mark.visible = false
	_mark.material = _unshaded()
	add_child(_mark)
	# The glint at the spear's point that says it is coming.
	_glint = Polygon2D.new()
	_glint.polygon = PackedVector2Array([Vector2(0, -9), Vector2(2, -2), Vector2(9, 0), Vector2(2, 2),
		Vector2(0, 9), Vector2(-2, 2), Vector2(-9, 0), Vector2(-2, -2)])
	_glint.color = Color(1.0, 0.85, 0.9)
	_glint.material = _unshaded()
	_glint.visible = false
	_glint.z_index = 4
	add_child(_glint)


## Each frame of the fight. `calm` keeps him still; Raka may still act.
func tick(delta: float, calm: bool, fierce: bool) -> void:
	if _freeze > 0.0:
		_freeze -= delta
		_sprite.speed_scale = 0.0
		return
	_sprite.speed_scale = 1.0
	_read_buttons(delta)
	if acting != &"":
		_act(delta)
	_recover(delta)
	_drive(delta, calm, fierce)


func _read_buttons(delta: float) -> void:
	var push := Input.get_axis(&"move_left", &"move_right")
	var stepped := Input.is_action_just_pressed(&"move_left") or Input.is_action_just_pressed(&"move_right")
	if not Input.is_action_pressed(&"guling"):
		_faced = _player.facing
	if Input.is_action_just_pressed(&"guling") or (stepped and Input.is_action_pressed(&"guling")):
		# A moment's grace, so Alt may go down just before the direction.
		_roll_pending = 0.09
	if _roll_pending > 0.0:
		_roll_pending -= delta
		if push != 0.0 or _roll_pending <= 0.0:
			_player._update_facing(float(_faced))
			roll(signf(push) if push != 0.0 else -float(_faced))
	if Input.is_action_just_pressed(&"jurus"):
		unleash()
	elif Input.is_action_just_pressed(&"serang"):
		attack()
	elif Input.is_action_pressed(&"tangkis") and acting == &"":
		guard()


## A cut. Pressed again while one is going, the next of the three follows it.
func attack() -> void:
	if acting in [&"serang", &"serang2", &"serang3"]:
		_queued = true
		return
	if acting == &"" or acting == &"tangkis":
		_cut(0)


func _cut(which: int) -> void:
	var data: Dictionary = COMBO[which]
	if breath <= 0.0 or not _player.is_on_floor():
		return
	release()
	cut = which
	var murkala := _meeting.get("murkala") as Node2D
	var push := Input.get_axis(&"move_left", &"move_right")
	var toward := push if push != 0.0 else murkala.position.x - _player.position.x
	_player._update_facing(signf(toward))
	_begin(data.anim, data.end)
	_spend(data.breath)
	_queued = false
	_landed = false
	_sound(data.sound, -5.0)


func guard() -> void:
	if acting != &"" or not _player.is_on_floor():
		return
	var murkala := _meeting.get("murkala") as Node2D
	_player._update_facing(signf(murkala.position.x - _player.position.x))
	_begin(&"tangkis", INF)


## The finishing art, once the gauge is full: nothing touches him while it goes.
func unleash() -> void:
	if energy < 100.0 or int(_boss.get("phase")) != 2 or acting in [&"jurus", &"kena", &"guling"] or not _player.is_on_floor():
		return
	release()
	var murkala := _meeting.get("murkala") as Node2D
	_player._update_facing(signf(murkala.position.x - _player.position.x))
	_begin(&"jurus", ART_LASTS)
	energy = 0.0
	_art_step = 0
	# He is caught where he stands.
	_stagger()
	_foe_timer = ART_LASTS + 0.4
	_sound("jurus", -1.0)
	_boss.call("_flash", Color(1.0, 0.82, 0.3, 0.35), 0.4)


func _art() -> void:
	var murkala := _meeting.get("murkala") as Node2D
	if _art_step == 0 and _timer >= ART_CAST_AT:
		_art_step = 1
		_boss.call("gate", murkala.position + Vector2(0, -42), _player.facing, 1.0)
	if _art_step == 1 and _timer >= ART_CAST_AT + float(_boss.call("gate_impact")):
		_art_step = 2
		_play("hantam", murkala.position + Vector2(0, -40), false, 2.0)
		_sound("hantam", 0.0)
		_boss.call("_shake", 0.5, 5.0)
		_boss.call("_flash", Color(1.0, 0.95, 0.75, 0.6), 0.35)
		_boss.call("hit_murkala", ART_DAMAGE, murkala.position + Vector2(0, -30))


func _gain(amount: float) -> void:
	energy = minf(energy + amount, 100.0)


## `way` is -1 or 1. He keeps facing as he did: the other way round it is a roll backwards.
func roll(way: float) -> void:
	_roll_pending = 0.0
	var cutting := acting in [&"serang", &"serang2", &"serang3"]
	if acting == &"guling" or acting == &"kena" or (cutting and not _landed):
		return
	if breath <= 0.0 or not _player.is_on_floor():
		return
	release()
	_roll_way = way
	_begin(&"guling", ROLL_LASTS)
	if way != float(_player.facing) and _sprite.sprite_frames.has_animation(&"guling"):
		_sprite.play_backwards(&"guling")
	_spend(ROLL_BREATH)
	_ghost_in = 0.0
	_sound("guling", -6.0)


func _begin(what: StringName, lasts: float) -> void:
	acting = what
	_timer = 0.0
	_lasts = lasts
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(false)
	_sprite.flip_h = _player.facing < 0
	if _sprite.sprite_frames.has_animation(what):
		_sprite.play(what)


func _act(delta: float) -> void:
	_timer += delta
	match acting:
		&"jurus":
			_art()
		&"guling":
			var left := 1.0 - _timer / ROLL_LASTS
			_player.move_and_collide(Vector2(_roll_way * (90.0 + 280.0 * left) * delta, 0.0))
			_ghost_in -= delta
			if _ghost_in <= 0.0:
				_ghost_in = 0.07
				_ghost()
		&"tangkis":
			if not Input.is_action_pressed(&"tangkis") and _timer >= 0.12:
				release()
				return
		&"kena":
			_player.move_and_collide(Vector2(-_player.facing * 90.0 * maxf(1.0 - _timer / _lasts, 0.0) * delta, 0.0))
		_:
			var data: Dictionary = COMBO[cut]
			# He steps into his cuts.
			if _timer < data.hit:
				_player.move_and_collide(Vector2(_player.facing * (90.0 if cut == 2 else 36.0) * delta, 0.0))
			if not _landed and _timer >= data.hit:
				_landed = true
				_slash(data)
				_judge_cut(data)
				if acting == &"":
					return
			if _queued and cut < 2 and _timer >= data.chain:
				_cut(cut + 1)
				return
	if _timer >= _lasts:
		release()


## Gives Raka back, whether what he was doing ran out or a scene is about to take him.
func release() -> void:
	if acting == &"":
		return
	acting = &""
	_queued = false
	_sprite.speed_scale = 1.0
	_player.set_physics_process(true)
	_player.state = Player.State.IDLE
	_player.state_changed.emit(_player.state)
	_sprite.play(&"idle")


func _spend(amount: float) -> void:
	breath = maxf(breath - amount, 0.0)
	_rest = 0.5


func _recover(delta: float) -> void:
	_rest = maxf(_rest - delta, 0.0)
	if _rest <= 0.0:
		breath = minf(breath + (14.0 if acting == &"tangkis" else 48.0) * delta, 100.0)


## The crescent, alight over whatever is behind it, its foot on the ground he stands on.
func _slash(data: Dictionary) -> void:
	var size: float = data.size
	# The crescent sits this far off the middle of its frame, above or below.
	var off := 14.0 if data.fx == "sabit_naik" else -14.0
	var sprite := _play(data.fx, _player.position + Vector2(_player.facing * 20.0 * size, -24.0 - off * size),
			_player.facing < 0, size)
	(sprite.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD


func _judge_cut(data: Dictionary) -> void:
	var murkala := _meeting.get("murkala") as Node2D
	var ahead := (murkala.position.x - _player.position.x) * _player.facing
	# His robes are wide, and he has to be low enough to be cut.
	if ahead < -10.0 or ahead > REACH + (30.0 if cut == 2 else 16.0) or murkala.position.y < STAND - 30.0:
		return
	var at := Vector2(murkala.position.x - _player.facing * 14.0, FLOOR - 30.0)
	var share := 2.0 if foe == Foe.STAGGER else 1.5 if foe == Foe.OPEN else 1.0
	if not _boss.call("hit_murkala", data.damage * share, at):
		_play("tangkis", at, false)
		_sound("tangkis", -6.0)
		return
	_play("hantam", at, false, 1.3 if cut == 2 else 1.0)
	_sound("kena", -2.0)
	_gain(7.0)
	_jolt = 0.16 if cut == 2 else 0.09
	_freeze = 0.11 if cut == 2 else 0.05
	murkala.position.x = clampf(murkala.position.x + _player.facing * (10.0 if cut == 2 else 3.0), ARENA.x, ARENA.y)
	var flash := murkala.create_tween()
	flash.tween_property(murkala, "self_modulate", Color(2.6, 2.0, 1.6), 0.04)
	flash.tween_property(murkala, "self_modulate", Color.WHITE, 0.16)


## A blow arriving from `from`. A roll passes through it, a raised keris takes it or, raised
## just now, throws it back.
func blow(damage: float, from: float) -> void:
	if acting == &"jurus":
		return
	if acting == &"guling" and _timer >= ROLL_SAFE.x and _timer <= ROLL_SAFE.y:
		return
	var toward := signf(from - _player.position.x)
	if acting == &"tangkis" and (toward == 0.0 or toward == float(_player.facing)):
		var at := _player.position + Vector2(_player.facing * 14.0, -26.0)
		if _timer <= PARRY_WITHIN:
			_play("hantam", at, false, 1.5)
			_play("tepis", at, false, 1.6)
			_gain(35.0)
			_sound("tepis", -2.0)
			_freeze = 0.14
			breath = minf(breath + 25.0, 100.0)
			_stagger()
			_boss.call("parried")
			return
		_spend(GUARD_BREATH)
		_play("tangkis", at, false, 1.6)
		_sound("tangkis", -3.0)
		_freeze = 0.05
		if breath > 0.0:
			_boss.call("struck", damage * 0.25)
			return
	release()
	_gain(5.0)
	_play("luka", _player.position + Vector2(0, -26), false, 1.6)
	_sound("luka", -2.0)
	_freeze = 0.08
	_begin(&"kena", 0.24)
	_boss.call("struck", damage)


func _stagger() -> void:
	foe = Foe.STAGGER
	_foe_timer = 1.5
	_follow = &""
	_mark.visible = false
	_glint.visible = false


## Murkala and his spear.
func _drive(delta: float, calm: bool, fierce: bool) -> void:
	var murkala := _meeting.get("murkala") as Sprite2D
	var gap := _player.position.x - murkala.position.x
	if foe == Foe.STALK or foe == Foe.OPEN:
		_face(murkala, signf(gap) if gap != 0.0 else _way)
	_foe_timer -= delta
	var spear := _meeting.get("spear") as Sprite2D
	var aim := 0.0
	var reach := 0.0
	var low := 0.0
	var lean := 0.0
	var height := STAND
	match foe:
		Foe.STALK:
			if not calm:
				if absf(gap) > 66.0:
					murkala.position.x = clampf(murkala.position.x + _way * (52.0 if fierce else 38.0) * delta, ARENA.x, ARENA.y)
				if _foe_timer <= 0.0 and absf(gap) < 220.0:
					warn(_choose(absf(gap)), fierce)
		Foe.WARN:
			var data: Dictionary = MOVES[move]
			match move:
				&"tusuk":
					aim = PI / 2.0
					reach = -18.0
					low = 26.0
					lean = -0.08
				&"sapu":
					aim = -0.9
					reach = -8.0
					lean = -0.12
				&"banting":
					aim = PI
					low = -10.0
					height = STAND - 74.0
					if _foe_timer > 0.3:
						_leap_to = clampf(_player.position.x, ARENA.x, ARENA.y)
					murkala.position.x = move_toward(murkala.position.x, _leap_to, 260.0 * delta)
					_mark.points = PackedVector2Array([Vector2(_leap_to - SLAM_REACH, FLOOR - 1.0), Vector2(_leap_to + SLAM_REACH, FLOOR - 1.0)])
				&"ombak":
					aim = -0.3
					low = -22.0
			_mark.default_color = Color(1.0, 0.25, 0.3, 0.5 + 0.45 * sin(_foe_timer * 34.0))
			_glint.rotation += delta * 9.0
			_glint.scale = Vector2.ONE * clampf(_foe_timer / float(data.warn) * 1.6, 0.25, 1.3)
			_glint.position = murkala.position + Vector2(_way * 22.0, -112.0 + low)
			if _foe_timer <= 0.0:
				_let_fly(murkala, data)
		Foe.STRIKE:
			var lasts: float = MOVES[move].strike
			var part := clampf(1.0 - _foe_timer / lasts, 0.0, 1.0)
			match move:
				&"tusuk":
					aim = PI / 2.0
					reach = 34.0
					low = 26.0
					lean = 0.14
					murkala.position.x = clampf(murkala.position.x + _way * 340.0 * (1.0 - part * 0.8) * delta, ARENA.x, ARENA.y)
					_judge_spear(murkala)
				&"sapu":
					aim = lerpf(-0.9, 2.6, 1.0 - pow(1.0 - part, 2.0))
					reach = 10.0
					lean = 0.14
					_judge_spear(murkala)
				&"banting":
					aim = PI
					low = 14.0
					height = lerpf(STAND - 74.0, STAND, part * part)
				_:
					low = 16.0
			if foe == Foe.STRIKE and _foe_timer <= 0.0:
				_recoil(murkala, fierce)
		Foe.OPEN:
			aim = 2.1 if move == &"sapu" else 0.45
			lean = 0.05
			if _foe_timer <= 0.0:
				foe = Foe.STALK
				_foe_timer = 0.8 if fierce else 1.3
		Foe.STAGGER:
			aim = -1.6
			low = 18.0
			lean = -0.2
			if _foe_timer <= 0.0:
				foe = Foe.STALK
				_foe_timer = 0.9
	_jolt = move_toward(_jolt, 0.0, delta * 0.7)
	murkala.rotation = lerp_angle(murkala.rotation, (lean - _jolt) * _way, minf(delta * 16.0, 1.0))
	if move == &"banting" and foe == Foe.STRIKE:
		murkala.position.y = height
	else:
		murkala.position.y = move_toward(murkala.position.y, height, 300.0 * delta)
	var smooth := minf(delta * (30.0 if foe == Foe.STRIKE else 13.0), 1.0)
	spear.position.x = lerpf(spear.position.x, (27.0 + reach) * _way, smooth)
	spear.position.y = lerpf(spear.position.y, -54.0 + low - 2.0 - 2.0 * sin(Time.get_ticks_msec() * 0.0016), smooth)
	# The blade points up at rest; turning it toward him is turning it the way he faces.
	spear.rotation = lerp_angle(spear.rotation, aim * _way, smooth)


func _choose(distance: float) -> StringName:
	_turns += 1
	if distance > 110.0:
		return ([&"tusuk", &"banting", &"ombak", &"tusuk"] as Array[StringName])[_turns % 4]
	return ([&"sapu", &"tusuk", &"banting", &"sapu", &"ombak"] as Array[StringName])[_turns % 5]


## Announces a blow: the spear drawn back, a glint at its point and its reach on the floor.
func warn(which: StringName, fierce: bool = false) -> void:
	var murkala := _meeting.get("murkala") as Sprite2D
	_face(murkala, signf(_player.position.x - murkala.position.x))
	move = which
	foe = Foe.WARN
	_foe_timer = float(MOVES[which].warn) * (0.76 if fierce else 1.0)
	# In the worst of it a sweep is followed at once by the point.
	_follow = &"tusuk" if fierce and which == &"sapu" else &""
	_leap_to = _player.position.x
	var far := THRUST_REACH + 34.0 if which == &"tusuk" else SWEEP_REACH
	var from := murkala.position.x - (SWEEP_REACH if which == &"sapu" else 0.0) * _way
	_mark.points = PackedVector2Array([Vector2(from, FLOOR - 1.0), Vector2(murkala.position.x + far * _way, FLOOR - 1.0)])
	_mark.visible = which != &"ombak"
	_glint.visible = true
	var flush := murkala.create_tween()
	flush.tween_property(murkala, "self_modulate", Color(2.2, 0.55, 0.7), 0.12)
	flush.tween_property(murkala, "self_modulate", Color.WHITE, 0.3)
	_meeting.call("gesture", _foe_timer + 0.25)
	_sound("awas", -7.0)


func _let_fly(murkala: Sprite2D, data: Dictionary) -> void:
	foe = Foe.STRIKE
	_foe_timer = data.strike
	_struck = false
	_mark.visible = false
	_glint.visible = false
	match move:
		&"tusuk":
			_sound("tebas3", -1.0)
			_play("tusuk", murkala.position + Vector2(_way * 80.0, -22.0), _way < 0.0)
		&"sapu":
			_sound("tebas2", -1.0)
			_play("sapu", murkala.position + Vector2(0, -24.0), _way < 0.0)
		&"ombak":
			_boss.call("_send_ripple")


func _recoil(murkala: Sprite2D, fierce: bool) -> void:
	if move == &"banting":
		murkala.position.y = STAND
		_sound("banting", 0.0)
		_play("banting", Vector2(murkala.position.x, FLOOR - 27.0), false)
		_boss.call("_shake", 0.4, 4.0)
		if absf(_player.position.x - murkala.position.x) <= SLAM_REACH:
			foe = Foe.OPEN
			_foe_timer = MOVES[move].open
			blow(MOVES[move].damage, murkala.position.x)
			return
	if _follow != &"":
		warn(_follow, false)
		_foe_timer = 0.34
		return
	foe = Foe.OPEN
	_foe_timer = float(MOVES[move].open) * (0.75 if fierce else 1.0)


func _judge_spear(murkala: Sprite2D) -> void:
	if _struck:
		return
	var gap := _player.position.x - murkala.position.x
	if move == &"tusuk":
		var ahead := gap * _way
		# The shaft is at his waist: a jump clears it.
		if ahead < -10.0 or ahead > THRUST_REACH or _player.position.y < FLOOR - 20.0:
			return
	elif absf(gap) > SWEEP_REACH or _player.position.y < FLOOR - 30.0:
		return
	# Met once, however it is met.
	_struck = true
	blow(MOVES[move].damage, murkala.position.x)


func _face(murkala: Sprite2D, way: float) -> void:
	if way == 0.0 or way == _way:
		return
	_way = way
	murkala.flip_h = way < 0.0
	for side in [-1.0, 1.0]:
		var eye := murkala.get_node("Mata%d" % int(side)) as ColorRect
		eye.position.x = side * 3.0 - 5.0 * way


## Puts the spear and him back to standing.
func rest() -> void:
	release()
	foe = Foe.STALK
	_foe_timer = 1.8
	_follow = &""
	_freeze = 0.0
	_roll_pending = 0.0
	breath = 100.0
	_mark.visible = false
	_glint.visible = false
	var murkala := _meeting.get("murkala") as Sprite2D
	murkala.rotation = 0.0
	murkala.position.y = STAND


## Where he was a moment ago, fading.
func _ghost() -> void:
	var texture := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	var ghost := Sprite2D.new()
	ghost.texture = texture
	ghost.flip_h = _sprite.flip_h
	ghost.position = _player.position + _sprite.position + _sprite.offset
	ghost.modulate = Color(1.0, 0.8, 0.4, 0.45)
	ghost.material = _unshaded()
	add_child(ghost)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.22)
	fade.tween_callback(ghost.queue_free)


## One of the drawn effects, played once.
func _play(effect: String, at: Vector2, flip: bool, size: float = 1.0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/effects/boss/%s.png" % effect)
	var count: int = ART[effect][0]
	if ART[effect].size() > 2:
		sprite.hframes = ART[effect][2]
		sprite.vframes = ceili(count / float(sprite.hframes))
	else:
		sprite.hframes = count
	sprite.scale = Vector2.ONE * size
	sprite.flip_h = flip
	sprite.position = at.round()
	sprite.z_index = 4
	sprite.material = _unshaded()
	add_child(sprite)
	var run := sprite.create_tween()
	run.tween_property(sprite, "frame", count - 1, (count - 1) / float(ART[effect][1]))
	run.tween_interval(1.0 / float(ART[effect][1]))
	run.tween_callback(sprite.queue_free)
	return sprite


func _unshaded() -> CanvasItemMaterial:
	var material := CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return material


func _sound(which: String, volume: float) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = load("res://assets/audio/murkala/%s.wav" % which)
	sound.bus = &"SFX"
	sound.volume_db = volume
	add_child(sound)
	sound.play()
	sound.finished.connect(sound.queue_free)
