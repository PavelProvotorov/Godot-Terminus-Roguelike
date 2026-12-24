extends Item

const damage:int = 2

func _init():
	category = CATEGORY.MELEE_WEAPON
	action = MeleeItem.new(self, {
		"on_use": funcref(self, "on_use"),
		"on_damage": funcref(self, "on_damage"),
		"get_damage": funcref(self, "get_damage"),
		"get_targets": funcref(self, "get_targets"),
		"sfx": Resources.SOUNDS.hit_0,
	})
	Callback.add(Callback.TYPE.TURN_SKIP, funcref(self, "_on_turn_skip_callback"), self)

func get_targets(origin_pos:Vector2, impact_pos:Vector2) -> Array:
	return get_reachable_targets([impact_pos], impact_pos)
	
func get_damage(distance:int, offset:int) -> int:
	return damage
	
func on_damage(target:Entity2D, alive:bool, received_damage:int) -> void:
	if Utility.get_chance(35):
		target.add_buff('stun', 2)

func _on_turn_skip_callback(entity:Entity2D):
	if not is_equiped():
		return 
		
	if not entity == self._entity:
		return
	
	_audio.play_sound(self._entity.position, Resources.SOUNDS.use)
	entity.add_buff('bulwark', 1, true)
