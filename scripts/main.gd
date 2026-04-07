extends CharacterBody3D

# Player movement constants
const GRAVITY = -20.0
const JUMP_FORCE = 8.0
const MOVE_SPEED = 10.0
const LANE_WIDTH = 4.0
const DUCK_HEIGHT = 1.0
const STAND_HEIGHT = 2.0

# Game states
enum State { RUNNING, JUMPING, DUCKING, DEAD }
var state = State.RUNNING

# References
var velocity = Vector3.ZERO
var target_lane = 0  # -1 = left, 0 = center, 1 = right
var is_ducking = false
var game_manager

func _ready() -> void:
	game_manager = get_node("../GameManager")

	# Set up collision shape
	var collision_shape = $CollisionShape
	if collision_shape:
		collision_shape.shape.size = Vector3(1, STAND_HEIGHT, 1)

func _physics_process(delta) -> void:
	if state == State.DEAD:
		return

	_handle_input()
	_apply_gravity(delta)
	_update_movement(delta)
	_update_animation_state()

	move_and_slide()

func _handle_input() -> void:
	# Jump input
	if Input.is_action_just_pressed("jump") and state != State.JUMPING:
		_Jump()

	# Duck input
	if Input.is_action_just_pressed("duck") and state == State.RUNNING:
		state = State.DUCKING
		is_ducking = true
		$CollisionShape.shape.size = Vector3(1, DUCK_HEIGHT, 1)
		position.y = DUCK_HEIGHT / 2

	if Input.is_action_just_released("duck") and state == State.DUCKING:
		state = State.RUNNING
		is_ducking = false
		$CollisionShape.shape.size = Vector3(1, STAND_HEIGHT, 1)
		position.y = STAND_HEIGHT / 2

	# Lane switching
	if Input.is_action_just_pressed("move_left") and target_lane > -1:
		target_lane -= 1
	elif Input.is_action_just_pressed("move_right") and target_lane < 1:
		target_lane += 1

func _Jump() -> void:
	state = State.JUMPING
	velocity.y = JUMP_FORCE

func _apply_gravity(delta) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

func _update_movement(delta) -> void:
	# Forward movement (constant speed)
	velocity.z = -MOVE_SPEED

	# Lane movement (smooth interpolation)
	var target_x = target_lane * LANE_WIDTH
	var current_x = position.x
	velocity.x = lerp(current_x, target_x, 0.1) - current_x

	# Keep player on ground when not jumping
	if is_on_floor() and state != State.JUMPING:
		velocity.y = 0

func _update_animation_state() -> void:
	match state:
		State.RUNNING:
			if is_on_floor():
				pass  # Running animation would go here
		State.JUMPING:
			pass  # Jumping animation would go here
		State.DUCKING:
			pass  # Ducking animation would go here
		State.DEAD:
			pass  # Death animation would go here

func _on_body_entered(body) -> void:
	if body.is_in_group("obstacles") and state != State.DEAD:
		_Die()

func _Die() -> void:
	state = State.DEAD
	velocity = Vector3.ZERO
	game_manager.GameOver()

	# Simple death effect - make player red temporarily
	var mesh_instance = $MeshInstance3D
	if mesh_instance:
		mesh_instance.material_override.albedo = Color(1, 0, 0)

func restart_game() -> void:
	state = State.RUNNING
	position = Vector3(0, STAND_HEIGHT/2, 0)
	target_lane = 0
	is_ducking = false
	$CollisionShape.shape.size = Vector3(1, STAND_HEIGHT, 1)
	position.y = STAND_HEIGHT / 2

	# Reset player color
	var mesh_instance = $MeshInstance3D
	if mesh_instance:
		mesh_instance.material_override = null