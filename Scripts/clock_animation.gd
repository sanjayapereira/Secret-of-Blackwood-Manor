extends Node2D

signal three_plays_finished

const LABEL_FADER = preload("res://Scripts/label_fader.gd")
const MAX_PLAYS := 3

@onready var clock_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var winding_audio: AudioStreamPlayer2D = $ClockWindingAudio
@onready var prompt: Label = $Label

var is_animating := false
var plays_completed := 0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F:
		if not is_animating and plays_completed < MAX_PLAYS:
			get_viewport().set_input_as_handled()
			_play_once()


func _play_once() -> void:
	is_animating = true
	LABEL_FADER.hide_slowly(prompt)
	clock_sprite.stop()
	clock_sprite.frame = 0
	winding_audio.stop()
	winding_audio.play()
	clock_sprite.play(&"default")
	await clock_sprite.animation_finished

	plays_completed += 1
	if plays_completed >= MAX_PLAYS:
		is_animating = false
		three_plays_finished.emit()
		return
	LABEL_FADER.show_now(prompt)
	is_animating = false
