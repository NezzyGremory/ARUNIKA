extends "res://scripts/world/area_events.gd"
## What happens in the kampung once it is asleep. Nothing comes before eleven.

const HOWL := "res://assets/audio/desa_pendek/howl.wav"
const KENTONGAN := "res://assets/audio/desa_pendek/kentongan.wav"


func _process(delta: float) -> void:
	var night := get_node_or_null("../LateNight")
	if night and night.call("is_late"):
		super(delta)


func _event_howl() -> void:
	_hear(HOWL, -12.0)
	announced.emit("Anjing melolong panjang di ujung kampung.")


func _event_kentongan() -> void:
	_hear(KENTONGAN, -10.0)
	announced.emit("Tok, tok, tok. Ronda keliling.")
	_say("Ronda", "Aman... aman...")


func _event_dogs() -> void:
	for dog in get_node("../Dogs").get_children():
		dog.call("bark")
	announced.emit("Anjing-anjing saling menyahut.")
	_say("Ronda", "Hush! Hush! Wis bengi, lho.")


func _event_cats() -> void:
	announced.emit("Kucing berantem di atas genteng.")
	_say("Ronda", "Kucinge sapa maneh iku...")


func _event_window() -> void:
	announced.emit("Ada lampu kamar dimatikan. Kampung makin sepi.")


func _say(who: String, line: String) -> void:
	var person := get_node_or_null("../NPCs/" + who) as Node2D
	var chatter := get_node_or_null("../Chatter")
	if person and person.visible and chatter and not chatter.call("is_talking"):
		chatter.call("remark", person, line)


func _hear(file: String, volume: float) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = load(file) as AudioStream
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
