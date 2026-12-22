extends Buff

func _ready():
	icon = Resources.icon_regeneration
	original_name = 'regeneration'
	_sprite_animations.add_animation(SpriteAnimations2D.TYPE.REGENERATION, self)

func _on_buff_tick_hook() -> void:
	target.restore_health(1)
