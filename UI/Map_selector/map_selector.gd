extends Control


@onready var grid_container: HFlowContainer = $GridContainer

@export var intern_maps : Array[String]

var maps_dir_path : String = ""
var maps : Array = []


func _ready() -> void:
	_import_intern_maps()
	

func _import_intern_maps():
	for map_path in intern_maps:
		if ResourceLoader.exists(map_path + "//map.tscn"):
			
			maps.append(map_path + "//map.tscn")
			var icon : Image = null
			if ResourceLoader.exists(map_path + "//icon.png"):
				var img = load(map_path + "//icon.png")
				if  img is Image:
					icon = img
				elif img is CompressedTexture2D:
					icon = img.get_image()
			
			var map_name : String = map_path.split("/")[-2].replace("_", " ").capitalize()
			_add_ui(map_name, maps.find(map_path + "//map.tscn"), icon)
	


func _add_external_map() -> void:
	if DirAccess.open(OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)).dir_exists("Chimken Racing"):
		if DirAccess.open(OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS) + "//Chimken Racing//").dir_exists("Maps"):
			maps_dir_path = (OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS) + "//Chimken Racing//Maps//")
	
	print(maps_dir_path)
	if maps_dir_path == "": return
	
	var maps_dir = DirAccess.open(maps_dir_path)
	
	for dir in maps_dir.get_directories():
		var map_dir            = DirAccess.open(maps_dir_path + dir)
		print(dir)
		
		if "map.tscn" in map_dir.get_files():
			maps.append(maps_dir_path + dir + "//" + "map.tscn")
			var index : int = maps.find(maps_dir_path + dir + "//" + "map.tscn")
			var icon : Image = null
			
			if "icon.png" in map_dir.get_files():
				icon = load(maps_dir_path + dir + "//" + "icon.png")
				
			_add_ui(dir.replace("_", " ").capitalize(), index, icon)


func _add_ui(map_name: String, index: int, icon: Image = null):
	var vbox: VBoxContainer = VBoxContainer.new()
	var new_icon: ImageTexture
	
	if icon != null:
		new_icon           = ImageTexture.create_from_image(icon)
	else :
		new_icon           = ImageTexture.create_from_image(Image.create(959,959,false,Image.FORMAT_RGBA8))
		
	var rect: TextureRect  = TextureRect.new()
		
	rect.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
	rect.texture = new_icon
	vbox.add_child(rect)
	
	var button: Button       = Button.new()
	button.name              = "Button_" + str(index)
	button.text              = map_name
	button.set_deferred("theme_override_font_sizes/font_size", 30)
	button.connect("pressed", _on_map_button_pressed.bind(button.name))
	
	vbox.add_child(button)
	grid_container.add_child(vbox)
	
	if index == 0:
		button.grab_focus()


func _on_map_button_pressed(button_name: String) -> void:
	SceneLoader.load_scene(maps[int(button_name.lstrip("Button_"))])


func _on_main_menu_button_pressed() -> void:
	SceneLoader.load_scene("res://UI/Main Menu/Main_menu.tscn")
