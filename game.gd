extends HBoxContainer

signal clue_selected(category: int, row: int)
signal back_pressed

@onready var grid: GridContainer = $GridContainer
@onready var current_clue: VBoxContainer = $CurrentClue
@onready var question_label: Label = $CurrentClue/QuestionLabel
@onready var answer_label: Label = $CurrentClue/AnswerLabel
@onready var back_button: Button = $CurrentClue/BackButton
@onready var scoreboard: VBoxContainer = $Scoreboard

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
