extends Node2D

const NARRATION_DELAY_SECONDS := 8.0
const NARRATION_FADE_SECONDS := 1.5
const NARRATION_HOLD_SECONDS := 10.0
const TRANSITION_FADE_SECONDS := 2.0
const ATTIC_SCENE: PackedScene = preload("res://Rooms/attic.tscn")

@onready var narration_image: TextureRect = get_node("diery naration") as TextureRect


func _ready() -> void:
	narration_image.modulate.a = 0.0
	narration_image.hide()
	await get_tree().create_timer(NARRATION_DELAY_SECONDS).timeout
	if not is_instance_valid(narration_image):
		return
	narration_image.show()
	var fade_in := create_tween()
	fade_in.tween_property(narration_image, "modulate:a", 1.0, NARRATION_FADE_SECONDS)
	await fade_in.finished
	await get_tree().create_timer(NARRATION_HOLD_SECONDS).timeout
	await _fade_into_attic()


func _fade_into_attic() -> void:
	var scene_tree := get_tree()
	var overlay := get_parent() as CanvasLayer
	var diary_fade := create_tween()
	diary_fade.tween_property(self, "modulate:a", 0.0, TRANSITION_FADE_SECONDS)
	await diary_fade.finished

	var transition_layer := CanvasLayer.new()
	transition_layer.name = "AtticFadeTransition"
	transition_layer.layer = 110
	var black_cover := ColorRect.new()
	black_cover.name = "BlackCover"
	black_cover.color = Color.BLACK
	black_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_layer.add_child(black_cover)
	scene_tree.root.add_child(transition_layer)

	var result := scene_tree.change_scene_to_packed(ATTIC_SCENE)
	if result != OK:
		transition_layer.queue_free()
		if is_instance_valid(overlay):
			overlay.queue_free()
		push_error("Could not load the attic after the diary narration.")
		return
	await scene_tree.process_frame
	var attic_fade := black_cover.create_tween()
	attic_fade.tween_property(black_cover, "color:a", 0.0, TRANSITION_FADE_SECONDS)
	if is_instance_valid(overlay):
		var blur := overlay.get_node_or_null("StudyRoomBlur") as ColorRect
		if blur != null:
			attic_fade.parallel().tween_property(blur, "modulate:a", 0.0, TRANSITION_FADE_SECONDS)
	await attic_fade.finished
	transition_layer.queue_free()
	if is_instance_valid(overlay):
		overlay.queue_free()
	var game_session := scene_tree.root.get_node_or_null("GameSession")
	if game_session != null:
		game_session.set("gameplay_active", true)
