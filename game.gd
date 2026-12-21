extends HBoxContainer

signal clue_selected(category: int, row: int)
signal back_pressed

@onready var grid: GridContainer = $GridContainer
@onready var current_clue: VBoxContainer = $CurrentClue
@onready var question_label: Label = $CurrentClue/QuestionLabel
@onready var answer_label: Label = $CurrentClue/AnswerLabel
@onready var back_button: Button = $CurrentClue/BackButton
@onready var scoreboard: VBoxContainer = $Scoreboard
@onready var board_preview: TextureRect = $Scoreboard/BoardPreview

var current_value := 0 # value of the last clue opened
var scores: Array[int] = []
var score_labels: Array[Label] = []
var team_rows := VBoxContainer.new()

func _ready() -> void:
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	current_clue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	answer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	back_button.text = "Back to board"
	back_button.pressed.connect(_on_back_pressed)
	current_clue.hide()
	board_preview.custom_minimum_size = Vector2(400, 225)
	board_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_build_scoreboard()

func build(data: Dictionary) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	current_clue.hide()

	var categories: Array = data["categories"]
	grid.columns = categories.size()

	var rows := 0
	for cat in categories:
		var header := Label.new()
		header.text = cat["name"]
		header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(header)
		rows = max(rows, cat["clues"].size())

	for row in rows:
		for c in categories.size():
			var clues: Array = categories[c]["clues"]
			if row >= clues.size():
				grid.add_child(Control.new())    # keeps the columns lined up
				continue
			var button := Button.new()
			button.text = "$%d" % int(clues[row]["value"])
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_on_tile_pressed.bind(button, clues[row], c, row))
			grid.add_child(button)

func _on_tile_pressed(button: Button, clue: Dictionary, category: int, row: int) -> void:
	button.disabled = true
	current_value = int(clue["value"])
	question_label.text = clue["question"]
	answer_label.text = "Answer: " + clue["answer"]
	current_clue.show()
	clue_selected.emit(category, row)

func _on_back_pressed() -> void:
	current_clue.hide()
	back_pressed.emit()

func set_board_texture(texture: Texture2D) -> void:
	board_preview.texture = texture

# ---------- Scoreboard ----------

func _build_scoreboard() -> void:
	var title := Label.new()
	title.text = "Teams"
	var count := SpinBox.new()
	count.min_value = 1
	count.max_value = 10
	count.value = 3
	count.value_changed.connect(_set_team_count)
	scoreboard.add_child(title)
	scoreboard.add_child(count)
	scoreboard.add_child(team_rows)
	_set_team_count(count.value)

func _set_team_count(value: float) -> void:
	scores.resize(int(value)) # new teams start at 0, existing scores are kept
	for child in team_rows.get_children():
		team_rows.remove_child(child)
		child.queue_free()
	score_labels.clear()

	for i in scores.size():
		var row := HBoxContainer.new()
		var name_label := Label.new()
		name_label.text = "Team %d" % (i + 1)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var score_label := Label.new()
		score_label.text = "$%d" % scores[i]
		var plus := Button.new()
		plus.text = "+"
		plus.pressed.connect(_change_score.bind(i, 1))
		var minus := Button.new()
		minus.text = "−"
		minus.pressed.connect(_change_score.bind(i, -1))
		row.add_child(name_label)
		row.add_child(score_label)
		row.add_child(plus)
		row.add_child(minus)
		team_rows.add_child(row)
		score_labels.append(score_label)

func _change_score(team: int, direction: int) -> void:
	scores[team] += direction * current_value
	score_labels[team].text = "$%d" % scores[team]
