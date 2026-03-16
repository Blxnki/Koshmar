extends Node2D

@export var max_moves: int = 17
@onready var spots: Node2D = $Spots
@onready var move_label: Label = $Move
@onready var player: Player_sokoban = $Player

var level_complete: bool = false
var game_over: bool = false
var moves_remaining: int = 0

func _ready() -> void:
	moves_remaining = max_moves
	move_label.text = "Moves:" + str(moves_remaining)
	player.moved.connect(_on_player_moved)

func _on_player_moved() -> void:
	if level_complete:
		return
	moves_remaining -= 1
	move_label.text = "Moves:" + str(moves_remaining)
	if moves_remaining <= 0:
		get_tree().reload_current_scene()

func _process(delta: float) -> void:
	if not level_complete and not game_over:
		check_spots()

func check_spots():
	var number_of_spots = spots.get_child_count()
	for each_spot in spots.get_children():
		if each_spot.occupied:
			number_of_spots -= 1
	if number_of_spots == 0:
		level_complete = true
		go_next_level()

func go_next_level():
	var current_scene_name = get_tree().current_scene.name
	print("Escena actual: ", current_scene_name)
	var level_no = int(current_scene_name.substr(4))
	level_no += 1
	var next_scene_path = "res://scene/main" + str(level_no) + ".tscn"
	print("Intentando cargar: ", next_scene_path)
	if FileAccess.file_exists(next_scene_path):
		get_tree().change_scene_to_file(next_scene_path)
	else:
		print("Nivel no existe: ", next_scene_path)
		print("Game Complete")
