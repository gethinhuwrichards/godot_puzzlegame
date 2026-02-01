extends Control

@onready var exploration_interface: Control = $ExplorationInterface
@onready var solving_interface: Control = $SolvingInterface
@onready var toggle_button: Button = $ToggleButton

var showing_exploration: bool = true


func _ready() -> void:
	get_viewport().physics_object_picking = true
	toggle_button.pressed.connect(_on_toggle_pressed)
	_load_test_level()
	_update_interface_visibility()
	exploration_interface.initialize()
	solving_interface.initialize()


func _on_toggle_pressed() -> void:
	showing_exploration = not showing_exploration
	_update_interface_visibility()


func _update_interface_visibility() -> void:
	exploration_interface.visible = showing_exploration
	solving_interface.visible = not showing_exploration
	toggle_button.text = "Solve" if showing_exploration else "Explore"


func _load_test_level() -> void:
	var level = LevelData.new()
	level.level_name = "The Winter of 1910"
	level.starting_area_id = "winter_village"

	# Winter village area
	var winter = AreaData.new()
	winter.area_id = "winter_village"
	winter.background_image = "res://images/winterbackground.png"
	winter.sparkles = [
		{
			"id": "signpost_sparkle",
			"position": Vector2(1220, 480),
			"word": "Aber",
			"detail_image": "",
			"detail_sparkles": []
		}
	]
	winter.arrows = [
		{
			"position": Vector2(250, 500),
			"target_area_id": "inside_cottage",
			"direction": "left"
		}
	]

	# Inside cottage area
	var cottage = AreaData.new()
	cottage.area_id = "inside_cottage"
	cottage.background_image = "res://images/inside cottage.png"
	cottage.sparkles = [
		{
			"id": "letter_sparkle",
			"position": Vector2(960, 500),
			"word": "",
			"detail_image": "res://images/letter.png",
			"detail_sparkles": [
				{
					"id": "letter_text_sparkle",
					"position": Vector2(680, 350),
					"word": "Margret",
					"detail_image": "",
					"detail_sparkles": []
				}
			]
		}
	]
	cottage.arrows = [
		{
			"position": Vector2(768, 950),
			"target_area_id": "winter_village",
			"direction": "down"
		}
	]

	level.areas = [winter, cottage]
	level.sentences = [
		"George was old by now. In the winter of 1910 he lay dying, in his village {blank_1}. He still loved {blank_2}."
	]
	level.correct_answers = {
		"blank_1": "Aber",
		"blank_2": "Margret"
	}

	GameState.load_level(level)
