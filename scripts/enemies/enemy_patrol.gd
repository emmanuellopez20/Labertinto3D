extends CharacterBody3D

# Enemy Patrol Script
# Handles enemy patrolling between waypoints and collision detection with player

@export var patrol_speed: float = 2.0
@export var waypoint_reach_distance: float = 0.5
@export var wait_time_at_waypoint: float = 1.0

var waypoints: Array[Vector3] = []
var current_waypoint_index: int = 0
var is_waiting: bool = false
var wait_timer: float = 0.0
var lives_manager: LivesManager

# Area3D for detecting player collision
var detection_area: Area3D
var last_damage_time: float = 0.0
var damage_cooldown: float = 1.0  # Cooldown entre daños para evitar spam

# Detección de atascamiento (stuck detection)
var last_position: Vector3 = Vector3.ZERO
var stuck_timer: float = 0.0
var stuck_threshold: float = 3.0  # Segundos sin movimiento antes de considerar atascado
var stuck_distance: float = 0.2  # Distancia mínima para considerar movimiento
var consecutive_collisions: int = 0
var max_consecutive_collisions: int = 5  # Aumentar umbral para evitar saltos prematuros
var waypoint_skip_count: int = 0  # Contador de waypoints saltados en esta ronda
var max_waypoint_skips: int = 8  # Máximo de waypoints que se pueden saltar antes de detenerse
var last_waypoint_skip_time: float = 0.0
var waypoint_skip_cooldown: float = 1.0  # Cooldown entre saltos de waypoint

func _ready():
	# Add to enemies group
	add_to_group("enemies")
	
	# Setup detection area (must be done in _ready, not _init)
	setup_detection_area()
	
	# Find lives manager
	lives_manager = get_node_or_null("/root/Main/LivesManager")
	if not lives_manager:
		lives_manager = get_node_or_null("../../LivesManager")
	
	# Initialize waypoints if not set (wait for setup)
	# Waypoints should be set by maze_setup or manually in editor
	
	# Debug: Verificar que el enemigo esté configurado correctamente
	print("Enemy initialized at: ", global_position)
	print("Enemy has detection area: ", detection_area != null)
	
	# Verificar que el modelo sea visible
	var models = find_all_mesh_instances(self)
	print("Enemy has ", models.size(), " mesh instances")
	for i in range(models.size()):
		var model = models[i]
		if model is Node3D:
			print("  Model ", i, ": scale=", model.scale, ", position=", model.position, ", visible=", model.visible)
	
	# Asegurar que el enemigo esté a la altura correcta
	# Calcular altura correcta basándome en el CollisionShape3D
	var correct_height = calculate_ground_height()
	if correct_height > 0:
		# Solo ajustar si la altura actual está muy fuera de rango
		if abs(global_position.y - correct_height) > 0.5:
			print("WARNING: Enemy Y position is ", global_position.y, ", adjusting to calculated height ", correct_height)
			global_position.y = correct_height

func calculate_ground_height() -> float:
	# Calcular altura correcta para que el CollisionShape3D toque el suelo
	var collision = get_node_or_null("CollisionShape3D")
	if not collision:
		return 0.0  # Retornar 0 para indicar que no se puede calcular
	
	var shape = collision.shape
	if not shape:
		return 0.0
	
	# Obtener transform del CollisionShape3D
	var collision_transform = collision.transform
	var collision_local_y = collision_transform.origin.y
	var collision_scale_y = collision_transform.basis.y.length()
	if collision_scale_y < 0.01:
		collision_scale_y = abs(collision.scale.y) if collision.scale.y != 0.0 else 1.0
	
	var enemy_scale_y = scale.y if scale.y != 0.0 else 1.0
	
	var shape_height = 0.0
	if shape is CapsuleShape3D:
		shape_height = shape.height
	elif shape is CylinderShape3D:
		shape_height = shape.height
	elif shape is BoxShape3D:
		shape_height = shape.size.y
	else:
		return 0.0
	
	var effective_height = shape_height * collision_scale_y * enemy_scale_y
	var bottom_local_y = collision_local_y - (effective_height / 2.0)
	var ground_height = -bottom_local_y
	
	return ground_height if ground_height > 0.1 and ground_height < 5.0 else 0.0

func find_all_mesh_instances(node: Node) -> Array:
	var result = []
	if node is MeshInstance3D:
		result.append(node)
	for child in node.get_children():
		result.append_array(find_all_mesh_instances(child))
	return result

func setup_detection_area() -> void:
	# Try to get existing detection area (check both possible names)
	detection_area = get_node_or_null("DetectionArea")
	if not detection_area:
		detection_area = get_node_or_null("Detection Area")
	
	if not detection_area:
		# Create detection area if it doesn't exist
		detection_area = Area3D.new()
		detection_area.name = "DetectionArea"
		add_child(detection_area)
	
	# Connect signal
	if detection_area and not detection_area.body_entered.is_connected(_on_player_detected):
		detection_area.body_entered.connect(_on_player_detected)
	
	# Ensure collision shape exists
	if detection_area:
		var collision = detection_area.get_node_or_null("CollisionShape3D")
		if not collision:
			collision = CollisionShape3D.new()
			var sphere_shape = SphereShape3D.new()
			sphere_shape.radius = 1.5  # Detection radius
			collision.shape = sphere_shape
			detection_area.add_child(collision)

func _physics_process(delta: float) -> void:
	# Aplicar gravedad
	var gravity = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if velocity.y < 0:
			velocity.y = 0
	
	# Manejar espera en waypoint
	if is_waiting:
		wait_timer -= delta
		if wait_timer <= 0:
			is_waiting = false
			# Move to next waypoint
			current_waypoint_index = (current_waypoint_index + 1) % waypoints.size()
			# Reset stuck detection al cambiar de waypoint
			reset_stuck_detection()
		move_and_slide()
		return
	
	# Si no hay waypoints, no moverse
	if waypoints.is_empty():
		velocity.x = 0
		velocity.z = 0
		move_and_slide()
		# Debug más frecuente para identificar el problema
		if Engine.get_process_frames() % 180 == 0:  # Cada ~3 segundos a 60fps
			print("ERROR [enemy_patrol]: Enemy at ", global_position, " has no waypoints! (waypoints array is empty)")
			print("DEBUG [enemy_patrol]: Enemy name: ", name)
			print("DEBUG [enemy_patrol]: Enemy is_inside_tree: ", is_inside_tree())
		return
	
	# Get current target waypoint
	if current_waypoint_index >= waypoints.size():
		current_waypoint_index = 0
		print("DEBUG [enemy_patrol]: Waypoint index out of range, resetting to 0")
	
	var target_waypoint := waypoints[current_waypoint_index]
	
	# Calcular dirección al waypoint (solo horizontal)
	var direction := (target_waypoint - global_position)
	direction.y = 0  # Keep movement on horizontal plane
	var distance = direction.length()
	
	# Detectar si está atascado (stuck detection)
	detect_stuck(delta)
	
	# Debug periódico del patrullaje
	if Engine.get_process_frames() % 300 == 0:  # Cada ~5 segundos
		print("DEBUG [enemy_patrol]: Enemy ", name, " patrolling - waypoint ", current_waypoint_index, "/", waypoints.size())
		print("DEBUG [enemy_patrol]: Current pos: ", global_position, " Target: ", target_waypoint, " Distance: ", distance)
		print("DEBUG [enemy_patrol]: Velocity: ", velocity, " Is waiting: ", is_waiting)
		print("DEBUG [enemy_patrol]: Stuck timer: ", stuck_timer, " Consecutive collisions: ", consecutive_collisions)
	
	if distance > waypoint_reach_distance:
		# Normalizar dirección solo si hay distancia
		direction = direction.normalized()
		
		# Verificar colisiones DESPUÉS de move_and_slide (se verifica en el siguiente frame)
		# Por ahora, solo intentar moverse hacia el waypoint
		
		# Move towards waypoint
		velocity.x = direction.x * patrol_speed
		velocity.z = direction.z * patrol_speed
		
		# Rotate to face movement direction
		if direction.length() > 0.1:
			var look_target = global_position + direction
			look_target.y = global_position.y  # Mantener altura
			look_at(look_target, Vector3.UP)
	else:
		# Llegó al waypoint, detenerse
		velocity.x = 0
		velocity.z = 0
		reset_stuck_detection()  # Reset al llegar al waypoint
		
		# Iniciar espera
		if not is_waiting:
			is_waiting = true
			wait_timer = wait_time_at_waypoint
	
	# Guardar posición antes de mover
	var position_before = global_position
	
	# Move the enemy
	move_and_slide()
	
	# Calcular movimiento real después de move_and_slide
	var position_after = global_position
	var actual_movement = Vector2(position_after.x - position_before.x, position_after.z - position_before.z).length()
	
	# Verificar colisiones DESPUÉS de move_and_slide
	var collision_count = get_slide_collision_count()
	
	# Solo considerar colisión problemática si:
	# 1. Hay colisión con pared
	# 2. Y el enemigo no se movió mucho (está realmente atascado, no solo rozando una pared)
	if collision_count > 0 and actual_movement < 0.1:
		# Verificar si la colisión es con una pared (StaticBody3D)
		var is_wall_collision = false
		for i in range(collision_count):
			var collision = get_slide_collision(i)
			if collision:
				var collider = collision.get_collider()
				if collider is StaticBody3D:
					is_wall_collision = true
					break
		
		# Solo contar colisiones con paredes cuando realmente está atascado
		if is_wall_collision:
			consecutive_collisions += 1
		else:
			# Reset si no es colisión con pared
			if consecutive_collisions > 0:
				consecutive_collisions = 0
	else:
		# Si se movió bien o no hay colisión, reset contadores
		if actual_movement > 0.1:  # Se movió significativamente
			consecutive_collisions = 0
			waypoint_skip_count = 0  # Reset contador de saltos si se mueve libremente
		elif collision_count == 0:
			# No hay colisión, reset
			if consecutive_collisions > 0:
				consecutive_collisions = 0
	
	# Verificar si debe saltar waypoint por colisiones (con cooldown y límite)
	var current_time = Time.get_ticks_msec() / 1000.0
	if consecutive_collisions >= max_consecutive_collisions:
		if current_time - last_waypoint_skip_time >= waypoint_skip_cooldown:
			if waypoint_skip_count < max_waypoint_skips:
				print("DEBUG [enemy_patrol]: Too many wall collisions (", consecutive_collisions, "), actual movement: ", actual_movement, ", skipping waypoint ", current_waypoint_index)
				skip_current_waypoint()
				last_waypoint_skip_time = current_time
				# NO resetear consecutive_collisions aquí, se resetea cuando se mueve
			else:
				# Si ha saltado demasiados waypoints, detenerse y esperar
				print("DEBUG [enemy_patrol]: Too many waypoints skipped (", waypoint_skip_count, "), enemy stopping and waiting")
				velocity.x = 0
				velocity.z = 0
				is_waiting = true
				wait_timer = 5.0  # Esperar 5 segundos antes de intentar de nuevo
				waypoint_skip_count = 0
				consecutive_collisions = 0
				reset_stuck_detection()
	
	# Guardar posición actual para detección de atascamiento (después de move_and_slide)
	last_position = global_position

func _on_player_detected(body: Node3D) -> void:
	# Check if body is the player
	if not body.is_in_group("player"):
		return
	
	# Check if player is invincible (power-up active)
	if body.is_in_group("invincible"):
		return
	
	# Cooldown para evitar daño múltiple muy rápido
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_damage_time < damage_cooldown:
		return
	
	# Player detected, lose a life
	if lives_manager:
		lives_manager.lose_life()
		last_damage_time = current_time
		print("Player hit! Lives remaining: ", lives_manager.get_current_lives())
		
		# Play damage sound
		var audio_manager = get_node_or_null("/root/Main/AudioManager")
		if not audio_manager:
			audio_manager = get_node_or_null("../../AudioManager")
		if audio_manager and audio_manager.has_method("play_damage_sound"):
			audio_manager.play_damage_sound()
	
	# Push player back slightly
	if body is CharacterBody3D:
		var push_direction := (body.global_position - global_position).normalized()
		push_direction.y = 0  # Solo empujar horizontalmente
		body.velocity += push_direction * 5.0

func detect_stuck(delta: float) -> void:
	# Verificar si el enemigo se ha movido
	var horizontal_movement = Vector2(global_position.x - last_position.x, global_position.z - last_position.z)
	var moved_distance = horizontal_movement.length()
	
	# Si no se ha movido lo suficiente y está intentando moverse
	if moved_distance < stuck_distance and velocity.length() > 0.1:
		stuck_timer += delta
		
		# Si está atascado por demasiado tiempo, saltar al siguiente waypoint
		if stuck_timer >= stuck_threshold:
			print("DEBUG [enemy_patrol]: Enemy ", name, " is stuck, skipping waypoint ", current_waypoint_index)
			skip_current_waypoint()
	else:
		# Reset timer si se está moviendo
		if stuck_timer > 0:
			stuck_timer = 0

func skip_current_waypoint() -> void:
	# Saltar al siguiente waypoint
	var previous_index = current_waypoint_index
	current_waypoint_index = (current_waypoint_index + 1) % waypoints.size()
	waypoint_skip_count += 1
	
	# Reset solo el timer de stuck, mantener colisiones para evitar saltos rápidos
	stuck_timer = 0.0
	# NO resetear consecutive_collisions aquí, se resetea cuando se mueve libremente
	
	print("DEBUG [enemy_patrol]: Skipped from waypoint ", previous_index, " to waypoint ", current_waypoint_index, " (skip count: ", waypoint_skip_count, ")")

func reset_stuck_detection() -> void:
	stuck_timer = 0.0
	consecutive_collisions = 0
	waypoint_skip_count = 0  # Reset contador de saltos
	last_position = global_position

func set_waypoints(new_waypoints: Array[Vector3]) -> void:
	print("DEBUG [enemy_patrol]: set_waypoints called with ", new_waypoints.size(), " waypoints")
	
	if new_waypoints.is_empty():
		print("ERROR [enemy_patrol]: Enemy received empty waypoints array!")
		return
	
	waypoints = new_waypoints.duplicate()  # Crear copia para evitar problemas de referencia
	current_waypoint_index = 0
	is_waiting = false
	wait_timer = 0.0
	reset_stuck_detection()  # Reset detección de atascamiento
	
	print("DEBUG [enemy_patrol]: Enemy waypoints set: ", waypoints.size(), " waypoints")
	print("DEBUG [enemy_patrol]: Waypoint positions: ", waypoints)
	print("DEBUG [enemy_patrol]: Enemy current position: ", global_position)
	print("DEBUG [enemy_patrol]: Enemy is_inside_tree: ", is_inside_tree())
	
	# Verificar que los waypoints estén a la altura correcta
	for i in range(waypoints.size()):
		if waypoints[i].y < 0.5 or waypoints[i].y > 2.0:
			waypoints[i].y = 1.0  # Asegurar altura correcta
			print("DEBUG [enemy_patrol]: Adjusted waypoint ", i, " Y position to 1.0")
	
	# Calcular distancia al primer waypoint
	if waypoints.size() > 0:
		var dist_to_first = (waypoints[0] - global_position).length()
		print("DEBUG [enemy_patrol]: Distance to first waypoint: ", dist_to_first)

