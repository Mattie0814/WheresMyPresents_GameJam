extends Node2D
class_name Plant

@export var detection_area: Area2D = null
@export_range(0, 2.0, 0.05) var cooldown_seconds: float = 1.0

var enemies_found: Array[EnemyElf]

signal checked_surounding


func _ready() -> void:
	var cooldown := get_node_or_null("Cooldown") as Timer
	if cooldown == null:
		return
	
	cooldown.wait_time = cooldown_seconds
	cooldown.one_shot = cooldown.wait_time > 0
	cooldown.autostart = true
	if not cooldown.timeout.is_connected(check_surroundings):
		cooldown.timeout.connect(check_surroundings)
	cooldown.start()


func check_surroundings() -> void:
	if detection_area == null:
		return
	
	enemies_found.clear()
	for body in detection_area.get_overlapping_bodies():
		if body is not EnemyElf or not is_instance_valid(body):
			continue

		var ray_query := PhysicsRayQueryParameters2D.create(global_position,body.global_position,detection_area.collision_mask)
		var collision := get_world_2d().direct_space_state.intersect_ray(ray_query)
		if collision.is_empty() or collision.get("collider") != body:
			continue

		enemies_found.append(body)

	if not enemies_found.is_empty():
		checked_surounding.emit()
