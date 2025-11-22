extends Control

# Victory Screen
	# Displayed when player reaches goal
# Automatically restarts game after 10 seconds

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var play_again_button: Button = null  # Will be found dynamically
@onready var quit_button: Button = null  # Will be found dynamically

var score_manager: ScoreManager
var game_manager: GameManager
var restart_timer: Timer
var countdown_label: Label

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
	
	# Create restart timer
	setup_restart_timer()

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
		print("ERROR: VBoxContainer not found!")
		return
	
	print("DEBUG: Searching for buttons in VBoxContainer...")
	print("DEBUG: VBoxContainer has ", vbox.get_child_count(), " children")
	
	# Try to find buttons by common names
	for child in vbox.get_children():
		print("DEBUG: Checking child: ", child.name, " (type: ", child.get_class(), ")")
		if child is Button:
			var button_name = child.name.to_lower()
			print("DEBUG: Found button: ", child.name)
			
			# Set process mode for buttons to work when paused
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			
			if "retry" in button_name or "play" in button_name or "again" in button_name or "intentar" in button_name:
				play_again_button = child
				# Disconnect any existing connections first
				if play_again_button.pressed.is_connected(_on_play_again_pressed):
					play_again_button.pressed.disconnect(_on_play_again_pressed)
				play_again_button.pressed.connect(_on_play_again_pressed)
				# Set button text if empty
				if play_again_button.text.is_empty():
					play_again_button.text = "Intentar de Nuevo"
				print("DEBUG: Connected play_again_button: ", play_again_button.name)
			elif "quit" in button_name or "salir" in button_name or "exit" in button_name:
				quit_button = child
				# Disconnect any existing connections first
				if quit_button.pressed.is_connected(_on_quit_pressed):
					quit_button.pressed.disconnect(_on_quit_pressed)
				quit_button.pressed.connect(_on_quit_pressed)
				# Set button text if empty
				if quit_button.text.is_empty():
					quit_button.text = "Salir"
				print("DEBUG: Connected quit_button: ", quit_button.name)
	
	# Also try direct node paths as fallback
	if not play_again_button:
		play_again_button = get_node_or_null("VBoxContainer/RetryButton")
		if not play_again_button:
			play_again_button = get_node_or_null("VBoxContainer/PlayAgainButton")
		if play_again_button:
			play_again_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if play_again_button.pressed.is_connected(_on_play_again_pressed):
				play_again_button.pressed.disconnect(_on_play_again_pressed)
			play_again_button.pressed.connect(_on_play_again_pressed)
			print("DEBUG: Connected play_again_button (fallback): ", play_again_button.name)
	
	if not quit_button:
		quit_button = get_node_or_null("VBoxContainer/QuitButton")
		if quit_button:
			quit_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if quit_button.pressed.is_connected(_on_quit_pressed):
				quit_button.pressed.disconnect(_on_quit_pressed)
			quit_button.pressed.connect(_on_quit_pressed)
			print("DEBUG: Connected quit_button (fallback): ", quit_button.name)
	
	if not play_again_button:
		print("WARNING: Play again button not found!")
	if not quit_button:
		print("WARNING: Quit button not found!")

func setup_restart_timer() -> void:
	# Create timer for automatic restart
	restart_timer = Timer.new()
	restart_timer.wait_time = 10.0
	restart_timer.one_shot = true
	restart_timer.timeout.connect(_on_restart_timer_timeout)
	add_child(restart_timer)
	
	# Try to find or create countdown label
	countdown_label = get_node_or_null("VBoxContainer/CountdownLabel")
	if not countdown_label:
		# Create countdown label if it doesn't exist
		countdown_label = Label.new()
		countdown_label.name = "CountdownLabel"
		countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var vbox = get_node_or_null("VBoxContainer")
		if vbox:
			vbox.add_child(countdown_label)
			# Move to end of VBoxContainer
			var child_count = vbox.get_child_count()
			vbox.move_child(countdown_label, child_count - 1)
	else:
		# Ensure existing countdown label is centered
		countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _on_state_changed(new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.VICTORY:
		show_screen()
	else:
		visible = false
		if restart_timer:
			restart_timer.stop()

func show_screen() -> void:
	visible = true
	
	# Ensure process mode is set
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Reconnect buttons in case they weren't found before
	find_and_connect_buttons()
	
	# Update title label if it exists
	var title_label = get_node_or_null("VBoxContainer/Victoria")
	if title_label:
		title_label.text = "¡VICTORIA!"
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Update score display
	if score_label:
		if score_manager:
			score_label.text = "Puntuación Final: %d" % score_manager.get_current_score()
		else:
			score_label.text = "¡Felicidades!"
		score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Start restart timer
	if restart_timer:
		restart_timer.start()
		print("DEBUG: Victory screen shown. Game will restart in 10 seconds.")
		print("DEBUG: Play again button: ", play_again_button)
		print("DEBUG: Quit button: ", quit_button)

func _process(_delta: float) -> void:
	# Update countdown every frame while timer is running
	if visible and restart_timer and not restart_timer.is_stopped():
		var time_left = restart_timer.time_left
		var seconds = int(ceil(time_left))
		
		if countdown_label:
			countdown_label.text = "Reiniciando en %d segundos..." % seconds

func _on_restart_timer_timeout() -> void:
	print("DEBUG: Auto-restart timer expired. Restarting game...")
	if game_manager:
		game_manager.restart_game()
	else:
		# Fallback: reload scene directly
		get_tree().reload_current_scene()

func _on_play_again_pressed() -> void:
	# Stop timer if button is pressed manually
	if restart_timer:
		restart_timer.stop()
	
	print("DEBUG: Play again button pressed. Restarting game...")
	
	# Restart the game
	if game_manager:
		game_manager.restart_game()
	else:
		# Fallback: reload scene directly
		get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	# Stop timer
	if restart_timer:
		restart_timer.stop()
	
	print("DEBUG: Quit button pressed. Closing game...")
	
	# Close the game
	get_tree().quit()

