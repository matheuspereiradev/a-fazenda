extends StaticBody3D

@onready var character_female_animation: AnimationPlayer = $"character-female-c2/AnimationPlayer"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var anim = character_female_animation.get_animation("idle") 
	anim.loop_mode = Animation.LOOP_LINEAR
	character_female_animation.play("idle")
