extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

#@onready var tyres: AnimatedSprite2D = $tyres
#@onready var tyres_2: AnimatedSprite2D = $tyres2
#@onready var tyres_3: AnimatedSprite2D = $tyres3

@onready var tyre_nodes: Array[AnimatedSprite2D] = [$tyres, $tyres2, $tyres3]

var HEARTS_PER_TYRE = 3
var current_hearts :int

func _physics_process(delta: float) -> void:
	sync_up()

func _ready() -> void:
	Engine.time_scale = 1.0
	current_hearts = Autoload.current_hearts
	#tyres_2.visible = false
	#tyres_3.visible = false
	trans_in()

func trans_in():
	animation_player.play("transition_in")
func trans_out():
	animation_player.play("transition_out")
	await animation_player.animation_finished

func sync_up() -> void:
	var hearts := Autoload.current_hearts
	if hearts == -1:
		return

	var tyre_count := ceili(maxi(Autoload.max_hearts, hearts) / float(HEARTS_PER_TYRE))

	for i in tyre_nodes.size():
		var tyre := tyre_nodes[i]
		tyre.visible = i < tyre_count
		if not tyre.visible:
			continue

		# first tyre 1 get empty then the next
		var tyres_after := tyre_count - 1 - i
		var hearts_in_tyre := clampi(hearts - tyres_after * HEARTS_PER_TYRE, 0, HEARTS_PER_TYRE)
		tyre.frame = HEARTS_PER_TYRE - hearts_in_tyre
