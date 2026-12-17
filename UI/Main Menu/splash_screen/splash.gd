extends Control


@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("in_out")

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	# Use `load()` instead of `preload()` to avoid delaying the splash screen's appearance.
	get_tree().change_scene_to_packed(load("res://UI/Main Menu/Main_menu.tscn"))
