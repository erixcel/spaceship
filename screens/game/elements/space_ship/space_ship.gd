extends CharacterBody2D

const ROCKET_SCENE = preload("res://screens/game/elements/rocket/rocket.tscn")

const MAX_SPEED = 140.0
const ACCELERATION = 0.03 # Factor de respuesta (0.0 a 1.0)

func _physics_process(delta: float):
	if Input.is_action_just_pressed("ui_accept"):
		shot()
		
	var direction = Input.get_axis("ui_left", "ui_right")
	
	# Si hay dirección, acelera progresivamente; si no, desacelera suavemente
	if direction != 0:
		velocity.x = lerp(velocity.x, direction * MAX_SPEED, ACCELERATION)
	else:
		velocity.x = lerp(velocity.x, 0.0, ACCELERATION)
		
	move_and_slide()

func shot():
	# Mantenemos el sonido de disparo porque es genial
	if has_node("ShotSound"):
		$ShotSound.play()
		
	var rocket = ROCKET_SCENE.instantiate()
	rocket.global_position = global_position + Vector2(0, -30)
	# Spawneamos el proyectil en el padre para que sea independiente del movimiento de la nave
	get_parent().add_child(rocket)

func take_damage():
	if has_node("DamageSound"):
		$DamageSound.play()
	GameState.change_lives(-1)
