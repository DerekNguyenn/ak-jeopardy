extends Window

@onready var grid: GridContainer = $Background/Grid
@onready var clue_view: Label = $Background/ClueView

var tiles: Array = [] # tiles[category][row] -> Label

func _ready() -> void:
	_inset(grid, 48)
	_inset(clue_view, 160)
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)

func build(data: Dictionary) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	tiles.clear()

	var categories: Array = data["categories"]
	grid.columns = categories.size()

	var header_size := _fit_header_size(categories)
	for cat in categories: # first row: category headers
		grid.add_child(_make_cell(cat["name"], header_size))

	var rows := 0
	for cat in categories:
		rows = max(rows, cat["clues"].size())
	for c in categories.size():
		tiles.append([])

	for row in rows:          # then one row per value
		for c in categories.size():
			var clues: Array = categories[c]["clues"]
			var text := ""
			if row < clues.size():
				text = "$%d" % int(clues[row]["value"])
			var tile := _make_cell(text)
			tiles[c].append(tile)
			grid.add_child(tile)

	show_grid()

func show_clue(text: String) -> void:
	clue_view.text = text
	clue_view.show()
	grid.hide()

func show_grid() -> void:
	clue_view.hide()
	grid.show()

func mark_used(category: int, row: int) -> void:
	tiles[category][row].modulate = Color(1, 1, 1, 0.3)

func _make_cell(text: String, font_size := 64) -> Label:
	var cell := Label.new()
	cell.text = text
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cell.add_theme_font_size_override("font_size", font_size)
	return cell

# Shrinks the headers until the longest word fits its column.
func _fit_header_size(categories: Array) -> int:
	var column_width := (1920.0 - 2 * 48 - 16 * (categories.size() - 1)) / categories.size()
	var font := grid.get_theme_font("font", "Label")
	var font_size := 64
	for cat in categories:
		for word in String(cat["name"]).split(" "):
			while font_size > 24 and font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > column_width:
				font_size -= 2
	return font_size

func _inset(control: Control, margin: int) -> void:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.offset_left = margin
	control.offset_top = margin
	control.offset_right = -margin
	control.offset_bottom = -margin
