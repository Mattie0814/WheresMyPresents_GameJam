extends Node

var active_areas: Array[InteractionArea] = []
var interactables: Dictionary = {}

func register_interaction_area(area: InteractionArea) -> void:
	if active_areas.has(area):
		return
	
	active_areas.append(area)


func unregister_interaction_area(area: InteractionArea) -> void:
	if active_areas.has(area):
		active_areas.erase(area)
	clear_interactables_for_area(area)


func get_closest_area() -> InteractionArea:
	var player: PlayerController = get_tree().get_first_node_in_group("Player")
	
	if player == null:
		return
	
	if active_areas.is_empty():
		return
	
	var closest: InteractionArea = null
	for area in active_areas:
		if is_instance_valid(area):
			closest = area
			break
	
	if closest == null:
		active_areas.clear()
		return
	
	for area in active_areas:
		if not is_instance_valid(area):
			continue
		if player.global_position.distance_to(area.global_position) < player.global_position.distance_to(closest.global_position):
			closest = area 
	
	return closest


func add_interactable(text: String, intr_duration: float, callback: Callable, _owner: Node = null) -> void:
	var key = text if _owner == null else "%s@%d" % [text, _owner.get_instance_id()]
	interactables[key] = {
		"Text": text,
		"IntrDuration": intr_duration,
		"Callback": callback,
		"Owner": _owner
	}


func clear_interactables_for_area(area: InteractionArea) -> void:
	var keys_to_remove: Array[String] = []
	for key in interactables:
		var interactable = interactables[key]
		if interactable.get("Owner") == area:
			keys_to_remove.append(key)
	
	for key in keys_to_remove:
		interactables.erase(key)
