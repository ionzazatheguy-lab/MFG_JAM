extends CharacterBody2D

@onready var drift_right: GPUParticles2D = $drift_right
@onready var drift_left: GPUParticles2D = $drift_left

@export_group("Engine & Steering")
@export var acceleration: float = 900.0
@export var max_speed: float = 650.0
@export var friction: float = 250.0
@export var turn_speed: float = 3.8
@export var overspeed_decel: float = 1500.0   # how fast speed falls back to the current limit

@export_group("Drifting")


@export var normal_grip: float = 6.0  # Higher = snappygrippy turns
@export var drift_grip: float = 1.6         # Lower = slides sideways longer
@export var drift_min_speed: float = 350.0   # need at least this speed to start a drift
@export var drift_start_delay: float = 0.15  

# seconds of holding a turn before the drift kicks in
@export var drift_turn_mult: float = 1.35

  # turns tighter while drifting
@export var drift_min_steer: float = 0.6    # lightest turn rate while drifting 0.1 is like 10 %
@export var drift_speed_mult: float = 0.75    # drifting caps you at 75% of max speed
@export var min_drift_slide_speed: float = 1.0

@export_group("Drift Boost")
@export var min_drift_time_for_boost: float = 0.5   # drift shorter than this wil have no boost
@export var boost_time_per_drift_second: float = 0.4 # 1s of drifting is 0.4s of boost
@export var max_boost_time: float = 1.5
@export var boost_kick: float = 150.0           # boost kick effect or sm
@export var boost_acceleration: float = 1800.0
@export var boost_max_speed_mult: float = 1.5

@export_group("Particles")	
@export var spark_color_charging := Color(1.0, 1.0, 1.0, 0.804)  #doesnt rlly work so just keep same color of botj
@export var spark_color_ready := Color(1.0, 1.0, 1.0, 1.0)    

var is_drifting := false
var drift_dir := 0.0       # -1 = left, 1 = right
var drift_time := 0.0
var boost_timer := 0.0

var _hold_dir := 0.0
var _hold_time := 0.0

func _ready() -> void:
	drift_left.process_material = drift_left.process_material.duplicate()
	drift_right.process_material = drift_right.process_material.duplicate()

func _physics_process(delta: float) -> void:
	
	var throttle := Input.get_action_strength("accelerate")        
	var steer_input := Input.get_axis("left", "right")   

	
	
	
	
	_update_drift_state(throttle, steer_input, delta)

	var forward_dir := Vector2.RIGHT.rotated(rotation)
	var boosting := boost_timer > 0.0
	if boosting:
		boost_timer -= delta

	steering(steer_input , delta, forward_dir)
	#
	accelerate(boosting, forward_dir, delta, throttle)

	
	limit(boosting , delta)

	#lateral Grip (Drift)
	var lateral_velocity := drift(forward_dir, delta)
	
	move_and_slide()
	drift_particles(is_drifting, lateral_velocity)


func _update_drift_state(throttle: float, steer_input: float, delta: float) -> void:
	var speed := velocity.length()

	if is_drifting:
		drift_time += delta
		var released := steer_input * drift_dir < 0.1   # stopped turning, or steered the other way
		var too_slow := speed < drift_min_speed * 0.6   #  lake hit a wall
		if released or too_slow:
			# Only reward a clean release but not a crash
			_end_drift(released and not too_slow)
		return

	# no drift need throttle, speed and a held turn
	if throttle > 0.0 and absf(steer_input) > 0.5 and speed >= drift_min_speed:
		var dir := signf(steer_input)
		if dir != _hold_dir:
			_hold_dir = dir
			_hold_time = 0.0
		_hold_time += delta
		if _hold_time >= drift_start_delay:
			is_drifting = true
			drift_dir = dir
			drift_time = 0.0
	else:
		_hold_dir = 0.0
		_hold_time = 0.0

func steering(steer_input , delta, forward_dir):
	var speed := velocity.length()
	if speed > 15.0:
		var effective_steer : float= steer_input
		var turn_mult := 1.0
		if is_drifting:
			# Locked into the drift direction; steering harder/lighter tightens/widens the arc
			effective_steer = drift_dir * lerpf(drift_min_steer, 1.0, absf(steer_input))
			turn_mult = drift_turn_mult
		var speed_factor := clampf(speed / (max_speed * 0.4), 0.3, 1.0)
		rotation += effective_steer * turn_speed * turn_mult * speed_factor * delta
		forward_dir = Vector2.RIGHT.rotated(rotation)

func accelerate(boosting, forward_dir, delta, throttle):
	if boosting:
		velocity += forward_dir * boost_acceleration * delta
	elif throttle > 0.0:
		velocity += forward_dir * throttle * acceleration * delta
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

func limit(boosting , delta):
	var speed_limit := max_speed
	if boosting:
		speed_limit *= boost_max_speed_mult
	elif is_drifting:
		speed_limit *= drift_speed_mult
		if velocity.length() > speed_limit:
			if boosting:
				velocity = velocity.limit_length(speed_limit)
			else:
				velocity = velocity.move_toward(velocity.normalized() * speed_limit, overspeed_decel * delta)
		
func drift(forward_dir: Vector2, delta: float) -> Vector2:
	var forward_velocity := forward_dir * velocity.dot(forward_dir)
	var lateral_velocity: Vector2 = velocity - forward_velocity

	var current_grip := drift_grip if is_drifting else normal_grip
	lateral_velocity = lateral_velocity.lerp(Vector2.ZERO, clampf(current_grip * delta, 0.0, 1.0))

	velocity = forward_velocity + lateral_velocity
	return lateral_velocity
	
func _end_drift(give_boost: bool) -> void:
	if give_boost and drift_time >= min_drift_time_for_boost:
		boost_timer = minf(drift_time * boost_time_per_drift_second, max_boost_time)
		velocity += Vector2.RIGHT.rotated(rotation) * boost_kick
	is_drifting = false
	drift_time = 0.0
	_hold_dir = 0.0
	_hold_time = 0.0


func drift_particles(drifting: bool, lateral_velocity: Vector2) -> void:
#	big brain shi guys	
	var should_emit: bool = drifting and lateral_velocity.length() > min_drift_slide_speed
	drift_left.emitting = should_emit
	drift_right.emitting = should_emit

	var col := spark_color_ready if drift_time >= min_drift_time_for_boost else spark_color_charging
	(drift_left.process_material as ParticleProcessMaterial).color = col
	(drift_right.process_material as ParticleProcessMaterial).color = col
