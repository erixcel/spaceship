extends CharacterBody2D

const BULLET_SCENE = preload("res://screens/game/elements/enemy_bullet/enemy_bullet.tscn")

@onready var raycast_left := $RayCastLeft
@onready var raycast_right := $RayCastRight
@onready var explosion_particles := $ExplosionParticles

var is_destroyed := false

func _physics_process(delta):
	if raycast_left.is_colliding() or raycast_right.is_colliding():
		get_tree().call_group("enemy_group", "change_direction")

func destroy():
	if is_destroyed:
		return
	is_destroyed = true
	
	GameState.change_points(1)
	GameState.enemy_died.emit()
	
	# Si al emitir el evento la escena cambió (ganaste/perdiste), evitamos el crash
	if not is_inside_tree():
		return
		
	explosion_particles.global_position = global_position
	
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	$AnimatedSprite2D.visible = false
	$ExplosionSound.play()
	explosion_particles.emitting = true
	
	await get_tree().create_timer(explosion_particles.lifetime).timeout
	
	queue_free()

func shot():
	var bullet = BULLET_SCENE.instantiate()
	bullet.global_position += global_position + Vector2(0, 10.0)
	add_child(bullet)
