extends Node2D

const ROW_STEP = 10.0
const SPEED_BOOST := 3.5

@onready var block_timer := $BlockTimer
@onready var shot_timer := $ShotTimer

var direction := Vector2.RIGHT
var speed := 10.0
var time_elapsed := 0.0

func _process(delta: float):
	global_position += direction * speed * delta
	
	# Incrementamos el tiempo transcurrido de la partida
	time_elapsed += delta
	
	# DIFICULTAD DINÁMICA - DISPAROS ENEMY FALS:
	# A medida que pasa el tiempo, el intervalo entre disparos de los enemigos se reduce.
	# Empieza en 3.0 segundos y baja gradualmente hasta un mínimo de 0.6 segundos.
	var new_wait_time = max(0.6, 3.0 - (time_elapsed * 0.04))
	if shot_timer.wait_time != new_wait_time:
		shot_timer.wait_time = new_wait_time

func change_direction():
	if block_timer.time_left > 0:
		return
	direction = Vector2.LEFT if direction == Vector2.RIGHT else Vector2.RIGHT
	
	# Solo bajamos si no hemos superado un poco más de la mitad de la pantalla (130px de 240px de alto)
	if global_position.y < 130.0:
		global_position.y += ROW_STEP
		
	speed += SPEED_BOOST
	block_timer.start()

func _on_shot_timer_timeout():
	var enemies = get_tree().get_nodes_in_group("enemy")
	if enemies.size() <= 0:
		return
		
	# DIFICULTAD DINÁMICA - CANTIDAD DE BALAS ENEMY FALS:
	# Determinamos cuántos enemigos van a disparar a la vez según el tiempo:
	var num_shooters := 1
	if time_elapsed >= 12.0 and time_elapsed < 25.0:
		num_shooters = 2 # 2 balas simultáneas
	elif time_elapsed >= 25.0:
		num_shooters = 3 # 3 balas simultáneas (¡caos!)
		
	# Mezclamos la lista de enemigos de forma aleatoria para elegir tiradores únicos
	enemies.shuffle()
	
	# Disparan los enemigos elegidos
	var actual_shooters = min(num_shooters, enemies.size())
	for i in range(actual_shooters):
		enemies[i].shot()
