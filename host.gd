extends Control

@onready var board: Window = $Board
@onready var file_dialog: FileDialog = $FileDialog
@onready var game: HBoxContainer = $Game

var data: Dictionary = {}

func _ready() -> void:
	game.clue_selected.connect(_on_clue_selected)
	game.back_pressed.connect(board.show_grid)
	game.set_board_texture(board.get_texture()) # live view of the board window
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.json ; Question files"])
	file_dialog.file_selected.connect(_on_file_selected)
	file_dialog.popup_centered_ratio(0.6)

func _on_file_selected(path: String) -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("categories"):
		push_error("Not a valid questions file: " + path)
		file_dialog.popup_centered_ratio(0.6)
		return
	data = parsed
	board.build(data)
	game.build(data)

func _on_clue_selected(category: int, row: int) -> void:
	board.show_clue(data["categories"][category]["clues"][row]["question"])
	board.mark_used(category, row)
