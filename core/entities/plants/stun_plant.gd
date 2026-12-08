extends Plant
class_name StunPlant


func _ready() -> void:
	super._ready()
	if not checked_surounding.is_connected(stun_enemies):
		checked_surounding.connect(stun_enemies)


func stun_enemies() -> void:
	for enemy in enemies_found:
		if !enemy.has_method("stun"):
			continue
		
		enemy.stun()
