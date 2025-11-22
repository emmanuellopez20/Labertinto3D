extends Control

# Settings Screen
# Displays game controls and information

@onready var back_button: Button = null  # Will be found dynamically

const MAIN_MENU_SCENE_PATH = "res://scenes/ui/main_menu.tscn"

func _ready():
	# Set process mode to always process
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Center the Control on screen
	setup_layout()
	
	# Find and connect buttons
	find_and_connect_buttons()
	
	# Make sure mouse is visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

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
		vbox.custom_minimum_size = Vector2(600, 700)
		# Center alignment for children
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		# Center all labels and set text alignment
		for child in vbox.get_children():
			if child is Label:
				child.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				child.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			elif child is VBoxContainer:
				# If there's a nested VBoxContainer for controls list
				for subchild in child.get_children():
					if subchild is Label:
						subchild.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
						subchild.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func find_and_connect_buttons() -> void:
	var vbox = get_node_or_null("VBoxContainer")
	if not vbox:
		print("ERROR [SettingsScreen]: VBoxContainer not found!")
		return
	
	print("DEBUG [SettingsScreen]: Searching for buttons in VBoxContainer...")
	
	# Try to find buttons by common names
	for child in vbox.get_children():
		if child is Button:
			var button_name = child.name.to_lower()
			print("DEBUG [SettingsScreen]: Found button: ", child.name)
			
			# Set process mode for buttons
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			
			if "back" in button_name or "volver" in button_name or "return" in button_name or "menu" in button_name:
				back_button = child
				# Disconnect any existing connections first
				if back_button.pressed.is_connected(_on_back_pressed):
					back_button.pressed.disconnect(_on_back_pressed)
				back_button.pressed.connect(_on_back_pressed)
				# Set button text if empty
				if back_button.text.is_empty():
					back_button.text = "Volver al Menú"
				print("DEBUG [SettingsScreen]: Connected back_button: ", back_button.name)
	
	# Also try direct node paths as fallback
	if not back_button:
		back_button = get_node_or_null("VBoxContainer/BackButton")
		if not back_button:
			back_button = get_node_or_null("VBoxContainer/ReturnButton")
		if back_button:
			back_button.process_mode = Node.PROCESS_MODE_ALWAYS
			if back_button.pressed.is_connected(_on_back_pressed):
				back_button.pressed.disconnect(_on_back_pressed)
			back_button.pressed.connect(_on_back_pressed)
			print("DEBUG [SettingsScreen]: Connected back_button (fallback): ", back_button.name)
	
	if not back_button:
		print("WARNING [SettingsScreen]: Back button not found!")

func _on_back_pressed() -> void:
	print("DEBUG [SettingsScreen]: Back button pressed. Returning to main menu...")
	
	# Change scene to main menu
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
	else:
		print("ERROR [SettingsScreen]: Main menu scene not found at: ", MAIN_MENU_SCENE_PATH)
		# Try alternative path
		var alt_path = "res://scenes/main_menu.tscn"
		if ResourceLoader.exists(alt_path):
			get_tree().change_scene_to_file(alt_path)
		else:
			print("ERROR [SettingsScreen]: Main menu scene not found at alternative path either!")

