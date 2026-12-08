extends CharacterBody2D
class_name PlantPot

const GLOW_PLANT_SCENE = preload("uid://bemvl8dajinkx")
const STUN_PLANT_SCENE = preload("uid://b5aj71ehqkks0")
const WALL_PLANT_SCENE = preload("uid://ciup8wlfr84lh")
const GUN_PLANT_SCENE = preload("uid://dj0ssb71c73bo")
const NOISE_PLANT_SCENE = preload("uid://dll72yoc1ggwm")

@export var has_plant: bool = false

@export var plant: Plant


func spawn_plant(type: int) -> void:
	if has_plant:
		return

	var scene: PackedScene = null
	match type:
		0:
			scene = GLOW_PLANT_SCENE
		1:
			scene = STUN_PLANT_SCENE
		2:
			scene = WALL_PLANT_SCENE
		3:
			scene = NOISE_PLANT_SCENE
		4:
			scene = GUN_PLANT_SCENE
		_:
			push_warning("PlantPot: Invalid plant type %d" % type)
			return

	plant = scene.instantiate() as Plant
	if plant == null:
		push_error("PlantPot: Failed to instantiate plant type %d" % type)
		return

	add_child(plant)
	has_plant = true
	GameManager.plant_placed.emit(plant)


func destroy_plant() -> void:
	if !has_plant:
		return

	for i in get_children():
		if i is Plant:
			i.queue_free()
	
	plant = null
	has_plant = false
