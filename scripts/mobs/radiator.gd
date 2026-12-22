extends Enemy2D

func _ready():
	behaviours = [
		AmbushBehaviour.new(self, {
			"close_in": true,
			"pre_hook": funcref(self, "radiate")
		}),
		MeleeBehaviour.new(self, {
			"pre_hook": funcref(self, "radiate")
		}),
		MoveBehaviour.new(self, {}),
		WanderBehaviour.new(self, {}),
	]
	blood = Blood.COLOUR.GREY
	attack_range = 1
	health = 5
	ranged_damage = 0
	melee_damage = 1
	visibility = 5

func radiate():
	if not Utility.get_chance(30):
		return
		
	var nearby_cells = Utility.get_nearby_cells_8(self.position)
	nearby_cells.append(self.position)
		
	var targets = get_reachable_targets(nearby_cells, self.position)
	
	for target in targets:
		if is_entity_hostile(target) and not target.is_stunned():
			target.add_buff('stun', 1)
	
	for cell in nearby_cells:
		if not self.level.is_tile_blocking(cell / grid_size):
			_sprite_animations.add_animation(SpriteAnimations2D.TYPE.SPARK, self.level, cell)
	
	if target.is_stunned() and Utility.get_chance(50):
		self.add_buff('speed', 1)
#	Without a delay the stun buff animation is not visible on the player
#	Adding a small delay fixes that and allows the player to evaluate the stuation before enemies action
	_audio.play_sound(self.position, Resources.SOUNDS.zap)
	var timer = get_tree().create_timer(0.5)
	yield(timer, "timeout")
