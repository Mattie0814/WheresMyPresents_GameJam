extends Node2D
class_name Plant


func _ready() -> void:
	$Cooldown.timeout.connect(check_surroundings)


func check_surroundings() -> void:
	var detection_area = $DetectionArea

	for body in detection_area.get_overlapping_bodies():
		if body is Enemy and body.highlighted:
			continue
		
		if !body.has_method("highlight"):
			continue
		
		var ray = RayCast2D.new()
		ray.target_position = to_local(body.global_position)
		ray.collision_mask = $DetectionArea.collision_mask
		add_child(ray)
		
		ray.force_raycast_update()
		
		var collider = ray.get_collider()
		ray.queue_free()
		
		if collider != body:
			continue
		
		if body.has_method("highlight"):
			body.highlight()
			print("Found body: ", body.name)
			return
