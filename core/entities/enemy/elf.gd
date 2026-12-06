
extends CharacterBody2D
class_name Enemy

@export var highlight_delay: float = 0.3

var highlighted: bool = false


func highlight() -> void:
	if highlighted:
		return
	
	highlighted = true
	
	await get_tree().create_timer(highlight_delay).timeout
	
	$Highlight.show()
	
	var detection_area = $HighlightArea
	
	for body in detection_area.get_overlapping_bodies():
		if body == self:
			continue
		
		if body is Enemy and body.highlighted:
			continue
		
		if !body.has_method("highlight"):
			continue
		
		var ray = RayCast2D.new()
		ray.target_position = to_local(body.global_position)
		ray.collision_mask = $HighlightArea.collision_mask
		ray.add_exception(self)
		
		add_child(ray)
		ray.force_raycast_update()
		
		var collider = ray.get_collider()
		ray.queue_free()
		
		if collider != body:
			continue
		
		print("Found body: ", body.name)
		body.highlight()
