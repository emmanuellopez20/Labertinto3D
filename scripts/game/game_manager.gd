extends Node
class_name GameManager

# Game Manager
# Orchestrates game states and manages overall game flow

enum GameState {
	PLAYING,
	PAUSED,
	GAME_OVER,
	VICTORY
}

signal state_changed(new_state: GameState)

var current_state: GameState = GameState.PLAYING
var score_manager: ScoreManager
var lives_manager: LivesManager
var player: CharacterBody3D

func _ready():
	# Find managers in scene tree (try different paths)
	score_manager = get_node_or_null("../ScoreManager")
	if not score_manager:
		score_manager = get_node_or_null("/root/Main/ScoreManager")
	
	lives_manager = get_node_or_null("../LivesManager")
	if not lives_manager:
		lives_manager = get_node_or_null("/root/Main/LivesManager")
	
	# Find player
	player = get_node_or_null("../Player")
	if not player:
		player = get_node_or_null("/root/Main/Player")
	
	# Connect signals
	if score_manager:
		if not score_manager.all_collectibles_collected.is_connected(_on_all_collectibles_collected):
			score_manager.all_collectibles_collected.connect(_on_all_collectibles_collected)
	
	if lives_manager:
		if not lives_manager.game_over.is_connected(_on_game_over):
			lives_manager.game_over.connect(_on_game_over)
	
	# Set initial state
	set_state(GameState.PLAYING)

func set_state(new_state: GameState) -> void:
	current_state = new_state
	state_changed.emit(new_state)
	
	# Find audio manager
	var audio_manager = get_node_or_null("../AudioManager")
	if not audio_manager:
		audio_manager = get_node_or_null("/root/Main/AudioManager")
	
	match current_state:
		GameState.PLAYING:
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			# Play game music
			if audio_manager:
				if audio_manager.has_method("play_game_music"):
					print("DEBUG [GameManager]: Calling play_game_music()")
					audio_manager.play_game_music()
				else:
					print("ERROR [GameManager]: AudioManager found but play_game_music() method not found")
			else:
				print("ERROR [GameManager]: AudioManager not found! Cannot play game music")
		GameState.PAUSED:
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		GameState.GAME_OVER:
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		GameState.VICTORY:
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func pause_game() -> void:
	if current_state == GameState.PLAYING:
		set_state(GameState.PAUSED)

func resume_game() -> void:
	if current_state == GameState.PAUSED:
		set_state(GameState.PLAYING)

func _input(event: InputEvent) -> void:
	# Handle pause with ESC or P
	# Note: Need to add "pause" action in project settings
	if event.is_action_pressed("ui_cancel"):
		if current_state == GameState.PLAYING:
			pause_game()
		elif current_state == GameState.PAUSED:
			resume_game()

func _on_all_collectibles_collected() -> void:
	# When all collectibles are collected, check if player is at goal
	# The goal_reward.gd script will handle the actual victory trigger
	# This signal is just for notification
	print("DEBUG: All collectibles collected! Player can now reach the goal.")

func _on_game_over() -> void:
	set_state(GameState.GAME_OVER)

func restart_game() -> void:
	# Reset lives before reloading scene
	if lives_manager:
		lives_manager.reset_lives()
		print("DEBUG: Lives reset to ", lives_manager.get_max_lives())
	
	# Reset score if needed (optional - you might want to keep score)
	# if score_manager:
	#     score_manager.reset_score()
	
	# Reload the scene
	get_tree().reload_current_scene()

func get_current_state() -> GameState:
	return current_state
