extends Enemy2D

func _ready():
	behaviours = [
		MeleeBehaviour.new(self, {
			"post_hook": funcref(self, "post_melee")
		}),
		PickupItemBehaviour.new(self, {
			"on_pickup": funcref(self, "on_pickup"),
			"sfx": Resources.SOUNDS.acid
		}),
		MoveBehaviour.new(self, {}),
	]
	blood = Blood.COLOUR.GREEN
	speed = 1
	attack_range = 1
	health = 3
	melee_damage = 1
	
func post_melee():
	var steal_amount:int = randi() % 2 + 1
	if get_chance(50): 
		_audio.play_sound(self.position, Resources.SOUNDS.acid)
		target.whitdraw_ammo(steal_amount)

func on_pickup(item:Item):
	var item_pos = item.rect_position
	
	var blood_splatter:Blood = Resources.sprite_blood.instance()
	blood_splatter.set_colour(Blood.COLOUR.GREEN)
	self.level.add_decorative_sprite(blood_splatter, item_pos)
	
	item.remove_item()
