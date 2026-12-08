extends Plant
class_name NoisePlant


func _ready() -> void:
	super._ready()
	if not checked_surounding.is_connected(distract_enemies):
		checked_surounding.connect(distract_enemies)


func distract_enemies() -> void:
	for enemy in enemies_found:
		if !enemy.has_method("distract"):
			continue
		
		enemy.distract(self)
