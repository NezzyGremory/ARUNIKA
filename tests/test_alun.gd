extends SceneTree
## Behaviour tests for Aloen Aloen Arunika. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const ALUN := "res://scenes/areas/alun_alun/aloen_aloen_arunika.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _enter(flag: bool) -> Node:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	for i in 5:
		await physics_frame
	if flag:
		_game.call("set_flag", &"morning_call_done")
	await _game.call("change_area", ALUN, &"Start")
	for i in 30:
		await physics_frame
	return _game.get_node("Area")


func _leave() -> void:
	_game.queue_free()
	for i in 3:
		await physics_frame


func _run() -> void:
	# Without the story flag the square is just a square.
	var area := await _enter(false)
	_check(area.scene_file_path == ALUN, "the square loads through the world manager")
	for node_name in ["Tugu", "Tulisan", "Gazebo", "Bendera", "Panggung", "Speaker", "PapanDicor", "Beton", "AlatCor", "KiosBakso", "BangkuTaman", "Parkir"]:
		_check(area.get_node_or_null("Interactables/" + node_name) != null, "%s can be examined" % node_name)
	_check(area.get_node_or_null("Interactables/KeDesa") != null, "there is a way back to the village")
	_check(area.get_node_or_null("Karnaval/Panggung") != null, "the stage is built")
	_check(area.get_node("Kerumunan").visible == false, "the crowd is not there before the show")
	_check(area.get_node("Penampil").visible == false, "the troupe is not there before the show")
	_check(area.get_node("Pekerja").get_child_count() >= 3, "the road crew and the driver exist")
	_check(area.get_node("BekasBan").get_child_count() > 5, "there are tyre-mark strips to reveal")
	_check(not bool(area.get_node("Story").get("running")), "the story stays quiet without the flag")
	# Nobody stands inside anybody else, in the square as it is and in the crowd that comes.
	for group in ["NPCs", "Pemeran", "Pengunjung", "Kerumunan"]:
		var people := area.get_node(group).get_children()
		var worst := 999.0
		for i in people.size():
			for j in range(i + 1, people.size()):
				var a := people[i] as Node2D
				var b := people[j] as Node2D
				if absf(a.position.y - b.position.y) < 5.0:
					worst = minf(worst, absf(a.position.x - b.position.x))
		_check(worst >= 18.0, "%s keep apart (closest %.0f px)" % [group, worst])
	var together := []
	for group in ["NPCs", "Pemeran", "Pengunjung"]:
		together.append_array(area.get_node(group).get_children())
	var closest := 999.0
	for i in together.size():
		for j in range(i + 1, together.size()):
			var a := together[i] as Node2D
			var b := together[j] as Node2D
			if absf(a.position.y - b.position.y) < 5.0:
				closest = minf(closest, absf(a.position.x - b.position.x))
	_check(closest >= 18.0, "the square's people do not overlap each other (closest %.0f px)" % closest)
	_check(area.get_node("Sampah").get_child_count() >= 10, "rubbish is scattered about")
	var piece := area.get_node("Sampah/Sampah1") as RigidBody2D
	for i in 90:
		await physics_frame
	_check(piece.position.y > 180.0 and piece.position.y < 195.0, "rubbish falls and rests on the ground")
	piece.apply_central_impulse(Vector2(0, -30))
	for i in 5:
		await physics_frame
	_check(piece.position.y < 189.0, "rubbish answers a push")
	_check(area.get_node("Merpati").get_child_count() > 0, "pigeons are about")
	var shade := area.get_node("Shadows")
	_check(shade.shadow_of(area.get_node("Monumen/Tugu")) != null, "the monument casts a shadow")
	_check(shade.shadow_of(area.get_node("Perabot/Gazebo")) != null, "the gazebo casts a shadow")
	await _leave()

	# With the flag it runs once, step by step.
	area = await _enter(true)
	var story := area.get_node("Story")
	for i in 30:
		await physics_frame
	_check(bool(story.get("running")), "the story starts after the morning call")
	_check(story.get_node_or_null("Fillya") != null, "Fillya is waiting in the square")
	var talker := area.get_node("NPCs/MahasiswaGazebo/Talk")
	var normal_line: String = talker.message
	story.set("phase", 1)
	story.call("_apply_strange")
	_check(talker.message != normal_line, "a student starts saying strange things once things change")
	_check(talker.again_lines.is_empty(), "strange lines replace the repeat lines")
	var before: Resource = area.get("profile")
	story.call("_set_strange", 1.0)
	var after: Resource = area.get("profile")
	_check(after != before, "the light is blended into a new profile")
	var calm = (before.get("golden") as Resource).get("lamps")
	var dark = (after.get("golden") as Resource).get("lamps")
	_check(calm != dark, "the cooler light differs from the morning's")
	_check(not _game.call("has_flag", &"alun_done"), "the square is not finished before the car")
	await _leave()

	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
