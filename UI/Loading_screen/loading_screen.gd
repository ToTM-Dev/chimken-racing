extends CanvasLayer

signal loading_screen_ready

@export var animation_player: AnimationPlayer
@onready var wheel: Sprite2D = $Wheel

func _ready() -> void:
	await animation_player.animation_finished
	loading_screen_ready.emit()
	wheel.show()

func _on_progress_changed(_new_value: float) -> void:
	wheel.global_rotation = _new_value * 5

func _on_load_finished() -> void:
	wheel.hide()
	animation_player.play_backwards("transition")
	await animation_player.animation_finished
	queue_free()
