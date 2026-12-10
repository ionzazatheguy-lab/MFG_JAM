extends Node

const HEART_LIMIT = 9 

var current_hearts: int = -1
var max_hearts: int = -1
var is_reloading := false

func reset_hearts() -> void:
	current_hearts = -1
	max_hearts = -1

func change_max_hearts(amount: int) -> void:
	var old_max := max_hearts
	max_hearts = clampi(max_hearts + amount, 1, HEART_LIMIT)#use clampi not f bro cuz i for int

	var gained := max_hearts - old_max
	if gained > 0:
		current_hearts += gained # new slots come filled
	current_hearts = mini(current_hearts, max_hearts)
