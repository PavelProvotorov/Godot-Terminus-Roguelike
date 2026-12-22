extends AnimatedSprite
class_name OneOffAnimation

func _init():
	connect("animation_finished", self, '_on_animation_finished')
	z_index = 6

func _on_animation_finished() -> void:
	queue_free()
