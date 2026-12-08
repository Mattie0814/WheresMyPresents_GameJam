extends Node

var player: PlayerController = null

var active_areas: Array[InteractionArea] = []
var interactables: Dictionary = {}


func register_interaction_area(area: InteractionArea) -> void:
	if not is_instance_valid(area) or active_areas.has(area):
		return

	active_areas.append(area)


func unregister_interaction_area(area: InteractionArea) -> void:
	active_areas.erase(area)
	clear_interactables_for_area(area)


func get_closest_area() -> InteractionArea:
	player = GameManager.get_player()
	
	if player == null or active_areas.is_empty():
		return null

	_remove_invalid_areas()
	if active_areas.is_empty():
		return null

	var closest := active_areas[0]
	var closest_dist_sq := player.global_position.distance_squared_to(closest.global_position)

	for i in range(1, active_areas.size()):
		var area := active_areas[i]
		var dist_sq := player.global_position.distance_squared_to(area.global_position)
		if dist_sq < closest_dist_sq:
			closest = area
			closest_dist_sq = dist_sq

	return closest


func add_interactable(text: String, intr_duration: float, callback: Callable, _owner: Node = null) -> void:
	var key := text if _owner == null else "%s@%d" % [text, _owner.get_instance_id()]
	interactables[key] = {
		"Text": text,
		"IntrDuration": intr_duration,
		"Callback": callback,
		"Owner": _owner,
	}


func clear_interactables_for_area(area: InteractionArea) -> void:
	if area == null:
		return

	var keys_to_remove: Array[String] = []
	for key in interactables:
		var interactable: Dictionary = interactables[key]
		if interactable.get("Owner") == area:
			keys_to_remove.append(key)

	for key in keys_to_remove:
		interactables.erase(key)


func _remove_invalid_areas() -> void:
	for i in range(active_areas.size() - 1, -1, -1):
		if not is_instance_valid(active_areas[i]):
			active_areas.remove_at(i)
