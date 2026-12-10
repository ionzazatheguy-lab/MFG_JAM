extends Area2D

@export var heart_deduction:int = 1

var out_of_hearts = false
@onready var ui: CanvasLayer = get_tree().get_first_node_in_group("ui")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("car") or body.is_dead:
		return

	body.died.connect(_on_car_died, CONNECT_ONE_SHOT)
	out_of_hearts = body.subtract_hearts(heart_deduction)
	body.die()

func _on_car_died() -> void:
	var tree := get_tree()  
	if Autoload.is_reloading:
		return
	Autoload.is_reloading = true

	var ui := tree.get_first_node_in_group("ui")
	if ui:
		await ui.trans_out()

	Autoload.is_reloading = false

	if out_of_hearts:
		Autoload.reset_hearts()
		var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
		tree.change_scene_to_file(main_scene)
	else:
		tree.reload_current_scene()


	#print(get_tree().get_nodes_in_group("ui"))
	#await ui.trans_out()
	#get_tree().reload_current_scene()
