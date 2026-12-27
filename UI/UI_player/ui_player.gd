extends Control

@onready var label: Label = $Label
var parent : RaycastCar


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_parent() is RaycastCar:
		parent = get_parent()
	else:
		queue_free()
	SignalBus.hide_ui.connect(hide)
	SignalBus.show_ui.connect(show)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = "Speed = " + str(round(parent.speed))
	
