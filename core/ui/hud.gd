extends CanvasLayer
class_name Hud


func _ready() -> void:
	hide()


func add_item(item: Item) -> void:
	if item == null:
		return
	
	$ItemContainer/HBoxContainer.add_child(item)


func remove_item(item: Item) -> void:
	if item == null:
		return
	
	for i in $ItemContainer/HBoxContainer.get_children():
		if i.id == item.item_id:
			i.queue_free()
			break
