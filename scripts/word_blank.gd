extends PanelContainer

var blank_id: String = ""
var correct_word: String = ""
var current_word: String = ""
var _source_node = null
var label: Label


func setup(id: String, answer: String) -> void:
	blank_id = id
	correct_word = answer


func _ready() -> void:
	label = Label.new()
	label.name = "Label"
	add_child(label)
	label.text = "_______"
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.91, 0.84, 0.72))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	custom_minimum_size = Vector2(120, 40)
	_update_style(false)


func _update_style(filled: bool) -> void:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.17, 0.1)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	if filled:
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.77, 0.64, 0.4)
	else:
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.55, 0.45, 0.33, 0.5)
	add_theme_stylebox_override("panel", style)


func _can_drop_data(_at_position: Vector2, data) -> bool:
	return data is Dictionary and data.has("word") and current_word == ""


func _drop_data(_at_position: Vector2, data) -> void:
	current_word = data["word"]
	_source_node = data["source"]
	label.text = current_word
	_update_style(true)
	if _source_node and _source_node.has_method("set_placed"):
		_source_node.set_placed(true)
	GameState.place_word(blank_id, current_word)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_word != "":
			_release_word()


func _release_word() -> void:
	GameState.remove_word(blank_id)
	if _source_node and _source_node.has_method("set_placed"):
		_source_node.set_placed(false)
	_source_node = null
	current_word = ""
	label.text = "_______"
	_update_style(false)


func clear() -> void:
	if current_word != "":
		_release_word()
