extends Area2D

@export var level:PackedScene
@export var ui_node:CanvasLayer
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

#func _ready() -> void:
	#print("hello")


func _on_body_entered(body: Node2D) -> void:
	
	if body.is_in_group("car") and level != null:
		audio_stream_player_2d.play()
		await ui_node.trans_out()
		get_tree().change_scene_to_packed(level)
