extends Node3D

@export var offset : float = 1
@export var heigth_speed : float = .01
@export var rotation_speed = .01
@export var initial_y_position : float = 0

func _ready() -> void:
	initial_y_position = global_position.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.y = initial_y_position + offset * sin(heigth_speed * Time.get_ticks_msec())
	rotate_y(delta * rotation_speed)
	rotate_x(delta * rotation_speed / 3)
	rotate_z(delta * rotation_speed / 3)
