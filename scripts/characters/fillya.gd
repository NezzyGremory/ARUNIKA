extends "res://scripts/characters/actor.gd"
## Fillya, for any scene: the walking and acting of actor.gd, and a mood that decides the
## portrait shown beside what she says. Knows nothing about the scene she is in.

signal mood_changed(mood: StringName)

const PORTRAITS := preload("res://assets/characters/fillya/exports/fillya_potret.png")
const SIZE := 72
## In the order of the frames in fillya_potret.aseprite.
const MOODS: Array[StringName] = [&"normal", &"grateful", &"angry", &"relieved", &"scared", &"annoyed",
	&"confused", &"surprised", &"happy"]

## How she stands while she feels like this, speaking or not. Other moods just talk.
const POSES := {&"relieved": &"lega", &"annoyed": &"cemberut", &"angry": &"cemberut", &"confused": &"heran", &"surprised": &"react"}

@export var mood: StringName = &"normal":
	set(value):
		assert(value in MOODS, "Fillya has no mood called %s" % value)
		mood = value
		mood_changed.emit(mood)


func speak(on: bool) -> void:
	if POSES.has(mood) and not is_moving():
		act(POSES[mood])
	else:
		super(on)


func portrait() -> AtlasTexture:
	var cut := AtlasTexture.new()
	cut.atlas = PORTRAITS
	cut.region = Rect2(MOODS.find(mood) * SIZE, 0, SIZE, SIZE)
	return cut
