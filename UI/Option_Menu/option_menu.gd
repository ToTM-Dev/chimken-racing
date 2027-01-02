class_name OptionMenu extends CanvasLayer

@export var animation_player: AnimationPlayer
@export var buttons: Array[Button]
@export var check_boxes: Array[CheckBox]
@export var sliders    : Array[Slider]
@export var scaling_label: Label

const scene: PackedScene = preload("res://UI/Option_Menu/option_menu.tscn")
signal menu_closed

var fullscreen_checkbox: CheckBox = null

enum Menus {MAIN, GRAPHICS, SOUND, CONTROLS}

var active_menu: int = 0

func _ready() -> void:
	await animation_player.animation_finished
	
	for button in buttons:
		button.pressed.connect(_on_button_pressed.bind(button.name))
	
	for checkbox in check_boxes:
		match checkbox.name:
			"FullscreenCheckBox":
				checkbox.button_pressed = SettingsManager.fullscreen_enable
			"SSAOCheckBox":
				checkbox.button_pressed = SettingsManager.ssao_enable
			"FogCheckBox":
				checkbox.button_pressed = SettingsManager.fog_enable
		
		checkbox.toggled.connect(_on_checkbox_toggled.bind(checkbox.name))
	
	for slider in sliders:
		if slider.name.left(-7) == "3dScaling":
			slider.value = get_tree().root.scaling_3d_scale
			if scaling_label:
				scaling_label.text = str(slider.value * 100) + "%"
		slider.value_changed.connect(_on_slider_value_changed.bind(slider.name))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if active_menu == Menus.MAIN:
			_quit()
		elif active_menu == Menus.GRAPHICS:
			SettingsManager.apply_settings()
			animation_player.play_backwards("graphics_transition")
			await animation_player.animation_finished
			active_menu = Menus.MAIN

func _on_button_pressed(_button_name: String) -> void:
	if animation_player.is_playing(): return
	
	match _button_name:
		"ReturnButton1":
			_quit()
		"ReturnButton2":
			SettingsManager.apply_settings()
			animation_player.play_backwards("graphics_transition")
			await animation_player.animation_finished
			active_menu = Menus.MAIN
		"GraphicsButton":
			animation_player.play("graphics_transition")
			await animation_player.animation_finished
			active_menu = Menus.GRAPHICS


func _on_checkbox_toggled(toggled_on: bool, check_box_name: String):
	match check_box_name.left(-8):
		"Fullscreen":
			SettingsManager.fullscreen_enable = toggled_on
		"SSAO":
			SettingsManager.ssao_enable = toggled_on
		"Fog":
			SettingsManager.fog_enable = toggled_on

func _on_slider_value_changed(value: float, slider_name: String):
	match slider_name.left(-7):
		"3dScaling":
			get_tree().root.scaling_3d_scale = value
			if scaling_label:
				scaling_label.text = str(value*100) + "%"


func _quit() -> void:
	animation_player.play_backwards("transition")
	await animation_player.animation_finished
	menu_closed.emit()
	queue_free()

static func new_instance() -> OptionMenu:
	return scene.instantiate()
