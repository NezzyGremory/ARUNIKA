extends SceneTree
## Behaviour tests for Desa Pendek and Raka's house. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const STATION := "res://scenes/areas/station_arunika/station_arunika.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const GROUND := "res://scenes/areas/raka_house/ground_floor.tscn"
const UPPER := "res://scenes/areas/raka_house/upper_floor.tscn"
const RAKA_FACE := "raka_sheet.png"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in [
		"test_the_station_leads_to_the_village",
		"test_night_has_fallen_on_arrival",
		"test_the_front_door",
		"test_a_door_opens_once",
		"test_the_stairs",
		"test_old_areas_are_gone",
		"test_villagers_never_pop",
		"test_turning_round_is_never_sudden",
		"test_everyone_has_room",
		"test_routes_repeat_exactly",
		"test_walkers_wait_to_talk",
		"test_ibu_balqis",
		"test_mother",
		"test_sister",
		"test_the_food_sellers",
		"test_every_spot_answers",
		"test_nearest_person_answers",
		"test_villagers_greet_raka",
		"test_night_light",
		"test_cooking_smoke",
		"test_rakas_room",
		"test_sounds_come_from_places",
		"test_camera_stays_inside",
		"test_art_has_sources",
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


## The game, moved straight to an area. Null when the area does not exist yet.
func _start(area: String, spawn: StringName = &"Start") -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(40)
	if area != STATION:
		if not ResourceLoader.exists(area):
			_check(false, "%s exists" % area.get_file())
			return null
		await _game.call("change_area", area, spawn)
		# Doors stay shut for a moment after arriving.
		await _frames(50)
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _area() -> Area:
	return _node("Area") as Area


func _minutes() -> float:
	return _node("WorldTime").get("minutes")


func _open() -> bool:
	return (_node("InteractionUI/MessagePanel") as Control).visible


func _text() -> String:
	return (_node("InteractionUI/MessagePanel/Text") as Label).text


func _speaker() -> String:
	return (_node("InteractionUI/MessagePanel").find_child("Name", true, false) as Label).text


func _move(x: float) -> void:
	(_node("Player") as Node2D).position = Vector2(x, 192)
	await _frames(8)


## Reads a whole conversation: [speaker, line] in order.
func _listen() -> Array:
	var said := []
	await _tap("interact")
	while _open() and said.size() < 30:
		said.append([_speaker(), _text()])
		await _tap("interact")
	return said


func _everyone() -> Array[Node2D]:
	var people: Array[Node2D] = []
	for group: String in ["NPCs", "Walkers"]:
		if _area().has_node(group):
			people.assign(people + _area().get_node(group).get_children())
	return people


func test_the_station_leads_to_the_village() -> bool:
	var player := await _start(STATION)
	var station := _area()
	var id := player.get_instance_id()
	await _move(1450.0)
	Input.action_press("move_right")
	await _frames(150)
	Input.action_release("move_right")
	await _frames(40)
	_check(_area() != null and _area().scene_file_path == VILLAGE, "the way out leads to Desa Pendek")
	_check(not is_instance_valid(station), "the station is freed, not hidden")
	_check((_node("Player") as Node).get_instance_id() == id, "the same Raka arrives")
	_check(root.find_children("*", "CharacterBody2D", true, false).size() == 1, "and there is only one of him")
	_check(player.is_on_floor() and player.position.x < 200.0, "by the village gate")
	_check(_node("HUD/Mission") != null, "he knows where he is going")
	return true


func test_night_has_fallen_on_arrival() -> bool:
	if await _start(VILLAGE) == null:
		return false
	_check(absf(_minutes() - 1200.0) < 2.0, "it is about eight in the evening (%d:%02d)" % [int(_minutes()) / 60, int(_minutes()) % 60])
	_node("WorldTime").call("set_time", 22, 30)
	await _game.call("change_area", GROUND, &"Start")
	await _game.call("change_area", VILLAGE, &"FromHouse")
	_check(absf(_minutes() - 1350.0) < 3.0, "coming back out never turns the clock back")
	_node("WorldTime").call("set_time", 0, 20)
	await _game.call("change_area", GROUND, &"Start")
	await _game.call("change_area", VILLAGE, &"FromHouse")
	_check(absf(_minutes() - 20.0) < 3.0, "nor does it after midnight")
	return true


func test_the_front_door() -> bool:
	var player := await _start(VILLAGE)
	if player == null:
		return false
	var door := _area().get_node("Interactables/RakaDoor") as Interactable
	var outside := door.position.x
	await _move(outside)
	var interactor := _node("Player/InteractionArea") as Interactor
	_check(interactor.target == door, "standing at the front door offers the door")
	await _tap("interact")
	await _frames(60)
	_check(_area().scene_file_path == GROUND, "E goes inside")
	_check(player.is_on_floor() and player.is_physics_processing(), "and Raka can walk on")
	var out := _area().get_node("Interactables/FrontDoor") as Interactable
	_check(absf(player.position.x - out.position.x) < 40.0, "he is just inside the door")
	await _frames(60)
	_check(_area().scene_file_path == GROUND, "he is not sent straight out again")
	await _move(out.position.x)
	await _tap("interact")
	await _frames(60)
	_check(_area().scene_file_path == VILLAGE, "E at the door goes back out")
	_check(absf(player.position.x - outside) < 24.0, "to the spot outside the same door")
	return true


func test_a_door_opens_once() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var entered := []
	_game.connect(&"area_changed", func(area: Area) -> void: entered.append(area.scene_file_path))
	await _move((_area().get_node("Interactables/RakaDoor") as Node2D).position.x)
	for i in 12:
		await _tap("interact")
	await _frames(80)
	_check(entered.size() == 1, "hammering E enters once (%d)" % entered.size())
	_check(not bool(_game.get("is_transitioning")), "and the fade finishes")
	return true


func test_the_stairs() -> bool:
	var player := await _start(GROUND)
	if player == null:
		return false
	var up := _area().get_node("Interactables/StairsUp") as Interactable
	var foot := up.position.x
	await _move(foot)
	await _tap("interact")
	await _frames(60)
	_check(_area().scene_file_path == UPPER, "the stairs lead up")
	var down := _area().get_node("Interactables/StairsDown") as Interactable
	_check(absf(player.position.x - down.position.x) < 24.0, "Raka arrives at the top of them")
	await _move(down.position.x)
	await _tap("interact")
	await _frames(60)
	_check(_area().scene_file_path == GROUND, "and back down")
	_check(absf(player.position.x - foot) < 24.0, "to the foot of the stairs")
	return true


func test_old_areas_are_gone() -> bool:
	if await _start(STATION) == null:
		return false
	for next: String in [VILLAGE, GROUND, UPPER]:
		if not ResourceLoader.exists(next):
			return false
		var old := _area()
		await _game.call("change_area", next, &"Start")
		await _frames(5)
		_check(not is_instance_valid(old), "%s leaves nothing behind" % next.get_file())
		var strays := 0
		for kind: String in ["PointLight2D", "CPUParticles2D", "AudioStreamPlayer2D", "Parallax2D"]:
			for thing: Node in root.find_children("*", kind, true, false):
				if not _area().is_ancestor_of(thing) and not (_node("Player") as Node).is_ancestor_of(thing) \
						and not (_node("Weather") as Node).is_ancestor_of(thing):
					strays += 1
		_check(strays == 0, "no lights, smoke or sounds of another area remain (%d)" % strays)
		_check(_game.get_children().filter(func(n: Node) -> bool: return n is Area).size() == 1, "one area at a time")
	return true


func test_villagers_never_pop() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var people := _everyone()
	_check(people.size() >= 18 and people.size() <= 24, "a lively but modest crowd (%d)" % people.size())
	var ids := people.map(func(p: Node2D) -> int: return p.get_instance_id())
	var start := people.map(func(p: Node2D) -> Vector2: return p.position)
	var last := start.duplicate()
	var sudden := {}
	var unseen := {}
	Engine.time_scale = 4.0
	for frame in 3600:
		await physics_frame
		for i in people.size():
			if not is_instance_valid(people[i]):
				sudden[ids[i]] = true
				continue
			var moved := people[i].position.distance_to(last[i])
			last[i] = people[i].position
			if moved > 6.0:
				sudden[people[i].name] = moved
			if not people[i].is_visible_in_tree() or people[i].modulate.a < 1.0:
				unseen[people[i].name] = true
	_check(sudden.is_empty(), "nobody jumps or vanishes in four minutes %s" % sudden)
	_check(unseen.is_empty(), "nobody is hidden or faded %s" % unseen)
	_check(_everyone().map(func(p: Node2D) -> int: return p.get_instance_id()) == ids, "they are the same people all along")
	var still := 0
	for i in people.size():
		if people[i].get_parent().name == &"NPCs":
			still += int(people[i].position == start[i])
	_check(still == _area().get_node("NPCs").get_child_count(), "those with a place keep it")
	return true


## People may turn back beyond the edge of the village, or after stopping for a while.
func test_turning_round_is_never_sudden() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var walkers := _area().get_node("Walkers").get_children()
	_check(walkers.size() >= 5, "people are out walking and cycling (%d)" % walkers.size())
	for walker: Node2D in walkers:
		var stops: Array = walker.get("stops")
		var fine := stops.size() >= 2
		for i in stops.size():
			var here: float = stops[i][0]
			var hidden := here <= -30.0 or here >= _area().bounds.end.x + 30.0
			fine = fine and (hidden or float(stops[i][1]) >= 2.0)
		_check(fine, "%s turns only out of sight or after a pause" % walker.name)
	var riders := walkers.filter(func(w: Node2D) -> bool: return bool(w.get("rides")))
	_check(riders.size() >= 1, "somebody cycles")
	for rider: Node2D in riders:
		_check((rider.get("stops") as Array).all(func(s: Array) -> bool:
			return s[0] <= -30.0 or s[0] >= _area().bounds.end.x + 30.0), "%s rides right through" % rider.name)
	return true


func test_everyone_has_room() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var people := _area().get_node("NPCs").get_children()
	var crowded := []
	for i in people.size():
		for j in range(i + 1, people.size()):
			if absf(people[i].position.x - people[j].position.x) < 20.0:
				crowded.append("%s/%s" % [people[i].name, people[j].name])
	_check(crowded.is_empty(), "nobody stands inside another %s" % [crowded])
	var door := (_area().get_node("Interactables/RakaDoor") as Node2D).position.x
	_check(people.all(func(p: Node2D) -> bool: return absf(p.position.x - door) > 30.0), "nobody blocks Raka's door")
	var lanes := {}
	for walker: Node2D in _area().get_node("Walkers").get_children():
		if walker.get("company") == null or str(walker.get("company")) == "":
			lanes[walker.position.y] = lanes.get(walker.position.y, 0) + 1
	_check(lanes.values().all(func(n: int) -> bool: return n == 1), "each route has a lane of its own %s" % lanes)
	return true


func test_routes_repeat_exactly() -> bool:
	var runs := []
	for i in 2:
		if await _start(VILLAGE) == null:
			return false
		await _game.call("change_area", GROUND, &"Start")
		await _game.call("change_area", VILLAGE, &"Start")
		await _frames(600)
		runs.append(_area().get_node("Walkers").get_children().map(func(w: Node2D) -> Vector2: return w.position.round()))
		if i == 0:
			_game.queue_free()
			await process_frame
	var apart := 0.0
	for i in runs[0].size():
		apart = maxf(apart, (runs[0][i] as Vector2).distance_to(runs[1][i]))
	_check(apart <= 3.0, "the same evening plays out the same way (%.0f px apart)" % apart)
	return true


func test_walkers_wait_to_talk() -> bool:
	var player := await _start(GROUND)
	if player == null:
		return false
	var sister := _area().get_node("Walkers/Adik") as Node2D
	var seen := {}
	Engine.time_scale = 4.0
	for i in 1500:
		await physics_frame
		seen[roundi(sister.position.x)] = true
	Engine.time_scale = 1.0
	_check(seen.size() > 30, "Raka's sister moves about the room")
	await _move(sister.position.x + 14.0)
	await _tap("interact")
	_check(_open(), "she can be talked to wherever she is")
	var at := sister.position.x
	await _frames(240)
	_check(sister.position.x == at, "and stays put while she talks")
	return true


func test_ibu_balqis() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var balqis := _area().get_node("NPCs/IbuBalqis") as Node2D
	await _move(balqis.position.x + 18.0)
	var said := await _listen()
	_check(said.size() == 8, "the whole conversation is there (%d lines)" % said.size())
	if said.size() != 8:
		return false
	_check(said[0] == ["Ibu Balqis", "Lho, Raka? Raka! Baru pulang, Nak?"], "she speaks first")
	_check(said[1] == ["Raka", "Nggih, Bu. Baru sampai."], "Raka answers under his own name")
	_check((said[2][1] as String).contains("abdi negara"), "Fian comes up")
	var names := said.map(func(line: Array) -> String: return line[0])
	_check(names == ["Ibu Balqis", "Raka", "Ibu Balqis", "Raka", "Ibu Balqis", "Raka", "Ibu Balqis", "Raka"], "they take turns")
	_check(not said.any(func(line: Array) -> bool: return (line[1] as String).begins_with("Raka:")), "no stage directions are shown")
	await _frames(30)
	var again := await _listen()
	_check(again.size() >= 1 and again.size() < 4 and again[0] != said[0], "she does not start over the second time")
	# His face is shown while he speaks.
	await _game.call("change_area", GROUND, &"Start")
	await _game.call("change_area", VILLAGE, &"Start")
	await _move(balqis_x() + 18.0)
	var third := await _listen()
	_check(third == again, "and still remembers after he has been inside")
	return true


func balqis_x() -> float:
	return (_area().get_node("NPCs/IbuBalqis") as Node2D).position.x


func test_mother() -> bool:
	if await _start(GROUND) == null:
		return false
	var mother := _area().get_node("NPCs/Ibu") as Node2D
	await _move(mother.position.x - 14.0)
	var portrait := _node("InteractionUI/MessagePanel/Portrait") as TextureRect
	await _tap("interact")
	_check(_text() == "Raka? Wis tekan, Le?" and _speaker() == "Ibu", "Ibu notices him")
	_check(not ((portrait.texture as AtlasTexture).atlas.resource_path).ends_with(RAKA_FACE), "with her own face")
	await _tap("interact")
	_check(_text() == "Nggih, Bu. Wis." and _speaker() == "Raka", "Raka answers")
	_check(((portrait.texture as AtlasTexture).atlas.resource_path).ends_with(RAKA_FACE), "with his")
	await _tap("interact")
	_check(_text().begins_with("Capek, ya?"), "she offers him rest and food")
	await _tap("interact")
	_check(_text().contains("Matur nuwun"), "he thanks her")
	await _tap("interact")
	_check(not _open(), "and that is all")
	return true


func test_sister() -> bool:
	if await _start(GROUND) == null:
		return false
	var sister := _area().get_node("Walkers/Adik") as Node2D
	await _move(sister.position.x + 14.0)
	var said := await _listen()
	_check(said.size() >= 4 and said[0][0] == "Adik", "she has things to say (%d lines)" % said.size())
	_check(said.any(func(line: Array) -> bool: return line[0] == "Raka"), "and he answers back")
	var hers := (sister.get_node("Sprite") as AnimatedSprite2D).sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	var mothers := (_area().get_node("NPCs/Ibu/Sprite") as AnimatedSprite2D).sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	_check(hers.region != mothers.region, "she is drawn as herself")
	return true


func test_the_food_sellers() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var bag := _node("Inventory")
	for spec: Array in [["Gorengan", "Gorengan"], ["Sate", "Sate Ayam"], ["Cilok", "Cilok"]]:
		var seller := _area().get_node_or_null("NPCs/" + spec[0]) as Node2D
		_check(seller != null, "%s is sold here" % spec[1])
		if seller == null:
			continue
		var before: int = bag.get("money")
		await _move(seller.position.x)
		var said := await _listen()
		_check(said.size() == 2 and int(bag.get("money")) < before, "%s can be bought" % spec[1])
		_check(spec[1] in bag.call("item_names"), "and goes into the bag")
	return true


## Standing at any point offers exactly that point, and using it says something.
func test_every_spot_answers() -> bool:
	for place: String in [VILLAGE, GROUND, UPPER]:
		if await _start(place) == null:
			return false
		var interactor := _node("Player/InteractionArea") as Interactor
		var wrong := []
		for walker in _area().get_node("Walkers").get_children() if _area().has_node("Walkers") else []:
			walker.set_physics_process(false)
		for point in _area().find_children("*", "Area2D", true, false):
			if not point is Interactable or not (point as Interactable).enabled:
				continue
			await _move((point as Node2D).global_position.x)
			if interactor.target != point:
				wrong.append("%s hidden by %s" % [point.get_path().get_concatenated_names().get_slice("Area/", 1), interactor.target])
			elif point.has_signal(&"exit_reached") or point.has_signal(&"used"):
				continue
			else:
				await _tap("interact")
				if not _open() or _text().strip_edges().is_empty():
					wrong.append("%s is silent" % point.name)
				await _tap("cancel")
				if _open():
					wrong.append("%s does not close" % point.name)
				await _frames(24)
		_check(wrong.is_empty(), "every spot in %s answers %s" % [place.get_file(), wrong])
		_game.queue_free()
		await process_frame
	return true


func test_nearest_person_answers() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var guard := _area().get_node("NPCs/Ronda") as Node2D
	await _move(guard.position.x)
	var said := await _listen()
	_check(said.size() >= 2 and said[0][0] == "Penjaga Ronda", "the night watch has time for a chat")
	_check((_node("Player") as Player).is_physics_processing(), "and lets him go afterwards")
	return true


func test_villagers_greet_raka() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var chatter := _area().get_node("Chatter")
	var said := []
	for person: Node2D in _area().get_node("NPCs").get_children():
		if str(person.get("greeting")) == "":
			continue
		chatter.call("hush")
		await _move(person.position.x + 34.0)
		await _frames(4)
		if bool(chatter.call("is_talking")) and person in chatter.get("speakers"):
			said.append(person.name)
	_check(said.size() >= 3, "neighbours call out as he passes %s" % [said])
	chatter.call("hush")
	await _frames(60)
	_check(not bool(chatter.call("is_talking")), "once each, not over and over")
	_check((chatter.get("pairs") as Array).size() >= 8, "and they have plenty to talk about among themselves")
	return true


func test_night_light() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var outside := (_node("Environment") as CanvasModulate).color
	_check(outside.get_luminance() < 0.6 and outside.b > outside.r, "the night outside is dark and blue")
	var lamps := get_nodes_in_group(&"night_light").filter(func(n: Node) -> bool: return n is PointLight2D and (n as PointLight2D).enabled)
	# Only lights near the screen burn (the director's budget); the village has plenty in all.
	var all_lamps := get_nodes_in_group(&"night_light").filter(func(n: Node) -> bool: return n is PointLight2D)
	_check(all_lamps.size() >= 10, "the village has street lamps and porch lights (%d)" % all_lamps.size())
	_check(lamps.size() >= 2, "and the ones in view are lit (%d)" % lamps.size())
	var flickering := lamps.filter(func(n: Node) -> bool: return bool(n.get("flickers")))
	_check(flickering.size() <= 1, "at most one old bulb flickers")
	var glowing := 0
	for house: Sprite2D in _area().get_node("Scenery").find_children("*", "Sprite2D", false, false):
		var material := house.material as ShaderMaterial
		if material and material.shader.resource_path.ends_with("window_glow.gdshader"):
			glowing += int(is_equal_approx(material.get_shader_parameter("level"), 1.0))
	_check(glowing >= 5, "windows are lit (%d houses)" % glowing)
	var raka: Sprite2D = _area().get_node("Scenery/rumah_raka")
	_check(is_equal_approx((raka.material as ShaderMaterial).get_shader_parameter("at_home"), 1.0), "somebody is always in at Raka's")
	await _game.call("change_area", GROUND, &"Start")
	var inside := (_node("Environment") as CanvasModulate).color
	# The house follows the hour as well: at night it is as dark as the street, and what makes it
	# a home is the warm light of its own lamps against that dark.
	_check(inside.get_luminance() < 0.4 and inside.get_luminance() >= outside.get_luminance() * 0.5, "indoors the night is dark too (%.2f)" % inside.get_luminance())
	var warm := get_nodes_in_group(&"night_light").filter(func(n: Node) -> bool: return n is PointLight2D and (n as PointLight2D).enabled and (n as PointLight2D).color.r > (n as PointLight2D).color.b)
	_check(warm.size() >= 3, "and warm lamps are lit in it (%d)" % warm.size())
	return true


func test_cooking_smoke() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var smoke := _area().get_node("Smoke").get_children().filter(func(n: Node) -> bool: return n is CPUParticles2D)
	_check(smoke.size() >= 2, "the fryer and the grill smoke (%d)" % smoke.size())
	var total := 0
	for puff: CPUParticles2D in smoke:
		total += puff.amount
		_check(puff.texture != null and puff.color_ramp != null, "%s fades in and out" % puff.name)
		_check(puff.get("rate") != null, "%s has an adjustable rate" % puff.name)
	_check(total <= 60, "with few particles (%d)" % total)
	_check((_area().get_node("Smoke") as Node2D).z_index < 0, "behind Raka, never over him")
	var one := smoke[0] as CPUParticles2D
	one.set("rate", 0.0)
	_check(not one.emitting, "and it can be put out")
	return true


func test_rakas_room() -> bool:
	if await _start(UPPER) == null:
		return false
	for spot: String in ["Desk", "Books", "MathPosters", "Bed", "SisterDrawings", "SisterBed", "Balcony"]:
		_check(_area().has_node("Interactables/" + spot), "%s can be looked at" % spot)
	var desk := _area().get_node("Interactables/Desk") as Node2D
	var down := _area().get_node("Interactables/StairsDown") as Node2D
	var hers := _area().get_node("Interactables/SisterBed") as Node2D
	_check(desk.position.x < down.position.x and hers.position.x > down.position.x, "the landing lies between the two rooms")
	return true


func test_sounds_come_from_places() -> bool:
	if await _start(VILLAGE) == null:
		return false
	var sound := _area().get_node("Sound")
	var placed := sound.find_children("*", "AudioStreamPlayer2D", true, false)
	_check(placed.size() >= 3 and placed.size() <= 6, "a few sounds have a place (%d)" % placed.size())
	_check(placed.all(func(p: AudioStreamPlayer2D) -> bool: return p.stream != null and p.max_distance <= 400.0), "and fade with distance")
	_check(sound.get_node("Ambience") != null and (sound.get_node("Ambience") as AudioStreamPlayer).playing, "night insects play")
	await _game.call("change_area", GROUND, &"Start")
	_check(root.find_children("*", "AudioStreamPlayer2D", true, false).all(func(p: Node) -> bool: return _area().is_ancestor_of(p)), "the street falls silent indoors")
	return true


func test_camera_stays_inside() -> bool:
	for place: String in [VILLAGE, GROUND, UPPER]:
		var player := await _start(place)
		if player == null:
			return false
		var bounds := _area().bounds
		var camera := player.get_node("Camera2D") as Camera2D
		for x: float in [bounds.position.x + 10.0, bounds.end.x - 10.0]:
			await _move(x)
			camera.reset_smoothing()
			await _frames(2)
			var middle := camera.get_screen_center_position().x
			_check(middle - 213.0 >= bounds.position.x - 0.5 and middle + 213.0 <= bounds.end.x + 0.5, "%s: the view stops at the edge" % place.get_file())
		Input.action_press("move_right")
		Input.action_press("run")
		await _frames(60)
		_check(player.position.x < bounds.end.x and player.is_on_floor(), "%s: Raka cannot walk out of the world" % place.get_file())
		Input.action_release("move_right")
		Input.action_release("run")
		_game.queue_free()
		await process_frame
	return true


func test_art_has_sources() -> bool:
	for place: String in ["desa_pendek", "raka_house"]:
		var base := "res://assets/environments/%s/" % place
		var files := DirAccess.get_files_at(base + "exports")
		_check(files.size() > 0, "%s has art" % place)
		for file in files:
			if not file.ends_with(".png"):
				continue
			var source := FileAccess.open(base + "source/" + file.get_basename() + ".aseprite", FileAccess.READ)
			var real := false
			if source:
				source.seek(4)
				real = source.get_16() == 0xA5E0
			_check(real, "%s comes from a real Aseprite file" % file)
	return true
