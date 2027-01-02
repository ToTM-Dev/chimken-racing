extends Node3D


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is RaycastCar:
		SignalBus.boost_car.emit(500, 0.6)
