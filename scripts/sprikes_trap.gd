extends Node3D

var active = false
@onready var trap_spikes_large: AnimationPlayer = $"trap-spikes-large/AnimationPlayer"

func _on_timer_timeout() -> void:

	trap_spikes_large.play("show-hide")
	active = not active
	#area_espinhos.set_deferred("monitorable", active)
