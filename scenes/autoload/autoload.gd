extends Node

const HEART_LIMIT = 9 

var current_hearts: int = -1
var max_hearts: int = -1
var is_reloading := false

var bg_song:AudioStreamMP3  = preload("res://scenes/win_screen/nocopyrightsound633-arcade-beat-323176.mp3")
var music_player := AudioStreamPlayer.new()

func _ready() -> void:
	music_player.volume_db = -15
	
	bg_song.loop = true
	music_player.stream = bg_song
	add_child(music_player)
	music_player.play()
	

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
