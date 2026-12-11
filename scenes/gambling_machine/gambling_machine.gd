extends CanvasLayer

@onready var slot_ui: CanvasLayer = $slot_ui
@onready var space: Label = $slot_ui/space
@onready var slot_machine_ui: AnimatedSprite2D = $slot_ui/slot_machine_ui

@onready var slot_scroll_timer: Timer = $slot_ui/slot_scroll_timer
@onready var slot_game: Sprite2D = $slot_game
@onready var static_collision: CollisionShape2D = $static_collision
@onready var e: Label = $e
@onready var gamble_area: Area2D = $gamble_area


func _process(delta: float) -> void:
	if is_car_in_area():
		e.visible = true
		if Input.is_action_just_pressed("interact")  :
			if not slot_ui.visible:
				slot_ui.visible = false
			else:
				slot_ui.visible = true
			
		
	else:
		e.visible = false


func is_car_in_area():
	for body in gamble_area.get_overlapping_areas():
		if body.is_in_group("car"):
			return true
	return false
