extends RigidBody3D
class_name RaycastCar

@export_group("Car physics properties")
@export var wheels: Array[RaycastWheel] 
@export var acceleration: float = 30
@export var max_speed: float = 60.0
@export var accel_curve: Curve
@export var tire_turn_speed: float = 2
@export var tire_max_turn_degrees : float = 20
@export var turn_input_curve: Curve
@export var skid_marks: Array[GPUParticles3D]
@export var max_tilt_angle: float = 10

@onready var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var total_wheels: float = wheels.size()

var initial_pos: Vector3 = Vector3.ZERO
var initial_rot: Vector3 = Vector3.ZERO
var motor_input: float = 0
var speed: float = 0.0
var hand_break: bool  = false
var is_slipping: bool  = false
var is_braking: bool  = false
var grounded: bool  = false
var turn_input: float = 0
var turn_offset: float = 0.0
var controller_connected: bool  = false

func _ready() -> void:
	if Input.get_connected_joypads().size() > 0:
		controller_connected = true
	initial_pos = global_position
	initial_rot = global_rotation
	
	Input.joy_connection_changed.connect(_on_input_joy_connection_changed)

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("handbreak") and absf(turn_input)>0.45 and speed>=20:
		hand_break = true
		is_slipping = true
		turn_offset = sign(turn_input) * 0.1
	elif  event.is_action_released("handbreak"):
		hand_break = false
		turn_offset = 0.0
	
	
	if event.is_action_pressed("brake"):
		is_braking = true
	if event.is_action_released("brake"):
		is_braking = false
	

	

func _basic_steering_rotation(wheel : RaycastWheel, delta : float) -> void:
	if not wheel.is_steer: return

	turn_input = 0.0
	
	turn_input = Input.get_axis("turn_right", "turn_left") * tire_turn_speed
	
	turn_input *= turn_input_curve.sample_baked((max_speed - speed) / max_speed)
	
	if controller_connected:
		turn_input = Input.get_axis("turn_right", "turn_left")
	
	if !controller_connected:
		if turn_input:
			wheel.rotation.y = wheel.rotation.y + turn_input * delta
			wheel.rotation.y = clampf(wheel.rotation.y , deg_to_rad(-tire_max_turn_degrees), deg_to_rad(tire_max_turn_degrees))
		else:
			wheel.rotation.y = move_toward(wheel.rotation.y, 0, tire_turn_speed * 0.1 * delta)
	else:
		turn_input += turn_offset
		if turn_offset > 0:
			turn_input = maxf(turn_input, -0.1)
		if turn_offset < 0:
			turn_input = minf(turn_input, 0.1)
		wheel.rotation.y = turn_input * deg_to_rad(tire_max_turn_degrees)



func  _physics_process(_delta: float) -> void:
	
	speed = linear_velocity.dot(-global_basis.z.normalized())
	
	motor_input = Input.get_axis("decelerate","accelerate")
	
	if speed>=2:
		motor_input = max(motor_input, 0)
	
	
	if global_basis.y.y > 0.2:
		global_rotation_degrees.z = clampf(global_rotation_degrees.z, -max_tilt_angle, max_tilt_angle)
	
	
	var id       : int = 0
	grounded = false
	
	for wheel in wheels:
		_basic_steering_rotation(wheel, _delta)
		wheel.apply_wheel_physics(self)
		
		if is_braking:
			wheel.is_braking = true
		else:
			wheel.is_braking = false
		
		# Skid mark
		skid_marks[id].global_position = wheel.get_collision_point() + Vector3.UP * 0.001
		skid_marks[id].look_at(skid_marks[id].global_position + global_basis.z)
		
		if not hand_break and wheel.grip_factor < 0.1:
			is_slipping = false
			skid_marks[id].emitting = false
		if hand_break and not skid_marks[id].emitting:
			skid_marks[id].emitting = true
		
		if wheel.is_colliding():
			grounded = true
		id += 1
	
	
	if !grounded:
		center_of_mass = Vector3.DOWN * 0.1
		angular_velocity *= 0.85
		global_rotation.x = lerp_angle(global_rotation.x, 0, _delta * 0.8)
		global_rotation.z = lerp_angle(global_rotation.z, 0, _delta * 0.8)
		if turn_input and global_basis.y.y >= 0:
			linear_velocity = linear_velocity.rotated(Vector3.UP, clampf(turn_input * 2,-2,2) * _delta)
			rotate_y(clampf(turn_input * 2,-2,2) * _delta)
	else:
		center_of_mass = Vector3.DOWN * 0.1
		angular_velocity *= 0.95
	
	if linear_velocity.length() > max_speed:
		
		var new_length : float = lerp(linear_velocity.length(),max_speed,_delta * 4)
		new_length = clampf(new_length, -max_speed * 1.3, max_speed * 1.3)
		linear_velocity = linear_velocity.normalized() * new_length

	if Input.is_action_pressed("reset_car") or global_position.y<-100:
		linear_velocity  = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		global_position  = initial_pos
		global_rotation  = initial_rot


func _get_point_velocity(point:Vector3) -> Vector3:
	return linear_velocity + angular_velocity.cross(point - to_global(center_of_mass))


func _on_input_joy_connection_changed(_device: int, _connected: bool) -> void:
	if Input.get_connected_joypads().size() > 0:
		controller_connected = true
