extends PanelContainer

var word_text: String = ""
var is_placed: bool = false
var label: Label


func setup(word: String) -> void:
	word_text = word


func _ready() -> void:
	label = Label.new()
	label.name = "Label"
	add_child(label)
	label.text = word_text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.91, 0.84, 0.72))

	custom_minimum_size = Vector2(80, 40)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.17, 0.1)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.55, 0.45, 0.33)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", style)


func _get_drag_data(_at_position: Vector2):
	if is_placed:
		return null
	var preview = Label.new()
	preview.text = word_text
	preview.add_theme_font_size_override("font_size", 22)
	preview.add_theme_color_override("font_color", Color(0.91, 0.84, 0.72))
	set_drag_preview(preview)
	modulate.a = 0.3
	return {"word": word_text, "source": self}


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		if not is_placed:
			modulate.a = 1.0


func set_placed(placed: bool) -> void:
	is_placed = placed
	visible = not placed
