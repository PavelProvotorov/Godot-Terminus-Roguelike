extends Enemy2D

func _ready():
	behaviours = [
		MeleeBehaviour.new(self, {
			"post_hook": funcref(self, "trigger_bulwark")
		}),
		MoveBehaviour.new(self, {
			"post_hook": funcref(self, "trigger_bulwark")
		}),
		WanderBehaviour.new(self, {}),
	]
	attack_range = 1
	health = 6
	melee_damage = 3
	blood = Blood.COLOUR.GREEN

func _turn_started_hook():
	if health <= 3:
		add_buff('strength', 10, true)
			
func trigger_bulwark():
	if health <= 5 and Utility.get_chance(45):
		add_buff('bulwark', 1, true)
