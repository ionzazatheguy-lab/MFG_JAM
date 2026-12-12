extends CanvasLayer

@onready var ui: CanvasLayer = $"../ui"


@export var level_1 : PackedScene
func _on_button_pressed() -> void:
	await ui.trans_out
	
	get_tree().change_scene_to_packed(level_1)
