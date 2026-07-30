extends CharacterBody3D

const CHASE_RANGE: float = 5.0
const ATTACK_RANGE: float = 1.5

@export var speed: float = 4.0
@export var gravity: float = 9.8
@export var rotation_speed: float = 8.0
@export var wait_time_at_point: float = 1.5

@export var patrol_radius: float = 6.0

@export var max_point_attempts: int = 10

@onready var nav_agent: NavigationAgent3D = $nav_agent
@onready var wait_timer: Timer = $WaitTimer
@onready var character_ooli: AnimationPlayer = $"character-ooli/AnimationPlayer"


enum State { PATROL, CHASE }

var spawn_position: Vector3
var is_waiting: bool = false
var current_state: State = State.PATROL

## Selecione aqui o alvo (ex: o Player) diretamente no Inspector,
## arrastando o nó CharacterBody3D da árvore da cena.
@export var target: CharacterBody3D = null


func _ready() -> void:
	spawn_position = global_position

	# Configura o timer de espera entre pontos, caso não exista na cena
	if not wait_timer:
		wait_timer = Timer.new()
		wait_timer.one_shot = true
		add_child(wait_timer)
	if not wait_timer.timeout.is_connected(_on_wait_timer_timeout):
		wait_timer.timeout.connect(_on_wait_timer_timeout)

	# O mapa de navegação só fica pronto para consulta após sincronizar
	# no servidor de física. O sinal 'map_changed' dispara para QUALQUER
	# mapa que sincronize, então usamos um loop para garantir que é
	# especificamente o NOSSO mapa (nav_map) que já terminou a sincronização.
	var nav_map: RID = nav_agent.get_navigation_map()
	while NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		await NavigationServer3D.map_changed

	_pick_new_patrol_point()


func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	_update_state()

	if current_state == State.CHASE:
		_process_chase(delta)
	else:
		_process_patrol(delta)


## Decide se deve perseguir com base na distância até o alvo.
func _update_state() -> void:
	if not target:
		current_state = State.PATROL
		return

	var distance_to_target: float = global_position.distance_to(target.global_position)

	if distance_to_target <= ATTACK_RANGE:
		character_ooli.play("die")
		current_state = State.CHASE
	elif distance_to_target <= CHASE_RANGE:
		current_state = State.CHASE
	else:
		current_state = State.PATROL


func _process_chase(delta: float) -> void:
	nav_agent.target_position = target.global_position

	if nav_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		character_ooli.play("idle")
		move_and_slide()
		return

	var next_path_position: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = (next_path_position - global_position)
	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	character_ooli.play("walk")

	_rotate_towards_direction(direction, delta)

	move_and_slide()


func _process_patrol(delta: float) -> void:
	if is_waiting:
		velocity.x = 0.0
		velocity.z = 0.0
		character_ooli.play("idle")
		move_and_slide()
		return

	if nav_agent.is_navigation_finished():
		_start_waiting()
		velocity.x = 0.0
		velocity.z = 0.0
		character_ooli.play("idle")
		move_and_slide()
		return

	var next_path_position: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = (next_path_position - global_position)
	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	character_ooli.play("walk")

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
