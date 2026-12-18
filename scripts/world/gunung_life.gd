extends Node2D
## What moves on the path up the mountain: grass that leans in the wind and bends as people
## push through it, monkeys swinging their tails, rabbits that bolt, birds going over.
## Presentation only.

const FLOOR := 192.0
## How near someone has to come to a tuft to brush it.
const BRUSH := 20.0
const SPRING := 55.0
const DAMP := 5.5
const SCARE := 78.0
const CAST := preload("res://shaders/lighting/cast_shadow.gdshader")
## How a standing thing's shadow lies on the ground: away from the sun, flattened.
const SUN_X := Vector2(1, 0)
const SUN_Y := Vector2(-0.7, -0.26)
const WIND := preload("res://shaders/environment/tree_wind.gdshader")
## A tree is a heavy spring: the wind leans on it and it swings back past upright.
const TREE_SPRING := 9.0
const TREE_DAMP := 1.3
## One bound of a rabbit: how long it takes and how high it goes.
const BOUND_TIME := 0.42
const BOUND_HIGH := 15.0
const CROUCH_TIME := 0.22
const LAND_TIME := 0.26
## How far a macaque will jump to another tree.
const LEAP_REACH := 520.0

@export var bird_frames: Array[Texture2D] = []
@export var rabbit_frames: Array[Texture2D] = []
@export var monkey_frames: Array[Texture2D] = []
## Twenty to a kind of deer: eight of walking, six from head up to head in the grass, six running.
@export var deer_frames: Array[Texture2D] = []
## White hen, brown hen, rooster, chick. Thirteen to a kind of chicken: standing, four walking, four pecking, four flapping.
@export var chicken_frames: Array[Texture2D] = []

var _time := 0.0
var _until_birds := 2.5
var _random := RandomNumberGenerator.new()
## tuft -> [bend, speed]
var _grass: Dictionary = {}
## rabbit -> {home, from, to, t}
var _rabbits: Dictionary = {}
var _birds: Array[Dictionary] = []
var _last: Dictionary = {}
## who casts it -> the shadow sprite
var _falls: Dictionary = {}
var _fall_material: ShaderMaterial
## frame -> empty rows under the animal's feet, so it is its feet that touch the ground
var _under: Dictionary = {}
## chicken -> {home, to, mode, t, span}
var _chickens: Dictionary = {}
var _clucks: Array[AudioStream] = []
var _crow: AudioStream
var _until_cluck := 1.0
var _until_crow := 5.0
## deer -> {home, to, walking, head (0 up, 1 in the grass), head_to, wait, step}
var _deer: Dictionary = {}
var _trees: Array[Node2D] = []
## tree -> [bend in pixels, speed, material, how hard it was shaken, seconds since]
var _sway: Dictionary = {}
## monkey -> {tree, at (from the tree's foot), mode, t, wait, from, to, next, span}
var _monkeys_at: Dictionary = {}


func _ready() -> void:
	_random.randomize()
	# Just before drawing, when the camera has finished moving for this frame.
	RenderingServer.frame_pre_draw.connect(_pin_light)
	for node in get_tree().get_nodes_in_group(&"gunung_rumput"):
		if owner.is_ancestor_of(node):
			_grass[node] = [0.0, 0.0]
	for node in get_tree().get_nodes_in_group(&"gunung_pohon"):
		if owner.is_ancestor_of(node):
			var tree := node as Sprite2D
			_trees.append(tree)
			var material := ShaderMaterial.new()
			material.shader = WIND
			var size := tree.texture.get_size()
			material.set_shader_parameter(&"region", Vector4(tree.region_rect.position.x / size.x, tree.region_rect.position.y / size.y,
				tree.region_rect.size.x / size.x, tree.region_rect.size.y / size.y))
			material.set_shader_parameter(&"pixel", Vector2.ONE / size)
			material.set_shader_parameter(&"phase", tree.position.x * 0.07)
			tree.material = material
			_sway[tree] = [0.0, 0.0, material, 0.0, 9.0]
	for monkey: Node2D in $"../Monyet".get_children():
		var nearest: Node2D = null
		for tree: Node2D in $"../Pohon".get_children():
			if nearest == null or absf(tree.position.x - monkey.position.x) < absf(nearest.position.x - monkey.position.x):
				nearest = tree
		_monkeys_at[monkey] = {"tree": nearest, "at": monkey.position - nearest.position, "mode": &"sit",
			"t": 0.0, "wait": _random.randf_range(1.5, 6.0)}
	for deer: Sprite2D in $"../Rusa".get_children():
		deer.flip_h = _random.randf() < 0.5
		_cast_shadow(deer, [34.0, 30.0, 27.0, 24.0, 19.0][int(deer.get_meta(&"jenis"))])
		_deer[deer] = {"home": deer.position.x, "to": deer.position.x, "walking": false,
			"head": _random.randf(), "head_to": 1.0, "wait": _random.randf_range(0.5, 4.0), "step": 0.0}
	for n in 3:
		_clucks.append(load("res://assets/audio/gunung/cluck%d.wav" % (n + 1)) as AudioStream)
	_crow = load("res://assets/audio/gunung/crow.wav") as AudioStream
	for hen: Sprite2D in $"../Ayam".get_children():
		hen.flip_h = _random.randf() < 0.5
		_cast_shadow(hen, 11.0 if int(hen.get_meta(&"jenis")) == 3 else 21.0)
		_chickens[hen] = {"home": hen.position.x, "to": hen.position.x, "mode": &"idle", "t": 0.0, "span": _random.randf_range(0.2, 2.0)}
	for rabbit: Node2D in $"../Kelinci".get_children():
		_rabbits[rabbit] = {"t": -1.0, "from": rabbit.position.x, "to": rabbit.position.x, "bounds": 0}


## The light lies over the screen but belongs to the place: tell it where the screen is.
func _pin_light() -> void:
	if not is_inside_tree():
		return
	var left := get_viewport().get_canvas_transform().affine_inverse().origin.x
	for path: NodePath in [^"../Sinar/Cahaya", ^"../CahayaTanah/Sorot"]:
		((get_node(path) as CanvasItem).material as ShaderMaterial).set_shader_parameter(&"scroll", left)


## How hard it is blowing at x just now, 0 to 1: gusts roll along the path.
func gust_at(x: float) -> float:
	var wave := 0.5 + 0.5 * sin(_time * 0.7 - x * 0.004)
	return lerpf(0.25, 1.0, wave * wave)


func _blow(delta: float, centre: float) -> void:
	for tree in _trees:
		var state: Array = _sway[tree]
		var x := tree.position.x
		var gust := gust_at(x)
		var force := gust * (9.0 + 7.0 * sin(_time * 1.35 - x * 0.013) + 3.0 * sin(_time * 3.1 - x * 0.037))
		state[4] += delta
		var shaking: float = state[3] * exp(-2.6 * state[4])
		state[1] += (force - TREE_SPRING * state[0] - TREE_DAMP * state[1]) * delta
		state[0] = clampf(state[0] + state[1] * delta, -9.0, 11.0)
		var material: ShaderMaterial = state[2]
		material.set_shader_parameter(&"bend", state[0] + shaking * sin(state[4] * 17.0))
		material.set_shader_parameter(&"stir", 0.2 + 0.4 * gust + absf(shaking) * 0.45)
	var leaves := $"../Daun" as CPUParticles2D
	var blowing := gust_at(centre)
	leaves.gravity = Vector2(-4.0 - 34.0 * blowing, 7.0)
	leaves.speed_scale = lerpf(0.85, 1.35, blowing)


## Something heavy has left or caught this tree: it shudders and lets go of its leaves.
func shake(tree: Sprite2D, way: float) -> void:
	var state: Array = _sway[tree]
	state[3] = 6.5 * way
	state[4] = 0.0
	var daun := $"../Daun" as CPUParticles2D
	var burst := CPUParticles2D.new()
	burst.name = "Hamburan"
	burst.texture = daun.texture
	burst.material = daun.material
	burst.color_initial_ramp = daun.color_initial_ramp
	burst.z_index = 4
	burst.position = tree.position + Vector2(0, -135)
	burst.one_shot = true
	burst.explosiveness = 0.82
	burst.amount = 38
	burst.lifetime = 4.2
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	burst.emission_rect_extents = Vector2(72, 50)
	burst.scale_amount_min = 1.0
	burst.scale_amount_max = 1.3
	burst.direction = Vector2(way * 0.4, -1)
	burst.spread = 85.0
	burst.initial_velocity_min = 25.0
	burst.initial_velocity_max = 85.0
	burst.damping_min = 18.0
	burst.damping_max = 40.0
	burst.gravity = Vector2(-22, 48)
	burst.angular_velocity_min = -180.0
	burst.angular_velocity_max = 180.0
	burst.anim_speed_min = 4.0
	burst.anim_speed_max = 9.0
	burst.anim_offset_max = 1.0
	burst.finished.connect(burst.queue_free)
	add_child(burst)


## How far the top of a tree is leaning, in pixels.
func lean_of(tree: Node) -> float:
	return (_sway.get(tree, [0.0]) as Array)[0]


## Lays the silhouette of whoever is moving about on the ground, frame by frame.
func _cast_all(leads: Array[Node2D]) -> void:
	if _fall_material == null:
		_fall_material = ShaderMaterial.new()
		_fall_material.shader = CAST
		_fall_material.set_shader_parameter(&"strength", 0.62)
	for lead in leads:
		for part: AnimatedSprite2D in lead.find_children("*", "AnimatedSprite2D", true, false):
			if part.sprite_frames and part.visible and part.sprite_frames.has_animation(part.animation):
				var texture := part.sprite_frames.get_frame_texture(part.animation, part.frame)
				_cast_one(part, lead, texture, part.centered, part.offset, part.flip_h)
				break
	for animal: Sprite2D in _chickens.keys() + _rabbits.keys():
		_cast_one(animal, animal, animal.texture, animal.centered, animal.offset, animal.flip_h)


func _cast_one(part: Node2D, body: Node2D, texture: Texture2D, centered: bool, offset: Vector2, flip: bool) -> void:
	var fall: Sprite2D = _falls.get(part)
	if fall == null:
		fall = Sprite2D.new()
		fall.material = _fall_material
		$"../BayanganJatuh".add_child(fall)
		_falls[part] = fall
	fall.texture = texture
	fall.centered = centered
	fall.offset = offset
	fall.flip_h = flip
	fall.visible = body.is_visible_in_tree()
	# Feet stay on the ground line, so a jump throws the shadow further off.
	var ground := Vector2(body.global_position.x, FLOOR + (body.global_position.y - FLOOR if body is Sprite2D else 0.0))
	var local := part.global_transform
	local.origin -= ground
	fall.global_transform = Transform2D(SUN_X, SUN_Y, ground) * local


## How far a tuft is pushed over by somebody, without the wind.
func bend_of(tuft: Node) -> float:
	return (_grass.get(tuft, [0.0, 0.0]) as Array)[0]


func _leads() -> Array[Node2D]:
	var leads: Array[Node2D] = []
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player:
		leads.append(player)
	var fillya := get_node_or_null("../Cerita/Fillya") as Node2D
	if fillya:
		leads.append(fillya)
	return leads


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_time += delta
	var leads := _leads()
	var moves: Array[float] = []
	for lead in leads:
		moves.append((lead.position.x - float(_last.get(lead, lead.position.x))) / maxf(delta, 0.001))
		_last[lead] = lead.position.x
	# Deer go through the grass behind the path: [x, how fast].
	var wading: Array[Vector2] = []
	for deer: Node2D in _deer:
		wading.append(Vector2(deer.position.x, (deer.position.x - float(_last.get(deer, deer.position.x))) / maxf(delta, 0.001)))
		_last[deer] = deer.position.x
	var camera := get_viewport().get_camera_2d()
	var centre := camera.get_screen_center_position().x if camera else 213.0
	for tuft: Node2D in _grass:
		var x := tuft.position.x
		if absf(x - centre) > 340.0:
			continue
		var state: Array = _grass[tuft]
		var push := 0.0
		for i in leads.size():
			var near := 1.0 - absf(leads[i].position.x - x) / BRUSH
			if near > 0.0 and leads[i].position.y > FLOOR - 24.0:
				push += near * clampf(moves[i] / 45.0, -2.0, 2.0) * 16.0
		if tuft.get_parent().name == &"Rumput":
			for deer in wading:
				var close := 1.0 - absf(deer.x - x) / 28.0
				if close > 0.0:
					push += close * clampf(deer.y / 28.0, -2.6, 2.6) * 17.0
		state[1] += (push - SPRING * state[0] - DAMP * state[1]) * delta
		state[0] = clampf(state[0] + state[1] * delta, -0.75, 0.75)
		# Gusts travel along the path instead of moving everything at once.
		var gust := gust_at(x)
		var wind := (0.07 + sin(_time * 1.9 - x * 0.021) * 0.11 + sin(_time * 3.7 - x * 0.05) * 0.04) * gust
		tuft.skew = wind + float(state[0])
	_blow(delta, centre)
	_clear_view(delta, leads)
	_monkeys(delta, leads)
	_hop(delta, leads)
	_herd(delta, leads)
	_flock(delta, leads)
	_cast_all(leads)
	_fly(delta, centre)


## A tree by the camera thins while Raka is behind it, so he is never lost.
func _clear_view(delta: float, leads: Array[Node2D]) -> void:
	if leads.is_empty():
		return
	var him := leads[0].get_global_transform_with_canvas().origin.x
	for tree: Node2D in get_tree().get_nodes_in_group(&"gunung_dekat"):
		if not owner.is_ancestor_of(tree):
			continue
		var gap := absf(tree.get_global_transform_with_canvas().origin.x - him)
		var wanted := lerpf(0.22, 1.0, smoothstep(105.0, 175.0, gap))
		tree.modulate.a = lerpf(tree.modulate.a, wanted, 1.0 - exp(-6.0 * delta))


## Where a place on a tree is just now, with the tree bent by the wind.
func _on_tree(tree: Sprite2D, at: Vector2) -> Vector2:
	var up := clampf(-at.y / tree.region_rect.size.y, 0.0, 1.0)
	return tree.position + at + Vector2(lean_of(tree) * up * up, 0.0)


func _choose_tree(from: Sprite2D) -> Sprite2D:
	var taken: Array[Node] = []
	for run: Dictionary in _monkeys_at.values():
		taken.append(run["tree"])
	var near: Array[Sprite2D] = []
	var free: Array[Sprite2D] = []
	for tree: Sprite2D in $"../Pohon".get_children():
		if not tree.is_in_group(&"gunung_pohon") or tree.region_rect.size.y < 180.0 or tree == from:
			continue
		if absf(tree.position.x - from.position.x) <= LEAP_REACH:
			near.append(tree)
			if tree not in taken:
				free.append(tree)
	if not free.is_empty():
		return free[_random.randi() % free.size()]
	return near[_random.randi() % near.size()] if not near.is_empty() else null


func _monkeys(delta: float, leads: Array[Node2D]) -> void:
	var order := [0, 1, 2, 1]
	var i := 0
	for monkey: Sprite2D in _monkeys_at:
		i += 1
		var run: Dictionary = _monkeys_at[monkey]
		var tree: Sprite2D = run["tree"]
		run["t"] = float(run["t"]) + delta
		var t: float = run["t"]
		match run["mode"]:
			&"sit":
				var frame: int = order[int(_time * 2.6 + i * 1.7) % 4]
				if fmod(_time + i * 1.3, 4.1) < 0.16:
					frame = 3
				monkey.texture = monkey_frames[frame]
				monkey.scale = Vector2.ONE
				monkey.rotation = 0.0
				monkey.position = _on_tree(tree, run["at"]) + Vector2(0, sin(_time * 2.1 + i) * 0.6)
				if not leads.is_empty():
					monkey.flip_h = leads[0].position.x < monkey.position.x
				if t > float(run["wait"]):
					var next := _choose_tree(tree)
					if next == null:
						run["t"] = 0.0
					else:
						run["next"] = next
						run["mode"] = &"crouch"
						run["t"] = 0.0
			&"crouch":
				var next: Sprite2D = run["next"]
				monkey.flip_h = next.position.x < monkey.position.x
				monkey.texture = monkey_frames[4]
				var k := sin(minf(t / CROUCH_TIME, 1.0) * PI * 0.5)
				monkey.scale = Vector2(1.0 + 0.12 * k, 1.0 - 0.14 * k)
				monkey.position = _on_tree(tree, run["at"]) + Vector2(0, 2.0 * k)
				if t >= CROUCH_TIME:
					shake(tree, -signf(next.position.x - tree.position.x))
					run["from"] = monkey.position
					run["to"] = Vector2(_random.randf_range(24.0, 34.0) * (1.0 if _random.randf() < 0.5 else -1.0), _random.randf_range(-106.0, -86.0))
					run["span"] = clampf(absf(next.position.x - tree.position.x) / 270.0, 0.75, 1.55)
					run["tree"] = next
					run["mode"] = &"leap"
					run["t"] = 0.0
			&"leap":
				var span: float = run["span"]
				var u := minf(t / span, 1.0)
				var from: Vector2 = run["from"]
				var to := _on_tree(tree, run["to"])
				var high := 34.0 + absf(to.x - from.x) * 0.09
				var before := monkey.position
				monkey.position = Vector2(lerpf(from.x, to.x, u), lerpf(from.y, to.y, u) - 4.0 * high * u * (1.0 - u))
				monkey.texture = monkey_frames[5 if u < 0.42 else (6 if u < 0.76 else 7)]
				monkey.scale = Vector2.ONE
				var path := monkey.position - before
				if absf(path.x) > 0.01:
					var lean := clampf(atan2(path.y, absf(path.x)) * 0.6, -0.6, 0.6)
					monkey.rotation = lerp_angle(monkey.rotation, lean * signf(path.x), 1.0 - exp(-14.0 * delta))
				if u >= 1.0:
					shake(tree, signf(to.x - from.x))
					run["at"] = run["to"]
					run["mode"] = &"land"
					run["t"] = 0.0
			&"land":
				var u := minf(t / LAND_TIME, 1.0)
				var squash := sin(u * PI) * 0.16
				monkey.texture = monkey_frames[4]
				monkey.scale = Vector2(1.0 + squash, 1.0 - squash)
				monkey.rotation = lerp_angle(monkey.rotation, 0.0, 1.0 - exp(-18.0 * delta))
				monkey.position = _on_tree(tree, run["at"]) + Vector2(0, 3.0 * sin(u * PI))
				if u >= 1.0:
					run["mode"] = &"sit"
					run["t"] = 0.0
					run["wait"] = _random.randf_range(3.0, 8.0)


func _hop(delta: float, leads: Array[Node2D]) -> void:
	for rabbit: Sprite2D in _rabbits:
		var run: Dictionary = _rabbits[rabbit]
		if float(run["t"]) < 0.0:
			# Sitting: mostly still, with a sniff, a look up and a nibble now and then.
			var beat := fmod(_time + rabbit.position.x * 0.013, 7.0)
			var frame := 0
			if beat > 1.6 and beat < 2.7:
				frame = 1 if fmod(beat, 0.36) < 0.18 else 0
			elif beat > 3.6 and beat < 4.2:
				frame = 2
			elif beat > 5.0 and beat < 6.5:
				frame = 3 if fmod(beat, 0.5) < 0.34 else 0
			_pose(rabbit, frame, 0.0)
			rabbit.scale = Vector2(1.0, 1.0 + 0.025 * sin(_time * 3.0 + rabbit.position.x))
			for lead in leads:
				var gap := rabbit.position.x - lead.position.x
				if absf(gap) < SCARE:
					var way := signf(gap) if gap != 0.0 else 1.0
					var to := rabbit.position.x + way * _random.randf_range(150.0, 210.0)
					if to < 30.0 or to > 3300.0:
						to = rabbit.position.x - way * 230.0
					run["from"] = rabbit.position.x
					run["to"] = to
					run["bounds"] = maxi(3, roundi(absf(to - rabbit.position.x) / 48.0))
					run["t"] = 0.0
					rabbit.flip_h = to < rabbit.position.x
					break
			continue
		var bounds: int = run["bounds"]
		run["t"] = float(run["t"]) + delta / BOUND_TIME
		var t: float = minf(run["t"], float(bounds))
		var done := minf(floorf(t), bounds - 1.0)
		var u := t - done
		# Each bound eases off the ground and into the landing.
		var along := (done + lerpf(u, smoothstep(0.0, 1.0, u), 0.55)) / bounds
		rabbit.position.x = lerpf(run["from"], run["to"], along)
		var air := sin(clampf((u - 0.12) / 0.76, 0.0, 1.0) * PI)
		_pose(rabbit, 4 + mini(int(u * 8.0), 7), air * BOUND_HIGH)
		rabbit.scale = Vector2.ONE
		if t >= float(bounds):
			run["t"] = -1.0


## A soft patch of dark under the feet. It stays on the ground when the animal leaves it.
func _cast_shadow(animal: Node2D, wide: float) -> void:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	fade.colors = PackedColorArray([Color(0.03, 0.08, 0.04, 0.55), Color(0.03, 0.08, 0.04, 0.36), Color(0.03, 0.08, 0.04, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = int(wide)
	texture.height = maxi(4, int(wide * 0.26))
	var shadow := Sprite2D.new()
	shadow.name = "Bayang"
	shadow.texture = texture
	shadow.position = Vector2(0, -1)
	shadow.show_behind_parent = true
	animal.add_child(shadow)


func _stand(animal: Sprite2D, frame: Texture2D, lift: float) -> void:
	if not _under.has(frame):
		var image := frame.get_image()
		if image.is_compressed():
			image.decompress()
		var used := image.get_used_rect()
		_under[frame] = image.get_height() - used.end.y
	animal.texture = frame
	var size := frame.get_size()
	animal.offset = Vector2(-size.x / 2.0, -size.y + float(_under[frame]) - roundf(lift))


## Where a startled deer runs to: well away from whoever came, inside the woods.
func _refuge(deer: Node2D, from: Node2D) -> float:
	var way := signf(deer.position.x - from.position.x)
	if way == 0.0:
		way = 1.0
	var to := deer.position.x + way * _random.randf_range(230.0, 330.0)
	if to < 50.0 or to > 2900.0:
		to = deer.position.x - way * _random.randf_range(300.0, 380.0)
	return clampf(to, 50.0, 2900.0)


## One takes fright and the rest of its herd goes with it, the same way.
func _bolt(first: Sprite2D, from: Node2D) -> void:
	var to := _refuge(first, from)
	var at := first.position.x
	for deer: Sprite2D in _deer:
		var run: Dictionary = _deer[deer]
		if absf(deer.position.x - at) > 140.0 or float(run.get("run", -1.0)) >= 0.0:
			continue
		run["to"] = clampf(to + deer.position.x - at, 50.0, 2900.0)
		run["run"] = 0.0
		run["step"] = _random.randf() * 6.0
		run["walking"] = false


func _herd(delta: float, leads: Array[Node2D]) -> void:
	for deer: Sprite2D in _deer:
		var run: Dictionary = _deer[deer]
		var kind: int = deer.get_meta(&"jenis")
		var near: Node2D = null
		var gap := INF
		for lead in leads:
			var d := absf(lead.position.x - deer.position.x)
			if d < gap:
				gap = d
				near = lead
		if not run.has("run"):
			run["run"] = -1.0
			run["nerve"] = 0.0
		var head: float = run["head"]
		var frame: int
		var lift := 0.0
		if float(run["run"]) >= 0.0:
			# Bounding away: it gathers speed, and eases down before it stops.
			run["run"] = float(run["run"]) + delta
			var t: float = run["run"]
			var to: float = run["to"]
			var left := absf(to - deer.position.x)
			var top := 150.0 - kind * 7.0
			var speed := top * smoothstep(0.0, 0.35, t) * lerpf(0.22, 1.0, smoothstep(0.0, 70.0, left))
			deer.flip_h = to < deer.position.x
			deer.position.x = move_toward(deer.position.x, to, maxf(speed, 18.0) * delta)
			run["step"] = float(run["step"]) + delta * (5.0 + 8.0 * speed / top)
			var cycle: float = run["step"]
			frame = 14 + int(cycle) % 6
			lift = maxf(0.0, sin(cycle / 6.0 * TAU)) * 7.0 * speed / top
			head = 0.0
			if is_equal_approx(deer.position.x, to):
				run["run"] = -1.0
				run["walking"] = false
				run["home"] = to
				run["head_to"] = 0.0
				run["wait"] = _random.randf_range(2.0, 3.5)
				run["nerve"] = 0.0
		else:
			var close := near != null and gap < 105.0
			if close:
				# It looks first; a moment later, or at once if they are almost on it, it bolts.
				run["nerve"] = float(run["nerve"]) + delta * (3.5 if gap < 65.0 else 1.0)
				if float(run["nerve"]) > 0.55 + kind * 0.06:
					_bolt(deer, near)
			else:
				run["nerve"] = maxf(0.0, float(run["nerve"]) - delta)
			if run["walking"] and not close:
				head = move_toward(head, 0.0, delta * 2.2)
				if head <= 0.01:
					var to: float = run["to"]
					deer.flip_h = to < deer.position.x
					deer.position.x = move_toward(deer.position.x, to, (26.0 if kind == 4 else 20.0) * delta)
					run["step"] = float(run["step"]) + delta * (9.5 if kind == 4 else 7.5)
					if is_equal_approx(deer.position.x, to):
						run["walking"] = false
						run["head_to"] = 1.0
						run["wait"] = _random.randf_range(3.0, 7.0)
			elif close:
				run["walking"] = false
				run["head_to"] = 0.0
				deer.flip_h = near.position.x < deer.position.x
				head = move_toward(head, 0.0, delta * 4.0)
			else:
				run["wait"] = float(run["wait"]) - delta
				if float(run["wait"]) <= 0.0:
					var roll := _random.randf()
					if roll < 0.45:
						run["to"] = clampf(float(run["home"]) + _random.randf_range(-70.0, 70.0), 50.0, 2900.0)
						run["walking"] = true
					else:
						run["head_to"] = 1.0 if roll < 0.82 else 0.0
						run["wait"] = _random.randf_range(2.5, 6.5)
				head = move_toward(head, run["head_to"], delta * 1.1)
			if run["walking"] and head <= 0.01:
				frame = int(run["step"]) % 8
			elif head > 0.97:
				frame = 13 if fmod(_time + deer.position.x, 0.9) < 0.6 else 12
			else:
				frame = 8 + roundi(head * 5.0)
		run["head"] = head
		_stand(deer, deer_frames[kind * 20 + frame], lift)


## A sound from where the bird stands; it fades with distance and frees itself.
func _call_out(hen: Node2D, stream: AudioStream, volume: float) -> void:
	var chick := int(hen.get_meta(&"jenis")) == 3
	var voice := AudioStreamPlayer2D.new()
	voice.stream = stream
	voice.bus = &"SFX"
	voice.volume_db = volume
	voice.max_distance = 520.0
	voice.pitch_scale = _random.randf_range(0.92, 1.1) * (1.75 if chick else 1.0)
	voice.position = hen.position
	voice.finished.connect(voice.queue_free)
	add_child(voice)
	voice.play()


func _flock(delta: float, leads: Array[Node2D]) -> void:
	var hens: Array = _chickens.keys()
	if hens.is_empty():
		return
	_until_cluck -= delta
	if _until_cluck <= 0.0:
		_until_cluck = _random.randf_range(0.7, 2.4)
		_call_out(hens[_random.randi() % hens.size()], _clucks[_random.randi() % _clucks.size()], -13.0)
	_until_crow -= delta
	if _until_crow <= 0.0:
		_until_crow = _random.randf_range(13.0, 26.0)
		for hen: Sprite2D in hens:
			if int(hen.get_meta(&"jenis")) == 2:
				_call_out(hen, _crow, -9.0)
				break
	var mother: Sprite2D = null
	for hen: Sprite2D in hens:
		if int(hen.get_meta(&"jenis")) == 0:
			mother = hen
			break
	var chick_no := 0
	for hen: Sprite2D in hens:
		var run: Dictionary = _chickens[hen]
		if int(hen.get_meta(&"jenis")) == 3 and mother:
			# A chick keeps its own place beside the hen and scurries after her.
			var place: float = mother.position.x + [-25.0, -39.0, 24.0, 38.0][chick_no % 4]
			chick_no += 1
			run["home"] = place
			if run["mode"] != &"flee" and absf(place - hen.position.x) > 16.0:
				run["to"] = place
				run["mode"] = &"walk"
		run["t"] = float(run["t"]) + delta
		var t: float = run["t"]
		if run["mode"] != &"flee":
			for lead in leads:
				var gap := hen.position.x - lead.position.x
				if absf(gap) < 30.0:
					var way := signf(gap) if gap != 0.0 else 1.0
					var to := hen.position.x + way * _random.randf_range(60.0, 110.0)
					if to < 2930.0 or to > 3385.0:
						to = hen.position.x - way * 120.0
					run["to"] = to
					run["mode"] = &"flee"
					if _random.randf() < 0.6:
						_call_out(hen, _clucks[2], -10.0)
					break
		var frame := 0
		var lift := 0.0
		match run["mode"]:
			&"idle":
				if t > float(run["span"]):
					var roll := _random.randf()
					run["t"] = 0.0
					if roll < 0.5:
						run["mode"] = &"peck"
						run["span"] = _random.randi_range(2, 5) * 0.55
					elif roll < 0.88:
						run["mode"] = &"walk"
						var roam := 9.0 if int(hen.get_meta(&"jenis")) == 3 else 55.0
						run["to"] = clampf(float(run["home"]) + _random.randf_range(-roam, roam), 2930.0, 3385.0)
					else:
						run["mode"] = &"flap"
						run["span"] = 0.9
			&"peck":
				var u := sin(fmod(t, 0.55) / 0.55 * PI)
				frame = 0 if u < 0.15 else 5 + mini(int(u * 4.0), 3)
				if t > float(run["span"]):
					run["mode"] = &"idle"
					run["t"] = 0.0
					run["span"] = _random.randf_range(0.5, 1.8)
			&"flap":
				frame = 9 + int(t * 12.0) % 4
				lift = sin(t / 0.9 * PI) * 3.0
				if t > float(run["span"]):
					run["mode"] = &"idle"
					run["t"] = 0.0
					run["span"] = _random.randf_range(0.8, 2.2)
			_:
				var fleeing: bool = run["mode"] == &"flee"
				var to: float = run["to"]
				hen.flip_h = to < hen.position.x
				var stroll := 46.0 if int(hen.get_meta(&"jenis")) == 3 else 21.0
				hen.position.x = move_toward(hen.position.x, to, (95.0 if fleeing else stroll) * delta)
				if fleeing:
					frame = 9 + int(t * 16.0) % 4
					lift = absf(sin(t * 7.0)) * 3.0
				else:
					frame = 1 + int(t * 7.0) % 4
				if is_equal_approx(hen.position.x, to):
					run["mode"] = &"idle"
					run["t"] = 0.0
					run["span"] = _random.randf_range(0.4, 1.6)
		_stand(hen, chicken_frames[int(hen.get_meta(&"jenis")) * 13 + frame], lift)


func _pose(rabbit: Sprite2D, frame: int, lift: float) -> void:
	rabbit.texture = rabbit_frames[frame]
	var size := rabbit.texture.get_size()
	rabbit.offset = Vector2(-size.x / 2.0, -size.y - roundf(lift))


func _fly(delta: float, centre: float) -> void:
	_until_birds -= delta
	if _until_birds <= 0.0:
		_until_birds = _random.randf_range(5.0, 11.0)
		var way := 1.0 if _random.randf() < 0.5 else -1.0
		var height := _random.randf_range(22.0, 85.0)
		for n in _random.randi_range(3, 6):
			var bird := Sprite2D.new()
			bird.flip_h = way < 0.0
			bird.position = Vector2(centre - way * (250.0 + n * _random.randf_range(14.0, 26.0)), height + _random.randf_range(-16.0, 16.0))
			add_child(bird)
			_birds.append({"node": bird, "speed": way * _random.randf_range(58.0, 76.0), "phase": _random.randf() * 4.0, "age": 0.0})
	for k in range(_birds.size() - 1, -1, -1):
		var one: Dictionary = _birds[k]
		var bird: Sprite2D = one["node"]
		one["age"] = float(one["age"]) + delta
		bird.position.x += float(one["speed"]) * delta
		bird.position.y += sin(_time * 2.0 + float(one["phase"])) * 6.0 * delta
		bird.texture = bird_frames[int(_time * 9.0 + float(one["phase"])) % bird_frames.size()]
		if float(one["age"]) > 16.0:
			bird.queue_free()
			_birds.remove_at(k)
