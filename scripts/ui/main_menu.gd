extends Control

# Main Menu
# Main menu screen with Start, Settings, and Quit buttons

@onready var start_button: Button = null  # Will be found dynamically
@onready var settings_button: Button = null  # Will be found dynamically
@onready var quit_button: Button = null  # Will be found dynamically

const MAIN_SCENE_PATH = "res://scenes/main.tscn"
const SETTINGS_SCENE_PATH = "res://scenes/ui/settings_screen.tscn"

func _ready():
	# Set process mode to always process
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Center the Control on screen
	setup_layout()
	
	# Find and connect buttons
	find_and_connect_buttons()
	
	# Make sure mouse is visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	# Play main menu music
	var audio_manager = get_node_or_null("AudioManager")
	if not audio_manager:
		audio_manager = get_node_or_null("../AudioManager")
	if audio_manager and audio_manager.has_method("play_main_menu_music"):
		audio_manager.play_main_menu_music()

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
		vbox.custom_minimum_size = Vector2(400, 400)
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
		print("ERROR [MainMenu]: VBoxContainer not found!")
		return
	
	print("DEBUG [MainMenu]: Searching for buttons in VBoxContainer...")
	print("DEBUG [MainMenu]: VBoxContainer has ", vbox.get_child_count(), " children")
	
	# Try to find buttons by common names
	for child in vbox.get_children():
		if child is Button:
			var button_name = child.name.to_lower()
			print("DEBUG [MainMenu]: Found button: ", child.name)
			
			# Set process mode for buttons
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			
			if "start" in button_name or "iniciar" in button_name or "jugar" in button_name or "play" in button_name:
				start_button = child
				# Disconnect any existing connections first
				if start_button.pressed.is_connected(_on_start_pressed):
					start_button.pressed.disconnect(_on_start_pressed)
				start_button.pressed.connect(_on_start_pressed)
				# Set button text if empty
				if start_button.text.is_empty():
					start_button.text = "Iniciar Juego"
				print("DEBUG [MainMenu]: Connected start_button: ", start_button.name)
			elif "settings" in button_name or "configuracion" in button_name or "opciones" in button_name:
				settings_button = child
				# Disconnect any existing connections first
				if settings_button.pressed.is_connected(_on_settings_pressed):
					settings_button.pressed.disconnect(_on_settings_pressed)
				settings_button.pressed.connect(_on_settings_pressed)
				# Set button text if empty
				if settings_button.text.is_empty():
					settings_button.text = "Configuración"
				print("DEBUG [MainMenu]: Connected settings_button: ", settings_button.name)
			elif "quit" in button_name or "salir" in button_name or "exit" in button_name:
				quit_button = child
				# Disconnect any existing connections first
				if quit_button.pressed.is_connected(_on_quit_pressed):
					quit_button.pressed.disconnect(_on_quit_pressed)
				quit_button.pressed.connect(_on_quit_pressed)
				# Set button text if empty
				if quit_button.text.is_empty():
					quit_button.text = "Salir"
				print("DEBUG [MainMenu]: Connected quit_button: ", quit_button.name)
	
	# Also try direct node paths as fallback
	if not start_button:
		start_button = get_node_or_null("VBoxContainer/StartButton")
		if not start_button:
			start_button = get_node_or_null("VBoxContainer/PlayButton")
		if start_button:
			start_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if start_button.pressed.is_connected(_on_start_pressed):
				start_button.pressed.disconnect(_on_start_pressed)
			start_button.pressed.connect(_on_start_pressed)
			print("DEBUG [MainMenu]: Connected start_button (fallback): ", start_button.name)
	
	if not settings_button:
		settings_button = get_node_or_null("VBoxContainer/SettingsButton")
		if settings_button:
			settings_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if settings_button.pressed.is_connected(_on_settings_pressed):
				settings_button.pressed.disconnect(_on_settings_pressed)
			settings_button.pressed.connect(_on_settings_pressed)
			print("DEBUG [MainMenu]: Connected settings_button (fallback): ", settings_button.name)
	
	if not quit_button:
		quit_button = get_node_or_null("VBoxContainer/QuitButton")
		if quit_button:
			quit_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if quit_button.pressed.is_connected(_on_quit_pressed):
				quit_button.pressed.disconnect(_on_quit_pressed)
			quit_button.pressed.connect(_on_quit_pressed)
			print("DEBUG [MainMenu]: Connected quit_button (fallback): ", quit_button.name)
	
	if not start_button:
		print("WARNING [MainMenu]: Start button not found!")
	if not settings_button:
		print("WARNING [MainMenu]: Settings button not found!")
	if not quit_button:
		print("WARNING [MainMenu]: Quit button not found!")

func _on_start_pressed() -> void:
	print("DEBUG [MainMenu]: Start button pressed. Loading game scene...")
	
	# Change scene to main game
	if ResourceLoader.exists(MAIN_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_SCENE_PATH)
	else:
		print("ERROR [MainMenu]: Main scene not found at: ", MAIN_SCENE_PATH)
		# Try alternative path
		var alt_path = "res://main.tscn"
		if ResourceLoader.exists(alt_path):
			get_tree().change_scene_to_file(alt_path)
		else:
			print("ERROR [MainMenu]: Main scene not found at alternative path either!")

func _on_settings_pressed() -> void:
	print("DEBUG [MainMenu]: Settings button pressed. Loading settings screen...")
	
	# Change scene to settings screen
	if ResourceLoader.exists(SETTINGS_SCENE_PATH):
		get_tree().change_scene_to_file(SETTINGS_SCENE_PATH)
	else:
		print("ERROR [MainMenu]: Settings scene not found at: ", SETTINGS_SCENE_PATH)
		# Try alternative path
		var alt_path = "res://scenes/settings_screen.tscn"
		if ResourceLoader.exists(alt_path):
			get_tree().change_scene_to_file(alt_path)
		else:
			print("ERROR [MainMenu]: Settings scene not found at alternative path either!")

func _on_quit_pressed() -> void:
	print("DEBUG [MainMenu]: Quit button pressed. Closing game...")
	
	# Close the game
	get_tree().quit()

