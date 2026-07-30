extends CharacterBody3D

## Inimigo com movimentação autônoma: patrulha aleatória ao redor do ponto
## onde ele nasceu (spawn_position), usando NavigationAgent3D.
## Requer uma cena com NavigationRegion3D + NavigationMesh já "baked".

@export var speed: float = 4.0
@export var gravity: float = 9.8
@export var rotation_speed: float = 8.0
@export var wait_time_at_point: float = 1.5

## Raio máximo (em metros) ao redor do ponto de nascimento que o inimigo
## pode explorar durante a patrulha.
@export var patrol_radius: float = 6.0

## Quantas tentativas fazer para achar um ponto válido na NavigationMesh
## antes de desistir naquele ciclo.
@export var max_point_attempts: int = 10

@onready var nav_agent: NavigationAgent3D = $nav_agent
@onready var wait_timer: Timer = $WaitTimer


var spawn_position: Vector3
var is_waiting: bool = false


func _ready() -> void:
	# Guarda a posição inicial (nascimento) como centro da patrulha
	spawn_position = global_position

	# Configura o timer de espera entre pontos, caso não exista na cena
	if not wait_timer:
		wait_timer = Timer.new()
		wait_timer.one_shot = true
		add_child(wait_timer)
	if not wait_timer.timeout.is_connected(_on_wait_timer_timeout):
		wait_timer.timeout.connect(_on_wait_timer_timeout)

	# Aguarda um frame para garantir que a NavigationMesh já está pronta
	call_deferred("_pick_new_patrol_point")


func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if is_waiting:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	if nav_agent.is_navigation_finished():
		_start_waiting()
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	var next_path_position: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = (next_path_position - global_position)
	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	_rotate_towards_direction(direction, delta)

	move_and_slide()


func _rotate_towards_direction(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.001:
		return

	var target_angle: float = atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)


func _start_waiting() -> void:
	is_waiting = true
	wait_timer.start(wait_time_at_point)


func _on_wait_timer_timeout() -> void:
	is_waiting = false
	_pick_new_patrol_point()


## Sorteia um ponto aleatório dentro do raio de patrulha (a partir do
## spawn_position) e valida na NavigationMesh usando o NavigationServer3D,
## para garantir que o ponto é alcançável.
func _pick_new_patrol_point() -> void:
	var nav_map: RID = nav_agent.get_navigation_map()
	var chosen_point: Vector3 = spawn_position

	for attempt in range(max_point_attempts):
		var random_angle: float = randf() * TAU
		var random_distance: float = randf() * patrol_radius
		var offset: Vector3 = Vector3(
			cos(random_angle) * random_distance,
			0.0,
			sin(random_angle) * random_distance
		)
		var candidate: Vector3 = spawn_position + offset

		# Projeta o ponto candidato na NavigationMesh mais próxima
		var closest_point: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, candidate)

		# Confere se o ponto projetado ainda está dentro do raio permitido
		if closest_point.distance_to(spawn_position) <= patrol_radius:
			chosen_point = closest_point
			break

	nav_agent.target_position = chosen_point
