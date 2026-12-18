extends SceneTree
## Behaviour tests for the parts every area shares: interaction, people, atmosphere.
## Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const HOUSE := "res://scenes/areas/raka_house/ground_floor.tscn"
const STATION := "res://scenes/areas/station_arunika/station_arunika.tscn"
const POINT := "res://scenes/objects/interactable.tscn"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in [
		"test_shops_are_typed",
		"test_a_shop_refuses_an_empty_wallet",
		"test_conversation_holds_raka",
		"test_space_advances_talk_without_jumping",
		"test_conversation_does_not_reopen",
		"test_disabled_points_are_ignored",
		"test_target_does_not_flicker",
		"test_door_leads_back",
		"test_people_vary",
		"test_people_face_raka",
		"test_travellers_are_data",
		"test_atmosphere_follows_the_area",
		"test_cloth_and_haze",
		"test_walkers_come_from_off_screen",
		"test_the_cat_never_vanishes",
		"test_pigeons_fly_back",
		"test_any_area_can_have_sound",
		"test_any_area_can_have_events",
		"test_neutral_light_costs_nothing",
		"test_raka_shows_what_he_feels",
		"test_raka_moves_on_whole_pixels",
	]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ["move_left", "move_right", "jump", "run", "interact", "cancel", "dialogue_advance"]:
			Input.action_release(action)
		Engine.time_scale = 1.0
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	# Real time, not frames: the sound thread lets go of stopped sounds at its own pace.
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await _loaded()


## The next area is read from disk behind a black screen. That takes as long as the disk needs,
## while frames without a window fly by, so they do not count as time that has passed.
func _loaded() -> void:
	while is_instance_valid(_game) and bool(_game.get("is_transitioning")) and (_game.get_node("Fade/Black") as ColorRect).color.a >= 1.0:
		await process_frame


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _start() -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(60)
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _open() -> bool:
	return (_node("InteractionUI/MessagePanel") as Control).visible


func _move(x: float) -> void:
	(_node("Player") as Node2D).position = Vector2(x, 192)
	await _frames(8)


## A plain point dropped into the area.
func _point(x: float, label: String) -> Interactable:
	var point := (load(POINT) as PackedScene).instantiate() as Interactable
	point.prompt_text = label
	point.message = label
	point.position = Vector2(x, 192)
	_node("Area").add_child(point)
	return point


func test_shops_are_typed() -> bool:
	await _start()
	for seller: String in ["Vendor", "MegonoSeller"]:
		var talk := _node("Area/NPCs/%s/Talk" % seller)
		_check(talk.get("item") != null and int(talk.get("price")) > 0, "%s sells through the shop script" % seller)
	var loose := _node("Area").find_children("*", "Area2D", true, false).filter(func(n: Node) -> bool:
		return n.has_meta("sells") or n.has_meta("price") or n.has_meta("tells"))
	_check(loose.is_empty(), "no behaviour hidden in metadata")
	return true


func test_a_shop_refuses_an_empty_wallet() -> bool:
	await _start()
	var bag := _node("Inventory")
	bag.set("money", 100)
	var before: Array = bag.call("item_names")
	await _move((_node("Area/NPCs/MegonoSeller") as Node2D).position.x)
	await _tap("interact")
	await _tap("interact")
	var said := (_node("InteractionUI/MessagePanel/Text") as Label).text
	_check(bag.get("money") == 100 and bag.call("item_names") == before, "nothing changes hands")
	_check("kurang" in said, "and the seller says why (%s)" % said)
	return true


## A pixel drawing shifted by half a pixel changes shape and seems to stutter, so the picture and
## the camera always sit on whole pixels while his body keeps its exact position.
func test_raka_moves_on_whole_pixels() -> bool:
	var player := await _start()
	await _move(120.0)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var camera := player.get_node("Camera2D") as Camera2D
	var loose := 0
	var travelled := player.position.x
	Input.action_press("move_right")
	for i in 90:
		await physics_frame
		var at := sprite.global_position
		var eye := camera.get_screen_center_position()
		if not (is_equal_approx(at.x, roundf(at.x)) and is_equal_approx(at.y, roundf(at.y))):
			loose += 1
	Input.action_release("move_right")
	_check(player.position.x - travelled > 30.0, "he walked (%.0f px)" % (player.position.x - travelled))
	_check(loose == 0, "and his picture was on a whole pixel every frame (%d frames off)" % loose)
	# Walking on into a run carries the stride on instead of starting over.
	Input.action_press("move_right")
	await _frames(25)
	var frame_before := sprite.frame
	Input.action_press("run")
	await _frames(2)
	_check(sprite.animation == &"run", "he runs")
	_check(sprite.frame != 0 or frame_before == 0, "and the run goes on from the stride he was in")
	Input.action_release("move_right")
	Input.action_release("run")
	return true


func test_raka_shows_what_he_feels() -> bool:
	var player := await _start()
	await _move(120.0)
	_check(player.get_node_or_null("Emote") == null, "nothing shows over him at rest")
	Input.action_press("run")
	Input.action_press("move_right")
	await _frames(60)
	_check(player.get_node_or_null("Emote") == null, "nor while he has only run a moment")
	await _frames(100)
	Input.action_release("move_right")
	await _frames(6)
	_check(player.get_node_or_null("Emote") != null, "a long run leaves him out of breath")
	Input.action_release("run")
	await _frames(150)
	_check(player.get_node_or_null("Emote") == null, "and it passes")
	# A sign he has not read puzzles him once; people never do.
	await _move((_node("Area/Interactables/InfoBoard") as Node2D).position.x)
	await _frames(30)
	await _tap("interact")
	_check(player.get_node_or_null("Emote") != null, "he wonders at a sign he has not read")
	await _tap("cancel")
	await _frames(150)
	await _tap("interact")
	_check(player.get_node_or_null("Emote") == null, "but not again at the same one")
	return true


func test_conversation_holds_raka() -> bool:
	var player := await _start()
	await _move((_node("Area/NPCs/Officer") as Node2D).position.x)
	Input.action_press("move_right")
	await _frames(4)
	await _tap("interact")
	_check(_open(), "the officer answers")
	var x := player.position.x
	await _frames(30)
	_check(is_equal_approx(player.position.x, x), "Raka stands still while talking")
	_check((player.get_node("AnimatedSprite2D") as AnimatedSprite2D).animation != &"walk", "and does not walk on the spot")
	await _tap("cancel")
	await _frames(20)
	_check(player.position.x > x, "and can go on afterwards")
	Input.action_release("move_right")
	# Looking at a sign is no conversation: he may stroll off, as before.
	await _move((_node("Area/Interactables/InfoBoard") as Node2D).position.x)
	await _frames(30)
	await _tap("interact")
	x = player.position.x
	Input.action_press("move_right")
	await _frames(30)
	_check(player.position.x > x, "signs do not hold him")
	return true


func test_space_advances_talk_without_jumping() -> bool:
	var player := await _start()
	var talk := _node("Area/NPCs/Officer/Talk") as Interactable
	await _move(talk.global_position.x)
	await _tap("interact")
	var first := (_node("InteractionUI/MessagePanel/Text") as Label).text
	for action: String in ["jump", "dialogue_advance"]:
		Input.action_press(action)
	await _frames(2)
	for action: String in ["jump", "dialogue_advance"]:
		Input.action_release(action)
	await _frames(2)
	_check((_node("InteractionUI/MessagePanel/Text") as Label).text != first, "Space turns the page")
	_check(player.is_on_floor(), "without a jump")
	for i in talk.get_lines().size() - 1:
		for action: String in ["jump", "dialogue_advance"]:
			Input.action_press(action)
		await _frames(2)
		for action: String in ["jump", "dialogue_advance"]:
			Input.action_release(action)
		await _frames(2)
	_check(not _open() and player.is_on_floor(), "nor on the last line")
	return true


func test_conversation_does_not_reopen() -> bool:
	await _start()
	var talk := _node("Area/NPCs/Officer/Talk") as Interactable
	await _move(talk.global_position.x)
	for i in talk.get_lines().size() + 1:
		await _tap("interact")
	_check(not _open(), "the talk is over")
	await _tap("interact")
	_check(not _open(), "one press too many does not start it again")
	await _frames(30)
	await _tap("interact")
	_check(_open(), "but a later press does")
	return true


func test_disabled_points_are_ignored() -> bool:
	await _start()
	var point := _point(200.0, "Uji")
	await _move(200.0)
	var prompt := _node("InteractionUI/Prompt") as Label
	_check(prompt.visible and "Uji" in prompt.text, "a dropped-in point works by itself")
	point.enabled = false
	await _frames(4)
	_check(not "Uji" in prompt.text or not prompt.visible, "switched off, it is gone")
	return true


func test_target_does_not_flicker() -> bool:
	var player := await _start()
	_point(1150.0, "Kiri")
	_point(1158.0, "Kanan")
	await _move(1150.0)
	var interactor := player.get_node("InteractionArea") as Interactor
	var changes := [0]
	interactor.target_changed.connect(func(_t: Interactable) -> void: changes[0] += 1)
	# Shuffling a pixel either side of the middle.
	for i in 10:
		player.position.x = 1154.5 if i % 2 == 0 else 1153.5
		await _frames(3)
	_check(changes[0] <= 1, "the prompt settles on one of two neighbours (%d changes)" % changes[0])
	player.position.x = 1162.0
	await _frames(6)
	_check(interactor.target.prompt_text == "Kanan", "and follows when he clearly moves over")
	return true


func test_door_leads_back() -> bool:
	var player := await _start()
	_game.call("set_flag", &"station_arunika_done")
	await _game.call("change_area", HOUSE, &"Start")
	var door := _node("Area/Interactables/FrontDoor") as Interactable
	_check(door != null, "the house has a way out")
	if door == null:
		return false
	await _frames(50)
	await _move(door.position.x)
	await _tap("interact")
	await _frames(60)
	_check((_node("Area") as Area).scene_file_path.contains("desa_pendek"), "it opens onto the village")
	_check(player.is_physics_processing() and not _open(), "and Raka walks on")
	await _game.call("change_area", STATION, &"FromHouse")
	await _frames(30)
	_check(player.position.x > 1300.0 and player.position.x < 1500.0, "the station is still there, by the way out (x %.0f)" % player.position.x)
	var train := _node("Area/Scenery/train") as CanvasItem
	_check(train == null or not train.visible, "the train does not arrive twice")
	_check((_node("Area") as Area).scene_file_path.contains("station"), "he is not sent straight out again")
	return true


func test_people_vary() -> bool:
	await _start()
	var seen := {}
	var turned := {}
	var people := _node("Area/NPCs").get_children()
	var home := {}
	for person: Node2D in people:
		seen[person] = {}
		home[person] = person.position
	# From two places, since those far from the camera are paused.
	for place: float in [1250.0, 640.0]:
		await _move(place)
		for i in 2400:
			await _frames(1)
			for person: Node2D in people:
				var sprite := person.get_node("Sprite") as AnimatedSprite2D
				seen[person][[sprite.animation, sprite.is_playing()]] = true
				if sprite.flip_h != bool(person.get("face_left")):
					turned[person] = true
	var near: Array = people.filter(func(p: Node2D) -> bool: return absf(p.position.x - 640.0) < 220.0)
	var pausing: Array = near.filter(func(p: Node2D) -> bool: return (seen[p] as Dictionary).size() >= 2)
	_check(pausing.size() >= 3, "busy people stop for a moment now and then (%d)" % pausing.size())
	_check(turned.size() >= 1, "someone looks around (%d)" % turned.size())
	_check(people.all(func(p: Node2D) -> bool: return p.position == home[p]), "nobody wanders off or paces")
	for person: Node2D in people:
		for other: Node2D in people:
			var gap := absf(person.position.x - other.position.x)
			if person != other and gap <= 32.0:
				_check(not turned.has(person), "%s keeps facing the one beside them" % person.name)
	return true


func test_people_face_raka() -> bool:
	await _start()
	var officer := _node("Area/NPCs/Officer") as Node2D
	var sprite := officer.get_node("Sprite") as AnimatedSprite2D
	await _move(officer.position.x - 10.0)
	await _tap("interact")
	_check(sprite.flip_h, "the officer turns to Raka on his left")
	await _tap("cancel")
	await _frames(10)
	_check(sprite.flip_h == bool(officer.get("face_left")), "and back again")
	return true


func test_travellers_are_data() -> bool:
	await _start()
	var travellers := _node("Area/Travellers")
	var roster: Variant = travellers.get("roster")
	_check(roster is Array and (roster as Array).size() >= 3, "who passes through is set by the area")
	var chatter := _node("Area/Chatter")
	_check(chatter.get("pairs") is Array and not (chatter.get("pairs") as Array).is_empty(), "and so is the small talk")
	return true


func test_atmosphere_follows_the_area() -> bool:
	await _start()
	var grade := (_node("Atmosphere/Grade") as ColorRect).material as ShaderMaterial
	var profile := _node("Area").get("profile") as Resource
	_check(profile != null, "the station has its own light")
	_node("WorldTime").call("pause")
	_node("WorldTime").call("set_time", 17, 0)
	await _frames(2)
	var station := profile.get("golden") as Resource
	if station == null:
		return false
	_check(is_equal_approx(grade.get_shader_parameter("rays"), station.get("rays")), "which the screen shader uses")
	await _game.call("change_area", HOUSE, &"Start")
	_check(is_zero_approx(grade.get_shader_parameter("rays")), "indoors there are no sun rays")
	return true


func test_cloth_and_haze() -> bool:
	await _start()
	var cloths := 0
	for piece: CanvasItem in _node("Area").find_children("*", "Sprite2D", true, false):
		var material := piece.material as ShaderMaterial
		if material and material.shader and material.shader.resource_path.ends_with("cloth_sway.gdshader"):
			cloths += 1
			_check((piece as Sprite2D).texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR, "%s stays crisp" % piece.name)
	_check(cloths >= 4, "banners and pennants stir (%d)" % cloths)
	var far := _node("Area/Background/Far/Art") as Sprite2D
	_check(far.material is ShaderMaterial and (far.material as ShaderMaterial).shader.resource_path.ends_with("background_haze.gdshader"), "the far town sits in haze")
	return true


func test_any_area_can_have_sound() -> bool:
	var sound := Node.new()
	sound.set_script(load("res://scripts/world/area_audio.gd"))
	if sound.get_script() == null:
		_check(false, "there is a shared area sound")
		sound.free()
		return true
	sound.set("ambience", load("res://assets/audio/station/ambience.wav"))
	root.add_child(sound)
	await _frames(60)
	var loop := sound.get_node("Ambience") as AudioStreamPlayer
	_check(loop.playing and (loop.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "its ambience loops")
	_check(sound.get_node_or_null("Music") == null, "music is optional")
	_check(is_equal_approx(loop.volume_db, sound.get("ambience_volume")), "it has faded up to its own volume")
	sound.call("fade_out", 0.2)
	await _frames(30)
	_check(loop.volume_db < -30.0, "and fades away when Raka leaves (%.0f dB)" % loop.volume_db)
	sound.queue_free()
	return true


func test_any_area_can_have_events() -> bool:
	var events := Node2D.new()
	events.set_script(load("res://scripts/world/area_events.gd"))
	if events.get_script() == null:
		_check(false, "there are shared area events")
		events.free()
		return true
	var kinds: Array[StringName] = [&"birds", &"announcement"]
	events.set("events", kinds)
	events.set("announcements", PackedStringArray(["Uji."]))
	events.set("first_wait", 0.1)
	events.set("wait", Vector2(0.1, 0.1))
	root.add_child(events)
	var said: Array[String] = []
	events.connect(&"announced", func(text: String) -> void: said.append(text))
	await _frames(70)
	_check(said.size() >= 3 and said[0] == "Uji.", "they happen by themselves (%d)" % said.size())
	_check(events.get_child_count() >= 3, "taking turns")
	events.queue_free()
	return true


func test_neutral_light_costs_nothing() -> bool:
	await _start()
	var grade := _node("Atmosphere/Grade") as CanvasItem
	_check(grade.visible, "the station's light is on")
	var plain := PackedScene.new()
	var area := Node2D.new()
	area.set_script(load("res://scripts/world/area.gd"))
	var spawns := Node2D.new()
	spawns.name = "SpawnPoints"
	area.add_child(spawns)
	spawns.owner = area
	var start := Marker2D.new()
	start.name = "Start"
	spawns.add_child(start)
	start.owner = area
	plain.pack(area)
	area.free()
	ResourceSaver.save(plain, "user://plain_area.tscn")
	await _game.call("change_area", "user://plain_area.tscn", &"Start")
	_check(not grade.visible, "an area without its own light skips the screen shader")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://plain_area.tscn"))
	return true


## Half the screen, less the few pixels a thin sprite leaves empty at its sides.
const IN_VIEW := 225.0


func _view() -> float:
	return root.get_camera_2d().get_screen_center_position().x


func _walkers() -> Dictionary:
	var found := {}
	for group: String in ["Crowd", "Travellers"]:
		for walker: Node2D in _node("Area/" + group).get_children():
			found[walker.get_instance_id()] = walker.position.x
	return found


func test_walkers_come_from_off_screen() -> bool:
	await _start()
	_node("Area/Events").process_mode = Node.PROCESS_MODE_DISABLED
	for place: float in [120.0, 440.0, 700.0]:
		await _move(place)
		await _frames(30)
		var last := _walkers()
		var popped: Array[String] = []
		_node("Area/Crowd").call("pet_the_cat")
		_node("Area/Travellers").call("start_next")
		for i in 1500:
			var now := _walkers()
			for id: int in now:
				if not last.has(id) and absf(now[id] - _view()) < IN_VIEW:
					popped.append("in at %.0f" % now[id])
			for id: int in last:
				if not now.has(id) and absf(last[id] - _view()) < IN_VIEW:
					popped.append("out at %.0f" % last[id])
			last = now
			await _frames(1)
		_check(popped.is_empty(), "with Raka at %.0f nobody appears or disappears in view %s" % [place, popped])
	return true


func test_the_cat_never_vanishes() -> bool:
	for place: float in [300.0, 444.0, 900.0]:
		await _start()
		await _move(place)
		await _frames(30)
		var events := _node("Area/Events")
		var home := _node("Area/Effects/Cat") as Node2D
		events.set("events", [] as Array[StringName])
		var was := home.visible
		events.call("trigger", &"chase")
		var popped := 0
		var changes := 0
		for i in 1200:
			await _frames(1)
			if home.visible == was:
				continue
			was = home.visible
			changes += 1
			var runner := events.get_node_or_null("Chase/Cat") as Node2D
			var beside := runner != null and runner.visible and runner.position.distance_to(home.position) < 16.0
			if absf(home.position.x - _view()) < IN_VIEW and not beside:
				popped += 1
		_check(changes == 2 and home.visible, "with Raka at %.0f the cat leaves and is back (%d)" % [place, changes])
		_check(popped == 0, "and is never just gone")
		_game.queue_free()
		await process_frame
	return true


func test_pigeons_fly_back() -> bool:
	var player := await _start()
	var pigeon := _node("Area/Effects/Pigeons/Pigeon3") as Node2D
	var home := pigeon.position
	await _move(home.x - 20.0)
	await _frames(30)
	_check(pigeon.position.y < home.y - 8.0, "it takes off")
	player.position.x = home.x - 90.0
	var jumps := 0
	var last := pigeon.position
	for i in 1500:
		await _frames(1)
		if pigeon.visible and pigeon.position.distance_to(last) > 6.0:
			jumps += 1
		last = pigeon.position
	_check(jumps == 0, "it never jumps from place to place")
	_check(absf(pigeon.position.y - home.y) < 1.0, "and lands again")
	return true
