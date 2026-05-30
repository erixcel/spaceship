extends Node

# Señales globales unificadas
signal points_changed(points: int)
signal lives_changed(lives: int)
signal enemy_died()

# Variables globales unificadas
var points := 0
var lives := 5

func change_points(diff: int):
	points += diff
	points_changed.emit(points)
	
func change_lives(diff: int):
	lives += diff
	lives_changed.emit(lives)
