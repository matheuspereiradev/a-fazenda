extends Node3D

@onready var camera: Camera3D = $camera_pivot/Camera
@onready var rocket_animation_player: AnimationPlayer = $rocket/AnimationPlayer
@onready var player: CharacterBody3D = $player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_entry()
	player.JUMP_VELOCITY = 7
	player.SPEED = 200


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func animation_entry():
	player.visible = false
	rocket_animation_player.play("go_down")
	await rocket_animation_player.animation_finished
	player.visible = true
	camera.make_current()
