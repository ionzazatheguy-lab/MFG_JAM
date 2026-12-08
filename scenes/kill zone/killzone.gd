extends Area2D

@export var heart_deduction:int = 1


@onready var ui: CanvasLayer = $"../ui"

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("car"):
		
		var out_of_hearts: bool = body.subtract_hearts(heart_deduction)
		if out_of_hearts:
			Autoload.reset_hearts() #
			body.die()
			
			
		else:
			
			body.die() 
			


func _on_car_died() -> void:
	await ui.trans_out()
	get_tree().reload_current_scene()
