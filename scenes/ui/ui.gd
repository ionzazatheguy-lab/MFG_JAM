extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	trans_in()

func trans_in():
	animation_player.play("transition_in")
func trans_out():
	animation_player.play("transition_out")
