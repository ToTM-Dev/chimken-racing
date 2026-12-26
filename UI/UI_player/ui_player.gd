extends Control

@onready var label: Label = $Label
var parent : RigidBody3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_parent() is RigidBody3D or get_parent() is RaycastCar:
		parent = get_parent()
	else:
		queue_free()
	SignalBus.hide_ui.connect(hide)
	SignalBus.show_ui.connect(show)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	visible = true
	label.text = "Speed = " + str(round(parent.linear_velocity.dot(-parent.global_basis.z.normalized())))
