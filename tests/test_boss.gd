extends SceneTree
## Murkala from his name card to the end of the story.

const GAME := "res://scenes/world/game.tscn"
const CASTLE := "res://scenes/areas/kastil/reruntuhan_kastil.tscn"

var _passed := 0
var _failed := 0
var _game: Node
var _boss: Node
var _player: Player


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	current_scene = _game
	await _frames(10)
	_game.call("set_flag", &"kastil_tiba")
	_game.call("set_flag", &"kastil_bertemu")
	await _game.call("change_area", CASTLE, &"Datang")
	_player = get_first_node_in_group(&"player") as Player
	_player.position.x = 420.0
	var area: Node = _game.get("area")
	_boss = area.get_node("Puncak")
	var meeting := area.get_node("Pertemuan")
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var walk := _player.walk_speed

	await _frames(20)
	_check(_phase() == 1, "it opens on his name")
	_check(not _player.is_physics_processing(), "Raka is held while it is shown")
	await _until(func() -> bool: return _phase() == 2, 900)
	_check(_phase() == 2 and _player.is_physics_processing(), "then the fight is on")
	_boss.set("quiet", true)

	var duel: Node = _boss.get("duel")
	var murkala := meeting.get("murkala") as Sprite2D
	_check(area.find_children("*", "Label", true, false).filter(func(n: Node) -> bool: return n.get_parent().has_meta(&"true")).is_empty()
			and not _boss.has_method("add_word"), "no words to collect any more")

	await _place(500.0, 540.0)
	duel.call("attack")
	await _frames(4)
	_check(sprite.animation == &"serang" and not _player.is_physics_processing(), "the keris is swung")
	duel.call("attack")
	await _frames(14)
	_check(sprite.animation == &"serang2", "a second press follows it with another cut")
	duel.call("attack")
	await _frames(14)
	_check(sprite.animation == &"serang3", "and a third with the lunge")
	await _frames(40)
	_check(_boss.get("pengaruh") == 84.0, "all three bite (%s)" % _boss.get("pengaruh"))
	_check(_player.is_physics_processing() and sprite.animation == &"idle", "then Raka is his own again")
	_check(float(duel.get("breath")) < 100.0, "cutting costs breath (%s)" % duel.get("breath"))
	murkala.position.x = 720.0
	duel.call("attack")
	await _frames(30)
	_check(_boss.get("pengaruh") == 84.0, "a swing at the air takes nothing")

	await _place(520.0, 700.0)
	var from := _player.position.x
	Input.action_press(&"guling")
	Input.action_press(&"move_right")
	await _frames(3)
	Input.action_release(&"move_right")
	Input.action_release(&"guling")
	_check(sprite.animation == &"guling", "Alt and a direction rolls")
	await _frames(40)
	_check(_player.position.x > from + 60.0 and _player.facing == 1, "forwards, the way he faces")
	await _place(520.0, 700.0)
	from = _player.position.x
	Input.action_press(&"guling")
	Input.action_press(&"move_left")
	await _frames(3)
	Input.action_release(&"move_left")
	Input.action_release(&"guling")
	await _frames(40)
	_check(_player.position.x < from - 60.0 and _player.facing == 1, "backwards, still facing him")
	await _place(520.0, 700.0)
	from = _player.position.x
	Input.action_press(&"guling")
	await _frames(3)
	Input.action_release(&"guling")
	await _frames(40)
	_check(_player.position.x < from - 60.0, "Alt alone rolls him back")

	_boss.set("nalar", 100.0)
	await _place(500.0, 590.0)
	duel.call("warn", &"tusuk")
	await _frames(80)
	_check(_boss.get("nalar") == 84.0, "the lunge lands if he stands there (%s)" % _boss.get("nalar"))
	await _place(500.0, 590.0)
	duel.call("warn", &"tusuk")
	await _frames(34)
	duel.call("roll", -1.0)
	await _frames(50)
	_check(_boss.get("nalar") == 84.0, "a timed roll passes through it (%s)" % _boss.get("nalar"))
	await _place(530.0, 590.0)
	duel.call("warn", &"sapu")
	await _frames(5)
	Input.action_press(&"tangkis")
	await _frames(70)
	_check(sprite.animation == &"tangkis", "the guard stays up while held")
	Input.action_release(&"tangkis")
	_check(_boss.get("nalar") == 80.5, "an early guard lets little through (%s)" % _boss.get("nalar"))
	await _place(530.0, 590.0)
	duel.call("warn", &"sapu")
	await _frames(34)
	Input.action_press(&"tangkis")
	await _frames(12)
	_check(int(duel.get("foe")) == 4, "a guard raised just in time throws it back and staggers him")
	Input.action_release(&"tangkis")
	_check(_boss.get("nalar") == 80.5, "and takes nothing")
	await _place(530.0, 590.0)
	duel.call("warn", &"banting")
	await _frames(90)
	_check(_boss.get("nalar") == 58.5, "the slam catches him under it (%s)" % _boss.get("nalar"))
	_check(absf(murkala.position.y - 210.0) < 1.0, "and Murkala comes back to the ground")

	await _place(500.0, 700.0)
	_boss.call("add_ripple", _player.position.x + 40.0, -1.0)
	await _frames(60)
	_check(_boss.get("nalar") == 46.5, "a ripple on the ground hurts (%s)" % _boss.get("nalar"))
	await _place(500.0, 700.0)
	_boss.call("add_ripple", _player.position.x + 40.0, -1.0)
	await _frames(12)
	Input.action_press(&"jump")
	await _frames(2)
	Input.action_release(&"jump")
	await _frames(60)
	_check(_boss.get("nalar") == 46.5, "and a jump clears it")

	_boss.set("nalar", 5.0)
	await _place(500.0, 590.0)
	duel.call("warn", &"tusuk")
	await _frames(100)
	_check(_boss.get("nalar") == 100.0 and _boss.get("pengaruh") == 100.0 and _phase() == 2,
			"falling starts the phase over, not the game")

	_boss.set("pengaruh", 90.0)
	await _place(500.0, 600.0)
	duel.set("energy", 40.0)
	duel.call("unleash")
	await _frames(5)
	_check(sprite.animation != &"jurus", "the art waits for a full gauge")
	duel.set("energy", 100.0)
	duel.call("unleash")
	await _frames(10)
	_check(sprite.animation == &"jurus" and float(duel.get("energy")) == 0.0, "full, it is cast")
	await _frames(20)
	_check(_boss.get_node_or_null("Gerbang") != null, "the gates open")
	await _frames(100)
	_check(_boss.get("pengaruh") == 70.0, "and their blades strike him (%s)" % _boss.get("pengaruh"))

	_boss.set("pengaruh", 44.0)
	await _place(500.0, 540.0)
	duel.call("attack")
	await _frames(20)
	_check(_phase() == 3, "with his hold loosened it comes to a head")
	await _talk_until(func() -> bool: return _player.is_physics_processing(), 1500)
	await _until(func() -> bool: return bool(_boss.get("finisher_ready")), 120)
	_check(bool(_boss.get("finisher_ready")), "and E is offered")
	var before: float = _boss.get("pengaruh")
	await _place(500.0, 540.0)
	duel.call("attack")
	await _frames(30)
	_check(float(_boss.get("pengaruh")) < before and _phase() == 3, "the keris still bites, and does not end it")
	# Far from the cage and from him: one press is enough.
	await _place(430.0, 700.0)
	Input.action_press(&"interact")
	await _until(func() -> bool: return _phase() == 4, 60)
	Input.action_release(&"interact")
	_check(_phase() == 4, "one press of E casts the finishing art")

	var lines: Array[String] = []
	(meeting.get("_dialogue") as Node).connect("line_shown", func(who: String, _text: String) -> void: lines.append(who))
	await _talk_until(func() -> bool: return _phase() == 5, 4000)
	_check(_phase() == 5, "the keris ends it")
	_check(bool(_game.call("has_flag", &"murkala_tamat")), "and the story remembers")
	_check(not (meeting.get("murkala") as CanvasItem).visible, "Murkala is gone before the ending begins")
	_check(sprite.sprite_frames.resource_path.ends_with("_frames.tres"), "Raka is at ease again")
	_check(_player.walk_speed == walk or _player.walk_speed == 45.0, "at his own pace (%.0f)" % _player.walk_speed)
	_check(not lines.has("fillya"), "Fillya says nothing")
	var spear: Variant = meeting.get("spear")
	_check(spear is Sprite2D and not (spear as Sprite2D).is_visible_in_tree(), "his spear is gone with him")
	var lying := meeting.get("fillya") as Sprite2D
	_check(lying != null and lying.visible and area.get_node_or_null("Fillya") == lying
			and area.get_node_or_null("FillyaSadar") == null, "and lies where she was, not woken")

	var ending: CanvasLayer = _boss.get("ending")
	var states: Array[int] = [int(ending.get("state"))]
	ending.connect("state_changed", func(state: int) -> void: states.append(state))
	ending.set("pace", 12.0)
	var climbed: Array[float] = []
	for i in 20000:
		var roll: Variant = ending.get("roll")
		if is_instance_valid(roll):
			climbed.append(roll.position.y)
		if ending.get("_may_leave"):
			break
		await process_frame
	_check(states == [1, 2, 3, 4], "white light, words, credits, thanks in that order %s" % [states])
	_check((ending.get("narrated") as Array).size() == 8, "every line of the narration is read")
	_check(climbed.size() > 10 and climbed[0] > 200.0 and climbed[-1] < -400.0,
			"the credits climb from the bottom to past the top")
	await _until(func() -> bool:
		return bool(_game.call("has_flag", &"jelajah")) and not bool(_game.get("is_transitioning")), 1500)
	await _frames(60)
	_check(current_scene == _game, "it does not go back to the menu by itself")
	var home := _game.get_node("Area") as Node
	_check(home.scene_file_path.ends_with("desa_pendek.tscn"), "but out into the village")
	_check(home.get_node_or_null("Ride") == null and home.find_child("Cerita", true, false) == null, "with no story left in it")
	_check((_game.get_node("HUD") as CanvasLayer).visible and _player.is_physics_processing(), "and Raka is his player's again")
	var clock: float = _game.get_node("WorldTime").get("minutes")
	await _frames(60)
	_check(float(_game.get_node("WorldTime").get("minutes")) - clock > 2.0, "time runs on")
	var roam := _game.get_node("Jelajah")
	var weather := _game.get_node("Weather")
	roam.call("turn_sky", &"heavy_rain")
	_check(weather.get("state") == &"heavy_rain", "the sky turns")
	roam.call("lightning")
	for place: Array in roam.get("PLACES"):
		roam.call("open_map")
		roam.call("travel", place[1])
		await _until(func() -> bool: return not bool(_game.get("is_transitioning")), 900)
		await _frames(30)
		var there := _game.get_node("Area") as Node
		_check(there.scene_file_path == place[1] and there.find_child("Fillya", true, false) == null
				and _player.is_physics_processing(), "%s can be walked, without her" % place[0])

	# Thunder still ringing at the way out is reported as a resource left in use.
	for ringing: Node in root.find_children("*", "AudioStreamPlayer", true, false):
		(ringing as AudioStreamPlayer).stop()
	await _frames(20)
	print("boss: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed else 0)


func _phase() -> int:
	return int(_boss.get("phase"))


## Both of them where they are wanted, rested and facing each other.
func _place(raka: float, him: float) -> void:
	var duel: Node = _boss.get("duel")
	duel.call("rest")
	var murkala := _boss.get_parent().get_node("Pertemuan").get("murkala") as Node2D
	_player.position = Vector2(raka, 216.0)
	murkala.position.x = him
	await _frames(40)
	duel.call("rest")
	_player.position = Vector2(raka, 216.0)
	murkala.position.x = him
	_player._update_facing(1.0)
	await _frames(2)


func _check(good: bool, what: String) -> void:
	if good:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", what)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame


func _talk_until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		Input.action_press(&"dialogue_advance")
		Input.action_press(&"interact")
		await physics_frame
		await process_frame
		Input.action_release(&"dialogue_advance")
		Input.action_release(&"interact")
		await physics_frame
		await process_frame
