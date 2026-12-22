extends Item

var flash_distance = 4

func _init():
	description = "<Thunderflash>: Portable distraction device which stuns targets in close proximity to the user;"
	action = ConsumeItem.new(self, {
		"on_check": funcref(self, "on_check"),
		"on_use": funcref(self, "on_use"),
		"use_turn": true,
	})
	
func on_check() -> bool:
	return true

func on_use() -> void:
	var targets = get_flash_targets()
	var visible_cells = get_visible_cells(_entity.position, flash_distance)
	_audio.play_sound(_entity.position, Resources.SOUNDS.use)
		
	for cell in visible_cells:
		var final_cell = cell * grid_size
		if final_cell != _entity.position:
			_sprite_animations.add_animation(SpriteAnimations2D.TYPE.SPARK, self.level, final_cell)
		
	for target in targets:
		target.add_buff('stun', 4, true)
		
		if target is Enemy2D:
			target.set_active(false)

func get_flash_targets() -> Array:
	var shadowcast = BaseShadowcaster.new(funcref(self.level, 'is_tile_blocking'))
	var reachable_cells = shadowcast.cast(_entity.position / grid_size, flash_distance)
	var entities:Array = get_tree().get_nodes_in_group("ENTITY")
	var targets:Array = []
	
	for entity in entities:
		if (entity.position / grid_size in reachable_cells) and entity != _entity:
			targets.append(entity)
	return targets
