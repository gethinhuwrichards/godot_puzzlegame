extends Control

signal arrow_clicked(target_area_id: String)

var target_area_id: String = ""
var arrow_direction: String = "right"

const ARROW_WIDTH := 60.0
const ARROW_HEIGHT := 40.0


func _ready() -> void:
	size = Vector2(ARROW_WIDTH, ARROW_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		GameState.play_arrow_sound()
		arrow_clicked.emit(target_area_id)
		accept_event()


func setup(data: Dictionary) -> void:
	target_area_id = data.get("target_area_id", "")
	arrow_direction = data.get("direction", "right")
	var center_pos: Vector2 = data.get("position", Vector2.ZERO)
	position = center_pos - Vector2(ARROW_WIDTH / 2.0, ARROW_HEIGHT / 2.0)

	var polygon = Polygon2D.new()
	polygon.color = Color(1.0, 1.0, 1.0, 0.7)
	var cx = ARROW_WIDTH / 2.0
	var cy = ARROW_HEIGHT / 2.0
	match arrow_direction:
		"right":
			polygon.polygon = PackedVector2Array([
				Vector2(cx - 15, cy - 12), Vector2(cx + 15, cy), Vector2(cx - 15, cy + 12)
			])
		"left":
			polygon.polygon = PackedVector2Array([
				Vector2(cx + 15, cy - 12), Vector2(cx - 15, cy), Vector2(cx + 15, cy + 12)
			])
		"up":
			polygon.polygon = PackedVector2Array([
				Vector2(cx - 12, cy + 15), Vector2(cx, cy - 15), Vector2(cx + 12, cy + 15)
			])
		"down":
			polygon.polygon = PackedVector2Array([
				Vector2(cx - 12, cy - 15), Vector2(cx, cy + 15), Vector2(cx + 12, cy - 15)
			])
	add_child(polygon)

	_start_bobbing()


func _start_bobbing() -> void:
	var base_y = position.y
	var tween = create_tween().set_loops()
	tween.tween_property(self, "position:y", base_y - 6.0, 0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "position:y", base_y + 6.0, 0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
