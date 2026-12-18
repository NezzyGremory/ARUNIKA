extends SceneTree
## Behaviour tests for Scene 3: walking the sister to the gate, Gang Kenanga, the five young
## men, Fillya and the reunion. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"
const LANE := "res://scenes/areas/gang/gang.tscn"
const FILLYA := "res://scenes/characters/npcs/fillya/fillya.tscn"
const GANG := ["Ketua", "Tudung", "Selempang", "Kalung", "Abu"]
## The furthest anyone may move in one physics frame; more is a teleport.
const STEP := 4.0

var _passed := 0
var _failed := 0
var _game: Node
## Every line shown in the box: [name on the plate, text]
var _heard: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in ["test_escort", "test_lane_is_quiet_before", "test_lane_is_neglected", "test_fillya_scene", "test_raka_keeps_his_look",
			"test_dialogue_keys", "test_encounter", "test_she_waits", "test_nobody_returns", "test_he_keeps_his_clothes"]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ["interact", "move_right", "move_left", "run", "dialogue_advance"]:
			Input.action_release(action)
		Engine.time_scale = 1.0
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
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


func _start(area: String, hour: int, flags: Array[StringName] = []) -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(5)
	_game.call("set_flag", &"station_arunika_done")
	_game.call("set_flag", StringName("told_" + VILLAGE))
	for flag in flags:
		_game.call("set_flag", flag)
	_node("WorldTime").call("set_time", hour, 0)
	await _game.call("change_area", area, &"Start")
	await _frames(30)
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _flag(flag: StringName) -> bool:
	return bool(_game.call("has_flag", flag))


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _until(condition: Callable, seconds: float) -> bool:
	for i in int(seconds * 60.0):
		if condition.call():
			return true
		await physics_frame
		await _loaded()
	return false


func _free(player: Player) -> bool:
	return player.visible and player.process_mode != Node.PROCESS_MODE_DISABLED and player.is_physics_processing()


## Taps through whatever is being said until something is true, noting every line.
func _read_until(condition: Callable, seconds: float) -> bool:
	var panel := _node("InteractionUI/MessagePanel") as CanvasItem
	var text := _node("InteractionUI/MessagePanel/Text") as Label
	for i in int(seconds * 60.0 / 4.0):
		if condition.call():
			return true
		if panel.visible:
			var plate := panel.find_child("Name", true, false) as Label
			var line := [plate.text, text.text]
			if _heard.is_empty() or _heard.back() != line:
				_heard.append(line)
		await _tap("dialogue_advance")
	return false


func test_escort() -> bool:
	var player := await _start(VILLAGE, 6)
	var bike := _node("Area/Interactables/Sepeda") as Interactable
	Engine.time_scale = 4.0
	bike.opened.emit(player)
	_check(await _until(func() -> bool: return _node("Area").scene_file_path == SCHOOL, 60.0), "they ride to the school street")
	_check(await _until(func() -> bool: return _flag(&"escorting") and _free(player), 60.0), "they get off and Raka is free to walk")
	Engine.time_scale = 1.0
	var sister := _node("Area/Escort/Adik") as Node2D
	_check(sister != null and sister.visible, "his sister walks with him")
	_check((_node("HUD/Mission") as Node).get_child(0).get_child(0).get("text") == "Antar Adik ke sekolah", "the objective says so")
	_check(not (_node("Area/Interactables/KeDesa") as Interactable).enabled, "there is no turning back with her")
	var gate := _node("Area/Interactables/AntarAdik") as Interactable
	_check(gate != null and gate.enabled, "the gate is where to take her")
	var jump := 0.0
	var apart := 0.0
	var was := sister.position.x
	Input.action_press("move_right")
	Input.action_press("run")
	for i in 60 * 12:
		await physics_frame
		jump = maxf(jump, absf(sister.position.x - was))
		was = sister.position.x
		apart = maxf(apart, absf(player.position.x - sister.position.x))
		if player.position.x >= gate.position.x:
			break
	Input.action_release("move_right")
	Input.action_release("run")
	_check(player.position.x >= gate.position.x - 2.0, "Raka walks to the gate himself")
	_check(jump <= STEP, "she never teleports (%.1f px at most)" % jump)
	_check(apart < 70.0, "and keeps near him (%.0f px at most)" % apart)
	await _frames(60)
	_check(absf(player.position.x - sister.position.x) > 12.0, "without standing inside him")
	await _tap("interact")
	_check(_node("InteractionUI/MessagePanel").get("visible"), "they say goodbye")
	_check(not (_node("HUD/Mission") as CanvasItem).is_visible_in_tree(), "with nothing lying over the box")
	_check(await _read_until(func() -> bool: return _flag(&"took_sister"), 40.0), "she goes in and the objective is done")
	_check(absf(player.position.x - gate.position.x) > 24.0, "and he is not standing in her way")
	_check(not sister.visible and not _flag(&"escorting"), "she is inside")
	_check(await _until(func() -> bool: return _free(player), 5.0), "Raka may go on")
	_check((_node("Area/Interactables/KeGang") as Interactable).enabled, "the lane is open")
	return true


func test_lane_is_quiet_before() -> bool:
	await _start(LANE, 8)
	_check(_node("Area").scene_file_path == LANE, "the lane loads")
	_check(root.find_children("*", "Area", true, false).size() == 1, "and it is the only area loaded")
	for who: String in GANG + ["Fillya"]:
		_check(not (_node("Area/NPCs/" + who) as CanvasItem).visible, "%s is not there before school" % who)
	return true


## Dark, dirty and no two walls alike, with Raka and the rest still easy to see.
func test_lane_is_neglected() -> bool:
	await _start(LANE, 8)
	var lane: Resource = _node("Area").get("profile").call("light_at", 480.0)
	var street: Resource = load("res://resources/areas/desa_pendek.tres").call("light_at", 480.0)
	var dim: float = (lane.get("ambient") as Color).get_luminance()
	_check(dim > 0.85 and dim <= (street.get("ambient") as Color).get_luminance() + 0.05, "it is morning in the lane too, not night")
	var roofs := _node("Area/RoofShade")
	_check(float(roofs.call("shade_at", 430.0, 192.0)) > 0.9, "the houses opposite keep the sun off it")
	_check(float(roofs.call("shade_at", 270.0, 192.0)) < 0.1, "but it comes in between them")
	var walls := {}
	for wall: String in ["rumah_krem", "rumah_biru", "tembok", "mural", "gerbang_besi"]:
		var sprite := _node("Area/Scenery/" + wall) as Sprite2D
		walls[sprite.region_rect] = true
	_check(walls.size() == 5, "every stretch of wall has its own painting")
	var kinds := {}
	for group: String in ["Area/Decals", "Area/Litter"]:
		for thing in _node(group).get_children():
			kinds[String(thing.name).get_slice("_", 0)] = int(kinds.get(String(thing.name).get_slice("_", 0), 0)) + 1
	for kind: String in ["lubang", "retak", "tambalan", "lumut", "gulma", "tanah", "koran", "kertas", "bungkus", "kresek", "botol", "kardus", "daun"]:
		_check(int(kinds.get(kind, 0)) >= 2, "there is %s (%d)" % [kind, int(kinds.get(kind, 0))])
	var flies := _node("Area/Flies")
	var all := 0
	for few in flies.get_children():
		all += few.get_child_count()
	_check(all >= 4 and all <= 12, "a few flies, not a cloud (%d)" % all)
	(_node("Player") as Node2D).position.x = 480.0
	await _frames(20)
	var few := flies.get_child(0)
	var was := []
	for fly: Node2D in few.get_children():
		was.append(fly.position)
	await _frames(40)
	var moved := false
	for i in was.size():
		var fly := few.get_child(i) as Node2D
		moved = moved or fly.position != was[i]
		_check(absf(fly.position.x) <= 20.0 and absf(fly.position.y) <= 20.0, "fly %d keeps to the rubbish" % i)
	_check(moved, "and they fly")
	_check((_node("Area/Dogs/Anjing").call("is_eating")), "a dog is at its breakfast")
	return true


## His acting is added to what he has, never in place of it.
func test_raka_keeps_his_look() -> bool:
	var own := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	var acting := load("res://resources/characters/raka_adegan_frames.tres") as SpriteFrames
	var same := true
	for animation in own.get_animation_names():
		same = same and acting.has_animation(animation) and acting.get_frame_count(animation) == own.get_frame_count(animation)
	_check(same, "he can still do everything he does in the game")
	for animation: StringName in [&"ragu", &"gugup", &"kaget", &"sadar", &"nekat", &"senggol", &"gapai", &"gandeng", &"napas"]:
		_check(acting.has_animation(animation) and acting.get_frame_count(animation) >= 3, "and %s" % animation)
	return true


func test_fillya_scene() -> bool:
	var fillya := (load(FILLYA) as PackedScene).instantiate() as Node2D
	root.add_child(fillya)
	await _frames(2)
	var frames := (fillya.get_node("Sprite") as AnimatedSprite2D).sprite_frames
	for animation: StringName in [&"idle", &"walk", &"run", &"talk", &"react", &"scared", &"glasses", &"gandeng", &"lega", &"heran", &"cemberut"]:
		_check(frames.has_animation(animation) and frames.get_frame_count(animation) >= 2, "she has %s" % animation)
	var seen := {}
	for mood: StringName in [&"normal", &"relieved", &"grateful", &"confused", &"annoyed", &"angry", &"happy", &"surprised", &"scared"]:
		fillya.set("mood", mood)
		seen[(fillya.call("portrait") as AtlasTexture).region] = true
		_check(fillya.get("mood") == mood, "she can look %s" % mood)
	_check(seen.size() == 9, "each with its own portrait")
	fillya.call("go_to", 60.0)
	_check(await _until(func() -> bool: return not fillya.call("is_moving"), 5.0) and fillya.position.x == 60.0, "she walks where she is sent, with no cinematic")
	fillya.queue_free()
	return true


func test_dialogue_keys() -> bool:
	var player := await _start(LANE, 8)
	var talk := _node("Area/Dialogue")
	var data := load("res://resources/dialogue/scene3/kejadian.tres")
	talk.call("play", data)
	await _frames(6)
	var text := _node("InteractionUI/MessagePanel/Text") as Label
	var first := text.text
	_check(text.visible_characters < first.length(), "a line is spelt out")
	await _tap("dialogue_advance")
	_check(text.text == first and text.visible_characters >= first.length(), "a press completes it")
	await _tap("dialogue_advance")
	_check(text.text != first, "and the next goes on")
	_check(player.is_physics_processing(), "reading by itself never holds Raka; scenes do")
	return true


func test_encounter() -> bool:
	_heard.clear()
	var player := await _start(LANE, 8, [&"took_sister"])
	var cast := {}
	var looks := {}
	for who: String in GANG + ["Fillya"]:
		var person := _node("Area/NPCs/" + who) as Node2D
		_check(person != null and person.visible, "%s is in the lane" % who)
		cast[who] = person
		looks[(person.get_node("Sprite") as AnimatedSprite2D).sprite_frames] = true
	_check(looks.size() == 6, "all of them look different")
	var apart := INF
	for a: String in cast:
		for b: String in cast:
			if a != b:
				apart = minf(apart, absf(cast[a].position.x - cast[b].position.x))
	_check(apart >= 28.0, "nobody stands in anybody (%.0f px)" % apart)
	var scene := _node("Area/Encounter")
	var dog := _node("Area/Dogs/Anjing") as Node2D
	var dog_at := dog.position
	var before := {}
	for who: String in cast:
		before[who] = cast[who].position.x

	# Watches every frame for jumps while the scene plays itself.
	var worst := [0.0, ""]
	var pan := [0.0]
	var camera := player.get_node("Camera2D") as Camera2D
	var track := {"Raka": player.position.x, "Camera": camera.get_screen_center_position().x}
	for who: String in cast:
		track[who] = cast[who].position.x
	var watch := func() -> void:
		if not is_instance_valid(player):
			return
		var now := {"Raka": player.position.x, "Camera": camera.get_screen_center_position().x}
		for who: String in cast:
			now[who] = (cast[who] as Node2D).position.x
		for who: String in now:
			var moved := absf(now[who] - track[who])
			if who == "Camera":
				pan[0] = maxf(pan[0], moved)
			elif moved > worst[0]:
				worst[0] = moved
				worst[1] = who
		track.merge(now, true)
	physics_frame.connect(watch)

	Input.action_press("move_right")
	_check(await _until(func() -> bool: return scene.get("running"), 20.0), "walking in starts the scene")
	await _frames(20)
	_check(not player.is_physics_processing(), "and Raka is no longer steered")
	Input.action_release("move_right")
	_check(not (_node("HUD") as CanvasLayer).visible, "the screen is cleared")
	_check(await _read_until(func() -> bool: return scene.get("waiting"), 60.0), "Raka finds something he can do")
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_check(sprite.sprite_frames.has_animation(&"gugup"), "and shows how he feels")
	var stack := _node("Area/Encounter/Stack") as CanvasItem
	var tin := _node("Area/Encounter/Roller") as Node2D
	await _frames(120)
	_check(scene.get("waiting") and stack.visible, "and it waits for the player")
	_check(_node("Area/Encounter/Ball") == null, "there is no ball to kick")
	_check(dog.call("is_eating") and absf(dog.position.x - player.position.x) > 50.0, "the dog eats on, well out of his reach")
	var did := {}
	var dog_sprite := dog.get_node("Sprite") as AnimatedSprite2D
	dog_sprite.animation_changed.connect(func() -> void: did[dog_sprite.animation] = true)
	var gap := [INF, 0.0]
	var hands := func() -> void:
		if is_instance_valid(player) and scene.get("holding"):
			var between: float = cast["Fillya"].position.x - player.position.x
			gap[0] = minf(gap[0], between)
			gap[1] = maxf(gap[1], between)
	physics_frame.connect(hands)
	await _tap("interact")
	_check(await _read_until(func() -> bool: return scene.get("distracted"), 20.0), "the tins come down")
	_check(tin.visible and tin.position.x > float(before["Abu"]), "one rolls past all five")
	var eyes := func(who: String) -> bool: return not (cast[who].get_node("Sprite") as AnimatedSprite2D).flip_h
	_check(GANG.all(eyes), "and all five look after it, away from her")
	_check(_node("Player/Emote") != null or did.has(&"kaget"), "the noise startles")
	_check(await _read_until(func() -> bool: return (cast["Fillya"] as Node2D).position.x < float(before["Fillya"]) - 250.0, 40.0), "she gets away")
	_check(gap[0] >= 30.0 and gap[1] <= 42.0, "he leads her by the hand, an arm's length apart (%.0f to %.0f px)" % gap)
	physics_frame.disconnect(hands)
	_check(did.has(&"kaget") and did.has(&"menoleh") and dog.call("is_eating"), "the dog jumped, looked round and went back to eating")
	var phone := _node("Inventory/Phone") as Control
	_check(await _read_until(func() -> bool: return phone.visible, 120.0), "she asks for his number and he takes his phone out")
	await _read_her_message(phone)
	_check(not _free(player), "putting it away does not end the scene")
	_check(await _read_until(func() -> bool: return _flag(&"met_fillya"), 120.0), "and the reunion is played through")
	_check(_node("Area").scene_file_path == LANE, "nobody goes to her campus yet")
	_check((cast["Fillya"].get_node("Talk") as Interactable).enabled, "she can be spoken to while she has her tea")
	physics_frame.disconnect(watch)
	_check(worst[0] <= STEP, "nobody teleports (%.1f px, %s)" % worst)
	_check(pan[0] <= 12.0, "the camera glides, never snaps (%.1f px a frame at most)" % pan[0])
	_check(await _until(func() -> bool: return _free(player), 5.0), "Raka is free again")
	_check((_node("HUD") as CanvasLayer).visible and not _node("InteractionUI/MessagePanel").get("visible"), "the screen is as it was")
	_check(absf(camera.offset.x) < 1.0, "the camera is back on him")
	_check(absf(player.position.x - cast["Fillya"].position.x) >= 28.0, "they stand apart")
	_check(await _until(func() -> bool: return GANG.all(func(who: String) -> bool: return not cast[who].visible), 20.0), "the five have left")
	_check(dog.position == dog_at, "the dog stayed where it was: nobody touched it and it chased nobody")
	_check(not sprite.sprite_frames.has_animation(&"gugup"), "Raka has his own frames back")

	var said := PackedStringArray()
	for line: Array in _heard:
		said.append("%s: %s" % line)
	var order := ["Makasih yaaa!", "kenapa-kenapa, kan?", "Eh... Raka?", "nggak kenal aku?", "pernah ketemu?", "HMPH!", "FILLYA?!",
		"akhirnya ingat juga!", "jago banget matematika", "kuliah di mana?", "Universitas Arunika. UNIRU. Aku ambil Matematika", "paling suka matematika", "suka ngotot", "yakin?", "Institut Teknologi Bramastya. Aku ambil Sains Data", "berurusan sama angka",
		"Minta nomor WA kamu", "cek HP kamu", "ada kelas pagi", "main ke kampusku!", "bukan mahasiswa situ", "Gapapa!"]
	var at := -1
	var right := true
	for part: String in order:
		var found := -1
		for i in said.size():
			if part in said[i]:
				found = i
				break
		right = right and found > at
		at = found
	_check(right, "the reunion is said in order")
	_check(_heard.any(func(line: Array) -> bool: return line[0] == "Fillya" and "HMPH" in line[1]), "under her own name")
	_check(_heard.any(func(line: Array) -> bool: return line[0] == "Raka" and "FILLYA?!" in line[1]), "and his")
	var repeated := false
	for i in said.size():
		repeated = repeated or said.find(said[i]) != i
	_check(not repeated, "no line is repeated")
	return true


## Home screen, the list with her on top, the chat with the sticker, and back.
func _read_her_message(phone: Control) -> void:
	var words := func() -> String:
		return " ".join(phone.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))
	_check("Fillya" in words.call() and "stiker" in words.call(), "with a message from her already there")
	await _tap("interact")
	var say := _node("Inventory/Say") as Control
	_check(say.visible and not "cewe" in (say.get_node("Line") as Label).text, "he is surprised, and has nothing to grumble about")
	await _tap("interact")
	var list: String = words.call()
	_check(list.find("Fillya") >= 0 and list.find("Fillya") < list.find("Ibu") and "[Stiker]" in list, "she is on top of the list")
	await _tap("interact")
	var sticker := phone.find_child("Stiker", true, false) as TextureRect
	_check(sticker != null and sticker.texture.resource_path.ends_with("stiker_hi.png"), "her chat has the sticker in it")
	for i in 3:
		await _tap("cancel")
	_check(not phone.visible, "Esc puts it away")
	_check(not (_node("Inventory/Panel") as Control).visible, "and the bag stays shut")


## The scene is played with the Raka the player dressed, not with a stand-in.
func test_he_keeps_his_clothes() -> bool:
	var outfits := {
		"res://resources/characters/raka_frames.tres": "raka_adegan_sheet",
		"res://resources/characters/raka_santai_frames.tres": "raka_adegan_santai_sheet",
	}
	for wearing: String in outfits:
		var player := await _start(LANE, 8, [&"took_sister"])
		var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
		sprite.sprite_frames = load(wearing) as SpriteFrames
		player.position.x = float(_node("Area/Encounter").get("trigger_x")) + 4.0
		_check(await _until(func() -> bool: return sprite.sprite_frames.has_animation(&"gugup"), 10.0), "the scene begins in %s" % wearing.get_file())
		for animation: StringName in [&"gugup", &"gandeng", &"senggol", &"gapai"]:
			var texture := sprite.sprite_frames.get_frame_texture(animation, 0) as AtlasTexture
			_check(texture != null and texture.atlas.resource_path.contains(outfits[wearing]), "%s is drawn in the same clothes (%s)" % [animation, outfits[wearing]])
		_check(sprite.sprite_frames.has_animation(&"idle") and sprite.sprite_frames.has_animation(&"run"), "and all he normally does is still there")
		_game.queue_free()
		await process_frame
	return true


func test_she_waits() -> bool:
	await _start(LANE, 9, [&"took_sister", &"met_fillya", &"fillya_number"])
	await _frames(5)
	var fillya := _node("Area/NPCs/Fillya") as Node2D
	_check(fillya.visible and (fillya.get_node("Talk") as Interactable).enabled, "she is still at the stall when he comes back")
	_check(GANG.all(func(who: String) -> bool: return not (_node("Area/NPCs/" + who) as CanvasItem).visible), "and the five are not")
	return true


func test_nobody_returns() -> bool:
	await _start(LANE, 9, [&"took_sister", &"met_fillya"])
	for who: String in GANG + ["Fillya"]:
		_check(not (_node("Area/NPCs/" + who) as CanvasItem).visible, "%s is gone afterwards" % who)
	await _game.call("change_area", SCHOOL, &"FromGang")
	await _frames(10)
	_check(root.find_children("*", "Area", true, false).size() == 1 and _node("Area/Encounter") == null, "the lane is unloaded on leaving")
	# To and fro a few times: nothing may pile up.
	var counts: Array[int] = []
	for i in 4:
		await _game.call("change_area", LANE, &"Start")
		await _game.call("change_area", SCHOOL, &"FromGang")
		await _frames(30)
		counts.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	_check(absi(counts[3] - counts[1]) <= 3 and int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) == 0,
			"nothing is left behind by coming and going (%s nodes)" % [counts])
	return true
