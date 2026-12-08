extends Plant
class_name GunPlant


func _ready() -> void:
	super._ready()
	if not checked_surounding.is_connected(kill_enemies):
		checked_surounding.connect(kill_enemies)


func kill_enemies() -> void:
	for enemy in enemies_found:
		if is_instance_valid(enemy):
			enemy.queue_free()
