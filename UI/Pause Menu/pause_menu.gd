class_name PauseMenu extends CanvasLayer

const pause_menu_scene: PackedScene = preload("res://UI/Pause Menu/pause_menu.tscn")

signal menu_closed

@export var animation_player: AnimationPlayer
@export var buttons: Array[Button]

var option_menu : OptionMenu = null

func _ready() -> void:
	SignalBus.hide_ui.emit()
	await animation_player.animation_finished
	
	for button in buttons:
		if button is Button:
			if button.name == "ResumeButton":
				button.grab_focus()
			button.pressed.connect(_on_button_pressed.bind(button.name))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit") and option_menu == null:
		_quit()


func _on_button_pressed(_button_name: String) -> void:
	match  _button_name:
		"ResumeButton":
			_quit()
		"MainMenuButton":
			SceneLoader.load_scene("res://UI/Main Menu/Main_menu.tscn")
			menu_closed.emit()
			queue_free()
		"OptionButton":
			animation_player.play_backwards("button_in_out")
			await animation_player.animation_finished
			option_menu = OptionMenu.new_instance()
			add_child(option_menu)
			await option_menu.menu_closed
			animation_player.play("button_in_out")
		"QuitButton":
			get_tree().quit()


func _quit() -> void:
	animation_player.play_backwards("transition")
	await animation_player.animation_finished
	menu_closed.emit()
	SignalBus.show_ui.emit()
	queue_free()

static func new_instance() -> PauseMenu:
	return pause_menu_scene.instantiate()
