extends Node3D

# Maze Generator
# Creates a 20x20 maze with at least 2 paths to the goal
# Uses KayKit Prototype Bits assets for walls and floors
# Manual design - no matrices

@export var grid_size: Vector2i = Vector2i(20, 20)
@export var cell_size: float = 5.0  # Size of each cell in units
@export var wall_height: float = 4.0  # Altura de las paredes

# Asset paths
const WALL_PATH = "res://assets/environment/container.tscn"
const FLOOR_PATH = "res://assets/environment/Floor.gltf"
const FLOOR_DIRT_PATH = "res://assets/environment/Floor_Dirt.gltf"

# Fixed positions
var start_pos: Vector2i = Vector2i(2, 1)  # Spawn en (2,1) - espacio abierto garantizado
var goal_pos: Vector2i = Vector2i(17, 18)  # Exit en (17,18) - espacio abierto cerca del borde

# Collectible and enemy positions (will be set during generation)
var collectibles_positions: Array[Vector2i] = []
var enemy_positions: Dictionary = {}

# Preloaded scenes
var wall_scene: PackedScene
var floor_scene: PackedScene

func _ready():
	# Load assets
	load_assets()
	# Build maze manually (no matrix generation)
	build_maze()

func load_assets() -> void:
	# Try to load wall asset (GLTF files are imported as PackedScene in Godot)
	if ResourceLoader.exists(WALL_PATH):
		var resource = load(WALL_PATH)
		if resource != null and resource is PackedScene:
			wall_scene = resource
		else:
			print("Warning: No se pudo cargar Wall.gltf como PackedScene")
	else:
		print("Warning: Wall.gltf no encontrado en: ", WALL_PATH)
	
	# Try to load floor asset (prefer Floor_Dirt for variety)
	if ResourceLoader.exists(FLOOR_DIRT_PATH):
		var resource = load(FLOOR_DIRT_PATH)
		if resource != null and resource is PackedScene:
			floor_scene = resource
		else:
			print("Warning: No se pudo cargar Floor_Dirt.gltf como PackedScene")
	elif ResourceLoader.exists(FLOOR_PATH):
		var resource = load(FLOOR_PATH)
		if resource != null and resource is PackedScene:
			floor_scene = resource
		else:
			print("Warning: No se pudo cargar Floor.gltf como PackedScene")
	else:
		print("Warning: Floor assets no encontrados")

# Manual maze design - 20x20
# Based on MAZE_DESIGN_20x20.md
func build_maze() -> void:
	# Create large floor covering entire maze
	create_large_floor()
	
	# Build outer walls
	build_outer_walls()
	
	# Build inner walls manually (pattern from design)
	build_inner_walls()
	
	# Set collectible and enemy positions
	setup_positions()
	
	# Create goal reward at exit
	create_goal_reward()
	
	print("DEBUG: Manual maze built - 20x20")
	print("DEBUG: Start at: ", start_pos, ", Goal at: ", goal_pos)

func build_outer_walls() -> void:
	# Build perimeter walls
	# Top and bottom rows
	for x in range(grid_size.x):
		create_wall(Vector3(x * cell_size, 0, 0))  # Top
		create_wall(Vector3(x * cell_size, 0, (grid_size.y - 1) * cell_size))  # Bottom
	
	# Left and right columns
	for y in range(1, grid_size.y - 1):
		create_wall(Vector3(0, 0, y * cell_size))  # Left
		create_wall(Vector3((grid_size.x - 1) * cell_size, 0, y * cell_size))  # Right

func build_inner_walls() -> void:
	# Build inner walls based on design pattern
	# Create a pattern that allows at least 2 paths from start to exit
	# IMPORTANT: Ensure spawn (2,1) and exit (17,18) are in open spaces
	
	# Vertical walls - create columns with gaps for paths
	for x in range(3, grid_size.x - 1, 4):  # Every 4 cells starting at 3
		for y in range(1, grid_size.y - 1):
			# Skip cells to create paths (allow movement)
			# Ensure spawn area (y=1) and exit area (y=18) are open
			if not (y == 1 or y == 2 or y == 17 or y == 18):
				create_wall(Vector3(x * cell_size, 0, y * cell_size))
	
	# Additional vertical walls for complexity
	for x in [7, 11, 15]:
		for y in range(3, grid_size.y - 3):
			if y != 5 and y != 9 and y != 13:
				create_wall(Vector3(x * cell_size, 0, y * cell_size))
	
	# Horizontal walls - create rows with gaps
	for y in range(3, grid_size.y - 1, 3):  # Every 3 rows starting at 3
		for x in range(2, grid_size.x - 2):
			# Skip some cells to create paths
			# Ensure spawn area (x=2) and exit area (x=17) are open
			if x != 1 and x != 2 and x != 4 and x != 8 and x != 12 and x != 16 and x != 17:
				create_wall(Vector3(x * cell_size, 0, y * cell_size))
	
	# Additional horizontal barriers
	for y in [6, 9, 12, 15]:
		for x in range(2, grid_size.x - 2):
			# Ensure spawn and exit areas are open
			if x % 4 != 0 and x != 2 and x != 17:
				create_wall(Vector3(x * cell_size, 0, y * cell_size))

func setup_positions() -> void:
	# Set collectible positions (based on design)
	collectibles_positions = [
		Vector2i(4, 2), Vector2i(4, 4), Vector2i(4, 6),
		Vector2i(0, 8), Vector2i(19, 8),
		Vector2i(4, 10), Vector2i(4, 12), Vector2i(4, 14), Vector2i(4, 16)
	]
	
	# Set enemy positions
	enemy_positions = {
		"EN1": Vector2i(10, 5),
		"EN2": Vector2i(10, 13)
	}
	
	print("DEBUG: Collectibles: ", collectibles_positions.size())
	print("DEBUG: Enemies: ", enemy_positions.size())

func create_wall(pos: Vector3) -> void:
	var wall: StaticBody3D = StaticBody3D.new()
	var wall_instance: Node3D = null
	var actual_wall_size: Vector3 = Vector3(cell_size * 0.9, wall_height, cell_size * 0.9)
	
	# Use asset if available, otherwise create simple wall
	if wall_scene:
		wall_instance = wall_scene.instantiate()
		if wall_instance:
			wall.add_child(wall_instance)
			var scale_factor = Vector3(cell_size / 3.0, wall_height / 3.0, cell_size / 3.0)
			wall_instance.scale = scale_factor
			
			var mesh_node = find_mesh_instance(wall_instance)
			if mesh_node and mesh_node.mesh:
				var mesh = mesh_node.mesh
				var aabb = mesh.get_aabb()
				if aabb.size.length() > 0.01:
					actual_wall_size = aabb.size * scale_factor
					var scaled_aabb_bottom = (aabb.position.y * scale_factor.y)
					wall_instance.position.y = -scaled_aabb_bottom
				else:
					actual_wall_size = Vector3(cell_size, wall_height, cell_size) * scale_factor
					wall_instance.position.y = actual_wall_size.y / 2.0
			else:
				actual_wall_size = Vector3(cell_size, wall_height, cell_size) * scale_factor
				wall_instance.position.y = actual_wall_size.y / 2.0
		else:
			var mesh_instance = MeshInstance3D.new()
			var box_mesh = BoxMesh.new()
			box_mesh.size = Vector3(cell_size * 0.9, wall_height, cell_size * 0.9)
			mesh_instance.mesh = box_mesh
			wall.add_child(mesh_instance)
			actual_wall_size = Vector3(cell_size * 0.9, wall_height, cell_size * 0.9)
	else:
		var mesh_instance = MeshInstance3D.new()
		var box_mesh = BoxMesh.new()
		box_mesh.size = Vector3(cell_size * 0.9, wall_height, cell_size * 0.9)
		mesh_instance.mesh = box_mesh
		wall.add_child(mesh_instance)
		actual_wall_size = Vector3(cell_size * 0.9, wall_height, cell_size * 0.9)
	
	# Add collision
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = actual_wall_size
	collision.shape = box_shape
	collision.position = Vector3(0, actual_wall_size.y / 2.0, 0)
	wall.add_child(collision)
	
	wall.position = pos
	add_child(wall)

func create_large_floor() -> void:
	var total_size_x = grid_size.x * cell_size
	var total_size_z = grid_size.y * cell_size
	var center_x = (grid_size.x - 1) * cell_size / 2.0
	var center_z = (grid_size.y - 1) * cell_size / 2.0
	
	var floor_node = StaticBody3D.new()
	floor_node.name = "LargeFloor"
	
	var mesh_instance: MeshInstance3D = null
	
	if floor_scene:
		var floor_instance = floor_scene.instantiate()
		if floor_instance:
			floor_node.add_child(floor_instance)
			floor_instance.scale = Vector3(total_size_x / 3.0, 1.0, total_size_z / 3.0)
			# Find mesh instance for texture
			mesh_instance = find_mesh_instance(floor_instance)
		else:
			mesh_instance = MeshInstance3D.new()
			var box_mesh = BoxMesh.new()
			box_mesh.size = Vector3(total_size_x, 0.1, total_size_z)
			mesh_instance.mesh = box_mesh
			floor_node.add_child(mesh_instance)
	else:
		mesh_instance = MeshInstance3D.new()
		var box_mesh = BoxMesh.new()
		box_mesh.size = Vector3(total_size_x, 0.1, total_size_z)
		mesh_instance.mesh = box_mesh
		floor_node.add_child(mesh_instance)
	
	# Apply floor texture if available
	apply_floor_texture(mesh_instance, total_size_x, total_size_z)
	
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	var floor_height = 2.0
	box_shape.size = Vector3(total_size_x, floor_height, total_size_z)
	collision.shape = box_shape
	collision.position = Vector3(0, -floor_height / 2.0, 0)
	floor_node.add_child(collision)
	
	floor_node.position = Vector3(center_x, 0, center_z)
	add_child(floor_node)
	
	print("DEBUG: Large floor created - Size: ", total_size_x, "x", total_size_z)

func find_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	for child in node.get_children():
		var result = find_mesh_instance(child)
		if result:
			return result
	return null

func apply_floor_texture(mesh_instance: MeshInstance3D, size_x: float, size_z: float) -> void:
	if not mesh_instance:
		print("WARNING: Cannot apply floor texture - mesh_instance is null")
		return
	
	# Try to load floor texture from multiple possible paths
	var texture_paths = [
		"res://assets/textures/floor_texture.png",
		"res://assets/textures/floor_texture.jpg",
		"res://assets/textures/floor.png",
		"res://assets/textures/floor.jpg",
		"res://assets/textures/Floor.png",
		"res://assets/textures/Floor.jpg"
	]
	
	var floor_texture: Texture2D = null
	for path in texture_paths:
		if ResourceLoader.exists(path):
			var loaded = load(path)
			if loaded is Texture2D:
				floor_texture = loaded
				print("DEBUG: Floor texture loaded from: ", path)
				break
	
	if floor_texture:
		# Create material with texture
		var material = StandardMaterial3D.new()
		material.albedo_texture = floor_texture
		
		# Enable texture repeating (tiling) - Godot 4 way
		# In Godot 4, texture flags are set differently
		# We use the material's texture filter and repeat settings
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
		# Calculate UV scale to repeat texture
		# Ajusta estos valores según el tamaño de tu textura y qué tan repetida quieres que se vea
		# Valores más altos = textura más pequeña (más repeticiones)
		# Valores más bajos = textura más grande (menos repeticiones)
		var texture_scale = 10.0  # Ajusta este valor: 5.0 = más grande, 20.0 = más pequeña
		var uv_scale = max(size_x, size_z) / texture_scale
		material.uv1_scale = Vector3(uv_scale, 1, uv_scale)
		
		# Optional: Ajustar otros parámetros del material
		material.metallic = 0.0  # No metálico
		material.roughness = 0.8  # Un poco rugoso
		
		# Apply material to mesh
		mesh_instance.material_override = material
		print("DEBUG: Floor texture applied successfully with UV scale: ", uv_scale)
		
		# Note: Texture repeating is handled by the UV scale in the material
		# The texture will automatically repeat based on the uv1_scale value
	else:
		print("DEBUG: No floor texture found in any of the expected paths.")
		print("DEBUG: Place floor texture at: assets/textures/floor_texture.png")

func get_start_position() -> Vector3:
	return Vector3(start_pos.x * cell_size, 1, start_pos.y * cell_size)

func get_goal_position() -> Vector3:
	return Vector3(goal_pos.x * cell_size, 1, goal_pos.y * cell_size)

func is_wall(x: int, y: int) -> bool:
	# Check if position is a wall (simplified - check boundaries and known wall positions)
	if x < 0 or x >= grid_size.x or y < 0 or y >= grid_size.y:
		return true
	
	# Check outer walls
	if x == 0 or x == grid_size.x - 1 or y == 0 or y == grid_size.y - 1:
		return true
	
	# Ensure spawn and exit positions are always open
	if Vector2i(x, y) == start_pos or Vector2i(x, y) == goal_pos:
		return false
	
	# Check inner wall pattern (simplified check)
	# Vertical walls
	if x % 4 == 3 and x < grid_size.x - 1:
		if not (y == 1 or y == 2 or y == 17 or y == 18):
			return true
	
	# Additional vertical walls
	if x in [7, 11, 15] and y >= 3 and y < grid_size.y - 3:
		if y != 5 and y != 9 and y != 13:
			return true
	
	# Horizontal walls
	if y % 3 == 0 and y >= 3 and y < grid_size.y - 1:
		# Ensure spawn (x=2) and exit (x=17) areas are open
		if x != 1 and x != 2 and x != 4 and x != 8 and x != 12 and x != 16 and x != 17:
			return true
	
	# Additional horizontal barriers
	if y in [6, 9, 12, 15] and x >= 2 and x < grid_size.x - 2:
		# Ensure spawn and exit areas are open
		if x % 4 != 0 and x != 2 and x != 17:
			return true
	
	return false

func get_collectible_positions() -> Array[Vector2i]:
	return collectibles_positions.duplicate()

func get_enemy_positions() -> Dictionary:
	return enemy_positions

func get_cell_type(x: int, y: int) -> String:
	# Return cell type based on position
	if is_wall(x, y):
		return "#"
	if Vector2i(x, y) == start_pos:
		return "S"
	if Vector2i(x, y) == goal_pos:
		return "E"
	if Vector2i(x, y) in collectibles_positions:
		return "C"
	for enemy_pos in enemy_positions.values():
		if Vector2i(x, y) == enemy_pos:
			return "X"
	return "."

func create_goal_reward() -> void:
	var goal_pos_3d = get_goal_position()
	
	var goal_area = Area3D.new()
	goal_area.name = "GoalReward"
	goal_area.position = goal_pos_3d
	
	var collision = CollisionShape3D.new()
	var sphere_shape = SphereShape3D.new()
	sphere_shape.radius = 2.0
	collision.shape = sphere_shape
	goal_area.add_child(collision)
	
	var mesh_instance = MeshInstance3D.new()
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 2.0
	sphere_mesh.height = 4.0
	mesh_instance.mesh = sphere_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color.GOLD
	material.emission_enabled = true
	material.emission = Color.GOLD
	material.emission_energy_multiplier = 2.0
	sphere_mesh.material = material
	
	mesh_instance.position = Vector3(0, 1.0, 0)
	goal_area.add_child(mesh_instance)
	
	var goal_script = load("res://scripts/maze/goal_reward.gd")
	if goal_script:
		goal_area.set_script(goal_script)
	
	add_child(goal_area)
	print("DEBUG: Goal reward created at: ", goal_pos_3d)
