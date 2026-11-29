extends Area2D

const GAME_SESSION_SCRIPT = preload("res://Scripts/game_session.gd")
const LABEL_FADER = preload("res://Scripts/label_fader.gd")
const ANDREW_RECORDING: AudioStream = preload("res://assests/androw_record.mp3")
const RADIO_NARRATION_SCENE = preload("res://Scenes/UI/redio_naration.tscn")
const STUDY_ROOM_SCENE: PackedScene = preload("res://Rooms/study_room.tscn")
const DEFAULT_PROMPT := "Press E to play"
const NARRATION_FADE_SECONDS := 2.0
const NARRATION_HOLD_SECONDS := 10.0

@onready var prompt: Label = get_node_or_null("Prompt") as Label
@onready var cassette_visual: CanvasItem = get_node_or_null("../Casette") as CanvasItem

var detective_nearby := false
var audio_player: AudioStreamPlayer
var game_session: Node
var narration_shown := false


func _ready() -> void:
	game_session = _get_or_create_game_session()
	if prompt == null:
		prompt = get_node_or_null("Label") as Label
	if prompt == null:
		push_error("RadioArea needs a direct child Label named Prompt.")
		return

	prompt.text = DEFAULT_PROMPT
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	audio_player = AudioStreamPlayer.new()
	audio_player.name = "AndrewRecording"
	audio_player.stream = ANDREW_RECORDING
	audio_player.finished.connect(_on_recording_finished)
	add_child(audio_player)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and prompt != null:
		detective_nearby = true
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and prompt != null:
		detective_nearby = false
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or not event.is_action_pressed("interact"):
		return
	if audio_player.playing or narration_shown:
		get_viewport().set_input_as_handled()
		return

	get_viewport().set_input_as_handled()
	if _cassette_has_been_collected():
		prompt.text = "Playing Andrew's recording..."
		audio_player.play()
	else:
		_show_nothing_to_play_message()


func _show_nothing_to_play_message() -> void:
	prompt.text = "Nothing to play."
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(prompt) and detective_nearby and not audio_player.playing:
		prompt.text = DEFAULT_PROMPT


func _on_recording_finished() -> void:
	if narration_shown:
		return

	narration_shown = true
	if is_instance_valid(prompt):
		LABEL_FADER.hide_slowly(prompt)
	var narration_layer := CanvasLayer.new()
	narration_layer.name = "RadioNarrationOverlay"
	narration_layer.layer = 20
	get_tree().root.add_child(narration_layer)
	var narration := RADIO_NARRATION_SCENE.instantiate()
	narration_layer.add_child(narration)
	narration.modulate.a = 0.0

	var fade_in := create_tween()
	fade_in.tween_property(narration, "modulate:a", 1.0, NARRATION_FADE_SECONDS)
	await fade_in.finished
	await get_tree().create_timer(NARRATION_HOLD_SECONDS).timeout
	if not is_instance_valid(narration_layer):
		return

	var fade_out := create_tween()
	fade_out.tween_property(narration, "modulate:a", 0.0, NARRATION_FADE_SECONDS)
	await fade_out.finished
	narration_layer.queue_free()
	var result := get_tree().change_scene_to_packed(STUDY_ROOM_SCENE)
	if result != OK:
		push_error("Could not load the study room after the radio narration.")


func _get_or_create_game_session() -> Node:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session == null:
		session = GAME_SESSION_SCRIPT.new()
		session.name = "GameSession"
		session.set("gameplay_active", true)
		get_tree().root.add_child(session)
	return session


func _cassette_has_been_collected() -> bool:
	if bool(game_session.get("has_cassette")) or bool(get_tree().root.get_meta("has_cassette", false)):
		return true

	var current_scene := get_tree().current_scene
	if current_scene == null:
		return false
	var pickup := current_scene.find_child("casset", true, false)
	if pickup != null and bool(pickup.get("cassette_collected")):
		return true
	if cassette_visual != null and not cassette_visual.visible:
		return true
	var scene_cassette := current_scene.find_child("Casette", true, false) as CanvasItem
	return scene_cassette != null and not scene_cassette.visible
