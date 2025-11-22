extends Control

# Pause Menu
# Shown when game is paused (ESC key)
# Similar functionality to Victory and Game Over screens

@onready var resume_button: Button = null  # Will be found dynamically
@onready var quit_button: Button = null  # Will be found dynamically

var game_manager: GameManager

func _ready():
	# IMPORTANT: Set process mode to always process, even when game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Hide by default
	visible = false
	
	# Center the Control on screen
	setup_layout()
	
	# Find game manager (try different paths)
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
		print("ERROR [PauseMenu]: VBoxContainer not found!")
		return
	
	print("DEBUG [PauseMenu]: Searching for buttons in VBoxContainer...")
	print("DEBUG [PauseMenu]: VBoxContainer has ", vbox.get_child_count(), " children")
	
	# Try to find buttons by common names
	for child in vbox.get_children():
		if child is Button:
			var button_name = child.name.to_lower()
			print("DEBUG [PauseMenu]: Found button: ", child.name)
			
			# Set process mode for buttons to work when paused
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			
			if "resume" in button_name or "continuar" in button_name or "reanudar" in button_name:
				resume_button = child
				# Disconnect any existing connections first
				if resume_button.pressed.is_connected(_on_resume_pressed):
					resume_button.pressed.disconnect(_on_resume_pressed)
				resume_button.pressed.connect(_on_resume_pressed)
				# Set button text if empty
				if resume_button.text.is_empty():
					resume_button.text = "Continuar"
				print("DEBUG [PauseMenu]: Connected resume_button: ", resume_button.name)
			elif "quit" in button_name or "salir" in button_name or "exit" in button_name:
				quit_button = child
				# Disconnect any existing connections first
				if quit_button.pressed.is_connected(_on_quit_pressed):
					quit_button.pressed.disconnect(_on_quit_pressed)
				quit_button.pressed.connect(_on_quit_pressed)
				# Set button text if empty
				if quit_button.text.is_empty():
					quit_button.text = "Salir"
				print("DEBUG [PauseMenu]: Connected quit_button: ", quit_button.name)
	
	# Also try direct node paths as fallback
	if not resume_button:
		resume_button = get_node_or_null("VBoxContainer/ResumeButton")
		if resume_button:
			resume_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if resume_button.pressed.is_connected(_on_resume_pressed):
				resume_button.pressed.disconnect(_on_resume_pressed)
			resume_button.pressed.connect(_on_resume_pressed)
			print("DEBUG [PauseMenu]: Connected resume_button (fallback): ", resume_button.name)
	
	if not quit_button:
		quit_button = get_node_or_null("VBoxContainer/QuitButton")
		if quit_button:
			quit_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if quit_button.pressed.is_connected(_on_quit_pressed):
				quit_button.pressed.disconnect(_on_quit_pressed)
			quit_button.pressed.connect(_on_quit_pressed)
			print("DEBUG [PauseMenu]: Connected quit_button (fallback): ", quit_button.name)
	
	if not resume_button:
		print("WARNING [PauseMenu]: Resume button not found!")
	if not quit_button:
		print("WARNING [PauseMenu]: Quit button not found!")

func _on_state_changed(new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.PAUSED:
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
	var title_label = get_node_or_null("VBoxContainer/Pausa")
	if title_label:
		title_label.text = "PAUSA"
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	print("DEBUG [PauseMenu]: Pause menu shown.")
	print("DEBUG [PauseMenu]: Resume button: ", resume_button)
	print("DEBUG [PauseMenu]: Quit button: ", quit_button)

func _on_resume_pressed() -> void:
	print("DEBUG [PauseMenu]: Resume button pressed. Resuming game...")
	
	# Resume the game
	if game_manager:
		game_manager.resume_game()
	else:
		print("ERROR [PauseMenu]: GameManager not found!")

func _on_quit_pressed() -> void:
	print("DEBUG [PauseMenu]: Quit button pressed. Closing game...")
	
	# Close the game
	get_tree().quit()

