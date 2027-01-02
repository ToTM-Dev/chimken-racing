extends Node

signal settings_changed

var ssao_enable : bool = false:
	set(value):
		ssao_enable = value
		settings_changed.emit()
var fullscreen_enable : bool = false:
	set(value):
		fullscreen_enable = value
		if fullscreen_enable:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		settings_changed.emit()
var fog_enable : bool = true:
	set(value):
		fog_enable = value
		settings_changed.emit()

func _ready() -> void:
	settings_changed.connect(_on_settings_changed)

func  _to_string() -> String:
	return "Fullscreen: %s, SSAO: %s, Fog: %s" % [fullscreen_enable, ssao_enable,fog_enable]

func apply_settings():
	print(self)
	
	if GameManager.active_environement:
		GameManager.active_environement.ssao_enabled = ssao_enable
		GameManager.active_environement.fog_enabled = fog_enable

func _on_settings_changed():
	apply_settings()
