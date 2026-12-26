extends Node

var in_pause_menu: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit") and PhotoManager.photo_mode==0 and !in_pause_menu:
		in_pause_menu = true
		var pause_menu:= PauseMenu.new_instance()
		add_child(pause_menu)
		get_tree().paused = true
		await pause_menu.menu_closed
		get_tree().paused = false
		in_pause_menu = false
