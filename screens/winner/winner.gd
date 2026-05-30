extends Control

func _ready() -> void:
	$MarginContainer/VBoxContainer/txt_points.text = "PUNTOS: " + str(GameState.points)
	$MarginContainer/VBoxContainer/btn_restart.pressed.connect(_on_restart_pressed)
	$MarginContainer/VBoxContainer/btn_menu.pressed.connect(_on_menu_pressed)

func _on_restart_pressed() -> void:
	GameState.points = 0
	GameState.lives = 5
	get_tree().change_scene_to_file("res://screens/game/game.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://screens/menu/menu.tscn")
