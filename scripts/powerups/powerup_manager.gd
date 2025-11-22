extends Area3D

# Power-up Manager
# Handles power-ups like speed boost and invincibility

enum PowerUpType {
	SPEED_BOOST,
	INVINCIBILITY
}

@export var powerup_type: PowerUpType = PowerUpType.SPEED_BOOST
@export var duration: float = 5.0
@export var speed_multiplier: float = 1.5  # For speed boost

signal powerup_collected(type: PowerUpType)

var is_collected: bool = false
var player: CharacterBody3D

func _ready():
	body_entered.connect(_on_body_entered)
	# Add visual effect (rotation animation)
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "rotation:y", rotation.y + TAU, 2.0)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not is_collected:
		collect(body)

func collect(body: Node3D) -> void:
	if is_collected:
		return
	
	is_collected = true
	player = body
	
	# Apply power-up effect
	match powerup_type:
		PowerUpType.SPEED_BOOST:
			apply_speed_boost()
		PowerUpType.INVINCIBILITY:
			apply_invincibility()
	
	powerup_collected.emit(powerup_type)
	
	# Visual effect
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3.ZERO, 0.2)
	await tween.finished
	queue_free()

func apply_speed_boost() -> void:
	if player and player.has_method("set_speed_multiplier"):
		player.set_speed_multiplier(speed_multiplier)
		await get_tree().create_timer(duration).timeout
		if player and player.has_method("set_speed_multiplier"):
			player.set_speed_multiplier(1.0)

func apply_invincibility() -> void:
	if player:
		player.add_to_group("invincible")
		# Visual effect: make player flash
		var tween = create_tween()
		tween.set_loops(int(duration * 2))
		if player.get_node_or_null("Model"):
			var model = player.get_node("Model")
			tween.tween_property(model, "modulate:a", 0.5, 0.25)
			tween.tween_property(model, "modulate:a", 1.0, 0.25)
		
		await get_tree().create_timer(duration).timeout
		if player:
			player.remove_from_group("invincible")


