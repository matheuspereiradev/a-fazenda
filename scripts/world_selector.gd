extends Control

@onready var btn_world_1: TextureButton = $GridContainer/btn_world_1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	btn_world_1.pressed.connect(_on_phase_button_pressed.bind(1))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_phase_button_pressed(phase_id: int):
	EventBus.phase_selected.emit(phase_id)
