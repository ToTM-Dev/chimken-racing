extends Node3D

@onready var animation_player: AnimationPlayer = $CanvasLayer/UI/AnimationPlayer
@onready var start_button: Button = $CanvasLayer/UI/Main/StartButton
@onready var camera_3d: Camera3D = $CameraPivot/Camera3D
@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
	animation_player.play("in")
	start_button.grab_focus()
	camera_3d.make_current()
	

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(load("res://UI/Map_selector/map_selector.tscn"))

#func _process(_delta: float) -> void:
	#button.add_theme_font_size_override("font_size", floor(sin(Time.get_ticks_msec()/500.0)*40)+70)


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _process(delta: float) -> void:
	camera_pivot.rotate_y(delta * 0.2)
