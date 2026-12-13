extends Area2D

@export var level:PackedScene
@export var ui_node:CanvasLayer
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

#func _ready() -> void:
	#print("hello")
var level_changed = false

func _on_body_entered(body: Node2D) -> void:
	
	if body.is_in_group("car") and level != null and not level_changed:
		audio_stream_player_2d.play()
		await ui_node.trans_out()
		level_changed = true
		#collision_shape_2d.queue_free()
		var tree := get_tree()
		if tree == null:
			push_warning("SceneTree is null; cannot change scene.")
			return

		var err := tree.change_scene_to_packed(level)
		if err != OK:
			push_error("Failed to change scene. Error code: " + str(err))
