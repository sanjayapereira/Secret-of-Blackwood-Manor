extends Area2D

const LABEL_FADER = preload("res://Scripts/label_fader.gd")

var prompt: Label


func _ready() -> void:
	prompt = get_node_or_null("Label") as Label
	if prompt == null:
		prompt = find_child("Label", true, false) as Label
	if prompt == null:
		push_error("Bedroom Area2D needs a Label child for its Press E prompt.")
		return

	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(prompt):
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(prompt):
		LABEL_FADER.hide_slowly(prompt)
