extends Node2D
class_name ItemPickup

@export var item_id: StringName = &""
@export var item_texture: CompressedTexture2D = null

var active_area: InteractionArea


func _ready() -> void:
	$Sprite2D.texture = item_texture


func on_intr_area_entered(area: InteractionArea = null):
	active_area = area
	handle_text(area)


func on_intr_area_exited(area: InteractionArea = null):
	InteractionManager.clear_interactables_for_area(area)
	if active_area == area:
		active_area = null


func handle_text(area: InteractionArea = null):
	InteractionManager.clear_interactables_for_area(area)
	
	InteractionManager.add_interactable(str("Pickup ", item_id), 0, Callable(self, "_pick_up_item"), area)

func _pick_up_item() -> void:
	GameManager.add_item(self)
	
	queue_free()
