extends Node3D

var photo_mode   : int = 0
var camera       : Camera3D
var scene_camera : Camera3D
var cam_speed    : float = 1
var can_photo    : bool  = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	var dir = DirAccess.open(OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP))
	dir.make_dir("cr_photos")
	get_tree().scene_changed.connect(verify_can_photo)
	


func _unhandled_input(event: InputEvent) -> void:
	if !can_photo: return
	
	if event.is_action("screen_shot") and photo_mode == 0:
		disable_UI()
		
		cam_speed = 1
		
		scene_camera = get_viewport().get_camera_3d()
		
		get_tree().paused = true
		photo_mode = true
		camera = Camera3D.new()
		add_child(camera)
		camera.global_position = scene_camera.global_position
		camera.global_rotation = scene_camera.global_rotation
		camera.fov             = scene_camera.fov
		
		camera.make_current()
		camera.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
		
		ProjectSettings.set_setting("rendering/scaling_3d/scale", 1)

	if photo_mode!=1:
		return
	
	if event.is_action("photo_take"):
		await RenderingServer.frame_post_draw
		take_photo(false, true)
		photo_mode = 2
		ProjectSettings.set_setting("rendering/scaling_3d/scale", .75)
	
	if event.is_action("photo_quit"):
		photo_mode = 2
		ProjectSettings.set_setting("rendering/scaling_3d/scale", .75)


func _process(delta: float) -> void:
	if photo_mode == 0:
		return

	elif photo_mode == 1:
		var input_xz  : Vector2 = Input.get_vector("photo_left", "photo_right", "photo_forward", "photo_backward")
		var input_y   : float   = Input.get_axis("photo_y-", "photo_y+")
		var pos_input : Vector3 = Vector3(input_xz.x, input_y, input_xz.y)
		pos_input               = pos_input.rotated(Vector3.UP, camera.global_rotation.y)
		
		var input_xzr : Vector2 = Input.get_vector("photo_ry-", "photo_ry+", "photo_rx-", "photo_rx+")
		var rot_input : Vector3 = Vector3(input_xzr.y, input_xzr.x, 0)
		
		var fov_input : float   = Input.get_axis("photo_fov-", "photo_fov+")
		
		var boost = 1
		if Input.is_action_pressed("photo_boost"):
			boost = 3
		
		camera.global_position += pos_input * delta * 20 * boost * cam_speed
		camera.global_rotation += rot_input * delta
		camera.fov             += fov_input
		camera.fov              = clampf(camera.fov, 20, 110)
		
		cam_speed *=  (1+Input.get_axis("photo_speed-","photo_speed+") * 0.1)
		cam_speed = clampf(cam_speed, 0.1, 50)
	
	elif photo_mode == 2:
		camera.global_position.x  = lerpf(camera.global_position.x, scene_camera.global_position.x, delta * 3)
		camera.global_position.y  = lerpf(camera.global_position.y, scene_camera.global_position.y, delta * 3)
		camera.global_position.z  = lerpf(camera.global_position.z, scene_camera.global_position.z, delta * 3)
		camera.global_rotation.x  = lerp_angle(camera.global_rotation.x, scene_camera.global_rotation.x, delta * 3)
		camera.global_rotation.y  = lerp_angle(camera.global_rotation.y, scene_camera.global_rotation.y, delta * 3)
		camera.global_rotation.z  = lerp_angle(camera.global_rotation.z, scene_camera.global_rotation.z, delta * 3)
		camera.fov                = lerpf(camera.fov, scene_camera.fov, delta * 5)
		
		if camera.global_position.distance_to(scene_camera.global_position) <0.3:
			photo_mode = 0
			enable_UI()
			get_tree().paused = false
			scene_camera.make_current()
		
		
		


func disable_UI():
	if get_tree().current_scene.find_child("CheckManager"):
		get_tree().current_scene.find_child("CheckManager").get_child(0).visible = false
	get_tree().current_scene.find_child("Car").find_child("UiPlayer").visible = false

func enable_UI():
	if get_tree().current_scene.find_child("CheckManager"):
		get_tree().current_scene.find_child("CheckManager").get_child(0).visible = true
	get_tree().current_scene.find_child("Car").find_child("UiPlayer").visible = true

func take_photo(fullscreen : bool = true, icon_mode : bool = false):
	
	var date : String = Time.get_date_string_from_system() + "_" + Time.get_time_string_from_system().replace(":",'-')
	
	var ss = get_viewport().get_texture().get_image()
	
	if !fullscreen:
		var ratio : float = float(ss.get_height()) * 5/6
		var x : int = floor(float(ss.get_width())/2-ratio/2)
		ss = ss.get_region(Rect2i(x, 0, floor(ratio), ss.get_height()))
	
	if icon_mode:
		var map_path : String = get_tree().current_scene.scene_file_path.trim_suffix("map.tscn")
		ss.save_png(map_path + "icon.png")
	else:
		var map_name : String = get_tree().current_scene.scene_file_path.split("/")[-2]
		ss.save_png(OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP) + "//cr_photos//" + date + "_" + map_name + "_photo.png")
	


func verify_can_photo():
	can_photo = get_tree().current_scene.name == "Map"
