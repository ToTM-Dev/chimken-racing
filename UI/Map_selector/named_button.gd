extends Button
class_name NamedButton

signal pressed_2

func _ready() -> void:
	connect("pressed", _on_pressed)


func _on_pressed():
	emit_signal("pressed_2", name)
