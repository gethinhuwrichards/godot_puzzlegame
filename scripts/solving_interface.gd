extends Control

var draggable_word_script = preload("res://scripts/draggable_word.gd")
var word_blank_script = preload("res://scripts/word_blank.gd")

var _word_nodes: Dictionary = {}
var _blank_nodes: Dictionary = {}

@onready var sentence_container: VBoxContainer = $Background/MarginContainer/VBoxContainer/SentenceContainer
@onready var word_bank: HFlowContainer = $Background/MarginContainer/VBoxContainer/WordBank
@onready var completion_label: Label = $Background/MarginContainer/VBoxContainer/CompletionLabel
@onready var level_complete_button: Button = $Background/MarginContainer/VBoxContainer/LevelCompleteButton


func _ready() -> void:
	GameState.word_unlocked.connect(_on_word_unlocked)
	GameState.word_placed.connect(_on_word_placed)
	GameState.word_removed.connect(_on_word_removed)
	GameState.level_reset.connect(_on_level_reset)
	GameState.level_completed.connect(_on_level_completed)
	level_complete_button.pressed.connect(_on_level_complete_pressed)
	completion_label.visible = false
	level_complete_button.visible = false


func initialize() -> void:
	_build_sentences()
	_rebuild_word_bank()


func _build_sentences() -> void:
	for child in sentence_container.get_children():
		child.queue_free()
	_blank_nodes.clear()

	if GameState.current_level_data == null:
		return

	for sentence_text in GameState.current_level_data.sentences:
		var flow = HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		sentence_container.add_child(flow)

		var regex = RegEx.new()
		regex.compile("\\{(\\w+)\\}")
		var last_end = 0

		for result in regex.search_all(sentence_text):
			var before_text = sentence_text.substr(last_end, result.get_start() - last_end).strip_edges()
			if before_text != "":
				for word in before_text.split(" "):
					if word.strip_edges() == "":
						continue
					var word_label = Label.new()
					word_label.text = word
					word_label.add_theme_font_size_override("font_size", 24)
					word_label.add_theme_color_override("font_color", Color(0.91, 0.84, 0.72))
					flow.add_child(word_label)

			var blank_id = result.get_string(1)
			var correct_answer = ""
			if GameState.current_level_data.correct_answers.has(blank_id):
				correct_answer = GameState.current_level_data.correct_answers[blank_id]

			var blank = PanelContainer.new()
			blank.set_script(word_blank_script)
			blank.setup(blank_id, correct_answer)
			_blank_nodes[blank_id] = blank
			flow.add_child(blank)

			last_end = result.get_end()

		var remaining = sentence_text.substr(last_end).strip_edges()
		if remaining != "":
			for word in remaining.split(" "):
				if word.strip_edges() == "":
					continue
				var word_label = Label.new()
				word_label.text = word
				word_label.add_theme_font_size_override("font_size", 24)
				word_label.add_theme_color_override("font_color", Color(0.91, 0.84, 0.72))
				flow.add_child(word_label)


func _rebuild_word_bank() -> void:
	for child in word_bank.get_children():
		child.queue_free()
	_word_nodes.clear()

	for word in GameState.unlocked_words:
		_add_word_to_bank(word)


func _add_word_to_bank(word: String) -> void:
	if _word_nodes.has(word):
		return
	var draggable = PanelContainer.new()
	draggable.set_script(draggable_word_script)
	draggable.setup(word)
	_word_nodes[word] = draggable
	word_bank.add_child(draggable)


func _on_word_unlocked(word: String) -> void:
	_add_word_to_bank(word)


func _on_word_placed(_blank_id: String, _word: String) -> void:
	pass


func _on_word_removed(_blank_id: String, word: String) -> void:
	if _word_nodes.has(word):
		_word_nodes[word].set_placed(false)


func _on_level_completed() -> void:
	completion_label.visible = true
	level_complete_button.visible = true


func _on_level_complete_pressed() -> void:
	completion_label.visible = false
	level_complete_button.visible = false
	GameState.reset_level()


func _on_level_reset() -> void:
	completion_label.visible = false
	level_complete_button.visible = false
	_word_nodes.clear()
	_blank_nodes.clear()
	_build_sentences()
	_rebuild_word_bank()
