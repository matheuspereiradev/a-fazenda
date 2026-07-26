extends Node3D


var active = false
@onready var trap_spikes_large: AnimationPlayer = $"StaticBody3D/trap-spikes-large/AnimationPlayer"
@onready var sprike_area: Area3D = $sprike_area

func _ready() -> void:
	trap_spikes_large.play("hide")

func _on_sprike_area_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		if not active:
			active = true
			sprike_area.set_deferred("monitorable", true)
			trap_spikes_large.play("show")
