extends Node3D


@onready var hurt_area: Area3D = $hurt_area
@onready var trap_spikes: AnimationPlayer = $"sprike/trap-spikes/AnimationPlayer"

var active = true

func _on_timer_timeout() -> void:
	active = not active
	hurt_area.set_deferred("monitorable", active)
	if active:
		trap_spikes.play("show")
	else:
		trap_spikes.play("hide")
