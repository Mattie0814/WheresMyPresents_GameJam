extends Node

const ITEM_SCENE: PackedScene = preload("uid://ksq2tbveh8ml")

@onready var root: Node = get_tree().get_first_node_in_group("Root")
@onready var hud: Hud = get_tree().get_first_node_in_group("Hud")

signal game_start
signal game_over
@warning_ignore("unused_signal")
signal plant_placed(plant: Plant)

var player: PlayerController = null
var inventory: Dictionary[StringName, ItemPickup] = {}
var current_level: StringName = &"MAIN_MENU"
var current_selected_plant: int = -1

signal selected_plant_changed(type: int)


func _ready() -> void:
	if not game_start.is_connected(_on_game_start):
		game_start.connect(_on_game_start)
	if not game_over.is_connected(_on_game_over):
		game_over.connect(_on_game_over)


func add_item(item: ItemPickup) -> void:
	if not is_instance_valid(item):
		return

	if hud == null:
		return

	var item_node := ITEM_SCENE.instantiate() as Item
	if item_node == null:
		push_warning("GameManager: Failed to instantiate ITEM_SCENE as Item.")
		return
	
	inventory[item.item_id] = item
	
	item_node.id = item.item_id
	item_node.texture = item.item_texture
	hud.add_item(item_node)


func remove_item(item_id: StringName) -> void:
	if item_id.is_empty() or not inventory.has(item_id):
		return

	inventory.erase(item_id)

	if hud != null:
		hud.remove_item(item_id)


func has_item(item_id: StringName) -> bool:
	return not item_id.is_empty() and inventory.has(item_id)


func get_player() -> PlayerController:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("Player") as PlayerController
	return player


func get_root() -> Node:
	if not is_instance_valid(root):
		root = get_tree().get_first_node_in_group("Root")
	return root


func get_current_level() -> StringName:
	return current_level


func get_hud() -> Hud:
	return get_tree().get_first_node_in_group("Hud") as Hud


func get_selected_plant() -> int:
	return current_selected_plant


func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	
	if Input.is_action_just_pressed("select_plant_1"):
		selected_plant_changed.emit(0)
		current_selected_plant = 0
	elif Input.is_action_just_pressed("select_plant_2"):
		selected_plant_changed.emit(1)
		current_selected_plant = 1
	elif Input.is_action_just_pressed("select_plant_3"):
		selected_plant_changed.emit(2)
		current_selected_plant = 2
	elif Input.is_action_just_pressed("select_plant_4"):
		selected_plant_changed.emit(3)
		current_selected_plant = 3
	elif Input.is_action_just_pressed("select_plant_5"):
		selected_plant_changed.emit(4)
		current_selected_plant = 4


func _on_game_start() -> void:
	print("Game Started")
	inventory.clear()


func _on_game_over() -> void:
	pass
