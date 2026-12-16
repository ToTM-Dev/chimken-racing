extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	animation_player.play("in")

func _on_button_pressed() -> void:
	get_tree().change_scene_to_packed(load("res://Maps/base_map/map.tscn"))
