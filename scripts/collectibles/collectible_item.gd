extends Area3D

# Collectible Item
# Handles collection of items (coins and objects from Adventurers)

signal collected()

@export var points_value: int = 10
@export var item_type: String = "coin"  # "coin", "mug", "spellbook", etc.

var is_collected: bool = false
var score_manager: ScoreManager

func _ready():
	# Connect body entered signal
	body_entered.connect(_on_body_entered)
	
	# Find score manager in scene tree
	score_manager = get_node_or_null("/root/Main/ScoreManager")
	if not score_manager:
		score_manager = get_node_or_null("../../ScoreManager")
	
	# Agregar rotación continua a la moneda/objeto
	start_rotation_animation()

func _on_body_entered(body: Node3D) -> void:
	# Check if the body is the player
	if body.is_in_group("player") and not is_collected:
		collect()

func collect() -> void:
	if is_collected:
		return
	
	is_collected = true
	
	# Notify score manager
	if score_manager:
		score_manager.collect_item(points_value)
	
	# Emit signal
	collected.emit()
	
	# Play collection effect (visual/audio)
	play_collect_effect()
	
	# Remove from scene after a short delay
	await get_tree().create_timer(0.1).timeout
	queue_free()

func start_rotation_animation() -> void:
	# Crear tween para rotación continua
	var rotation_tween = create_tween()
	rotation_tween.set_loops()
	rotation_tween.tween_property(self, "rotation:y", rotation.y + TAU, 2.0)
	
	# Agregar movimiento flotante (bob)
	var bob_tween = create_tween()
	bob_tween.set_loops()
	bob_tween.tween_property(self, "position:y", position.y + 0.3, 1.0)
	bob_tween.tween_property(self, "position:y", position.y, 1.0)

func play_collect_effect() -> void:
	# Visual effect: scale up then fade out
	var tween = create_tween()
	tween.tween_property(self, "scale", scale * 1.5, 0.1)
	tween.tween_property(self, "scale", Vector3.ZERO, 0.1)
	
	# Play sound effect
	var audio_manager = get_node_or_null("/root/Main/AudioManager")
	if not audio_manager:
		audio_manager = get_node_or_null("../../AudioManager")
	if audio_manager and audio_manager.has_method("play_collect_sound"):
		audio_manager.play_collect_sound()
	
	# TODO: Add particle effect

