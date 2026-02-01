extends Node

signal word_unlocked(word: String)
signal word_placed(blank_id: String, word: String)
signal word_removed(blank_id: String, word: String)
signal level_completed()
signal level_reset()

var current_level_data = null
var current_area_id: String = ""
var unlocked_words: Array[String] = []
var placed_words: Dictionary = {}
var clicked_sparkle_ids: Array[String] = []

var _sparkle_player: AudioStreamPlayer
var _arrow_player: AudioStreamPlayer


func _ready() -> void:
	_sparkle_player = AudioStreamPlayer.new()
	_sparkle_player.stream = _generate_sound(880.0, 0.15, 18.0)
	_sparkle_player.volume_db = -6.0
	add_child(_sparkle_player)

	_arrow_player = AudioStreamPlayer.new()
	_arrow_player.stream = _generate_sound(440.0, 0.1, 25.0)
	_arrow_player.volume_db = -6.0
	add_child(_arrow_player)


func play_sparkle_sound() -> void:
	_sparkle_player.play()


func play_arrow_sound() -> void:
	_arrow_player.play()


func _generate_sound(frequency: float, duration: float, decay: float) -> AudioStreamWAV:
	var sample_rate := 44100
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)

	for i in range(num_samples):
		var t := float(i) / sample_rate
		var amplitude := exp(-t * decay) * 0.5
		var sample_val := sin(TAU * frequency * t) * amplitude
		var sample_int := int(sample_val * 32767.0)
		data[i * 2] = sample_int & 0xFF
		data[i * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream


func load_level(level_data) -> void:
	current_level_data = level_data
	reset_state()
	current_area_id = level_data.starting_area_id


func reset_state() -> void:
	unlocked_words.clear()
	placed_words.clear()
	clicked_sparkle_ids.clear()


func reset_level() -> void:
	reset_state()
	if current_level_data:
		current_area_id = current_level_data.starting_area_id
	level_reset.emit()


func unlock_word(word: String) -> void:
	if word not in unlocked_words:
		unlocked_words.append(word)
		word_unlocked.emit(word)


func place_word(blank_id: String, word: String) -> void:
	placed_words[blank_id] = word
	word_placed.emit(blank_id, word)
	if check_completion():
		level_completed.emit()


func remove_word(blank_id: String) -> void:
	if placed_words.has(blank_id):
		var word = placed_words[blank_id]
		placed_words.erase(blank_id)
		word_removed.emit(blank_id, word)


func is_sparkle_clicked(sparkle_id: String) -> bool:
	return sparkle_id in clicked_sparkle_ids


func mark_sparkle_clicked(sparkle_id: String) -> void:
	if sparkle_id not in clicked_sparkle_ids:
		clicked_sparkle_ids.append(sparkle_id)


func check_completion() -> bool:
	if current_level_data == null:
		return false
	var answers = current_level_data.correct_answers
	for blank_id in answers:
		if not placed_words.has(blank_id):
			return false
		if placed_words[blank_id] != answers[blank_id]:
			return false
	return true


func get_area_data(area_id: String):
	if current_level_data == null:
		return null
	for area in current_level_data.areas:
		if area.area_id == area_id:
			return area
	return null
