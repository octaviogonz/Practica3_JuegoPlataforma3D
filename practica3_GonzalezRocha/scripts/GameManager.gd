extends Node

#Variable para guardar puntuacion
var score: int = 0
signal score_updated(new_score)

var game_scene_path = "res://Scenes/Nivel/mundo.tscn"

func _read():
	score = 0

func add_score(amount: int):
	score += amount
	score_updated.emit(score)

func start_game():
	score = 0
	get_tree().change_scene_to_file(game_scene_path)
	
func go_to_main_menu():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
