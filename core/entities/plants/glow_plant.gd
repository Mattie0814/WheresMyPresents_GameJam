extends Plant
class_name GlowPlant


func _ready() -> void:
	super._ready()
	if not checked_surounding.is_connected(highlight_enemies):
		checked_surounding.connect(highlight_enemies)


func highlight_enemies() -> void:
	for enemy in enemies_found:
		if !enemy.has_method("highlight"):
			continue
		
		enemy.highlight()
