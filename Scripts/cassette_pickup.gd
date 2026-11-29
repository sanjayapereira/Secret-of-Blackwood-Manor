extends Area2D

const GAME_SESSION_SCRIPT = preload("res://Scripts/game_session.gd")

@export var cassette_visual_path: NodePath = ^"../Casette"

@onready var prompt: Label = get_node_or_null("Prompt") as Label
@onready var cassette_visual: CanvasItem = get_node_or_null(cassette_visual_path) as CanvasItem

var detective_nearby := false
var game_session: Node


func _ready() -> void:
	game_session = _get_or_create_game_session()
	if prompt == null:
		prompt = get_node_or_null("Label") as Label
	if prompt == null:
		push_error("CassetteArea needs a direct child Label named Prompt.")
		return
	if cassette_visual == null:
		cassette_visual = get_node_or_null("../Casette") as CanvasItem

	prompt.text = "Press E to take cassette"
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if _cassette_already_collected():
		_hide_cassette()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and prompt != null:
		detective_nearby = true
		prompt.show()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and prompt != null:
		detective_nearby = false
		prompt.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or not event.is_action_pressed("interact"):
		return
	if game_session == null or bool(game_session.get("has_cassette")):
		return

	get_viewport().set_input_as_handled()
	game_session.set("has_cassette", true)
	get_tree().root.set_meta("has_cassette", true)
	_hide_cassette()
	prompt.text = "Cassette collected!"
	prompt.show()
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(prompt):
		prompt.hide()


func _hide_cassette() -> void:
	if cassette_visual != null:
		cassette_visual.hide()
	if prompt != null:
		prompt.hide()
	monitoring = false
	monitorable = false


func _get_or_create_game_session() -> Node:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session == null:
		session = GAME_SESSION_SCRIPT.new()
		session.name = "GameSession"
		session.set("gameplay_active", true)
		get_tree().root.add_child(session)
	return session


func _cassette_already_collected() -> bool:
	return bool(game_session.get("has_cassette")) or bool(get_tree().root.get_meta("has_cassette", false))
