extends BaseBehaviour
class_name PickupItemBehaviour

func _init(entity:EntityAI, config:Dictionary).(entity, config):
	pass

func check() -> bool:
	if _entity.get_nearby_items().size() > 0:
		Utility.print_debug("PICKUP ITEM", _entity)
		return true
	return false
	
func _handler() -> void:
	var sfx = _config.get("sfx", null)
	var nearby_items:Array = _entity.get_nearby_items()
	var item:Item = nearby_items.pick_random()
	var start:Vector2 = _entity.position
	var end:Vector2 = item.rect_position
	
	if sfx:
		_audio.play_sound(_entity.position, sfx)
		
	item.get_parent().remove_child(item)
	item.pickup(_entity)
	
	var on_pickup_hook = Utility.call_funcref(_config.get("on_pickup", null), [
		item
	])
	if on_pickup_hook is GDScriptFunctionState: 
		yield(on_pickup_hook, "completed")
	
	if start == end:
		return
	
	if not _entity.is_path_hidden(start / GRID_SIZE, end / GRID_SIZE):
		yield(_entity.play_melee_animation(start, end), 'completed')
		
