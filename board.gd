extends Window

@onready var grid: GridContainer = $Background/Grid

func build(data: Dictionary) -> void:
	var categories: Array = data["categories"]
	grid.columns = categories.size()
	for cat in categories: # first row: category headers
		var header := Label.new()
		header.text = cat["name"]
		grid.add_child(header)
	var rows: int = categories[0]["clues"].size()
	for row in rows: # then one row per value
		for cat in categories:
			var tile := Button.new()
			tile.text = "$%d" % cat["clues"][row]["value"]
			grid.add_child(tile)
