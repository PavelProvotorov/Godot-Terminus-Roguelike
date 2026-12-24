extends Enemy2D

func _ready():
	behaviours = [
		MeleeBehaviour.new(self, {}),
		MoveBehaviour.new(self, {}),
		WanderBehaviour.new(self, {}),
	]
	attack_range = 1
	health = 6
	melee_damage = 3
	blood = Blood.COLOUR.GREEN

func _turn_started_hook():
	if health <= 3:
		add_buff('strength', 10, true)
		
		if Utility.get_chance(25):
			add_buff('bulwark', 1, true)
