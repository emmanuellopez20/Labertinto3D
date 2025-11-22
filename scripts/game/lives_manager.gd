extends Node
class_name LivesManager

# Lives Manager
# Manages player lives system (minimum 3 lives)

signal lives_changed(current_lives: int)
signal game_over()

@export var max_lives: int = 3
var current_lives: int

func _ready():
	reset_lives()

func reset_lives() -> void:
	current_lives = max_lives
	lives_changed.emit(current_lives)

func lose_life() -> void:
	if current_lives > 0:
		current_lives -= 1
		lives_changed.emit(current_lives)
		check_game_over()

func check_game_over() -> void:
	if current_lives <= 0:
		# Play game over sound BEFORE emitting signal (so it plays before pause)
		var audio_manager = get_node_or_null("/root/Main/AudioManager")
		if not audio_manager:
			audio_manager = get_node_or_null("../../AudioManager")
		if not audio_manager:
			audio_manager = get_node_or_null("../AudioManager")
		
		if audio_manager:
			if audio_manager.has_method("play_game_over_sound"):
				print("DEBUG [LivesManager]: Calling play_game_over_sound()")
				audio_manager.play_game_over_sound()
			else:
				print("ERROR [LivesManager]: AudioManager found but play_game_over_sound() method not found")
		else:
			print("ERROR [LivesManager]: AudioManager not found! Cannot play game over sound")
		
		game_over.emit()

func get_current_lives() -> int:
	return current_lives

func get_max_lives() -> int:
	return max_lives

