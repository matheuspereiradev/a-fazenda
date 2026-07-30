extends CharacterBody3D

@export var view: Node3D

@onready var animator = $"character-male-b2/AnimationPlayer"
@onready var start_position = global_transform.origin

@export var SPEED = 150
@export var JUMP_VELOCITY = 5

var gravity = 0
var movement_velocity:Vector3
var rotation_direct: float
var is_knockback := false

func _physics_process(delta: float) -> void:
	if !is_knockback:
		handle_input(delta)
		
	apply_gravity(delta)
	jump()
	handle_animations()
	var applied_velocity: Vector3
	
	applied_velocity = velocity.lerp(movement_velocity, delta * 10)
	applied_velocity.y = -gravity
	
	velocity = applied_velocity
	move_and_slide()

func apply_gravity(delta):
	if not is_on_floor():
		gravity += 20 * delta

func jump():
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

func knockback(impact: Vector3, force: Vector3):
	force.y = abs(force.y)
	velocity = force.limit_length(15.0)
	is_knockback = true
	await get_tree().create_timer(0.3).timeout
	is_knockback = false

func _on_area_3d_body_entered(body: Node3D) -> void:
	pass #handle_collision(body)

func _on_area_3d_area_entered(area: Area3D) -> void:
	handle_collision(area)

func handle_collision(damage: Node3D):
	var body_collision = (damage.global_position - global_position)
	var force = -body_collision
	force *= 10.0
	gravity = -5
	knockback(body_collision, force)
