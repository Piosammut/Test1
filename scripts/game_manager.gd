extends Node

# Game constants
const SPAWN_INTERVAL = 1.5  # Seconds between obstacle spawns
const OBSTACLE_SPEED = 15.0
const SCENE_SIZE = 50.0

# References
var player
var obstacles_container
var score_label
var spawn_timer = 0
var score = 0
var game_active = true

func _ready() -> void:
	player = get_node("../Player")
	obstacles_container = get_node("../Obstacles")
	score_label = get_node("../UI/ScoreLabel")
	randomize()

func _process(delta) -> void:
	if not game_active:
		return

	_spawn_obstacles(delta)
	_update_score(delta)
	_move_obstacles(delta)
	_cleanup_obstacles()

func _spawn_obstacles(delta) -> void:
	spawn_timer += delta
	if spawn_timer >= SPAWN_INTERVAL:
		spawn_timer = 0
		_SpawnObstacle()

func _SpawnObstacle() -> void:
	var obstacle_type = randi() % 3  # 0=wall, 1=low_block, 2=high_block
	var lane = randi() % 3 - 1  # -1, 0, or 1
	var z_position = SCENE_SIZE / 2

	var obstacle = _CreateObstacle(obstacle_type, lane, z_position)
	obstacles_container.add_child(obstacle)

func _CreateObstacle(type, lane, z_pos) -> Node3D:
	var obstacle = Node3D.new()
	obstacle.name = "Obstacle"
	obstacle.position = Vector3(lane * 4, 0, z_pos)
	obstacle.add_to_group("obstacles")

	var collision_shape = CollisionShape3D.new()
	obstacle.add_child(collision_shape)

	match type:
		0:  # Wall obstacle (full height)
			var mesh = MeshInstance3D.new()
			mesh.mesh = BoxMesh.new()
			mesh.mesh.size = Vector3(3, 4, 1)
			obstacle.add_child(mesh)

			var material = StandardMaterial3D.new()
			material.albedo_color = Color(1, 0, 0)  # Red
			mesh.material_override = material

			collision_shape.shape = BoxShape3D.new()
			collision_shape.shape.size = Vector3(3, 4, 1)

		1:  # Low block (can jump over)
			var mesh = MeshInstance3D.new()
			mesh.mesh = BoxMesh.new()
			mesh.mesh.size = Vector3(3, 1, 1)
			obstacle.add_child(mesh)

			var material = StandardMaterial3D.new()
			material.albedo_color = Color(1, 0, 0)  # Red
			mesh.material_override = material

			collision_shape.shape = BoxShape3D.new()
			collision_shape.shape.size = Vector3(3, 1, 1)
			obstacle.position.y = 0.5  # Half height off ground

		2:  # High block (must duck under)
			var mesh = MeshInstance3D.new()
			mesh.mesh = BoxMesh.new()
			mesh.mesh.size = Vector3(3, 3, 1)
			obstacle.add_child(mesh)

			var material = StandardMaterial3D.new()
			material.albedo_color = Color(1, 0, 0)  # Red
			mesh.material_override = material

			collision_shape.shape = BoxShape3D.new()
			collision_shape.shape.size = Vector3(3, 3, 1)
			obstacle.position.y = 1.5  # Centered vertically

	return obstacle

func _move_obstacles(delta) -> void:
	for child in obstacles_container.get_children():
		if child is Node3D:
			child.position.z -= OBSTACLE_SPEED * delta

func _cleanup_obstacles() -> void:
	for child in obstacles_container.get_children():
		if child is Node3D and child.position.z < -SCENE_SIZE / 2:
			child.queue_free()

func _update_score(delta) -> void:
	score += delta * 10  # Increase score over time
	score_label.text = "Score: %d" % int(score)

func GameOver() -> void:
	game_active = false
	score_label.text = "Game Over! Score: %d\nPress R to Restart" % int(score)

func _on_input_event(viewport, event, shape_idx) -> void:
	if event is InputEventKey and event.pressed and event.keycode == Key.R and not game_active:
		_RestartGame()

func _RestartGame() -> void:
	player.restart_game()

	# Clear existing obstacles
	for child in obstacles_container.get_children():
		child.queue_free()

	score = 0
	game_active = true
	score_label.text = "Score: 0"