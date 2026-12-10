extends Node2D

const INTERACT_ACTIONS: PackedStringArray = [
	"interact_first",
	"interact_second",
	"interact_third",
]

const RING_MAX_FRAME: int = 49

@onready var intr_display: CanvasItem = %InteractionDisplay
@onready var intr_text: Label = %IntrText
@onready var outer_ring: AnimatedSprite2D = %OuterRing

@export_category("Effect")
@export var sprite_hover_mod: Color = Color(1.5, 1.4, 1.2, 1.0)
@export var intr_display_hover_mod: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var intr_display_original_mod: Color = Color(1.0, 1.0, 1.0, 0.0)

@export_category("Speed")
@export var transition_speed: float = 10.0
@export var outer_ring_transition_speed: float = 10.0

var intr_target_mod: Color
var active_sprite: CanvasItem
var sprite_original_mods: Dictionary = {}
var animation_progress: float = 0.0

var intr_duration: float = 1.0
var can_interact: bool = true
var inside_intr_area: bool = false

var _current_key: String = ""
var _current_callback: Callable = Callable()


func _ready() -> void:
	intr_display.modulate = intr_display_original_mod
	intr_target_mod = intr_display_original_mod


func on_intr_area_entered(sprite: CanvasItem) -> void:
	if not is_instance_valid(sprite):
		return

	if is_instance_valid(active_sprite) and active_sprite != sprite:
		_restore_sprite_modulate(active_sprite)

	if not sprite_original_mods.has(sprite):
		sprite_original_mods[sprite] = sprite.modulate

	active_sprite = sprite
	intr_target_mod = intr_display_hover_mod
	inside_intr_area = true


func on_intr_area_exited(sprite: CanvasItem) -> void:
	if active_sprite != sprite:
		return

	_restore_sprite_modulate(sprite)

	var closest_area = InteractionManager.get_closest_area()
	if is_instance_valid(closest_area) and is_instance_valid(closest_area.sprite):
		on_intr_area_entered(closest_area.sprite)
	else:
		active_sprite = null
		intr_target_mod = intr_display_original_mod
		inside_intr_area = false


func _process(delta: float) -> void:
	_update_sprite_highlight(delta)
	intr_display.modulate = intr_display.modulate.lerp(intr_target_mod, transition_speed * delta)

	if not inside_intr_area:
		_fade_ring_out(delta)
		_reset_hold_state()
		can_interact = true
		_current_callback = Callable()
		return

	_update_intr_text()

	if not can_interact:
		_fade_ring_out(delta)
		if not _any_interact_held():
			can_interact = true
		return

	var pressed_key := _get_just_pressed_interactable()
	if pressed_key != "":
		_begin_interaction(pressed_key)

	_update_ring_visibility(delta)
	_process_hold_interaction(delta)


func _restore_sprite_modulate(sprite: CanvasItem) -> void:
	if is_instance_valid(sprite) and sprite_original_mods.has(sprite):
		sprite.modulate = sprite_original_mods[sprite]


func _update_sprite_highlight(delta: float) -> void:
	if not is_instance_valid(active_sprite):
		return

	var target: Color = sprite_hover_mod if inside_intr_area else sprite_original_mods.get(active_sprite, Color.WHITE)
	active_sprite.modulate = active_sprite.modulate.lerp(target, transition_speed * delta)


func _get_active_interactables() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var closest_area = InteractionManager.get_closest_area()

	for key in InteractionManager.interactables:
		var item: Dictionary = InteractionManager.interactables[key]
		var _owner = item.get("Owner")
		if _owner != null and _owner != closest_area:
			continue
		var entry := item.duplicate()
		entry["_key"] = key
		result.append(entry)

	return result


func _get_interactable_by_index(index: int) -> Dictionary:
	var active := _get_active_interactables()
	var zero_based := index - 1
	if zero_based < 0 or zero_based >= active.size():
		return {}
	return active[zero_based]


func _update_intr_text() -> void:
	var active := _get_active_interactables()
	var lines: PackedStringArray = []

	for i in range(active.size()):
		var item := active[i]
		var keybind := _get_keybind_label(i)
		lines.append("%s [%s]" % [item.get("Text", ""), keybind])

	intr_text.text = "\n".join(lines)


func _get_keybind_label(slot_index: int) -> String:
	if slot_index < 0 or slot_index >= INTERACT_ACTIONS.size():
		return ""
	var events := InputMap.action_get_events(INTERACT_ACTIONS[slot_index])
	if events.is_empty():
		return ""
	return events[0].as_text().trim_suffix(" (Physical)")


func _get_just_pressed_interactable() -> String:
	for i in range(INTERACT_ACTIONS.size()):
		if Input.is_action_just_pressed(INTERACT_ACTIONS[i]):
			var item := _get_interactable_by_index(i + 1)
			if not item.is_empty():
				return item.get("_key", "")
	return ""


func _get_held_interactable() -> Dictionary:
	for i in range(INTERACT_ACTIONS.size()):
		if Input.is_action_pressed(INTERACT_ACTIONS[i]):
			var item := _get_interactable_by_index(i + 1)
			if not item.is_empty():
				return item
	return {}


func _any_interact_held() -> bool:
	for action in INTERACT_ACTIONS:
		if Input.is_action_pressed(action):
			return true
	return false


func _begin_interaction(key: String) -> void:
	if not InteractionManager.interactables.has(key):
		return

	var interactable: Dictionary = InteractionManager.interactables[key]
	intr_duration = float(interactable.get("IntrDuration", 0.0))
	_current_key = key

	var callback: Variant = interactable.get("Callback", Callable())
	_current_callback = callback if callback is Callable else Callable()

	if intr_duration <= 0.0:
		_complete_interaction()
		return

	if outer_ring.sprite_frames and outer_ring.sprite_frames.has_animation("default"):
		outer_ring.sprite_frames.set_animation_speed("default", 50.0 / intr_duration)


func _process_hold_interaction(delta: float) -> void:
	var held_item := _get_held_interactable()
	if held_item.is_empty():
		_reset_hold_state()
		return

	var key: String = held_item.get("_key", "")
	if key != _current_key:
		_begin_interaction(key)

	if intr_duration <= 0.0:
		_reset_hold_state()
		return

	animation_progress = minf(animation_progress + delta / intr_duration, 1.0)
	outer_ring.frame = int(animation_progress * RING_MAX_FRAME)

	if animation_progress >= 1.0:
		_complete_interaction()


func _complete_interaction() -> void:
	can_interact = false
	_reset_hold_state()
	if _current_callback.is_valid():
		_current_callback.call()
	_current_callback = Callable()


func _reset_hold_state() -> void:
	animation_progress = 0.0
	outer_ring.frame = 0


func _update_ring_visibility(delta: float) -> void:
	var target_alpha := 0.0 if (outer_ring.frame == 0 or outer_ring.frame >= RING_MAX_FRAME) else 1.0
	var target_color := Color(1.0, 1.0, 1.0, target_alpha)
	outer_ring.modulate = outer_ring.modulate.lerp(target_color, outer_ring_transition_speed * delta)


func _fade_ring_out(delta: float) -> void:
	outer_ring.modulate = outer_ring.modulate.lerp(Color(1.0, 1.0, 1.0, 0.0), outer_ring_transition_speed * delta)
