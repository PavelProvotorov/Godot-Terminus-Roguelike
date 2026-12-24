extends Enemy2D

var ambushed:bool = false

func _ready():
	behaviours = [
		AmbushBehaviour.new(self, {
			"close_in": true,
			"post_hook": funcref(self, "post_ambush")
		}),
		MeleeBehaviour.new(self, {
			"post_hook": funcref(self, "post_melee")
		}),
		MoveBehaviour.new(self, {
			"post_hook": funcref(self, "post_move")
		}),
	]
	attack_range = 1
	melee_damage = 2
	health = 4
	speed = 1
	
func post_ambush():
	ambushed = true
	
func post_move():
	var reachable:bool = (path.size()-2) <= attack_range
	if ambushed and self.path.size() == 3 and target_in_sight() and reachable:
		target.add_buff('cripple', 2)
	ambushed = false

func post_melee():
	if Utility.get_chance(45):
		target.add_buff('cripple', 2)
		self.add_buff('strength', 2)
