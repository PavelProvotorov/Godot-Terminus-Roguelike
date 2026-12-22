extends Item

const damage:int = 3

func _init():
	category = CATEGORY.MELEE_WEAPON
	action = MeleeItem.new(self, {
		"on_use": funcref(self, "on_use"),
		"get_damage": funcref(self, "get_damage"),
		"get_targets": funcref(self, "get_targets"),
		"sfx": Resources.SOUNDS.hit_0,
	})

func get_targets(origin_pos:Vector2, impact_pos:Vector2) -> Array:
	return get_reachable_targets([impact_pos], impact_pos)
	
func get_damage(distance:int, offset:int) -> int:
	return damage
	
func on_use(origin_pos:Vector2, impact_pos:Vector2) -> void:
	
	if not Utility.get_chance(35):
		return
	
	var nearby_cells = Utility.get_nearby_cells_8(origin_pos)
	var entities:Array = get_reachable_targets(
		nearby_cells, 
		impact_pos
	)
	
	_audio.play_sound(_entity.position, Resources.SOUNDS.zap)
	for entity in entities:
		if _entity.is_entity_hostile(entity):
			entity.receive_damage(_entity, 1)
	
	for cell in nearby_cells:
		if not self.level.is_tile_blocking(cell / grid_size):
			_sprite_animations.add_animation(SpriteAnimations2D.TYPE.SPARK, self.level, cell)
