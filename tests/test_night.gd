extends SceneTree
## Behaviour tests for the Esc menu and for the village and house after eleven at night.
## Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const GROUND := "res://scenes/areas/raka_house/ground_floor.tscn"
const UPPER := "res://scenes/areas/raka_house/upper_floor.tscn"
const SETTINGS := "user://settings.cfg"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# The player's own settings are put back afterwards.
	var saved := FileAccess.get_file_as_bytes(SETTINGS) if FileAccess.file_exists(SETTINGS) else PackedByteArray()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS))
	for test_name: String in [
		"test_escape_opens_the_menu",
		"test_escape_closes_other_things_first",
		"test_volumes_are_kept",
		"test_choosing_resume_does_nothing_else",
		"test_evening_is_busy",
		"test_late_village_is_quiet",
		"test_people_go_home_out_of_sight",
		"test_morning_brings_them_back",
		"test_windows_are_lit_again",
		"test_dogs_roam",
		"test_family_sleeps",
		"test_mother_goes_in_front_of_him",
		"test_raka_changes_clothes",
		"test_raka_sleeps_until_six",
		"test_breakfast",
		"test_morning_stays_morning",
		"test_buildings_have_depth",
		"test_warm_house",
		"test_house_follows_the_hour",
		"test_rubbish_and_bananas",
		"test_room_details",
	]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ["move_left", "move_right", "jump", "run", "interact", "cancel", "dialogue_advance"]:
			Input.action_release(action)
		paused = false
		Engine.time_scale = 1.0
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS))
	if not saved.is_empty():
		FileAccess.open(SETTINGS, FileAccess.WRITE).store_buffer(saved)
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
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


## A real key event, as the keyboard would send it.
func _press(action: String) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(3)


func _start(area: String, hour: int = -1) -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(20)
	if hour >= 0:
		_game.get_node("WorldTime").call("set_time", hour, 0)
	await _game.call("change_area", area, &"Start")
	await _frames(50)
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _menu() -> Node:
	return _node("Settings")


func _move(x: float) -> void:
	(_node("Player") as Node2D).position = Vector2(x, 192)
	(_node("Player/Camera2D") as Camera2D).reset_smoothing()
	await _frames(8)


func _set_time(hour: int) -> void:
	_node("WorldTime").call("set_time", hour, 0)


func _people() -> Array[Node2D]:
	var people: Array[Node2D] = []
	for group: String in ["NPCs", "Walkers"]:
		if _game.has_node("Area/" + group):
			people.assign(people + _node("Area/" + group).get_children())
	return people


func _about() -> int:
	return _people().filter(func(p: Node2D) -> bool: return p.visible).size()


func _dogs() -> Array:
	return _node("Area/Dogs").get_children()


func test_escape_opens_the_menu() -> bool:
	await _start(VILLAGE)
	_check(_menu() != null and not bool(_menu().call("is_open")), "the menu starts shut")
	await _press("cancel")
	_check(bool(_menu().call("is_open")) and paused, "Esc opens it and the world stops")
	var minutes: float = _node("WorldTime").get("minutes")
	await _frames(60)
	_check(is_equal_approx(_node("WorldTime").get("minutes"), minutes), "time stands still")
	await _press("cancel")
	_check(not bool(_menu().call("is_open")), "Esc again closes it")
	await _frames(5)
	_check(not paused and (_node("Player") as Node).is_physics_processing(), "and Raka walks on")
	var text := ""
	for label: Label in _menu().find_children("*", "Label", true, false):
		text += label.text + "|"
	for word: String in ["Lanjut", "Musik", "Efek suara", "Layar penuh", "Keluar game"]:
		_check(text.contains(word), "it offers '%s'" % word)
	return true


func test_escape_closes_other_things_first() -> bool:
	await _start(VILLAGE)
	await _move((_node("Area/Interactables/Gapura") as Node2D).position.x)
	await _press("interact")
	_check((_node("InteractionUI/MessagePanel") as Control).visible, "a message is open")
	await _press("cancel")
	_check(not (_node("InteractionUI/MessagePanel") as Control).visible, "Esc closes the message")
	_check(not bool(_menu().call("is_open")), "without opening the menu too")
	Input.action_press("inventory")
	await _frames(3)
	Input.action_release("inventory")
	await _frames(3)
	await _press("cancel")
	_check(not bool(_node("Inventory").call("is_open")) and not bool(_menu().call("is_open")), "and the bag the same")
	return true


func test_volumes_are_kept() -> bool:
	await _start(VILLAGE)
	var music := AudioServer.get_bus_index("Music")
	var sfx := AudioServer.get_bus_index("SFX")
	_check(music >= 0 and sfx >= 0, "music and effects have their own volume")
	if music < 0 or sfx < 0:
		return false
	_check((_node("Area/Sound/Music") as AudioStreamPlayer).bus == &"Music", "the song plays on the music bus")
	_check((_node("Area/Sound/Ambience") as AudioStreamPlayer).bus == &"SFX", "the crickets on the effects bus")
	await _press("cancel")
	await _press("move_right")
	_check(is_equal_approx(_menu().call("volume", &"Music"), 1.0), "left and right do nothing on 'Lanjut'")
	_menu().call("select", &"music")
	for i in 5:
		await _press("move_left")
	_check(is_equal_approx(_menu().call("volume", &"Music"), 0.5), "five steps down is half")
	_check(AudioServer.get_bus_volume_db(music) < -3.0, "and it is heard at once")
	for i in 8:
		await _press("move_left")
	_check(AudioServer.is_bus_mute(music) and not AudioServer.is_bus_mute(sfx), "all the way down is silent, effects untouched")
	await _press("cancel")
	_game.queue_free()
	await process_frame
	AudioServer.set_bus_mute(music, false)
	await _start(VILLAGE)
	_check(is_zero_approx(_menu().call("volume", &"Music")) and AudioServer.is_bus_mute(music), "the choice is remembered")
	_menu().call("set_volume", &"Music", 1.0)
	return true


func test_choosing_resume_does_nothing_else() -> bool:
	await _start(VILLAGE)
	await _move((_node("Area/Interactables/Gapura") as Node2D).position.x)
	await _press("cancel")
	await _press("interact")
	await _frames(10)
	_check(not paused and not bool(_menu().call("is_open")), "E on 'Lanjut' closes the menu")
	_check(not (_node("InteractionUI/MessagePanel") as Control).visible, "and does not also read the sign")
	return true


func test_evening_is_busy() -> bool:
	await _start(VILLAGE)
	_check(_about() == 21, "at eight everybody is out (%d)" % _about())
	_check(_dogs().size() >= 3 and _dogs().all(func(d: Node2D) -> bool: return not d.visible), "no stray dogs yet")
	return true


func test_late_village_is_quiet() -> bool:
	await _start(VILLAGE, 23)
	await _frames(30)
	_check(_about() >= 1 and _about() <= 3, "after eleven almost everyone has gone in (%d left)" % _about())
	_check(_node("Area/NPCs/Ronda").visible, "the night watch stays up")
	_check(_dogs().all(func(d: Node2D) -> bool: return d.visible), "the dogs have the street")
	for name: String in ["Wajan", "Arang"]:
		_check(float(_node("Area/Smoke/" + name).get("rate")) == 0.0, "the %s is out" % name)
	var gone := _node("Area/NPCs/IbuBalqis") as Node2D
	await _move(gone.position.x)
	var interactor := _node("Player/InteractionArea") as Interactor
	_check(interactor.target == null or interactor.target.get_parent() != gone, "nobody can be talked to who is not there")
	var chatter := _node("Area/Chatter")
	for i in 20:
		chatter.call("hush")
		chatter.call("start_random")
		_check(chatter.get("speakers").all(func(s: Node2D) -> bool: return s.visible), "only those still out chat")
		if _failed > 0:
			break
	var events := _node("Area/Events")
	var said := []
	events.connect(&"announced", func(text: String) -> void: said.append(text))
	events.call("trigger", &"howl")
	events.call("trigger", &"kentongan")
	_check(said.size() == 2, "the night has its own happenings %s" % [said])
	return true


## Nobody may vanish where the player can see it.
func test_people_go_home_out_of_sight() -> bool:
	await _start(VILLAGE)
	await _move(700.0)
	var camera := _node("Player/Camera2D") as Camera2D
	var shown := {}
	for person: Node2D in _people():
		shown[person] = true
	_set_time(23)
	var seen_vanishing := []
	Engine.time_scale = 4.0
	for frame in 1500:
		await physics_frame
		for person: Node2D in _people():
			if shown[person] and not person.visible:
				shown[person] = false
				if absf(person.position.x - camera.get_screen_center_position().x) < 226.0:
					seen_vanishing.append(person.name)
	Engine.time_scale = 1.0
	_check(seen_vanishing.is_empty(), "nobody pops out of view %s" % [seen_vanishing])
	_check(_about() <= 3, "and in the end the street empties (%d left)" % _about())
	_check(_dogs().any(func(d: Node2D) -> bool: return d.visible), "dogs have turned up")
	return true


func test_morning_brings_them_back() -> bool:
	await _start(VILLAGE, 23)
	await _move(1400.0)
	_set_time(6)
	await _frames(30)
	var balqis := _node("Area/NPCs/IbuBalqis") as Node2D
	_check(balqis.visible and balqis.position.x == 604.0, "out of sight, they are back in their places")
	return true


## The share of windows with somebody home, house by house.
func _homes() -> Array[float]:
	var homes: Array[float] = []
	for spec: Array in _node("Area/LateNight").get("windows"):
		var material := (_node("Area/" + spec[0]) as CanvasItem).material as ShaderMaterial
		homes.append(float(material.get_shader_parameter(&"at_home")))
	return homes


func test_windows_are_lit_again() -> bool:
	# Held on to, as the game does while another scene still uses it.
	var village := load(VILLAGE) as PackedScene
	await _start(VILLAGE, 20)
	var evening := _homes()
	_node("WorldTime").call("set_time", 23, 30)
	await _frames(5)
	_check(_homes() != evening, "late at night fewer windows are lit")
	_node("WorldTime").call("set_time", 7, 0)
	await _frames(5)
	_check(_homes() == evening, "by morning it is as it was %s" % [_homes()])
	_node("WorldTime").call("set_time", 23, 30)
	await _frames(5)
	await _game.call("change_area", GROUND, &"Start")
	_node("WorldTime").call("set_time", 20, 0)
	await _game.call("change_area", VILLAGE, &"Start")
	await _frames(5)
	_check(village != null and _homes() == evening, "and so it is for who left in the middle of the night %s" % [_homes()])
	return true


func test_dogs_roam() -> bool:
	await _start(VILLAGE, 23)
	var start := _dogs().map(func(d: Node2D) -> float: return d.position.x)
	var last := start.duplicate()
	var jumps := 0
	var barked := {}
	Engine.time_scale = 4.0
	for frame in 1500:
		await physics_frame
		for i in _dogs().size():
			var dog := _dogs()[i] as Node2D
			jumps += int(absf(dog.position.x - last[i]) > 6.0)
			last[i] = dog.position.x
			if (dog.get_node("Sprite") as AnimatedSprite2D).animation == &"bark":
				barked[dog] = true
	Engine.time_scale = 1.0
	var moved := 0
	for i in _dogs().size():
		moved += int(absf((_dogs()[i] as Node2D).position.x - start[i]) > 20.0)
	_check(moved >= 2, "the dogs wander (%d moved)" % moved)
	_check(jumps == 0, "without jumping about")
	_check(barked.size() >= 2, "and bark now and then")
	_check(_dogs().any(func(d: Node) -> bool: return d.get_node_or_null("Bark") is AudioStreamPlayer2D), "from where they are")
	return true


func test_family_sleeps() -> bool:
	await _start(GROUND)
	_check(_node("Area/NPCs/Ibu").visible and _node("Area/Walkers/Adik").visible, "at eight they are up")
	await _game.call("change_area", UPPER, &"Start")
	_check(not (_node("Area/Sleepers/Adik") as CanvasItem).visible, "the sister's bed is empty")
	_set_time(23)
	await _game.call("change_area", GROUND, &"Start")
	await _frames(20)
	_check(not _node("Area/NPCs/Ibu").visible and not _node("Area/Walkers/Adik").visible, "late at night neither is about")
	_check(_node("Area/Sleepers/Ibu") == null, "and Ibu is not shown sleeping")
	await _game.call("change_area", UPPER, &"Start")
	await _frames(20)
	_check((_node("Area/Sleepers/Adik") as CanvasItem).visible, "Adik is under her blanket")
	await _move((_node("Area/Sleepers/Adik") as Node2D).position.x)
	await _press("interact")
	_check((_node("InteractionUI/MessagePanel/Text") as Label).text.contains("Adik"), "he can look in on her")
	_set_time(5)
	await _frames(10)
	_check((_node("Area/Sleepers/Adik") as CanvasItem).visible, "five is still too early")
	return true


func test_mother_goes_in_front_of_him() -> bool:
	await _start(GROUND)
	await _move(400.0)
	_set_time(23)
	await _frames(10)
	var mother := _node("Area/NPCs/Ibu") as Node2D
	_check(mother.visible, "she does not vanish on the stroke of eleven")
	Engine.time_scale = 4.0
	await _frames(1200)
	Engine.time_scale = 1.0
	_check(not mother.visible, "she walks off to bed")
	_check(not _node("Area/Walkers/Adik").visible, "Adik has gone upstairs")
	return true


func _wardrobe_and_bed() -> Array:
	return [(_node("Area/Interactables/Wardrobe") as Node2D).position.x, (_node("Area/Interactables/Bed") as Node2D).position.x]


func _outfit() -> String:
	var sprite := (_node("Player") as Node).find_children("*", "AnimatedSprite2D", false, false)[0] as AnimatedSprite2D
	return sprite.sprite_frames.resource_path


func test_raka_changes_clothes() -> bool:
	await _start(UPPER)
	_check(_outfit().ends_with("raka_frames.tres"), "he arrives in his jacket")
	await _move(_wardrobe_and_bed()[0])
	await _press("interact")
	await _frames(60)
	_check(_outfit().ends_with("raka_santai_frames.tres"), "the wardrobe puts him in house clothes")
	var home := load("res://resources/characters/raka_santai_frames.tres") as SpriteFrames
	var out := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	for animation: StringName in out.get_animation_names():
		_check(home.has_animation(animation) and home.get_frame_count(animation) == out.get_frame_count(animation),
				"house clothes can %s too" % animation)
	await _game.call("change_area", GROUND, &"Start")
	await _frames(20)
	_check(_outfit().ends_with("raka_santai_frames.tres"), "and he keeps them on downstairs")
	await _game.call("change_area", UPPER, &"Start")
	await _frames(50)
	await _move(_wardrobe_and_bed()[0])
	await _press("interact")
	await _frames(60)
	_check(_outfit().ends_with("raka_frames.tres"), "the wardrobe again brings the jacket back")
	return true


func test_raka_sleeps_until_six() -> bool:
	await _start(UPPER, 23)
	await _move(_wardrobe_and_bed()[1])
	await _press("interact")
	await _frames(30)
	_check(not (_node("Player") as CanvasItem).visible, "he is under the blanket")
	_check((_node("Area/Sleepers/Raka") as CanvasItem).visible, "which is all there is to see")
	await _frames(400)
	var clock := _node("WorldTime")
	_check(int(clock.call("hour")) == 6, "he wakes at six (%d)" % clock.call("hour"))
	_check((_node("Player") as CanvasItem).visible and (_node("Player") as Node).is_physics_processing(), "and can walk")
	_check(not (_node("Area/Sleepers/Raka") as CanvasItem).visible, "the bed is empty again")
	_check(not (_node("Area/Sleepers/Adik") as CanvasItem).visible, "Adik is up too")
	await _move(_wardrobe_and_bed()[1])
	await _press("interact")
	await _frames(60)
	_check(int(clock.call("hour")) == 6 and (_node("Player") as CanvasItem).visible, "no going back to bed in the morning")
	return true


func test_breakfast() -> bool:
	await _start(GROUND)
	_check(not (_node("Area/Breakfast") as CanvasItem).visible, "no breakfast at night")
	var sister := _node("Area/Walkers/Adik/Sprite") as AnimatedSprite2D
	var night_clothes: Texture2D = (sister.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture).atlas
	var night_row: float = (sister.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture).region.position.y
	_set_time(6)
	await _game.call("change_area", GROUND, &"Start")
	await _frames(30)
	sister = _node("Area/Walkers/Adik/Sprite") as AnimatedSprite2D
	_check(_node("Area/NPCs/Ibu").visible and _node("Area/Walkers/Adik").visible, "at six they are both up")
	_check((_node("Area/Breakfast") as CanvasItem).visible, "breakfast is laid")
	_check((_node("Area/DayWindows") as CanvasItem).visible, "it is light outside the windows")
	var frame := sister.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	_check(frame.atlas != night_clothes or frame.region.position.y != night_row, "Adik is in her school uniform")
	await _move((_node("Area/Walkers/Adik") as Node2D).position.x)
	await _press("interact")
	_check((_node("InteractionUI/MessagePanel/Text") as Label).text.to_lower().contains("sekolah"), "and talks about school")
	await _press("cancel")
	_set_time(12)
	await _frames(20)
	_check(not (_node("Area/Breakfast") as CanvasItem).visible, "cleared away by midday")
	return true


func test_morning_stays_morning() -> bool:
	await _start(VILLAGE)
	_set_time(6)
	await _game.call("change_area", GROUND, &"Start")
	await _game.call("change_area", VILLAGE, &"FromHouse")
	await _frames(20)
	_check(int(_node("WorldTime").call("hour")) == 6, "stepping out does not turn it back into evening")
	_check(_dogs().all(func(d: Node) -> bool: return (d.get_node("Sprite") as AnimatedSprite2D).sprite_frames.get_frame_count(&"walk") == 8), "dogs walk in eight frames")
	return true


func test_rubbish_and_bananas() -> bool:
	await _start(VILLAGE)
	var litter := _node("Area/Litter")
	_check(litter != null and litter.get_child_count() >= 8, "rubbish lies about")
	_check(_node("Area/Scenery").get_children().filter(func(n: Node) -> bool: return str(n.name).begins_with("pisang")).size() >= 3, "banana trees grow between the houses")
	var puddles := _node("Area/Puddles")
	_check(puddles != null and puddles.get_child_count() >= 3, "water stands at the roadside")
	await _move((_node("Area/Interactables/LaranganSampah") as Node2D).position.x)
	await _press("interact")
	_check((_node("InteractionUI/MessagePanel/Text") as Label).text.to_lower().contains("dilarang"), "under a sign forbidding it")
	return true


func test_room_details() -> bool:
	await _start(UPPER)
	for spot: String in ["Trophy", "Headphones", "Wardrobe"]:
		_check(_node("Area/Interactables/" + spot) != null, "there is a %s to look at" % spot)
	return true


func test_buildings_have_depth() -> bool:
	await _start(VILLAGE)
	for path: String in ["Area/Scenery/rumah_raka", "Area/Scenery/pos_ronda", "Area/Background/Mid/Art"]:
		var material := (_node(path) as CanvasItem).material as ShaderMaterial
		var depth: Variant = material.get_shader_parameter(&"depth_shade")
		_check(depth != null and float(depth) > 0.0, "%s is shaded from roof to ground" % path.get_file())
	var figures := _node("Area/Shadows/Figures") as CanvasItem
	_check(figures.modulate.a >= 0.35, "shadows are solid even at night (%.2f)" % figures.modulate.a)
	_check(_node("Area/Shadows").call("shadow_of", _node("Area/Walkers/Pemuda")) != null, "walkers throw one too")
	return true


## The rooms take the light of the hour: dark with pools of lamplight at night, bright by day,
## and the windows show what is outside.
func test_house_follows_the_hour() -> bool:
	await _start(GROUND, 21)
	var director := _game.get_node("Environment") as CanvasModulate
	var night := director.color
	_check(night.get_luminance() < 0.4, "at night the house is dark (%.2f)" % night.get_luminance())
	_check(night.b > night.r, "and the dark is cool, so the lamps are warm against it")
	var lamps := get_nodes_in_group(&"night_light").filter(func(l: Node) -> bool: return (l as Light2D).enabled)
	_check(lamps.size() >= 3 and lamps.all(func(l: Node) -> bool: return (l as Light2D).energy >= 0.6), "the lamps are on and strong (%d)" % lamps.size())
	_check(not (_node("Area/DayWindows") as CanvasItem).visible, "and it is dark outside the windows")
	_set_time(13)
	await _frames(40)
	var day := director.color
	_check(day.get_luminance() > 0.85, "at midday the house is bright (%.2f)" % day.get_luminance())
	_check(day.get_luminance() > night.get_luminance() + 0.5, "so there is a real difference between the two")
	_check((_node("Area/DayWindows") as CanvasItem).visible, "it is light outside the windows in the afternoon too")
	_set_time(18)
	await _frames(40)
	_check(not (_node("Area/DayWindows") as CanvasItem).visible, "and dark again by six")
	return true


func test_warm_house() -> bool:
	await _start(GROUND)
	_check(_node("Area/Shadows") != null, "things throw shadows indoors")
	_check(_node("Area/Tv/Screen") != null and _node("Area/Tv/Spill") != null, "the television has a picture and throws its light")
	var glow := _node("Area/Tv/Light") as PointLight2D
	var seen := {}
	for i in 90:
		await physics_frame
		seen[snappedf(glow.energy, 0.02)] = true
	_check(seen.size() >= 4, "and the light flickers with it (%d levels)" % seen.size())
	_check(not (_node("Area/SunBeams") as CanvasItem).visible, "no sunshine at night")
	await _game.call("change_area", UPPER, &"Start")
	_set_time(6)
	await _frames(20)
	var beams := _node("Area/SunBeams") as CanvasItem
	_check(beams.visible and beams.get_child_count() >= 2, "at six the sun comes in at the windows")
	var first: float = ((beams.get_child(0) as CanvasItem).material as ShaderMaterial).get_shader_parameter(&"slant")
	_set_time(9)
	await _frames(20)
	var later: float = ((beams.get_child(0) as CanvasItem).material as ShaderMaterial).get_shader_parameter(&"slant")
	_check(not is_equal_approx(first, later), "and it moves round with the hour")
	_set_time(14)
	await _frames(20)
	_check(not beams.visible, "gone by the afternoon")
	return true
