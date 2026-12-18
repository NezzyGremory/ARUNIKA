extends Node2D
## A small flock crosses the forest sky, reusing the crow sprites from the mountain.
## It owns no mountain animals or layout logic.

@export var bird_frames: Array[Texture2D] = []

var _time := 0.0
var _until_flock := 1.4
var _until_call := 4.0
var _random := RandomNumberGenerator.new()
var _birds: Array[Dictionary] = []
var _call_audio: AudioStream


func _ready() -> void:
	_random.randomize()
	_call_audio = load("res://assets/audio/fantasi/gagak.wav") as AudioStream
	_until_call = _random.randf_range(3.0, 6.0)


func _process(delta: float) -> void:
	_time += delta
	_until_flock -= delta
	_until_call -= delta
	if _until_flock <= 0.0 and not bird_frames.is_empty():
		_until_flock = _random.randf_range(8.0, 14.0)
		_flock()
	for i in range(_birds.size() - 1, -1, -1):
		var bird: Sprite2D = _birds[i]["node"]
		var direction: float = _birds[i]["direction"]
		_birds[i]["age"] = float(_birds[i]["age"]) + delta
		bird.position.x += direction * float(_birds[i]["speed"]) * delta
		bird.position.y += sin(_time * 1.8 + float(_birds[i]["phase"])) * 5.0 * delta
		bird.texture = bird_frames[int(_time * 8.0 + float(_birds[i]["phase"])) % bird_frames.size()]
		if _until_call <= 0.0:
			var player := get_tree().get_first_node_in_group(&"player") as Node2D
			if player and absf(bird.global_position.x - player.global_position.x) < 125.0:
				_call_bird(bird)
		if float(_birds[i]["age"]) > 15.0:
			bird.queue_free()
			_birds.remove_at(i)


func _flock() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var centre := player.global_position.x if player else 220.0
	var direction := 1.0 if _random.randf() < 0.5 else -1.0
	var count := _random.randi_range(2, 4)
	var height := _random.randf_range(28.0, 78.0)
	for i in count:
		var bird := Sprite2D.new()
		bird.texture = bird_frames[0]
		bird.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bird.flip_h = direction < 0.0
		bird.position = Vector2(centre - direction * (245.0 + i * _random.randf_range(16.0, 24.0)),
			height + _random.randf_range(-9.0, 9.0))
		add_child(bird)
		_birds.append({"node": bird, "direction": direction,
			"speed": _random.randf_range(54.0, 72.0), "phase": _random.randf() * 4.0, "age": 0.0})


## One call per passing flock; the voice moves with the bird and fades with distance.
func _call_bird(bird: Sprite2D) -> AudioStreamPlayer2D:
	_until_call = _random.randf_range(18.0, 28.0)
	if _call_audio == null:
		return null
	var voice := AudioStreamPlayer2D.new()
	voice.stream = _call_audio
	voice.bus = &"SFX"
	voice.volume_db = -12.0
	voice.max_distance = 480.0
	voice.pitch_scale = _random.randf_range(0.94, 1.04)
	bird.add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()
	return voice


