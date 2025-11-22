extends CanvasLayer

# Game UI Script
# Displays collectibles count, lives, and score during gameplay

@onready var collectibles_label: Label = $VBoxContainer/CollectiblesLabel
@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var lives_label: Label = $VBoxContainer/LivesLabel

var score_manager: ScoreManager
var lives_manager: LivesManager

func _ready():
	# Find managers (try different paths)
	score_manager = get_node_or_null("/root/Main/ScoreManager")
	if not score_manager:
		score_manager = get_node_or_null("../ScoreManager")
	
	lives_manager = get_node_or_null("/root/Main/LivesManager")
	if not lives_manager:
		lives_manager = get_node_or_null("../LivesManager")
	
	# Connect signals
	if score_manager:
		if not score_manager.collectible_collected.is_connected(_on_collectible_collected):
			score_manager.collectible_collected.connect(_on_collectible_collected)
		if not score_manager.score_changed.is_connected(_on_score_changed):
			score_manager.score_changed.connect(_on_score_changed)
	
	if lives_manager:
		if not lives_manager.lives_changed.is_connected(_on_lives_changed):
			lives_manager.lives_changed.connect(_on_lives_changed)
	
	# Initialize display
	update_display()

func update_display() -> void:
	if score_manager:
		var collected = score_manager.get_collectibles_collected()
		var total = score_manager.get_total_collectibles()
		collectibles_label.text = "Objetos: %d / %d" % [collected, total]
		score_label.text = "Puntuación: %d" % score_manager.get_current_score()
	
	if lives_manager:
		lives_label.text = "Vidas: %d" % lives_manager.get_current_lives()

func _on_collectible_collected(current: int, total: int) -> void:
	collectibles_label.text = "Objetos: %d / %d" % [current, total]

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Puntuación: %d" % new_score

func _on_lives_changed(current_lives: int) -> void:
	lives_label.text = "Vidas: %d" % current_lives
