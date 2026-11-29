extends Area2D

const CLOCK_OVERLAY_SCRIPT = preload("res://Scripts/clock_overlay.gd")
const LABEL_FADER = preload("res://Scripts/label_fader.gd")

var thought_image: TextureRect
var prompt: Label
var detective_nearby := false
var clock_is_open := false
var game_session: Node


func _ready() -> void:
	game_session = get_tree().root.get_node_or_null("GameSession")
	if game_session != null:
		game_session.set("gameplay_active", true)
	thought_image = get_node_or_null("TextureRect") as TextureRect
	prompt = get_node_or_null("Label") as Label
	if thought_image == null or prompt == null:
		push_error("Living room Area2D needs direct TextureRect and Label children.")
		return

	thought_image.hide()
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(thought_image) and is_instance_valid(prompt):
		detective_nearby = true
		thought_image.show()
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(thought_image) and is_instance_valid(prompt):
		detective_nearby = false
		thought_image.hide()
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if detective_nearby and not clock_is_open and event.is_action_pressed("interact"):
		_open_clock_overlay()
		get_viewport().set_input_as_handled()


func _open_clock_overlay() -> void:
	clock_is_open = true
	thought_image.hide()
	LABEL_FADER.hide_slowly(prompt)

	var can_resume_gameplay := game_session != null and bool(game_session.get("gameplay_active"))
	if game_session != null:
		game_session.set("gameplay_active", false)

	var overlay := CLOCK_OVERLAY_SCRIPT.new()
	overlay.connect("closed", _on_clock_overlay_closed.bind(can_resume_gameplay))
	get_tree().current_scene.add_child(overlay)


func _on_clock_overlay_closed(can_resume_gameplay: bool) -> void:
	clock_is_open = false
	if game_session != null and can_resume_gameplay:
		game_session.set("gameplay_active", true)
	if detective_nearby:
		thought_image.show()
		LABEL_FADER.show_now(prompt)
