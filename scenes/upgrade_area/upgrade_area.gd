extends Area2D

@export var state_changer:bool = true
@export var speed_upgrade:float
var slipperiness:float

@export var add_to_movement:bool = false
@export var speed_boost:float = 150
@export var boost_time:float = 0.5
@onready var white: Sprite2D = $white
@onready var red: Sprite2D = $red


@export var stats:CarStats
var default_stats :CarStats

func _ready() -> void:
	
	print("hellooooo")
	if stats != null:
		default_stats = stats.duplicate(true)
	if state_changer and not add_to_movement:
		white.visible = true
		red.visible = false
	if add_to_movement and not state_changer:
		white.visible = false
		red.visible = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("car"):
		if add_to_movement and not state_changer:
			body.apply_boost(boost_time, speed_boost)
		if state_changer and not add_to_movement:
			body.set_state(body.stats.max_speed + speed_upgrade,body.stats.friction - slipperiness)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("car"):
		if body.has_method("set_state"):
			body.set_state(body.base_max_speed, body.base_friction)
