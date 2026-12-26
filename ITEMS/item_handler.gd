extends Node

@export var jump_enable: bool = false

var parent : RaycastCar

var nitro_enabled_time : float  = 0.5
var nitro_time         : float = 10
var nitro_power        : float   = 0.1


func _ready() -> void:
	if get_parent() is RaycastCar:
		parent = get_parent()
	else:
		queue_free()


func _process(delta: float) -> void:
	
	if nitro_time<nitro_enabled_time:
		var forward_dir : Vector3 = -parent.global_basis.z.normalized()
		var accel_force    : Vector3 = forward_dir * 50
		if  !parent.grounded:
			accel_force *= 0.1
		parent.apply_central_impulse(accel_force)
		nitro_time += delta
	else:
		if Input.is_action_just_pressed("nitro") and parent.global_basis.y.y > 0.6 and parent.grounded:
			nitro_time = 0

	
	if Input.is_action_just_pressed("jump") and parent.grounded and jump_enable:
		if parent.linear_velocity.y > 0:
			parent.linear_velocity.y += 100
		else:
			parent.linear_velocity.y = 100
