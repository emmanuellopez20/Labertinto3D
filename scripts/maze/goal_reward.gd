extends Area3D

# Goal Reward
# Detects when player reaches the goal and triggers victory

signal goal_reached()

var game_manager: GameManager
var score_manager: ScoreManager
var player_reached: bool = false

func _ready():
	# Find managers
	game_manager = get_node_or_null("/root/Main/GameManager")
	if not game_manager:
		game_manager = get_node_or_null("../../GameManager")
	
	score_manager = get_node_or_null("/root/Main/ScoreManager")
	if not score_manager:
		score_manager = get_node_or_null("../../ScoreManager")
	
	# Connect body entered signal
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Add rotation animation
	start_rotation_animation()

func _on_body_entered(body: Node3D) -> void:
	# Check if it's the player (check by name or group)
	var is_player = body.is_in_group("player") or body.name == "Player" or "Player" in body.name
	
	if is_player and not player_reached:
		player_reached = true
		print("DEBUG: Player reached the goal!")
		
		# Play victory sound BEFORE changing state (so it plays before pause)
		var audio_manager = get_node_or_null("/root/Main/AudioManager")
		if not audio_manager:
			audio_manager = get_node_or_null("../../AudioManager")
		if not audio_manager:
			audio_manager = get_node_or_null("../AudioManager")
		
		if audio_manager:
			if audio_manager.has_method("play_victory_sound"):
				print("DEBUG [GoalReward]: Calling play_victory_sound()")
				audio_manager.play_victory_sound()
			else:
				print("ERROR [GoalReward]: AudioManager found but play_victory_sound() method not found")
		else:
			print("ERROR [GoalReward]: AudioManager not found! Cannot play victory sound")
		
		# Always trigger victory when player reaches goal
		if game_manager:
			game_manager.set_state(GameManager.GameState.VICTORY)
			print("DEBUG: Victory triggered!")
		else:
			print("ERROR: GameManager not found! Cannot trigger victory.")
		
		goal_reached.emit()

func start_rotation_animation() -> void:
	# Create a simple rotation animation using a Tween
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "rotation_degrees:y", 360.0, 3.0)
	
	# Add bobbing animation (if MeshInstance3D exists)
	var mesh_node = get_node_or_null("MeshInstance3D")
	if mesh_node:
		var bobbing_tween = create_tween()
		bobbing_tween.set_loops()
		bobbing_tween.tween_property(mesh_node, "position:y", 2.5, 1.0)
		bobbing_tween.tween_property(mesh_node, "position:y", 1.0, 1.0)

