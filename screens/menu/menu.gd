extends Control

func _ready() -> void:
	# Conectamos las señales de clic (pressed) a nuestras funciones callback
	$MarginContainer/VBoxContainer/btn_enter.pressed.connect(_on_enter_pressed)
	$MarginContainer/VBoxContainer/btn_out.pressed.connect(_on_out_pressed)

func _on_enter_pressed() -> void:
	# Cambiamos a la escena del juego activo
	get_tree().change_scene_to_file("res://screens/game/game.tscn")

func _on_out_pressed() -> void:
	# Cerramos el ejecutable
	get_tree().quit()
