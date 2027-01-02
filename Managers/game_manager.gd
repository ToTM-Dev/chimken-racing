extends Node

var in_pause_menu: bool = false
var active_environement : Environment = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().scene_changed.connect(_on_current_scene_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit") and PhotoManager.photo_mode==0 and !in_pause_menu:
		in_pause_menu = true
		var pause_menu:= PauseMenu.new_instance()
		add_child(pause_menu)
		get_tree().paused = true
		await pause_menu.menu_closed
		get_tree().paused = false
		in_pause_menu = false

func _on_current_scene_changed():
	SettingsManager.apply_settings()
	if get_tree().current_scene.name == "Map":
		SignalBus.show_ui.emit()
		
		if get_tree().current_scene.get_child(1) is WorldEnvironment:
			active_environement = get_tree().current_scene.get_child(1).environment
		else:
			active_environement = null
