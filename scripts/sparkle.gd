extends Control

signal sparkle_clicked(sparkle_node: Control)

var sparkle_id: String = ""
var word_to_unlock: String = ""
var detail_image: String = ""
var detail_sparkles: Array = []

const RADIUS := 30.0


func _ready() -> void:
	size = Vector2(RADIUS * 2, RADIUS * 2)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var particles = CPUParticles2D.new()
	particles.position = Vector2(RADIUS, RADIUS)
	particles.emitting = true
	particles.amount = 8
	particles.lifetime = 0.8
	particles.one_shot = false
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 3.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = 5.0
	particles.initial_velocity_max = 15.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 5.0
	particles.color = Color(1.0, 0.95, 0.6, 1.0)
	add_child(particles)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not GameState.is_sparkle_clicked(sparkle_id):
			GameState.mark_sparkle_clicked(sparkle_id)
			GameState.play_sparkle_sound()
			sparkle_clicked.emit(self)
			_play_collect_animation()
			accept_event()


func _play_collect_animation() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(2.0, 2.0), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)


func setup(data: Dictionary) -> void:
	sparkle_id = data.get("id", "")
	var center_pos: Vector2 = data.get("position", Vector2.ZERO)
	position = center_pos - Vector2(RADIUS, RADIUS)
	word_to_unlock = data.get("word", "")
	detail_image = data.get("detail_image", "")
	detail_sparkles = data.get("detail_sparkles", [])
