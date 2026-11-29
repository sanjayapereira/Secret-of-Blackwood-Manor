extends Node2D

const CORRECT_CODE := "0812"
const LETTER_SCENE: PackedScene = preload("res://Scenes/UI/letter_read.tscn")
const ATTIC_SCENE: PackedScene = preload("res://Rooms/attic.tscn")

@onready var locker_animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var solve_hint: TextureRect = $hintToSolve
@onready var code_display: Label = $CodeDisplay
@onready var submit_button: Button = $SubmitButton

var entered_code := ""
var code_submitted := false


func _ready() -> void:
	code_display.text = "____"
	submit_button.pressed.connect(_submit_code)
	await get_tree().create_timer(10.0).timeout
	if is_instance_valid(solve_hint):
		solve_hint.hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if code_submitted or not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return

	var key_event := event as InputEventKey
	var digit := _get_pressed_digit(key_event)
	if digit != "" and entered_code.length() < 4:
		entered_code += digit
		_update_code_display()
		get_viewport().set_input_as_handled()
	elif key_event.physical_keycode == KEY_BACKSPACE and not entered_code.is_empty():
		entered_code = entered_code.left(entered_code.length() - 1)
		_update_code_display()
		get_viewport().set_input_as_handled()
	elif key_event.physical_keycode == KEY_ENTER:
		_submit_code()
		get_viewport().set_input_as_handled()


func _submit_code() -> void:
	if code_submitted:
		return
	if entered_code.length() != 4:
		code_display.text = " ENTER 4 DIGITS "
		await get_tree().create_timer(1.0).timeout
		if is_instance_valid(code_display) and not code_submitted:
			_update_code_display()
		return
	if entered_code != CORRECT_CODE:
		code_display.text = " WRONG PIN - TRY AGAIN "
		submit_button.disabled = true
		await get_tree().create_timer(1.2).timeout
		if not is_inside_tree() or code_submitted:
			return
		entered_code = ""
		submit_button.disabled = false
		_update_code_display()
		return

	code_submitted = true
	code_display.text = _format_code(entered_code)
	submit_button.disabled = true
	locker_animation.stop()
	locker_animation.frame = 0
	locker_animation.play(&"default")
	var animation_seconds := float(locker_animation.sprite_frames.get_frame_count(&"default")) / locker_animation.sprite_frames.get_animation_speed(&"default")
	await get_tree().create_timer(animation_seconds).timeout
	if not is_inside_tree():
		return
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree():
		var locker_fade := create_tween()
		locker_fade.tween_property(self, "modulate:a", 0.0, 2.0)
		await locker_fade.finished
	if is_inside_tree():
		await _show_letter()


func _show_letter() -> void:
	var previous_layer := get_parent() as CanvasLayer
	var letter_layer := CanvasLayer.new()
	letter_layer.name = "LetterReadLayer"
	letter_layer.layer = 12
	get_tree().root.add_child(letter_layer)
	var letter := LETTER_SCENE.instantiate() as CanvasItem
	if letter == null:
		letter_layer.queue_free()
		push_error("Could not load the letter reading scene.")
		return
	letter.modulate.a = 0.0
	letter_layer.add_child(letter)
	var skip_button := Button.new()
	skip_button.name = "SkipLetterButton"
	skip_button.text = "SKIP"
	skip_button.size = Vector2(180.0, 64.0)
	skip_button.anchor_left = 1.0
	skip_button.anchor_top = 1.0
	skip_button.anchor_right = 1.0
	skip_button.anchor_bottom = 1.0
	skip_button.offset_left = -220.0
	skip_button.offset_top = -100.0
	skip_button.offset_right = -40.0
	skip_button.offset_bottom = -36.0
	skip_button.add_theme_font_size_override("font_size", 26)
	letter_layer.add_child(skip_button)
	skip_button.pressed.connect(_skip_letter.bind(letter_layer))
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.set("gameplay_active", true)
	var letter_fade := letter_layer.create_tween()
	if is_instance_valid(previous_layer):
		letter_fade.tween_property(previous_layer, "modulate:a", 0.0, 2.0)
	letter_fade.parallel().tween_property(letter, "modulate:a", 1.0, 2.0)
	await letter_fade.finished
	if is_instance_valid(previous_layer):
		previous_layer.queue_free()
	queue_free()


func _skip_letter(overlay: CanvasLayer) -> void:
	if not is_instance_valid(overlay):
		return
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.set("gameplay_active", true)
	var fade := overlay.create_tween()
	fade.tween_property(overlay, "modulate:a", 0.0, 2.0)
	await fade.finished
	overlay.queue_free()
	var transition_layer := CanvasLayer.new()
	transition_layer.layer = 21
	var cover := ColorRect.new()
	cover.color = Color.BLACK
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_layer.add_child(cover)
	get_tree().root.add_child(transition_layer)
	var result := get_tree().change_scene_to_packed(ATTIC_SCENE)
	if result != OK:
		transition_layer.queue_free()
		push_error("Could not return to the attic after skipping the letter.")
		return
	await get_tree().process_frame
	var attic := get_tree().current_scene as CanvasItem
	if attic != null:
		attic.modulate.a = 0.0
		var fade_in := create_tween()
		fade_in.tween_property(attic, "modulate:a", 1.0, 2.0)
		fade_in.parallel().tween_property(cover, "color:a", 0.0, 2.0)
		await fade_in.finished
	transition_layer.queue_free()


func _get_pressed_digit(event: InputEventKey) -> String:
	var keycode := event.physical_keycode
	if keycode >= KEY_0 and keycode <= KEY_9:
		return str(keycode - KEY_0)
	if keycode >= KEY_KP_0 and keycode <= KEY_KP_9:
		return str(keycode - KEY_KP_0)
	return ""


func _update_code_display() -> void:
	var padded_code := entered_code + "_".repeat(4 - entered_code.length())
	code_display.text = _format_code(padded_code)


func _format_code(code: String) -> String:
	var spaced := ""
	for index in range(code.length()):
		if index > 0:
			spaced += "   "
		spaced += code.substr(index, 1)
	return spaced
