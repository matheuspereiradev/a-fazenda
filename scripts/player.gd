extends CharacterBody3D

@export var view: Node3D

@onready var animator = $"character-male-b2/AnimationPlayer"
@onready var start_position = global_transform.origin

@export var SPEED = 150
@export var JUMP_VELOCITY = 5

var gravity = 0
var movement_velocity:Vector3
var rotation_direct: float

func _physics_process(delta: float) -> void:
	handle_input(delta)
	apply_gravity(delta)
	jump(delta)
	handle_animations()
	var applied_velocity: Vector3
	
	applied_velocity = velocity.lerp(movement_velocity, delta * 10)
	applied_velocity.y = -gravity
	
	velocity = applied_velocity
	move_and_slide()

func apply_gravity(delta):
	if not is_on_floor():
		gravity += 20 * delta

func jump(delta):
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		gravity = -JUMP_VELOCITY
		
	if gravity > 0 and is_on_floor():
		gravity = 0

func handle_input(delta):
	var input:= Vector3.ZERO
	input.x = Input.get_axis("move_left", "move_right")
	input.z = Input.get_axis("move_up", "move_down")
	
	input = input.rotated(Vector3.UP, view.rotation.y).normalized()
	
	velocity = input * SPEED * delta
	
	if Vector2(velocity.z, velocity.x).length() > 0:
		rotation_direct = Vector2(velocity.z, velocity.x).angle()
		
	rotation.y = lerp_angle(rotation.y, rotation_direct, delta * 10)

func handle_animations():
	if is_on_floor():
		if abs(velocity.x) > 1 or abs(velocity.z) > 1:
			animator.play("walk", 0.3)
		else:
			animator.play("idle", 0.3)
	else:
		if gravity < 2: 
			animator.play("jump",0.3)
		else:
			animator.play("fall",0.3)

func respawn():
	transform.origin = start_position
