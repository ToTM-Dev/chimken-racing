extends Node3D
class_name Check

@onready var portal: MeshInstance3D = $Portal
@onready var area_3d: Area3D = $Area3D

signal car_passed

func activate():
	portal.visible = true
	area_3d.set_deferred("monitoring", true)

func desactivate():
	portal.visible = false
	area_3d.set_deferred("monitoring", false)


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is RaycastCar:
		emit_signal("car_passed")
		desactivate()
