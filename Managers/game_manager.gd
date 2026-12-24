extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit") and PhotoManager.photo_mode==0:
		get_tree().change_scene_to_file("res://UI/Main Menu/Main_menu.tscn")
