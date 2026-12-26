extends Node3D


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is RaycastCar:
		var forward_dir: Vector3 = -body.global_basis.z.normalized()
		body.apply_central_impulse(forward_dir * 1000)
