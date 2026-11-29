extends TextureRect

const VISIBLE_SECONDS := 10.0
const FADE_SECONDS := 2.0


func _ready() -> void:
	await get_tree().create_timer(VISIBLE_SECONDS).timeout
	if is_instance_valid(self):
		var fade := create_tween()
		fade.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
		await fade.finished
		hide()
