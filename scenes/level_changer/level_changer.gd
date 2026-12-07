extends Area2D

@export var level:PackedScene
@export var ui_node:CanvasLayer

#func _ready() -> void:
	#print("hello")


func _on_body_entered(body: Node2D) -> void:
	
	if body.is_in_group("car") and level != null:
		await ui_node.trans_out()
		get_tree().change_scene_to_packed(level)
