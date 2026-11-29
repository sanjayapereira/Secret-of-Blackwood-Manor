extends Control

const PIECE_FOLDER = "res://assests/bedroom/puzzle/"
const POSITIONS_FILE = "res://assests/bedroom/puzzle/piece_positions.json"

const GRID_WIDTH = 800.0
const GRID_HEIGHT = 560.0

const ORIGINAL_WIDTH = 1448.0
const ORIGINAL_HEIGHT = 1086.0

const SNAP_DISTANCE = 100.0

var board_position = Vector2.ZERO
var scale_x = 0.0
var scale_y = 0.0

var placed_count = 0
var dragging_piece: TextureRect = null
var drag_offset = Vector2.ZERO

var flip_button: Button
var showing_back = false
var numbered_grid: Control


class PuzzleGrid extends Control:

	func _draw() -> void:
		var cell_width = size.x / 3.0
		var cell_height = size.y / 3.0
		var font = ThemeDB.fallback_font

		draw_rect(
			Rect2(Vector2.ZERO, size),
			Color.GOLD,
			false,
			4.0
		)

		for row in range(3):
			for col in range(3):

				var number = row * 3 + col + 1

				var rect = Rect2(
					col * cell_width,
					row * cell_height,
					cell_width,
					cell_height
				)

				draw_rect(
					rect,
					Color(1.0, 0.75, 0.2, 0.95),
					false,
					3.0
				)

				draw_string(
					font,
					rect.position + Vector2(12, 30),
					str(number),
					HORIZONTAL_ALIGNMENT_LEFT,
					-1,
					26,
					Color.GOLD
				)


func _ready() -> void:

	$PuzzleArea/PhotoBack.hide()
	$PuzzleArea/PuzzlePieces.show()

	scale_x = GRID_WIDTH / ORIGINAL_WIDTH
	scale_y = GRID_HEIGHT / ORIGINAL_HEIGHT

	# Center the grid inside PuzzleArea.
	var area_size = $PuzzleArea.size

	board_position = Vector2(
		(area_size.x - GRID_WIDTH) / 2.0,
		(area_size.y - GRID_HEIGHT) / 2.0
	)

	create_numbered_grid()
	create_flip_button()
	load_puzzle_pieces()


func create_numbered_grid() -> void:

	numbered_grid = PuzzleGrid.new()

	numbered_grid.name = "NumberedGrid"
	numbered_grid.position = board_position
	numbered_grid.size = Vector2(GRID_WIDTH, GRID_HEIGHT)
	numbered_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	numbered_grid.z_index = 2

	# Grid is a sibling of PuzzlePieces.
	$PuzzleArea.add_child(numbered_grid)

	numbered_grid.queue_redraw()


func create_flip_button() -> void:

	var canvas = CanvasLayer.new()
	canvas.name = "FlipButtonLayer"
	canvas.layer = 10
	add_child(canvas)

	flip_button = Button.new()

	flip_button.name = "FlipPhotographButton"
	flip_button.text = "FLIP PHOTOGRAPH"
	flip_button.size = Vector2(300, 65)

	flip_button.add_theme_font_size_override(
		"font_size",
		24
	)

	flip_button.position = Vector2(
		(get_viewport_rect().size.x - 300) / 2.0,
		get_viewport_rect().size.y - 240
	)

	canvas.add_child(flip_button)

	flip_button.hide()

	flip_button.pressed.connect(
		_on_flip_button_pressed
	)


func load_puzzle_pieces() -> void:

	var file = FileAccess.open(POSITIONS_FILE, FileAccess.READ)

	if file == null:
		push_error("Cannot open piece_positions.json")
		return

	var data = JSON.parse_string(file.get_as_text())

	if data == null:
		push_error("Invalid puzzle JSON")
		return

	var scattered_positions = [
		Vector2(40, 55),
		Vector2(330, 25),
		Vector2(610, 85),
		Vector2(100, 280),
		Vector2(400, 240),
		Vector2(650, 330),
		Vector2(20, 550),
		Vector2(330, 520),
		Vector2(600, 600)
	]

	scattered_positions.shuffle()

	var pieces_container = $PuzzleArea/PuzzlePieces

	for i in range(9):

		var piece_data = data["pieces"][i]
		var piece_number = i + 1

		var image_path = PIECE_FOLDER + "Piece_%02d.png" % piece_number
		var texture = load(image_path) as Texture2D

		if texture == null:
			push_error("Missing image: " + image_path)
			continue

		var piece = TextureRect.new()

		piece.name = "Piece_%02d" % piece_number
		piece.texture = texture

		piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		piece.stretch_mode = TextureRect.STRETCH_SCALE

		piece.size = Vector2(
			539.0 * scale_x,
			418.0 * scale_y
		)

		piece.mouse_filter = Control.MOUSE_FILTER_STOP

		# Calculate the target position relative to the grid.
		var grid_local_position = Vector2(
			float(piece_data["x"] + 28) * scale_x,
			float(piece_data["y"] + 28) * scale_y
		)

		# Convert grid coordinates into PuzzlePieces coordinates.
		var grid_transform = numbered_grid.get_global_transform_with_canvas()
		var pieces_inverse = pieces_container.get_global_transform_with_canvas().affine_inverse()

		var target_position = pieces_inverse * (
			grid_transform * grid_local_position
		)

		piece.set_meta("target_position", target_position)
		piece.set_meta("is_placed", false)

		piece.position = scattered_positions[i]
		piece.z_index = 1

		piece.gui_input.connect(
			_on_piece_gui_input.bind(piece)
		)

		pieces_container.add_child(piece)


func _on_piece_gui_input(
	event: InputEvent,
	piece: TextureRect
) -> void:

	if piece.get_meta("is_placed"):
		return

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:

			if event.pressed:

				dragging_piece = piece

				drag_offset = (
					piece.get_global_mouse_position()
					- piece.global_position
				)

				piece.z_index = 10

			else:

				if dragging_piece == piece:
					check_piece_position(piece)
					dragging_piece = null

	elif event is InputEventMouseMotion:

		if dragging_piece == piece:

			piece.global_position = (
				piece.get_global_mouse_position()
				- drag_offset
			)


func check_piece_position(piece: TextureRect) -> void:

	var target_position: Vector2 = piece.get_meta("target_position")

	var piece_center = piece.position + piece.size / 2
	var target_center = target_position + piece.size / 2

	var distance = piece_center.distance_to(target_center)

	print(piece.name, " distance: ", distance)

	if distance <= SNAP_DISTANCE:

		piece.position = target_position
		piece.set_meta("is_placed", true)

		piece.z_index = 1
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE

		placed_count += 1

		print("Pieces placed: ", placed_count, "/9")

		if placed_count == 9:
			on_puzzle_completed()


func on_puzzle_completed() -> void:

	print("PUZZLE COMPLETED!")

	flip_button.show()


func _on_flip_button_pressed() -> void:

	showing_back = !showing_back

	if showing_back:

		$PuzzleArea/PuzzlePieces.hide()
		numbered_grid.hide()
		$PuzzleArea/PhotoBack.show()

		flip_button.text = "VIEW PHOTOGRAPH"

	else:

		$PuzzleArea/PuzzlePieces.show()
		numbered_grid.show()
		$PuzzleArea/PhotoBack.hide()

		flip_button.text = "FLIP PHOTOGRAPH"
