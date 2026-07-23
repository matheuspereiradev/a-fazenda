extends Node3D

@onready var trap_spikes_large: AnimationPlayer = $"trap-spikes-large/AnimationPlayer"

@onready var area_espinhos: Area3D = $"trap-spikes-large2/trap-spikes-large/area_espinhos"
var active = false

func _on_timer_timeout() -> void:
	trap_spikes_large.play("show-hide")
	active = not active
	area_espinhos.set_deferred("monitorable", active)
	print("aa")

	
