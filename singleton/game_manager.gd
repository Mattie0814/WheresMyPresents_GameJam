extends Node


var inventory: Dictionary[StringName, ItemPickup] = {}

signal game_start


func _ready() -> void:
	game_start.connect(_on_game_start)


func add_item(item: ItemPickup) -> void:
	if item == null:
		return
	
	inventory[item.item_id] = item
	
	var hud = get_tree().get_first_node_in_group("Hud")
	
	var item_container = hud.get_node_or_null("ItemContainer/HBoxContainer")
	
	var item_node = Item.new(item.item_id, item.item_texture)

	item_container.add_child(item_node)


func remove_item(item: ItemPickup) -> void:
	if item == null:
		return
	
	if !inventory.has(item):
		return
	
	inventory.erase(item)
	
	var hud = get_tree().get_first_node_in_group("Hud")
	
	var item_container = hud.get_node_or_null("ItemContainer/HBoxContainer")
	
	for i in item_container.get_children():
		if i.id == item.item_id:
			i.queue_free()
			break


func has_item(item: StringName) -> bool:
	return inventory.has(item)


func _on_game_start() -> void:
	var cam = get_tree().get_first_node_in_group("PlayerCam")
	
	if cam == null:
		push_error("Couldn't find Player Cam")
	
	cam.enabled = true
