extends Node
class_name ScoreManager

# Score Manager
# Manages score and collectible tracking

signal score_changed(new_score: int)
signal collectible_collected(current: int, total: int)
signal all_collectibles_collected()

@export var total_collectibles: int = 10
var current_score: int = 0
var collectibles_collected: int = 0

func _ready():
	reset_score()

func reset_score() -> void:
	current_score = 0
	collectibles_collected = 0
	score_changed.emit(current_score)
	collectible_collected.emit(collectibles_collected, total_collectibles)

func add_score(points: int) -> void:
	current_score += points
	score_changed.emit(current_score)

func collect_item(points: int = 10) -> void:
	collectibles_collected += 1
	add_score(points)
	collectible_collected.emit(collectibles_collected, total_collectibles)
	
	# Check if all collectibles are collected
	if collectibles_collected >= total_collectibles:
		all_collectibles_collected.emit()

func get_current_score() -> int:
	return current_score

func get_collectibles_collected() -> int:
	return collectibles_collected

func get_total_collectibles() -> int:
	return total_collectibles

