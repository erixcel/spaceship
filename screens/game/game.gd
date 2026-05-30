extends Node2D

const ENEMY_GROUP_SCENE = preload("res://screens/game/elements/enemy_group/enemy_group.tscn")

var total_enemies := 0
var current_round := 1

# Llamado cuando el nodo entra al árbol de escenas por primera vez
func _ready():
	# Inicializamos el estado del juego siempre al arrancar la partida
	GameState.points = 0
	GameState.lives = 5
	
	GameState.lives_changed.connect(func(lives): check_game_over())
	GameState.enemy_died.connect(check_game_over)
	
	# Contamos cuántos enemigos hay físicamente al comenzar el nivel
	total_enemies = get_tree().get_nodes_in_group("enemy").size()
	print("Enemigos totales cargados en Ronda 1: ", total_enemies)
	
	# EFECTO DE INTRO DE RONDA 1:
	var first_group = get_node_or_null("EnemyGroup")
	if first_group:
		animate_wave_entrance(first_group)

func check_game_over():
	# 1. Condición de Derrota: Te quedas sin vidas
	if GameState.lives <= 0:
		get_tree().change_scene_to_file("res://screens/game_over/game_over.tscn")
		return
		
	# 2. Condición de Victoria / Siguiente Ronda:
	# Si tus bajas/puntos alcanzaron el total de enemigos requeridos
	if GameState.points >= total_enemies and total_enemies > 0:
		if current_round < 3:
			next_round()
		else:
			# Al matar a los enemigos de la 3ra ronda, ganas definitivamente
			get_tree().change_scene_to_file("res://screens/winner/winner.tscn")

func next_round():
	current_round += 1
	
	# Eliminamos el grupo de enemigos viejo si existe
	var old_group = get_node_or_null("EnemyGroup")
	if old_group:
		old_group.queue_free()
		
	# Instanciamos la nueva oleada de enemigos
	var new_group = ENEMY_GROUP_SCENE.instantiate()
	new_group.name = "EnemyGroup"
	
	# 🛡️ SOLUCIÓN MAESTRA AL CONTEO DE ENEMIGOS:
	# Contamos cuántos enemigos hay en la nueva oleada ANTES de meterlos al árbol de escenas.
	# Esto es 100% inmune al retraso de queue_free() de los enemigos muertos de la ronda anterior.
	var wave_size = 0
	for child in new_group.get_children():
		if child.has_method("destroy"): # Solo los enemigos tienen la función destroy()
			wave_size += 1
			
	# Sumamos los nuevos enemigos al total requerido
	total_enemies += wave_size
	
	# Añadimos el nuevo grupo a la escena
	add_child(new_group)
	
	# Animamos la entrada de la nueva ronda descendiendo desde el espacio
	animate_wave_entrance(new_group)
	
	print("¡Comienza la Ronda ", current_round, "! Bajas totales requeridas para ganar: ", total_enemies)

# Función utilitaria para animar la entrada descendente de los marcianos (efecto hiperspacio)
func animate_wave_entrance(group: Node2D):
	# Colocamos al grupo fuera del límite superior de la pantalla
	group.position = Vector2(16, -120)
	
	# Detenemos temporalmente su velocidad de movimiento lateral
	group.speed = 0.0
	
	# Creamos una interpolación suave (Tween) en Godot 4
	var tween = create_tween()
	
	# Transición cúbica amortiguada (ease_out) de y=-120 a y=24 en 1.8 segundos
	tween.tween_property(group, "position:y", 24.0, 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	# Al terminar la animación, devolvemos su velocidad lateral inicial
	tween.tween_callback(func(): group.speed = 10.0)
