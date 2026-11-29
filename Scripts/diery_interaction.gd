extends Node2D

const PROMPT_FADE_SECONDS := 0.6
const SCENE_FADE_SECONDS := 2.0
const DIARY_READ_SCENE: PackedScene = preload("res://Scenes/Tasks/diery_read.tscn")

@onready var diary_animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var diary_audio: AudioStreamPlayer2D = $AnimatedSprite2D/AudioStreamPlayer2D
@onready var prompt: Label = $Label

var reading := false


func _ready() -> void:
	prompt.hide()
	diary_animation.animation_finished.connect(_on_animation_finished)
	play_diary()


func play_diary() -> void:
	diary_animation.play(&"default")
	diary_audio.play()


func _on_animation_finished() -> void:
	prompt.modulate.a = 0.0
	prompt.show()
	var tween := create_tween()
	tween.tween_property(prompt, "modulate:a", 1.0, PROMPT_FADE_SECONDS)


func _unhandled_input(event: InputEvent) -> void:
	if reading or not prompt.visible or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	reading = true
	var fade_out := create_tween()
	fade_out.set_parallel(true)
	fade_out.tween_property(prompt, "modulate:a", 0.0, SCENE_FADE_SECONDS)
	fade_out.tween_property(diary_animation, "modulate:a", 0.0, SCENE_FADE_SECONDS)
	await fade_out.finished
	prompt.hide()
	diary_animation.hide()

	var diary_read := DIARY_READ_SCENE.instantiate()
	get_parent().add_child(diary_read)
	diary_read.modulate.a = 0.0
	var fade_in := create_tween()
	fade_in.tween_property(diary_read, "modulate:a", 1.0, SCENE_FADE_SECONDS)
	await fade_in.finished
	queue_free()
