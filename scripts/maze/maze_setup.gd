extends Node

# Maze Setup Helper
# Helps position player, enemies, and collectibles in the maze

@export var collectible_scene: PackedScene
@export var total_collectibles: int = 10
@export var total_enemies: int = 2
@export var enemy_height_offset: float = 0.0  # Offset adicional para ajustar altura de enemigos (puede ser negativo o positivo)

var maze_generator: Node3D
var collectibles_container: Node3D
var enemies_container: Node3D

func _ready():
	# Find maze generator
	maze_generator = get_node_or_null("../MazeGenerator")
	if not maze_generator:
		maze_generator = get_node_or_null("/root/Main/MazeGenerator")
	
	# Find containers
	collectibles_container = get_node_or_null("../Collectibles")
	if not collectibles_container:
		collectibles_container = get_node_or_null("/root/Main/Collectibles")
	
	enemies_container = get_node_or_null("../Enemies")
	if not enemies_container:
		enemies_container = get_node_or_null("/root/Main/Enemies")
	
	# Wait for maze to generate
	await get_tree().process_frame
	setup_maze_objects()

func setup_maze_objects() -> void:
	if not maze_generator or not maze_generator.has_method("get_start_position"):
		print("Maze generator not found or doesn't have required methods")
		return
	
	# Position player at start
	position_player()
	
	# Place collectibles
	place_collectibles()
	
	# Position enemies
	position_enemies()

func position_player() -> void:
	var player = get_node_or_null("../Player")
	if not player:
		player = get_node_or_null("/root/Main/Player")
	
	if player and maze_generator.has_method("get_start_position"):
		var start_pos = maze_generator.get_start_position()
		# Asegurar que el player esté sobre el suelo
		start_pos.y = 1.0
		player.global_position = start_pos
		print("Player positioned at: ", start_pos)

func place_collectibles() -> void:
	if not collectibles_container:
		print("Collectibles container not found")
		return
	
	# Get collectible scene if not set
	if not collectible_scene:
		collectible_scene = load("res://scenes/collectible.tscn") as PackedScene
	
	if not collectible_scene:
		print("Could not load collectible scene")
		return
	
	# Get collectible positions from maze generator (if available)
	var collectible_positions = []
	if maze_generator.has_method("get_collectible_positions"):
		collectible_positions = maze_generator.get_collectible_positions()
	else:
		# Fallback: use positions from example
		collectible_positions = [
			Vector2i(3, 1), Vector2i(12, 2), Vector2i(18, 2),
			Vector2i(8, 4), Vector2i(14, 5), Vector2i(20, 5),
			Vector2i(5, 7), Vector2i(15, 7), Vector2i(22, 8),
			Vector2i(4, 10), Vector2i(11, 11), Vector2i(17, 11),
			Vector2i(6, 14), Vector2i(13, 15)
		]
	
	# Collectibles are already extracted from MAZE_LAYOUT in generate_maze()
	# No need to scan again - the positions are already in collectible_positions
	
	# Place collectibles at specified positions
	var placed = 0
	for pos_2d in collectible_positions:
		if placed >= total_collectibles:
			break
		
		# Check if it's an open space
		if maze_generator.has_method("is_wall") and not maze_generator.is_wall(pos_2d.x, pos_2d.y):
			var pos = Vector3(pos_2d.x * maze_generator.cell_size, 1.0, pos_2d.y * maze_generator.cell_size)
			
			# Create collectible
			var collectible = collectible_scene.instantiate()
			
			# IMPORTANT: Add to tree BEFORE setting global_position
			collectibles_container.add_child(collectible)
			
			# Now we can safely set global_position
			collectible.global_position = pos
			
			placed += 1
	
	print("Placed ", placed, " collectibles")

func position_enemies() -> void:
	if not enemies_container:
		print("ERROR: Enemies container not found")
		return
	
	# Limpiar enemigos existentes sin waypoints (pueden ser de corridas anteriores)
	print("DEBUG: Cleaning up existing enemies without waypoints...")
	for child in enemies_container.get_children():
		if child.is_in_group("enemies"):
			# Verificar si tiene waypoints
			if child.has_method("get_waypoints"):
				var wp = child.get_waypoints()
				if wp == null or wp.is_empty():
					print("DEBUG: Removing enemy without waypoints: ", child.name)
					child.queue_free()
			elif "waypoints" in child:
				if child.waypoints == null or child.waypoints.is_empty():
					print("DEBUG: Removing enemy without waypoints: ", child.name)
					child.queue_free()
			else:
				# Si no tiene forma de verificar waypoints, asumir que no los tiene
				print("DEBUG: Removing enemy (cannot verify waypoints): ", child.name)
				child.queue_free()
	
	# Esperar un frame para que se eliminen los enemigos
	await get_tree().process_frame
	
	# Get enemy scene - intentar diferentes rutas posibles
	var enemy_scene = load("res://scenes/Enemy.tscn") as PackedScene
	if not enemy_scene:
		enemy_scene = load("res://scenes/enemy.tscn") as PackedScene
	if not enemy_scene:
		print("ERROR: Could not load enemy scene from res://scenes/Enemy.tscn or res://scenes/enemy.tscn")
		print("Creating enemy programmatically...")
		# Crear enemigo programáticamente si la escena no existe
		create_enemies_programmatically()
		return
	
	print("Enemy scene loaded successfully")
	
	# Enemy model assets to use - intentar diferentes rutas posibles
	var enemy_assets = [
		"res://assets/characters/Knight.glb",
		"res://assets/characters/Rogue.glb",
		"res://assets/characters/Mage.glb",
		"res://assets/enemies/Knight.glb",
		"res://assets/enemies/Rogue.glb",
		"res://assets/enemies/Mage.glb"
	]
	
	# Get enemy positions from maze generator (if available)
	var enemy_positions_dict = {}
	if maze_generator.has_method("get_enemy_positions"):
		enemy_positions_dict = maze_generator.get_enemy_positions()
	else:
		# Fallback: use positions from example
		enemy_positions_dict = {
			"EN1": Vector2i(8, 12),
			"EN2": Vector2i(18, 22)
		}
	
	# Place enemies at specified positions
	var placed = 0
	for enemy_name in enemy_positions_dict.keys():
		if placed >= total_enemies:
			break
		
		var pos_2d = enemy_positions_dict[enemy_name]
		
		# Validar que la posición esté en un espacio abierto
		if not maze_generator.has_method("is_wall"):
			print("ERROR: maze_generator doesn't have is_wall method")
			break
		
		# Verificar que las coordenadas estén dentro del rango válido PRIMERO
		if pos_2d.x < 1 or pos_2d.x >= maze_generator.grid_size.x - 1:
			print("WARNING: Enemy position ", enemy_name, " X out of range: ", pos_2d.x)
			continue
		if pos_2d.y < 1 or pos_2d.y >= maze_generator.grid_size.y - 1:
			print("WARNING: Enemy position ", enemy_name, " Y out of range: ", pos_2d.y)
			continue
		
		# Verificar que la posición esté en un espacio abierto
		if maze_generator.is_wall(pos_2d.x, pos_2d.y):
			print("WARNING: Enemy position ", enemy_name, " is in a wall at: ", pos_2d)
			continue
		
		# Find a good position for enemy - usar rango más seguro
		var x = pos_2d.x
		var y = pos_2d.y
		
		# Verificar que NO sea una pared (ya verificado arriba, pero por seguridad)
		if maze_generator.is_wall(x, y):
			print("WARNING: Enemy position ", enemy_name, " is in a wall (double check)")
			continue  # Skip if it's a wall
		
		# Verificar que haya al menos un espacio abierto adyacente para patrullaje
		var has_adjacent_open = false
		var adjacent_dirs = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for dir in adjacent_dirs:
			var adj_x = x + dir.x
			var adj_y = y + dir.y
			if adj_x >= 1 and adj_x < maze_generator.grid_size.x - 1 and \
			   adj_y >= 1 and adj_y < maze_generator.grid_size.y - 1:
				if not maze_generator.is_wall(adj_x, adj_y):
					has_adjacent_open = true
					break
		
		if not has_adjacent_open:
			continue  # Skip if no adjacent open spaces for patrolling
		
		var pos = Vector3(x * maze_generator.cell_size, 1.0, y * maze_generator.cell_size)
		
		# Create enemy
		var enemy = enemy_scene.instantiate()
		if not enemy:
			print("ERROR: Failed to instantiate enemy scene")
			continue
		
		# IMPORTANTE: Agregar al árbol ANTES de calcular altura y waypoints
		enemy.name = "Enemy_" + str(placed)
		enemies_container.add_child(enemy)
		
		# Esperar un frame para que el nodo esté completamente en el árbol
		await get_tree().process_frame
		
		# Verificar que el nodo esté en el árbol antes de usar global_position
		if not enemy.is_inside_tree():
			print("ERROR: Enemy not in tree after add_child and await!")
			enemy.queue_free()
			continue
		
		# Calcular altura correcta basándome en el CollisionShape3D
		var correct_y = calculate_enemy_ground_height(enemy)
		# Aplicar offset adicional si es necesario (ajustable en el inspector)
		correct_y += enemy_height_offset
		pos.y = correct_y
		
		# Calcular waypoints DESPUÉS de calcular la altura correcta
		print("DEBUG: Calculating waypoints for enemy at cell (", x, ", ", y, ") with height ", correct_y, " (offset: ", enemy_height_offset, ")")
		var waypoints: Array[Vector3] = []
		waypoints = calculate_patrol_waypoints(pos, maze_generator)
		print("DEBUG: Calculated ", waypoints.size(), " waypoints: ", waypoints)
		
		if waypoints.size() == 0:
			print("WARNING: No waypoints calculated for enemy at (", x, ", ", y, "), skipping...")
			enemy.queue_free()
			continue
		
		# Ahora sí podemos usar global_position
		enemy.global_position = pos
		print("DEBUG: Enemy ", placed, " global_position set to: ", enemy.global_position, " (calculated ground height: ", correct_y, ", offset: ", enemy_height_offset, ")")
		
		# Verificar que el modelo del enemigo sea visible
		ensure_enemy_visible(enemy)
		
		# Intentar cargar y asignar modelo de enemigo si no tiene uno visible
		if not has_visible_model(enemy):
			setup_enemy_model(enemy, enemy_assets[placed % enemy_assets.size()])
		
		# Configurar waypoints en el enemigo (ahora que está en el árbol)
		if enemy.has_method("set_waypoints"):
			print("DEBUG: Calling set_waypoints with ", waypoints.size(), " waypoints")
			enemy.set_waypoints(waypoints)
			
			# Verificar que los waypoints se configuraron correctamente
			if enemy.has_method("get_waypoints"):
				var configured_waypoints = enemy.get_waypoints()
				print("DEBUG: Enemy ", placed, " waypoints after set: ", configured_waypoints.size() if configured_waypoints else 0)
			else:
				# Intentar acceder directamente a la variable waypoints si existe
				if "waypoints" in enemy:
					var wp_count = enemy.waypoints.size() if enemy.waypoints else 0
					print("DEBUG: Enemy ", placed, " waypoints count: ", wp_count)
			
			print("SUCCESS: Enemy ", placed, " configured with ", waypoints.size(), " waypoints at positions: ", waypoints)
		else:
			print("ERROR: Enemy does not have set_waypoints method!")
		
		print("Enemy ", placed, " placed at: ", pos)
		placed += 1
	
	if placed < total_enemies:
		print("WARNING: Only placed ", placed, " enemies out of ", total_enemies, " requested")
	else:
		print("SUCCESS: Placed all ", placed, " enemies")

func setup_enemy_model(enemy: Node, asset_path: String) -> void:
	# Intentar cargar el modelo del enemigo - probar diferentes rutas
	var actual_path = asset_path
	if not ResourceLoader.exists(actual_path):
		# Intentar con .gltf en lugar de .glb
		actual_path = asset_path.replace(".glb", ".gltf")
		if not ResourceLoader.exists(actual_path):
			# Intentar sin extensión
			actual_path = asset_path.get_base_dir() + "/" + asset_path.get_file().get_basename()
			if not ResourceLoader.exists(actual_path):
				print("WARNING: Enemy asset not found at any path. Tried: ", asset_path)
				# Crear un modelo simple como fallback
				create_simple_enemy_model(enemy)
				return
	
	var asset = load(actual_path) as PackedScene
	if not asset:
		# Intentar cargar como Resource directamente
		var resource = load(actual_path)
		if resource:
			asset = resource as PackedScene
		
		if not asset:
			print("WARNING: Could not load enemy asset as PackedScene: ", actual_path)
			create_simple_enemy_model(enemy)
			return
	
	# Buscar o crear nodo para el modelo
	var model_node = enemy.get_node_or_null("Model")
	if not model_node:
		# Buscar cualquier MeshInstance3D existente
		model_node = find_mesh_instance(enemy)
	
	if model_node:
		# Reemplazar modelo existente
		var old_children = []
		for child in model_node.get_children():
			old_children.append(child)
		for child in old_children:
			child.queue_free()
		
		var new_model = asset.instantiate()
		if new_model:
			# Asegurar tamaño visible - los modelos de KayKit son pequeños, escalar a tamaño visible
			# El player usa Barbarian que es del mismo tamaño, así que usar escala similar
			new_model.scale = Vector3(1.0, 1.0, 1.0)  # Tamaño normal (los .glb ya vienen en escala correcta)
			
			# Asegurar que el modelo esté posicionado correctamente
			if new_model is Node3D:
				new_model.position = Vector3.ZERO
			
			model_node.add_child(new_model)
			print("Enemy model loaded: ", asset_path, " with scale: ", new_model.scale)
	else:
		# Crear nuevo nodo para el modelo
		model_node = Node3D.new()
		model_node.name = "Model"
		enemy.add_child(model_node)
		
		var new_model = asset.instantiate()
		if new_model:
			new_model.scale = Vector3(1.0, 1.0, 1.0)
			model_node.add_child(new_model)
			print("Enemy model created and loaded: ", asset_path)

func find_mesh_instance(node: Node) -> Node:
	if node is MeshInstance3D:
		return node
	for child in node.get_children():
		var result = find_mesh_instance(child)
		if result:
			return result
	return null

func ensure_enemy_visible(enemy: Node) -> void:
	# Buscar todos los modelos en el enemigo y asegurar que sean visibles
	var models = find_all_mesh_instances(enemy)
	for model in models:
		if model is Node3D:
			# Asegurar que la escala sea al menos 1.0 para que sea visible
			if model.scale.length() < 0.8:
				model.scale = Vector3(1.0, 1.0, 1.0)
				print("Adjusted enemy model scale to 1.0 for visibility")
			# Asegurar que esté posicionado correctamente
			if model.position.y < 0:
				model.position.y = 0

func has_visible_model(enemy: Node) -> bool:
	# Verificar si el enemigo ya tiene un modelo visible
	var models = find_all_mesh_instances(enemy)
	return models.size() > 0

func find_all_mesh_instances(node: Node) -> Array:
	var result = []
	if node is MeshInstance3D:
		result.append(node)
	for child in node.get_children():
		result.append_array(find_all_mesh_instances(child))
	return result

func calculate_enemy_ground_height(enemy: CharacterBody3D) -> float:
	# Calcular la altura correcta para que el enemigo esté al nivel del suelo
	# El suelo está en Y=0, así que necesitamos posicionar el enemigo para que su CollisionShape3D toque el suelo
	
	var collision = enemy.get_node_or_null("CollisionShape3D")
	if not collision:
		# Si no hay CollisionShape3D, usar altura por defecto
		print("DEBUG: No CollisionShape3D found, using default height 1.0")
		return 1.0
	
	# Obtener el shape y calcular su altura
	var shape = collision.shape
	if not shape:
		print("DEBUG: No shape in CollisionShape3D, using default height 1.0")
		return 1.0
	
	# Obtener transform del CollisionShape3D
	# Usar transform para obtener posición y escala correctas
	var collision_transform = collision.transform
	var collision_local_y = collision_transform.origin.y
	
	# Obtener escala del transform (magnitud del vector Y de la base)
	var collision_scale_y = collision_transform.basis.y.length()
	if collision_scale_y < 0.01:  # Si es muy pequeño, usar scale.y
		collision_scale_y = abs(collision.scale.y) if collision.scale.y != 0.0 else 1.0
	
	# Obtener escala del CharacterBody3D
	var enemy_scale_y = enemy.scale.y if enemy.scale.y != 0.0 else 1.0
	
	var shape_height = 0.0
	
	# Obtener la altura del shape según su tipo
	if shape is CapsuleShape3D:
		shape_height = shape.height
	elif shape is CylinderShape3D:
		shape_height = shape.height
	elif shape is BoxShape3D:
		shape_height = shape.size.y
	else:
		# Shape desconocido, usar altura por defecto
		print("DEBUG: Unknown shape type, using default height 1.0")
		return 1.0
	
	# Calcular altura efectiva del shape con todas las escalas
	var effective_height = shape_height * collision_scale_y * enemy_scale_y
	
	# Calcular la posición Y del punto más bajo del CollisionShape3D en coordenadas locales del enemigo
	# El CollisionShape3D está centrado en collision_local_y
	# El punto más bajo está en: collision_local_y - (effective_height / 2)
	var bottom_local_y = collision_local_y - (effective_height / 2.0)
	
	# Para que el punto más bajo del CollisionShape3D esté en Y=0 (suelo global),
	# el CharacterBody3D debe estar en: enemy_y = -bottom_local_y
	var ground_height = -bottom_local_y
	
	# Asegurar que sea positivo y razonable
	if ground_height < 0.1 or ground_height > 5.0:
		print("DEBUG: Calculated height out of range (", ground_height, "), using default 1.0")
		return 1.0
	
	print("DEBUG: Enemy collision calculation:")
	print("  - Shape height: ", shape_height)
	print("  - Collision local Y: ", collision_local_y)
	print("  - Collision scale Y: ", collision_scale_y)
	print("  - Enemy scale Y: ", enemy_scale_y)
	print("  - Effective height: ", effective_height)
	print("  - Bottom local Y: ", bottom_local_y)
	print("  - Calculated ground height: ", ground_height)
	
	return ground_height

func create_simple_enemy_model(enemy: Node) -> void:
	# Crear un modelo simple visible como fallback
	var mesh_instance = MeshInstance3D.new()
	var capsule_mesh = CapsuleMesh.new()
	capsule_mesh.height = 2.0  # Altura igual al player
	capsule_mesh.radius = 0.5
	mesh_instance.mesh = capsule_mesh
	
	# Material rojo para que sea visible
	var material = StandardMaterial3D.new()
	material.albedo_color = Color.RED
	mesh_instance.material_override = material
	
	# Asegurar posición y escala correctas
	mesh_instance.position = Vector3(0, 0, 0)
	mesh_instance.scale = Vector3(1.0, 1.0, 1.0)
	mesh_instance.name = "Model"
	enemy.add_child(mesh_instance)
	print("Created simple enemy model (red capsule) as fallback at position: ", mesh_instance.position)

func calculate_patrol_waypoints(start_pos: Vector3, maze_gen: Node3D) -> Array[Vector3]:
	# Calcular waypoints de patrullaje asegurando que estén en espacios abiertos
	var waypoints: Array[Vector3] = []
	var cell_size = maze_gen.cell_size
	
	# Guardar la altura Y del start_pos para usar en todos los waypoints
	var waypoint_height = start_pos.y
	
	# Waypoint 1: Posición inicial (ya validada)
	waypoints.append(start_pos)
	
	# Calcular celda inicial
	var start_cell_x = int(round(start_pos.x / cell_size))
	var start_cell_z = int(round(start_pos.z / cell_size))
	
	# Asegurar que las coordenadas estén en rango válido
	start_cell_x = clamp(start_cell_x, 1, maze_gen.grid_size.x - 2)
	start_cell_z = clamp(start_cell_z, 1, maze_gen.grid_size.y - 2)
	
	# Buscar waypoints cercanos en espacios abiertos (hasta 2 celdas de distancia)
	var directions = [
		Vector2i(1, 0),   # Derecha
		Vector2i(0, 1),   # Adelante (Z positivo)
		Vector2i(-1, 0),  # Izquierda
		Vector2i(0, -1)   # Atrás (Z negativo)
	]
	
	# Buscar waypoints en las 4 direcciones principales
	for dir in directions:
		if waypoints.size() >= 4:  # Máximo 4 waypoints
			break
		
		# Intentar diferentes distancias (1 o 2 celdas)
		for dist in [1, 2]:
			var cell_x = start_cell_x + (dir.x * dist)
			var cell_z = start_cell_z + (dir.y * dist)
			
			# Validar que esté dentro del laberinto
			if cell_x < 1 or cell_x >= maze_gen.grid_size.x - 1:
				continue
			if cell_z < 1 or cell_z >= maze_gen.grid_size.y - 1:
				continue
			
			# Verificar que no sea una pared
			if not maze_gen.has_method("is_wall"):
				break
			
			if maze_gen.is_wall(cell_x, cell_z):
				continue
			
			# Agregar waypoint válido (usar la misma altura que el start_pos)
			var wp_pos = Vector3(cell_x * cell_size, waypoint_height, cell_z * cell_size)
			waypoints.append(wp_pos)
			break  # Encontramos un waypoint en esta dirección, pasar a la siguiente
	
	# Si no encontramos suficientes waypoints, intentar diagonales
	if waypoints.size() < 3:
		var diagonal_dirs = [
			Vector2i(1, 1),   # Diagonal derecha-adelante
			Vector2i(-1, 1),  # Diagonal izquierda-adelante
			Vector2i(1, -1),  # Diagonal derecha-atrás
			Vector2i(-1, -1)  # Diagonal izquierda-atrás
		]
		
		for dir in diagonal_dirs:
			if waypoints.size() >= 4:
				break
			
			var cell_x = start_cell_x + dir.x
			var cell_z = start_cell_z + dir.y
			
			if cell_x < 1 or cell_x >= maze_gen.grid_size.x - 1:
				continue
			if cell_z < 1 or cell_z >= maze_gen.grid_size.y - 1:
				continue
			
			if maze_gen.is_wall(cell_x, cell_z):
				continue
			
			var wp_pos = Vector3(cell_x * cell_size, waypoint_height, cell_z * cell_size)
			waypoints.append(wp_pos)
	
	# Asegurar al menos 2 waypoints (posición inicial + al menos uno más)
	if waypoints.size() < 2:
		# Si solo tenemos la posición inicial, buscar cualquier espacio abierto cercano
		for radius in range(1, 4):
			for dx in range(-radius, radius + 1):
				for dz in range(-radius, radius + 1):
					if dx == 0 and dz == 0:
						continue
					
					var cell_x = start_cell_x + dx
					var cell_z = start_cell_z + dz
					
					if cell_x < 1 or cell_x >= maze_gen.grid_size.x - 1:
						continue
					if cell_z < 1 or cell_z >= maze_gen.grid_size.y - 1:
						continue
					
					if maze_gen.is_wall(cell_x, cell_z):
						continue
					
					var wp_pos = Vector3(cell_x * cell_size, waypoint_height, cell_z * cell_size)
					waypoints.append(wp_pos)
					
					if waypoints.size() >= 3:
						break
				
				if waypoints.size() >= 3:
					break
			
			if waypoints.size() >= 2:
				break
	
	# Si aún no tenemos suficientes, al menos tener la posición inicial
	if waypoints.size() < 1:
		waypoints = [start_pos]
		print("WARNING: Could not find valid waypoints, using only start position")
	
	return waypoints

func create_enemies_programmatically() -> void:
	# Crear enemigos completamente programáticamente si no hay escena
	print("Creating enemies programmatically...")
	
	var placed = 0
	var attempts = 0
	var max_attempts = 100
	
	while placed < total_enemies and attempts < max_attempts:
		attempts += 1
		
		var x = randi_range(2, maze_generator.grid_size.x - 3)
		var y = randi_range(2, maze_generator.grid_size.y - 3)
		
		# Validar posición (misma lógica que position_enemies)
		if x < 1 or x >= maze_generator.grid_size.x - 1:
			continue
		if y < 1 or y >= maze_generator.grid_size.y - 1:
			continue
		
		if not maze_generator.has_method("is_wall") or maze_generator.is_wall(x, y):
			continue
		
		# Verificar que haya espacio adyacente abierto
		var has_adjacent_open = false
		var adjacent_dirs = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for dir in adjacent_dirs:
			var adj_x = x + dir.x
			var adj_y = y + dir.y
			if adj_x >= 1 and adj_x < maze_generator.grid_size.x - 1 and \
			   adj_y >= 1 and adj_y < maze_generator.grid_size.y - 1:
				if not maze_generator.is_wall(adj_x, adj_y):
					has_adjacent_open = true
					break
		
		if not has_adjacent_open:
			continue
		
		var pos = Vector3(x * maze_generator.cell_size, 1.0, y * maze_generator.cell_size)
		
		# Crear CharacterBody3D para el enemigo
		var enemy = CharacterBody3D.new()
		enemy.name = "Enemy_" + str(placed)
		
		# Agregar script
		var script = load("res://scripts/enemies/enemy_patrol.gd")
		if script:
			enemy.set_script(script)
		
		# Crear CollisionShape3D
		var collision = CollisionShape3D.new()
		var capsule_shape = CapsuleShape3D.new()
		capsule_shape.height = 2.0
		capsule_shape.radius = 0.5
		collision.shape = capsule_shape
		enemy.add_child(collision)
		
		# Crear modelo simple visible
		create_simple_enemy_model(enemy)
		
		# IMPORTANTE: Agregar al árbol ANTES de configurar posición y waypoints
		enemies_container.add_child(enemy)
		await get_tree().process_frame
		
		# Calcular altura correcta basándome en el CollisionShape3D
		var correct_y = calculate_enemy_ground_height(enemy)
		# Aplicar offset adicional si es necesario
		correct_y += enemy_height_offset
		pos.y = correct_y
		
		# Ahora configurar posición
		enemy.global_position = pos
		
		# Calcular waypoints usando la función mejorada (con altura correcta)
		var waypoints = calculate_patrol_waypoints(pos, maze_generator)
		
		# Configurar waypoints
		if enemy.has_method("set_waypoints") and waypoints.size() > 0:
			enemy.set_waypoints(waypoints)
			print("Programmatically created enemy ", placed, " at: ", pos, " with ", waypoints.size(), " waypoints")
		else:
			print("WARNING: Programmatically created enemy ", placed, " has no valid waypoints!")
		
		placed += 1
	
	if placed < total_enemies:
		print("WARNING: Only created ", placed, " enemies programmatically out of ", total_enemies)

