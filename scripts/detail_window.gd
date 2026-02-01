extends CanvasLayer

var sparkle_script = preload("res://scripts/sparkle.gd")
var _sparkle_data: Array = []

@onready var backdrop: ColorRect = $Backdrop
@onready var panel: PanelContainer = $Panel
@onready var detail_image: TextureRect = $Panel/MarginContainer/VBoxContainer/ImageHolder/DetailImage
@onready var sparkle_container: Control = $Panel/MarginContainer/VBoxContainer/ImageHolder/SparkleContainer
@onready var close_button: Button = $Panel/MarginContainer/VBoxContainer/TopBar/CloseButton


func _ready() -> void:
	close_button.pressed.connect(_on_close)
	backdrop.gui_input.connect(_on_backdrop_input)


func setup(image_path: String, sparkles: Array) -> void:
	var texture = load(image_path)
	if texture:
		detail_image.texture = texture
	_sparkle_data = sparkles
	# Wait one frame for layout to settle, then spawn sparkles
	await get_tree().process_frame
	_spawn_sparkles()


func _spawn_sparkles() -> void:
	for child in sparkle_container.get_children():
		child.queue_free()

	if detail_image.texture == null:
		return

	var tex_size = detail_image.texture.get_size()
	var rect_size = detail_image.size
	if rect_size.x == 0 or rect_size.y == 0:
		return

	var scale_factor = min(rect_size.x / tex_size.x, rect_size.y / tex_size.y)
	var displayed_size = tex_size * scale_factor
	var image_offset = (rect_size - displayed_size) / 2.0

	for sparkle_data in _sparkle_data:
		if GameState.is_sparkle_clicked(sparkle_data.get("id", "")):
			continue
		var mapped_data = sparkle_data.duplicate()
		var src_pos: Vector2 = sparkle_data.get("position", Vector2.ZERO)
		mapped_data["position"] = image_offset + src_pos * scale_factor
		var sparkle = Control.new()
		sparkle.set_script(sparkle_script)
		sparkle_container.add_child(sparkle)
		sparkle.setup(mapped_data)
		sparkle.sparkle_clicked.connect(_on_sparkle_clicked)


func _on_sparkle_clicked(sparkle_node: Control) -> void:
	if sparkle_node.word_to_unlock != "":
		GameState.unlock_word(sparkle_node.word_to_unlock)


func _on_close() -> void:
	_fade_out()


func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_fade_out()


func _fade_out() -> void:
	var tween = create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, 0.2)
	tween.parallel().tween_property(backdrop, "color:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
