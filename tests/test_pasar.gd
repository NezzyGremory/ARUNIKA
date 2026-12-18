extends SceneTree
## Behaviour tests for Pasar Arunika. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const PASAR := "res://scenes/areas/pasar/pasar_arunika.tscn"
const ROAD := "res://scenes/areas/jalan_sawah/jalan_sawah.tscn"
const MOTIFS := ["Jlamprang", "Buketan", "Liong", "Encim", "Semen", "Hokokai"]
const SNACKS := ["Klepon", "Cenil", "Getuk", "Wajik", "Apem", "Serabi", "OndeOnde", "KueLapis"]
const MEALS := ["Megono", "Tauto", "GarangAsem", "NasiUwet"]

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


func _run() -> void:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	for i in 5:
		await physics_frame
	await _game.call("change_area", PASAR, &"FromRoad")
	for i in 30:
		await physics_frame
	var area := _game.get_node("Area") as Node
	_check(area.scene_file_path == PASAR, "the market loads through the world manager")
	_check(area.get_node_or_null("Interactables/KeJalan") != null, "there is a way back to the road")
	_check(area.has_node("Interactables/PapanBatik"), "the batik info board can be read")
	_check(area.has_node("Interactables/Gerbang"), "the gate sign can be read")
	for motif in MOTIFS:
		_check(area.has_node("Interactables/Kain" + motif), "the %s cloth can be examined" % motif)
	_check(area.has_node("Interactables/KainPagiSore1"), "the pagi sore cloth can be examined")
	for food in SNACKS + MEALS:
		_check(area.has_node("Interactables/" + food), "%s can be looked at" % food)
	for canting in ["MejaCanting1", "MejaCanting2", "KainJemur"]:
		_check(area.has_node("Interactables/" + canting), "the workshop has %s" % canting)
	var hokokai := area.get_node("Interactables/KainHokokai") as Interactable
	var said := " ".join(hokokai.get_lines())
	_check(said.contains("1942") and said.contains("Jepang"), "the Jawa Hokokai note gives its history")
	var seen := {}
	var talkers := 0
	for person in area.get_node("NPCs").get_children():
		seen[person.name] = true
		if person.has_node("Talk"):
			talkers += 1
	_check(talkers >= 12, "the vendors have something to say (%d)" % talkers)
	_check(seen.has("PenjualBatik") and seen.has("PembatikBapak"), "the batik seller and the craftsman are there")
	_check(area.get_node("Walkers").get_child_count() >= 3, "people walk through the market")
	var jlamprang := area.get_node("Interactables/KainJlamprang") as Interactable
	_check(jlamprang.get_script().resource_path.ends_with("shop_point.gd") and jlamprang.get("item") == "kain_jlamprang" and int(jlamprang.get("price")) > 0, "the jlamprang cloth is for sale")
	_check(" ".join(jlamprang.get_lines()).contains("Pekalongan"), "the jlamprang note names Pekalongan")
	_check(load("res://resources/items/kain_jlamprang.tres") != null, "the cloth is an item")
	for spawn in ["Start", "FromRoad"]:
		_check(area.get_node_or_null("SpawnPoints/" + spawn) != null, "spawn %s exists" % spawn)
	var player := _game.get_node("Player") as Player
	_check(player.visible and player.is_physics_processing(), "Raka can move in the market")
	_check(player.position.y > 150.0 and player.position.x < 120.0, "Raka arrives by the gate")
	var start_x := player.position.x
	Input.action_press("move_right")
	for i in 60:
		await physics_frame
	Input.action_release("move_right")
	_check(player.position.x > start_x + 20.0, "Raka walks along the street")
	# Every line fits the dialogue box: three lines of the real label, no more.
	var ui := _game.get_node("InteractionUI")
	var label := ui.get_node("MessagePanel/Text") as Label
	var too_long: Array = []
	var every: Array = []
	for point: Node in area.get_node("Interactables").get_children():
		if point is Interactable:
			every.append_array((point as Interactable).get_lines())
	for person in area.get_node("NPCs").get_children():
		var talk := person.get_node_or_null("Talk") as Interactable
		if talk:
			every.append_array(talk.get_lines())
			every.append_array(talk.again_lines)
	for file in DirAccess.get_files_at("res://resources/dialogue/pasar"):
		if file.ends_with(".tres"):
			for raw in (load("res://resources/dialogue/pasar/" + file).get("lines") as PackedStringArray):
				every.append(raw.get_slice("|", 2).strip_edges())
	for line: String in every:
		ui.call("show_message", "Raka", line.trim_prefix("Raka: "))
		await process_frame
		if label.get_line_count() > 3 or line.trim_prefix("Raka: ").length() > 118:
			too_long.append(line.left(40))
	ui.call("hide_message")
	_check(too_long.is_empty(), "every line fits the dialogue box (%d too long: %s)" % [too_long.size(), str(too_long)])
	# Buying the jlamprang through the real interaction: offer, then the hand-over.
	var bag := _game.get_node("Inventory")
	var before: int = bag.money
	player.position = Vector2(584.0, 192.0)
	for i in 60:
		await physics_frame
	var interactor := player.get_node("InteractionArea") as Interactor
	_check(interactor.target != null and interactor.target.name == "KainJlamprang", "the jlamprang cloth is the nearest thing at its place")
	for press in ["interact", "interact", "interact", "interact", "interact", "interact"]:
		Input.action_press(press)
		for i in 12:
			await physics_frame
		Input.action_release(press)
		for i in 12:
			await physics_frame
	_check(bag.money == before - 175000, "paying Rp175.000 for the cloth")
	_check(bag.item_names().has("kain_jlamprang") or str(bag.item_names()).contains("Jlamprang"), "the cloth is in the bag")
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
