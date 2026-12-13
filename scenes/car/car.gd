extends CharacterBody2D

@onready var drift_right: GPUParticles2D = $drift_right
@onready var drift_left: GPUParticles2D = $drift_left
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $drift
@onready var death: AudioStreamPlayer2D = $death
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var car_sprite: AnimatedSprite2D = $car_sprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D




@export var stats:CarStats


var current_hearts: int:# keeps sync
	get: return Autoload.current_hearts
	set(value): Autoload.current_hearts = value

@export var can_move = true

var was_drifting = false
var is_drifting := false
var just_started_drifting:bool
var drift_dir := 0.0       # -1 = left, 1 = right
var drift_time := 0.0
var boost_timer := 0.0

var _hold_dir := 0.0
var _hold_time := 0.0

var base_max_speed: float
var base_friction: float

var is_dead := false
signal died

func _ready() -> void:
	
	stats = stats.duplicate()
	base_max_speed = stats.max_speed
	base_friction = stats.friction	
	#if Autoload.current_hearts == -1:
		#Autoload.current_hearts = stats.max_hearts
	#current_hearts = Autoload.current_hearts
	if Autoload.max_hearts == -1:
		Autoload.max_hearts = stats.max_hearts
		Autoload.current_hearts = stats.max_hearts
	
	
	drift_left.process_material = drift_left.process_material.duplicate()
	drift_right.process_material = drift_right.process_material.duplicate()

func _physics_process(delta: float) -> void:
	if can_move:
		var throttle := Input.get_action_strength("accelerate")        
		var steer_input := Input.get_axis("left", "right")   
		var brake := Input.get_action_strength("brake")
		
		
		
		
		update_drift_state(throttle, steer_input, delta)

		var forward_dir := Vector2.RIGHT.rotated(rotation)
		var boosting := boost_timer > 0.0
		if boosting:
			boost_timer -= delta

		steering(steer_input , delta, forward_dir)
		#
		accelerate(boosting, forward_dir, delta, throttle,brake)

		
		limit(boosting , delta)

		#lateral Grip (Drift)
		var lateral_velocity := drift(forward_dir, delta)
		var pre_velocity = velocity          
		move_and_slide()
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i) #gett normal gives direction for collisions
			velocity = pre_velocity.bounce(collision.get_normal()) * stats.bounciness
	
	
		if is_drifting and not was_drifting:
			just_started_drifting = true
		else:
			just_started_drifting = false
			audio_stream_player_2d.playing = false
		
		if just_started_drifting and not audio_stream_player_2d.playing :
			audio_stream_player_2d.play()
			
		
		drift_particles(is_drifting, lateral_velocity)
		update_animation()

func update_drift_state(throttle: float, steer_input: float, delta: float) -> void:
	var speed := velocity.length()

	if is_drifting:
		drift_time += delta
		var released := steer_input * drift_dir < 0.1   # stopped turning, or steered the other way
		var too_slow := speed < stats.drift_min_speed * 0.6   #  lake hit a wall
		if released or too_slow:
			# Only reward a clean release but no a crash
			_end_drift(released and not too_slow)
		return

	# no drift need throttle, speed and a held turn
	if throttle > 0.0 and absf(steer_input) > 0.5 and speed >= stats.drift_min_speed:
		var dir := signf(steer_input)
		if dir != _hold_dir:
			_hold_dir = dir
			_hold_time = 0.0
		_hold_time += delta
		if _hold_time >= stats.drift_start_delay:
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
			effective_steer = drift_dir * lerpf(stats.drift_min_steer, 1.0, absf(steer_input))
			turn_mult = stats.drift_turn_mult
		var speed_factor := clampf(speed / (stats.max_speed * 0.4), 0.3, 1.0)
		rotation += effective_steer * stats.turn_speed * turn_mult * speed_factor * delta
		forward_dir = Vector2.RIGHT.rotated(rotation)

func accelerate(boosting, forward_dir, delta, throttle,brake):
	if boosting:
		
		
		velocity += forward_dir * stats.boost_acceleration * delta
	elif throttle > 0.0:
		velocity += forward_dir * throttle * stats.acceleration * delta
	elif brake>0.0:
		var reverse_accel = stats.acceleration * stats.break_power
		velocity -= forward_dir *brake *delta * reverse_accel	
	else:
		velocity = velocity.move_toward(Vector2.ZERO, stats.friction * delta)

func limit(boosting , delta):
	var speed_limit := stats.max_speed
	if boosting:
		speed_limit *= stats.boost_max_speed_mult
	elif is_drifting:
		speed_limit *= stats.drift_speed_mult


	if velocity.length() > speed_limit:
		velocity = velocity.move_toward(velocity.normalized() * speed_limit, stats.overspeed_decel * delta)
		
func drift(forward_dir: Vector2, delta: float) -> Vector2:
	
	
	var forward_velocity := forward_dir * velocity.dot(forward_dir)
	var lateral_velocity: Vector2 = velocity - forward_velocity

	var current_grip : = stats.drift_grip if is_drifting else stats.normal_grip
	lateral_velocity = lateral_velocity.lerp(Vector2.ZERO, clampf(current_grip * delta, 0.0, 1.0))

	velocity = forward_velocity + lateral_velocity
	return lateral_velocity
	
	
func _end_drift(give_boost: bool) -> void:
	if give_boost and drift_time >= stats.min_drift_time_for_boost:
		boost_timer = minf(drift_time * stats.boost_time_per_drift_second, stats.max_boost_time)
		velocity += Vector2.RIGHT.rotated(rotation) * stats.boost_kick
	is_drifting = false
	drift_time = 0.0
	_hold_dir = 0.0
	_hold_time = 0.0

func apply_boost(time: float, boost:= 0.0) -> void:
	boost_timer = maxf(boost_timer, time)  # so that existing boost dont get smol
	velocity += Vector2.RIGHT.rotated(rotation) * boost

func set_state(new_max_speed: float, new_friction: float) -> void:#be careful and use mxf it a bitch
	stats.max_speed = maxf(new_max_speed, 0.0)
	stats.friction = maxf(new_friction, 0.0)
	velocity = velocity.limit_length(stats.max_speed)

func drift_particles(drifting: bool, lateral_velocity: Vector2) -> void:
#	big brain shi guys	
	if drift_left and drift_right:
		var should_emit: bool = drifting and lateral_velocity.length() > stats.min_drift_slide_speed
		
		drift_left.emitting = should_emit
		drift_right.emitting = should_emit

		var col :Color= stats.spark_color_ready if drift_time >= stats.min_drift_time_for_boost else stats.spark_color_charging
		(drift_left.process_material as ParticleProcessMaterial).color = col
		(drift_right.process_material as ParticleProcessMaterial).color = col

func add_hearts(amount: int):
	current_hearts = mini(current_hearts + amount, 9)

func subtract_hearts(amount: int) -> bool:
	current_hearts = maxi(current_hearts - amount, 0)
	return current_hearts <= 0
func die():
	#if car_sprite:\
	if is_dead:
		return
	is_dead = true
	car_sprite.queue_free()
	drift_left.queue_free()
	drift_right.queue_free()
	collision_shape_2d.queue_free()
	Engine.time_scale = 0.2
	death.play()
	gpu_particles_2d.emitting = true

func has_died() -> bool:
	return is_dead


func change_stats(def_stats:CarStats):
	stats = def_stats
	



func update_animation() -> void:


	var is_moving := velocity.length() > 10.0
	if is_moving:
		if car_sprite:
			car_sprite.play("default")
	else:
		if car_sprite:
			if car_sprite.is_playing():
				car_sprite.stop()
			car_sprite.frame = 0
	


func _on_gpu_particles_2d_finished() -> void:
	Engine.time_scale = 1
	died.emit()


func sieze_movement(sieze= true):
	if can_move and sieze:
		can_move = false
	elif not can_move and not sieze:
		can_move = true
	
