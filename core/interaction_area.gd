extends Area2D
class_name InteractionArea

@export var sprite: Node2D
@export var interactable_node: Node

var player: PlayerController = null

var intr_display_instance

func _exit_tree():
	InteractionManager.unregister_interaction_area(self)
	InteractionManager.clear_interactables_for_area(self)

func _ready():
	_connect_signals()


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	
	if !body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
		
	if !body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D):
	if body is not PlayerController:
		return
	
	InteractionManager.register_interaction_area(self)
	if is_instance_valid(interactable_node) and interactable_node.has_method("on_intr_area_entered"):
		interactable_node.on_intr_area_entered(self)
	
	if not is_instance_valid(intr_display_instance):
		intr_display_instance = body.get_node_or_null("InteractionDisplay")
	if is_instance_valid(intr_display_instance) and sprite:
		intr_display_instance.on_intr_area_entered(sprite)


func _on_body_exited(body: Node2D):
	if body is not PlayerController:
		return
	
	InteractionManager.unregister_interaction_area(self)
	if is_instance_valid(interactable_node) and interactable_node.has_method("on_intr_area_exited"):
		interactable_node.on_intr_area_exited(self)
	
	if is_instance_valid(intr_display_instance) and sprite:
		intr_display_instance.on_intr_area_exited(sprite)


func _on_game_start() -> void:
	player = GameManager.get_player()
	
	if is_instance_valid(player):
		intr_display_instance = player.get_node_or_null("InteractionDisplay")
