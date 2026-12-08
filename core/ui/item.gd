extends TextureRect
class_name Item

var id: StringName = &""


func _init(item_id: StringName = &"", item_texture: CompressedTexture2D = null) -> void:
	id = item_id
	texture = item_texture
