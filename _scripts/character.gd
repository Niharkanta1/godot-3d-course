extends CharacterBody3D

const JUMP_VELOCITY = 4.5

@export_category("Movement")
@export var _walking_speed: float = 1
@export var _running_speed: float = 2
@export var _acceleration: float = 2
@export var _deceleration: float = 4
@export var _rotation_speed: float = PI * 2

@onready var _animation: AnimationTree = $AnimationTree
@onready var _rig: Node3D = $Rig_Medium
@onready var _state_machine: AnimationNodeStateMachinePlayback = _animation["parameters/playback"]

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var _direction: Vector3
var _xz_velocity: Vector3
var _angle_difference: float
var _movement_speed: float = _walking_speed

func move(direction: Vector3):
	_direction = direction

func _physics_process(delta: float) -> void:
	# If player has movement input, face that direction
	if _direction:
		_angle_difference = wrapf(atan2(_direction.x, _direction.z) - _rig.rotation.y, -PI, PI)
		_rig.rotation.y += sign(_angle_difference) * clamp( _rotation_speed * delta, 0,  abs(_angle_difference))
		
	
	# Copy character's x, z values 
	_xz_velocity = Vector3(velocity.x, 0, velocity.z)
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Apply movement input to xz velocity
	if _direction:
		# Accelerate
		if _direction.dot(velocity) >= 0:
			_xz_velocity = _xz_velocity.move_toward(_direction * _movement_speed, _acceleration * delta)
		# Turn around
		else:
			_xz_velocity = _xz_velocity.move_toward(_direction * _movement_speed, _deceleration * delta)
	# Deceleration
	else:
		_xz_velocity = _xz_velocity.move_toward(Vector3.ZERO, _deceleration * delta)
	
	_animation.set("parameters/Locomotion/blend_position", _xz_velocity.length() / _running_speed)
	
	# Apply adjusted velocity to the character
	velocity.x = _xz_velocity.x
	velocity.z = _xz_velocity.z

	move_and_slide()

func walk() -> void:
	_movement_speed = _walking_speed

func run() -> void:
	_movement_speed = _running_speed

func jump() -> void:
	if is_on_floor():
		_state_machine.travel("Jump_Start")

func apply_jump_velocity() -> void:
	velocity.y = JUMP_VELOCITY
