extends Area2D

var thought_image: TextureRect
var prompt: Label


func _ready() -> void:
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
		thought_image.show()
		prompt.show()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(thought_image) and is_instance_valid(prompt):
		thought_image.hide()
		prompt.hide()
