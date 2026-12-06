extends Area2D

@export var heart_deduction:int = 1

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("car"):
		body.subtract_hearts(heart_deduction)
