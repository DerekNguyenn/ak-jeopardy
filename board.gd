extends Window

@onready var grid: GridContainer = $Background/Grid
@onready var clue_view: Label = $Background/ClueView

var tiles: Array = []    # tiles[category][row] -> Label

func build(data: Dictionary) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	tiles.clear()

	var categories: Array = data["categories"]
	grid.columns = categories.size()

	for cat in categories:    # first row: category headers
		grid.add_child(_make_cell(cat["name"]))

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
	tiles[category][row].text = ""

func _make_cell(text: String) -> Label:
	var cell := Label.new()
	cell.text = text
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cell.add_theme_font_size_override("font_size", 64)
	return cell
