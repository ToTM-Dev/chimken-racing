extends Control


@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("in_out")
	await animation_player.animation_finished
	get_tree().change_scene_to_packed(load("res://UI/Main Menu/Main_menu.tscn"))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		SceneLoader.load_scene("res://UI/Main Menu/Main_menu.tscn")
