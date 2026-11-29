extends TextureRect


func _ready() -> void:
	await get_tree().create_timer(10.0).timeout
	hide()
