extends Node3D

var parent : RaycastCar
var offset : float = 0

var speeds : float = 0

var t : float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parent = get_parent()
	top_level = true
	
	#process_mode = Node.PROCESS_MODE_ALWAYS
	#parent.process_mode = Node.PROCESS_MODE_DISABLED
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	var camera_input : Vector2 = Input.get_vector("camera_right","camera_left","camera_up","camera_down") * PI/12
	
	position = parent.position
	global_rotation.z = lerp_angle(global_rotation.z, 0, 4 * _delta)
	
	
	
	if parent.turn_input:
		offset = move_toward(offset, parent.turn_input * 0.55, 5 * parent.tire_turn_speed * _delta) * 0.75 + camera_input.x
	else :
		offset = move_toward(offset, parent.turn_input * 0.5, 2 * parent.tire_turn_speed * _delta) * 0.75 + camera_input.x
	
	
	
	if speeds >= -20 and !Input.is_action_pressed("look backward"):
		global_rotation.y = lerp_angle(global_rotation.y, parent.global_rotation.y + offset, 4 *_delta)
	else:
		global_rotation.y = lerp_angle(global_rotation.y, parent.global_rotation.y + PI - offset, 4 *_delta)
	
	if parent.grounded:
		global_rotation.x = lerp_angle(global_rotation.x, parent.global_rotation.x + camera_input.y * 1.5, 4 * _delta)
	else :
		global_rotation.x = lerp_angle(global_rotation.x, camera_input.y * 1.5, 4 * _delta)
	
	if parent.global_basis.y.y<0:
		global_rotation = parent.global_rotation
	
	if clampf(rad_to_deg(parent.global_basis.x.y),-1,1)==rad_to_deg(parent.global_basis.x.y):
		pass
	


	if t> .5:
		print("___________________________________________________________________________________")
		print_rich("	parent.global_basis.get_euler().x = [color=red][b]", parent.global_basis.y.y)
		print_rich("	parent.global_rotation.x = [color=red][b]", rad_to_deg(parent.global_rotation.z))
		if clampf(rad_to_deg(-parent.global_basis.z.y), -41, 41) == rad_to_deg(-parent.global_basis.z.y) and parent.global_basis.y.y:
			print("A l'endroit")
		
		print_rich("Steering ration = [color=red][b]", round((parent.max_speed - parent.speed) / parent.max_speed * 100),"%")
		t=0
	
	#t += _delta
	
	speeds = (speeds * 6 + parent.speed)/7
