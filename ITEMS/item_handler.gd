extends Node

@export var jump_enable: bool = false

var parent : RaycastCar

var nitro_enabled_time : float  = 0.5
var nitro_time         : float = 10
var nitro_power        : float   = 200
var in_nitro: bool = false


func _ready() -> void:
	if get_parent() is RaycastCar:
		parent = get_parent()
	else:
		queue_free()
	
	SignalBus.boost_car.connect(_on_boost_car)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("nitro") and parent.global_basis.y.y > 0.6 and parent.grounded and !in_nitro:
		_on_boost_car(nitro_power,nitro_enabled_time)



func _process(_delta: float) -> void:

	
	if Input.is_action_just_pressed("jump") and parent.grounded and jump_enable:
		await get_tree().process_frame
		parent.global_position.y += 0.5
		if parent.linear_velocity.y > 50:
			parent.linear_velocity.y += 80
		else:
			parent.linear_velocity.y = 100


func _on_boost_car(boost_force: float, boost_duration: float = 0.3) -> void:
	in_nitro = true
	var timer: Timer = Timer.new()
	add_child(timer)
	timer.one_shot = true
	timer.start(boost_duration)
	while timer.time_left > 0:
		await get_tree().physics_frame
		var forward_dir : Vector3 = -parent.global_basis.z.normalized()
		var accel_force    : Vector3 = forward_dir * boost_force
		if  !parent.grounded:
			accel_force *= 0.01
		parent.apply_central_force(accel_force)
	timer.queue_free()
	in_nitro = false
