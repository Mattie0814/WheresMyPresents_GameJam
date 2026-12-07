extends Node


var inventory: Dictionary[StringName, ItemPickup] = {}

signal game_start
signal player_spotted


func _ready() -> void:
	game_start.connect(_on_game_start)
	player_spotted.connect(_on_player_spotted)


func add_item(item: ItemPickup) -> void:
	if item == null:
		return
	
	inventory[item.item_id] = item
	
	var hud = get_tree().get_first_node_in_group("Hud")
	var item_node = Item.new(item.item_id, item.item_texture)
	
	hud.add_item(item_node)


func remove_item(item: ItemPickup) -> void:
	if item == null:
		return
	
	if !inventory.has(item):
		return
	
	inventory.erase(item)
	
	var hud = get_tree().get_first_node_in_group("Hud")
	
	hud.remove_item(item)


func has_item(item: StringName) -> bool:
	return inventory.has(item)


func _on_game_start() -> void:
	var cam = get_tree().get_first_node_in_group("PlayerCam")
	
	if cam == null:
		push_error("Couldn't find Player Cam")
	
	cam.enabled = true


func _on_player_spotted() -> void:
	var cam = get_tree().get_first_node_in_group("PlayerCam")
	
	if cam == null:
		push_error("Couldn't find Player Cam")
	
	cam.enabled = true
