extends Node3D

@onready var control_rocket: Control = $control_rocket
@onready var rocket_animation_player: AnimationPlayer = $area_rocket/rocket/AnimationPlayer
@onready var camera: Camera3D = $camera_pivot/Camera
@onready var camera_rocket: Camera3D = $area_rocket/camera_rocket
@onready var player: CharacterBody3D = $player
@onready var world_selector: Control = $WorldSelector

const WORLD_1 = preload("uid://bno8uux7the7a")


func _ready() -> void:
	EventBus.phase_selected.connect(go_to_level)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	handle_input(delta)

func handle_input(delta):
	
	if Input.is_action_just_pressed("open_map"):
		world_selector.visible = !world_selector.visible


func _on_area_rocket_body_entered(body: Node3D) -> void:
	control_rocket.visible = true



func _on_area_rocket_body_exited(body: Node3D) -> void:
	control_rocket.visible = false
	
func go_to_level(level:int):
	if Global.player_unblocked_level <= level:
		match level:
			1:
				load_phase(WORLD_1)
			2:
				print("dois")
			"idle":
				print("parado")
			_:
				print("nenhum dos casos acima (default)")

func load_phase (phase:PackedScene):
	if phase != null: 
		world_selector.visible = false
		player.visible = false
		camera_rocket.make_current()
		rocket_animation_player.play("go_up")
		await rocket_animation_player.animation_finished
		await get_tree().create_timer(1).timeout
		get_tree().change_scene_to_packed(phase)
