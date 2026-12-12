extends StaticBody2D

@export var block: StaticBody2D

@onready var slot_ui: CanvasLayer = $slot_ui
@onready var space: Label = $slot_ui/space
@onready var slot_machine_ui: AnimatedSprite2D = $slot_ui/slot_machine_ui

@onready var slot_scroll_timer: Timer = $slot_ui/slot_scroll_timer
@onready var slot_game: Sprite2D = $slot_game
@onready var static_collision: CollisionShape2D = $static_collision
@onready var e: Label = $e
@onready var gamble_area: Area2D = $gamble_area

@onready var bet1: Button = $slot_ui/bet1
@onready var bet2: Button = $slot_ui/bet2
@onready var bet3: Button = $slot_ui/bet3

@onready var reward_given: AudioStreamPlayer = $reward_given
@onready var sliding_sound: AudioStreamPlayer = $sliding_sound

var bet := 0
var used = false


func _ready() -> void:
	slot_ui.visible = false
	e.visible = false
	slot_scroll_timer.one_shot = true
	
	bet1.tooltip_text = "opens the block"
	bet2.tooltip_text = "opens the block + 50% chance to get your 2 tyres back"
	bet3.tooltip_text = "opens the block + 35% chance to get 5 tyres (9 maximum tyres)"
	
	# else space presses the button too and it gets weird
	bet1.focus_mode = Control.FOCUS_NONE
	bet2.focus_mode = Control.FOCUS_NONE
	bet3.focus_mode = Control.FOCUS_NONE


func _process(delta: float) -> void:
	if used:
		return
		
	var car = is_car_in_area()
	if car != null:
		e.visible = true
		if Input.is_action_just_pressed("interact")  :
			if not slot_ui.visible:
				car.sieze_movement()
				slot_ui.visible = true
				bet = 0
				slot_machine_ui.animation = "crank"
				space.text = "Press Space to crank it up"
				
				bet1.disabled = car.current_hearts < 1
				bet2.disabled = car.current_hearts < 2
				bet3.disabled = car.current_hearts < 3
				
			else:
				car.sieze_movement(false)
				slot_ui.visible = false
				
		if slot_ui.visible and bet > 0 and Input.is_action_just_pressed("ui_accept"):
			crank(car)
		
	else:
		e.visible = false


func is_car_in_area():
	
	for body in gamble_area.get_overlapping_bodies():
		if body.is_in_group("car"):
			return body 
	return null


func _on_bet_1_pressed():
	bet = 1
	space.text = "Press Space to gamble 1"

func _on_bet_2_pressed():
	bet = 2
	space.text = "Press Space to gamble 2"

func _on_bet_3_pressed():
	bet = 3
	space.text = "Press Space to gamble 3"


func crank(car):
	used = true
	e.visible = false
	bet1.disabled = true
	bet2.disabled = true
	bet3.disabled = true
	
	car.subtract_hearts(bet)
	space.text = "cranking..."
	
	slot_machine_ui.play("crank")
	await slot_machine_ui.animation_finished
	await get_tree().create_timer(0.3).timeout
	
	slot_machine_ui.play("sliding")
	sliding_sound.play()
	slot_scroll_timer.start()
	await slot_scroll_timer.timeout
	slot_machine_ui.stop()
	sliding_sound.stop()
	
	var won := 0
	if bet == 2:
		if randf() < 0.55:
			won = 2
	elif bet == 3:
		if randf() < 0.35:
			won = 5
			
	car.add_hearts(won)
	
	# checking after the roll so winning can still save u
	if car.current_hearts <= 0:
		slot_ui.visible = false
		car.died.connect(_on_car_died, CONNECT_ONE_SHOT)
		car.die()
		return
	
	if won > 0:
		reward_given.play()
		space.text = "u got %d hearts!" % won
	else:
		space.text = "access granted"
		
	await get_tree().create_timer(1.5).timeout
	slot_ui.visible = false
	
	if block:
		block.queue_free()
	car.sieze_movement(false)


func _on_car_died() -> void:
	var tree := get_tree()
	if Autoload.is_reloading:
		return
	Autoload.is_reloading = true

	var ui := tree.get_first_node_in_group("ui")
	if ui:
		await ui.trans_out()

	Autoload.is_reloading = false

	Autoload.reset_hearts()
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	tree.change_scene_to_file(main_scene)
