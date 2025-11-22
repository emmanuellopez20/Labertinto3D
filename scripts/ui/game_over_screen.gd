extends Control

# Game Over Screen
# Displayed when player loses all lives
# Similar functionality to Victory Screen

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var retry_button: Button = null  # Will be found dynamically
@onready var quit_button: Button = null  # Will be found dynamically

var score_manager: ScoreManager
var game_manager: GameManager

func _ready():
	# IMPORTANT: Set process mode to always process, even when game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Hide by default
	visible = false
	
	# Center the Control on screen
	setup_layout()
	
	# Find managers (try different paths)
	score_manager = get_node_or_null("/root/Main/ScoreManager")
	if not score_manager:
		score_manager = get_node_or_null("../ScoreManager")
	
	game_manager = get_node_or_null("/root/Main/GameManager")
	if not game_manager:
		game_manager = get_node_or_null("../GameManager")
	
	# Connect signals
	if game_manager:
		if not game_manager.state_changed.is_connected(_on_state_changed):
			game_manager.state_changed.connect(_on_state_changed)
	
	# Find buttons dynamically (they might be named differently)
	find_and_connect_buttons()

func setup_layout() -> void:
	# Make Control fill entire screen
	set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Use call_deferred to ensure nodes are ready
	call_deferred("_setup_vbox_layout")

func _setup_vbox_layout() -> void:
	# Center VBoxContainer
	var vbox = get_node_or_null("VBoxContainer")
	if vbox:
		# Set anchors to center
		vbox.set_anchors_preset(Control.PRESET_CENTER)
		# Set size for VBoxContainer
		vbox.custom_minimum_size = Vector2(400, 300)
		# Center alignment for children
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		# Center all labels
		for child in vbox.get_children():
			if child is Label:
				child.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				child.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func find_and_connect_buttons() -> void:
	var vbox = get_node_or_null("VBoxContainer")
	if not vbox:
		print("ERROR: VBoxContainer not found in Game Over screen!")
		return
	
	print("DEBUG [GameOver]: Searching for buttons in VBoxContainer...")
	print("DEBUG [GameOver]: VBoxContainer has ", vbox.get_child_count(), " children")
	
	# Try to find buttons by common names
	for child in vbox.get_children():
		if child is Button:
			var button_name = child.name.to_lower()
			print("DEBUG [GameOver]: Found button: ", child.name)
			
			# Set process mode for buttons to work when paused
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			
			if "retry" in button_name or "play" in button_name or "again" in button_name or "intentar" in button_name:
				retry_button = child
				# Disconnect any existing connections first
				if retry_button.pressed.is_connected(_on_retry_pressed):
					retry_button.pressed.disconnect(_on_retry_pressed)
				retry_button.pressed.connect(_on_retry_pressed)
				# Set button text if empty
				if retry_button.text.is_empty():
					retry_button.text = "Intentar de Nuevo"
				print("DEBUG [GameOver]: Connected retry_button: ", retry_button.name)
			elif "quit" in button_name or "salir" in button_name or "exit" in button_name:
				quit_button = child
				# Disconnect any existing connections first
				if quit_button.pressed.is_connected(_on_quit_pressed):
					quit_button.pressed.disconnect(_on_quit_pressed)
				quit_button.pressed.connect(_on_quit_pressed)
				# Set button text if empty
				if quit_button.text.is_empty():
					quit_button.text = "Salir"
				print("DEBUG [GameOver]: Connected quit_button: ", quit_button.name)
	
	# Also try direct node paths as fallback
	if not retry_button:
		retry_button = get_node_or_null("VBoxContainer/RetryButton")
		if retry_button:
			retry_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if retry_button.pressed.is_connected(_on_retry_pressed):
				retry_button.pressed.disconnect(_on_retry_pressed)
			retry_button.pressed.connect(_on_retry_pressed)
			print("DEBUG [GameOver]: Connected retry_button (fallback): ", retry_button.name)
	
	if not quit_button:
		quit_button = get_node_or_null("VBoxContainer/QuitButton")
		if quit_button:
			quit_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if quit_button.pressed.is_connected(_on_quit_pressed):
				quit_button.pressed.disconnect(_on_quit_pressed)
			quit_button.pressed.connect(_on_quit_pressed)
			print("DEBUG [GameOver]: Connected quit_button (fallback): ", quit_button.name)
	
	if not retry_button:
		print("WARNING [GameOver]: Retry button not found!")
	if not quit_button:
		print("WARNING [GameOver]: Quit button not found!")

func _on_state_changed(new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.GAME_OVER:
		show_screen()
	else:
		visible = false

func show_screen() -> void:
	visible = true
	
	# Ensure process mode is set
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Reconnect buttons in case they weren't found before
	find_and_connect_buttons()
	
	# Update title label if it exists
	var title_label = get_node_or_null("VBoxContainer/GameOver")
	if title_label:
		title_label.text = "GAME OVER"
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Update score display
	if score_label:
		if score_manager:
			score_label.text = "Puntuación Final: %d" % score_manager.get_current_score()
		else:
			score_label.text = "¡Inténtalo de nuevo!"
		score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	print("DEBUG [GameOver]: Game Over screen shown.")
	print("DEBUG [GameOver]: Retry button: ", retry_button)
	print("DEBUG [GameOver]: Quit button: ", quit_button)

func _on_retry_pressed() -> void:
	print("DEBUG [GameOver]: Retry button pressed. Restarting game...")
	
	# Restart the game
	if game_manager:
		game_manager.restart_game()
	else:
		# Fallback: reload scene directly
		get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	print("DEBUG [GameOver]: Quit button pressed. Closing game...")
	
	# Close the game
	get_tree().quit()

