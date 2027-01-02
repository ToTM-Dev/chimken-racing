extends Node3D
class_name CheckManager

@export var turns : int = 1
@export var time_label: Label
@export var progress_bar : ProgressBar
@export var ui : Control

var check_points : Array[Check]
var active_point : int   = 0
var time_started : bool  = false
var timer        : float = 0
var progression  : float = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	time_label.text = "Time : 0.0s"
	SignalBus.hide_ui.connect(ui.hide)
	SignalBus.show_ui.connect(ui.show)
	time_started = false
	
	for i in get_children():
		if i is Check:
			check_points.append(i)
			i.connect("car_passed", self._on_car_passed)
			i.desactivate()
	
	if check_points.size() > 0:
		check_points[0].activate()
	else:
		queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action("reset_car"):
		reset()

func reset() -> void:
	
	time_label.text = "Time : 0.0s"
	time_started = false
	timer = 0
	progression = 0.0
	
	for i in check_points:
		i.desactivate()
	
	active_point = 0
	check_points[0].activate()

func _on_car_passed():
	
	if active_point == 0:
		timer = 0
		time_started = true
	elif active_point == check_points.size()-1:
		time_started = false
	
	active_point += 1
	progression = float(active_point)/float(check_points.size())*100.0
	active_point %= check_points.size()
	check_points[active_point].activate()



func _process(delta: float) -> void:
	if time_started:
		timer += delta
		time_label.text = "Time : " + str(round(timer * 1000)/1000) + "s"
	
	progress_bar.value = lerp(progress_bar.value, progression, delta * 1.2)
		
