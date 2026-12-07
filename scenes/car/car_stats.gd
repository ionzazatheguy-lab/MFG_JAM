
class_name  CarStats
extends Resource

@export_group("Engine & Steering")
@export var acceleration: float = 900.0
@export var max_speed: float = 650.0
@export var friction: float = 250.0
@export var turn_speed: float = 3.8
@export var overspeed_decel: float = 1500.0   # how fast speed falls back to the current limit
@export var break_power:float = 0.6
@export var bounciness := 0.6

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

@export var max_hearts:int = 3
