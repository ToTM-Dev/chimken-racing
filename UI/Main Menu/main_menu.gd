extends Node3D

@onready var camera_3d: Camera3D = $CameraPivot/Camera3D
@onready var camera_pivot: Node3D = $CameraPivot

@export var version_label: Label
@export var animation_player: AnimationPlayer
@export var buttons: Array[Button] = []

func _ready() -> void:
	
	version_label.text = "Version " + ProjectSettings.get_setting("application/config/version")
	camera_3d.make_current()
	
	for button in buttons:
		button.pressed.connect(_on_button_pressed.bind(button.name))
	

func _on_button_pressed(_button_name: String) -> void:
	match _button_name:
		"StartButton":
			animation_player.play_backwards("in")
			await animation_player.animation_finished
			SceneLoader.load_scene("res://UI/Map_selector/map_selector.tscn")
		"OptionButton":
			animation_player.play_backwards("in_2")
			await animation_player.animation_finished
			var option_menu:= OptionMenu.new_instance()
			add_child(option_menu)
			await option_menu.menu_closed
			animation_player.play("in_2")
		"QuitButton":
			animation_player.play_backwards("in")
			await animation_player.animation_finished
			get_tree().quit()




func _process(delta: float) -> void:
	camera_pivot.rotate_y(delta * 0.2)
