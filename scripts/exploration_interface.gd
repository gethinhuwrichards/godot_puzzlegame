extends Control

var sparkle_script = preload("res://scripts/sparkle.gd")
var nav_arrow_script = preload("res://scripts/nav_arrow.gd")
var detail_window_scene = preload("res://scenes/detail_window.tscn")

@onready var background: TextureRect = $Background
@onready var interactables_layer: Control = $InteractablesLayer
@onready var detail_window_layer: Node = $DetailWindowLayer


func _ready() -> void:
	GameState.level_reset.connect(_on_level_reset)


func initialize() -> void:
	load_area(GameState.current_area_id)


func load_area(area_id: String) -> void:
	GameState.current_area_id = area_id
	_clear_interactables()

	var area_data = GameState.get_area_data(area_id)
	if area_data == null:
		return

	var texture = load(area_data.background_image)
	if texture:
		background.texture = texture

	for sparkle_data in area_data.sparkles:
		if GameState.is_sparkle_clicked(sparkle_data.get("id", "")):
			continue
		_spawn_sparkle(sparkle_data)

	for arrow_data in area_data.arrows:
		_spawn_arrow(arrow_data)


func _spawn_sparkle(data: Dictionary) -> void:
	var sparkle = Control.new()
	sparkle.set_script(sparkle_script)
	interactables_layer.add_child(sparkle)
	sparkle.setup(data)
	sparkle.sparkle_clicked.connect(_on_sparkle_clicked)


func _spawn_arrow(data: Dictionary) -> void:
	var arrow = Control.new()
	arrow.set_script(nav_arrow_script)
	interactables_layer.add_child(arrow)
	arrow.setup(data)
	arrow.arrow_clicked.connect(_on_arrow_clicked)


func _on_sparkle_clicked(sparkle_node: Control) -> void:
	if sparkle_node.word_to_unlock != "":
		GameState.unlock_word(sparkle_node.word_to_unlock)
	if sparkle_node.detail_image != "":
		_open_detail_window(sparkle_node.detail_image, sparkle_node.detail_sparkles)


func _on_arrow_clicked(target_area_id: String) -> void:
	load_area(target_area_id)


func _open_detail_window(image_path: String, sparkles: Array) -> void:
	var detail_window = detail_window_scene.instantiate()
	detail_window_layer.add_child(detail_window)
	detail_window.setup(image_path, sparkles)


func _clear_interactables() -> void:
	for child in interactables_layer.get_children():
		child.queue_free()


func _on_level_reset() -> void:
	_clear_interactables()
	for child in detail_window_layer.get_children():
		child.queue_free()
	load_area(GameState.current_area_id)
