extends CharacterBody2D
class_name PlantPot

const PLANT_SCENE = preload("res://core/entities/plants/plant.tscn")

@export var has_plant: bool = false

@export var plant: Plant

func spawn_plant() -> void:
	if has_plant:
		return
	
	plant = PLANT_SCENE.instantiate()
	add_child(plant)
	has_plant = true
