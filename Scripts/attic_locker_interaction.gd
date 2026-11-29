extends Area2D

const LABEL_FADER = preload("res://Scripts/label_fader.gd")

@onready var prompt: Label = $Label
@onready var hint_panel: TextureRect = get_node_or_null("../hint") as TextureRect

var detective_nearby := false
var hint_seen := false
var hint_visible := false
var solved := false


func _ready() -> void:
	prompt.text = "Press E to inspect locker"
	prompt.hide()
	if hint_panel != null:
		hint_panel.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not solved:
		detective_nearby = true
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		detective_nearby = false
		if hint_visible:
			_hide_hint()
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or solved or not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return

	if event.physical_keycode == KEY_E and not hint_seen:
		get_viewport().set_input_as_handled()
		_show_hint()
	elif event.physical_keycode == KEY_H and hint_seen:
		get_viewport().set_input_as_handled()
		_solve_locker()


func _show_hint() -> void:
	hint_seen = true
	hint_visible = true
	if hint_panel != null:
		hint_panel.show()
	prompt.text = "Press H to solve"
	LABEL_FADER.show_now(prompt)


func _hide_hint() -> void:
	hint_visible = false
	if hint_panel != null:
		hint_panel.hide()
	if detective_nearby and not solved:
		prompt.text = "Press H to solve"
		LABEL_FADER.show_now(prompt)


func _solve_locker() -> void:
	solved = true
	hint_visible = false
	if hint_panel != null:
		hint_panel.hide()
	prompt.text = "Locker solved"
	LABEL_FADER.show_now(prompt)
	monitoring = false
	monitorable = false
