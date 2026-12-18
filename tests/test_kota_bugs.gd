extends SceneTree
## Things that have gone wrong in the city before: people walking through Raka, a rescue going
## on behind a sad scene, shop signs glowing between their letters, and Raka being drawn behind
## himself while a scene walks him.

const ART := "res://assets/environments/kota/exports/kota"

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	print("  ok   " if ok else "  FAIL ", what)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var game: Node = (load("res://scenes/dev/kota_preview.tscn") as PackedScene).instantiate()
	game.set("flags", PackedStringArray(["station_arunika_done", "murkala_done", "antar_done"]))
	root.add_child(game)
	await _frames(120)
	var area := game.get_node("Area")
	var player := game.get_node("Player") as Node2D
	var walker := area.get_node("Walkers").get_child(0) as Node2D
	walker.set_process(false)
	walker.set_physics_process(false)

	var body := walker.get_node("Sprite") as AnimatedSprite2D
	for person: Node2D in area.get_node("Walkers").get_children():
		_check(absf(person.position.y - 192.0) < 0.5, "%s has both feet on the ground" % person.name)
	var man := area.get_node("Warga/BapakBurung") as Node2D
	_check(absf(man.position.y - 192.0) < 0.5, "so has the man at the distro")
	for other: Node2D in area.get_node("Walkers").get_children():
		if other != walker:
			other.visible = false
	walker.position.x = 1450.0
	player.position = Vector2(1400, 192)
	await _frames(30)
	Input.action_press("move_right")
	await _frames(180)
	_check(player.position.x > walker.position.x + 15.0, "Raka walks past people, they are not solid")
	_check(absf(body.offset.y) < 0.1 and walker.modulate.a > 0.99, "they neither float away nor fade")
	Input.action_release("move_right")
	await _frames(60)
	walker.position.x = 3000.0

	var mutterer := area.get_node_or_null("Warga/BapakBurung") as Node2D
	_check(mutterer != null, "somebody stands in front of the distro")
	if mutterer:
		var chatter := area.get_node("Chatter")
		player.position.x = mutterer.position.x - 60.0
		var heard := {}
		for i in 60 * 12:
			await process_frame
			if chatter.call("is_talking"):
				heard[(chatter.get("_lines") as Array)[int(chatter.get("_index"))]] = true
		var all := " ".join(heard.keys())
		for part: String in ["beli baju", "istri di Taiwan belum TF", "pakan burung"]:
			_check(part in all, "he mutters: " + part)
		chatter.call("hush")

	var events := area.get_node("Kejadian") as Node2D
	var story := area.get_node("Cerita")
	story.set("confronting", true)
	await _frames(5)
	_check(not events.visible, "no ladders or cats while they have it out")
	story.set("confronting", false)
	await _frames(5)
	_check(events.visible, "and they are back afterwards")

	var visuals := player.get_node("AnimatedSprite2D")
	player.set_physics_process(false)
	visuals.set_physics_process(false)
	visuals.set("_after", player.global_position)
	visuals.set("_before", player.global_position - Vector2(6, 0))
	var worst := 0.0
	for i in 8:
		visuals.call("_snap_to_pixels")
		worst = maxf(worst, (visuals.get("_snapped") as Vector2).length())
	_check(worst < 0.75, "a scene that moves Raka has him drawn where he is")

	var sheet: Image = (load(ART + ".png") as Texture2D).get_image()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ART + ".json"))
	var wall := 0
	for slice: Dictionary in meta["meta"]["slices"]:
		if not String(slice["name"]) in ["kafe_senja_nyala", "ruko_a_nyala", "ruko_b_nyala"]:
			continue
		var b: Dictionary = slice["keys"][0]["bounds"]
		for y in int(b["h"]):
			for x in int(b["w"]):
				var c := sheet.get_pixel(int(b["x"]) + x, int(b["y"]) + y)
				if c.a > 0.5 and c.to_html(false) in ["efe2d2", "fbf3e6", "d8c5b4"]:
					wall += 1
	_check(wall == 0, "no wall glows between the letters of a sign (%d px)" % wall)

	game.queue_free()
	for i in 12:
		OS.delay_msec(50)
		await process_frame
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
