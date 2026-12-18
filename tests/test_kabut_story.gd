extends SceneTree
## The walk up Lereng Kabut with Fillya, the meeting with Murkala, the keris thrown and the way
## into another world. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const SLOPE := "res://scenes/areas/gunung/lereng_kabut.tscn"

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _run() -> void:
	var game := (load(GAME) as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	for i in 5:
		await physics_frame
	for flag in [&"station_arunika_done", &"morning_call_done", &"alun_done", &"spring_done", &"murkala_done", &"antar_done", &"gunung_done", &"mbah_done"]:
		game.call("set_flag", flag)
	await game.call("change_area", SLOPE, &"Start")
	for i in 30:
		await physics_frame
	var area := game.get_node("Area")
	var story := area.get_node_or_null("Cerita")
	_check(story != null, "the slope has its story")
	_check(story != null and story.get_node_or_null("Fillya") != null, "Fillya has come up with him")
	var player := game.get_node("Player") as Player
	# Walks right the way a player would.
	Engine.time_scale = 4.0
	Input.action_press("move_right")
	var asked := false
	var portal := false
	var murkala := false
	var gone := false
	var met := false
	var thrown := false
	for frame in 60000:
		await physics_frame
		if frame % 40 < 4:
			Input.action_press("dialogue_advance")
		else:
			Input.action_release("dialogue_advance")
		if not asked and player.position.x >= 1500.0:
			asked = true
			Input.action_release("move_right")
		if story == null or not is_instance_valid(story):
			break
		portal = portal or story.get_node_or_null("Portal") != null
		var m := story.get_node_or_null("Murkala") as Sprite2D
		murkala = murkala or (m != null and m.visible)
		var f := story.get_node_or_null("Fillya") as Node2D
		met = met or f != null
		gone = gone or (met and (f == null or not f.visible))
		var raka := game.get_node("Player").get_node("AnimatedSprite2D") as AnimatedSprite2D
		thrown = thrown or (met and gone and not raka.visible)
		if bool(game.call("has_flag", &"kabut_done")):
			break
	Input.action_release("move_right")
	Input.action_release("dialogue_advance")
	Engine.time_scale = 1.0
	_check(asked, "he gets as far as the place they stop")
	_check(portal, "a portal opens")
	_check(murkala, "Murkala comes out of it")
	_check(gone, "Fillya is taken")
	_check(thrown, "the gate takes him")
	_check(bool(game.call("has_flag", &"kabut_done")), "the scene is remembered")
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
