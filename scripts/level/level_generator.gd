extends Node
class_name Generator2D

const DIRECTIONS = [
	Vector2.UP,
	Vector2.DOWN,
	Vector2.LEFT,
	Vector2.RIGHT
]

const MIN_ROOM_SIZE = 2
const MIN_SPLIT_SIZE = MIN_ROOM_SIZE * 2 + 1
var MAP_HEIGHT:int
var MAP_WIDTH:int
var TILES:Dictionary
var _tilemap:TileMap
var grid_size = 8

func _init(tilemap:TileMap):
	randomize()
	self._tilemap = tilemap
	self.MAP_WIDTH = tilemap.get_used_rect().size.x
	self.MAP_HEIGHT = tilemap.get_used_rect().size.y
	self.TILES = {
		EMPTY = _tilemap.tile_set.find_tile_by_name("TILE_EMPTY"),
		FLOOR = _tilemap.tile_set.find_tile_by_name("TILE_FLOOR"),
		WALL = _tilemap.tile_set.find_tile_by_name("TILE_WALL"),
		DOOR = _tilemap.tile_set.find_tile_by_name("TILE_DOOR"),
		OBJECT = _tilemap.tile_set.find_tile_by_name("TILE_OBJECT"),
		ENTRANCE = _tilemap.tile_set.find_tile_by_name("TILE_ENTRANCE"),
		EXIT = _tilemap.tile_set.find_tile_by_name("TILE_EXIT"),
	}
	generator_generate_level()

func generator_generate_level() -> void:
	generator_clear_level()
	generator_room_subdivide(2, 2, MAP_WIDTH - 1, MAP_HEIGHT - 1)
	generator_clear_dead_ends([TILES.DOOR, TILES.WALL], TILES.FLOOR, TILES.FLOOR)
	generator_fill_one_way_rooms(TILES.FLOOR, TILES.WALL)
	generator_fill_room_centre()
	generator_remove_room_walls([TILES.WALL, TILES.DOOR])
	generator_add_room_arches()
	generator_clear_stray_doors()
	generator_add_passages()

func generator_room_subdivide(x1, y1, x2, y2):
	var w = x2 - x1 + 1
	var h = y2 - y1 + 1
	
	var split_horizontal = randf() < 0.5
	if split_horizontal:
		if w >= MIN_SPLIT_SIZE:
			generator_room_subdivide_width(x1, y1, x2, y2)
		elif h >= MIN_SPLIT_SIZE:
			generator_room_subdivide_height(x1, y1, x2, y2)
	else:
		if h >= MIN_SPLIT_SIZE:
			generator_room_subdivide_height(x1, y1, x2, y2)
		elif w >= MIN_SPLIT_SIZE:
			generator_room_subdivide_width(x1, y1, x2, y2)

func generator_room_subdivide_width(x1, y1, x2, y2):
	var x = rand_range(x1 + MIN_ROOM_SIZE, x2 - MIN_ROOM_SIZE)

	for y in range(y1, y2 + 1):
		_tilemap.set_cell(x, y, TILES.WALL)

	if randf() < 0.5:
		generator_room_subdivide(x1, y1, x - 1, y2)
		generator_room_subdivide(x + 1, y1, x2, y2)
	else:
		generator_room_subdivide(x + 1, y1, x2, y2)
		generator_room_subdivide(x1, y1, x - 1, y2)

	var doory = rand_range(y1 + 1, y2 - 1)
	_tilemap.set_cell(x, doory, TILES.DOOR)

	# Account for walls placed deeper into recursion.
	_tilemap.set_cell(x-1, doory, TILES.FLOOR)
	_tilemap.set_cell(x+1, doory, TILES.FLOOR)

func generator_room_subdivide_height(x1, y1, x2, y2):
	var y = rand_range(y1 + MIN_ROOM_SIZE, y2 - MIN_ROOM_SIZE)

	for x in range(x1, x2 + 1):
		_tilemap.set_cell(x, y, TILES.WALL)

	if randf() < 0.5:
		generator_room_subdivide(x1, y1, x2, y - 1)
		generator_room_subdivide(x1, y + 1, x2, y2)
	else:
		generator_room_subdivide(x1, y + 1, x2, y2)
		generator_room_subdivide(x1, y1, x2, y - 1)

	var doorx = rand_range(x1 + 1, x2 - 1)
	_tilemap.set_cell(doorx, y, TILES.DOOR)
	
	# Account for walls placed deeper into recursion.
	_tilemap.set_cell(doorx, y-1, TILES.FLOOR)
	_tilemap.set_cell(doorx, y+1, TILES.FLOOR)

func generator_clear_dead_ends(ids:Array, check_tile:int, set_tile:int):
	var completed = false

	while !completed:
		completed = true
		var cells = tilemap_get_cells_in_array(ids)

		for cell in cells:
			var count = util_count_nearby_tiles_4(cell, [check_tile])
			if count >= 3:
				_tilemap.set_cellv(cell, set_tile)
				completed = false

	pass

func generator_remove_room_walls(tiles:Array) -> void:
	var walls:Array = generator_get_room_walls(tiles)
	walls.shuffle()
	
	var cells = []
	for i in (randi() % 6 + 1):
		if walls.size() > 2:
			var wall = walls.pick_random()
			cells.append_array(wall)
			walls.erase(wall)
	
	for cell in cells:
		_tilemap.set_cellv(cell, TILES.FLOOR)
	
	generator_clear_dead_ends([TILES.DOOR, TILES.WALL], TILES.FLOOR, TILES.FLOOR)
	pass

func generator_add_columns() -> void:
	var doors = _tilemap.get_used_cells_by_id(TILES.DOOR)
	var cells = []
	doors.shuffle()
	
	for i in (randi() % 4 + 0):
		if doors.size() > 0:
			var door = doors.pick_random()
			cells.append_array(door)
			doors.erase(door)
			
			
	
	for cell in cells:
		_tilemap.set_cellv(cell, TILES.FLOOR)

func generator_get_room_walls(tiles:Array) -> Array:
	var walls = []
	var visited = []
	
	for x in range(0, MAP_WIDTH):
		for y in range(0, MAP_HEIGHT):
			
			var cell = Vector2(x, y)
			if _tilemap.get_cellv(cell) in tiles and !visited.has(cell) and util_count_nearby_tiles_4(cell, [TILES.FLOOR]) >= 2:
				var wall = generator_wall_flood_fill(tiles, cell, visited)
				if wall.size() > 0:
					walls.append(wall)
	return walls

func generator_wall_flood_fill(tiles:Array, start_cell:Vector2, visited:Array):
	var wall = []
	var stack = [start_cell]
	
	while stack:
		var cell = stack.pop_back()
		
		if !visited.has(cell) and _tilemap.get_cellv(cell) in tiles:
			visited.append(cell)
			if util_count_nearby_tiles_4(cell, [TILES.FLOOR]) >= 2:
				wall.append(cell)
			
			for direction in DIRECTIONS:
				var neighbor = cell + direction
				if !visited.has(neighbor) and _tilemap.get_cellv(neighbor) in tiles:
					if util_count_nearby_tiles_4(neighbor, [TILES.FLOOR]) >= 2:
						stack.append(neighbor)
	return wall

func generator_room_apply_padding(room:Array) -> Array:
	var result = []
	for cell in room:
		var count = 0
		count += util_count_nearby_tiles_4(cell, [TILES.WALL, TILES.DOOR])
		if count == 0:
			result.append(cell)
			
	return result

func generator_get_rooms(tile:int):
	var rooms = []
	var visited = []
	
	for x in range(0, MAP_WIDTH):
		for y in range(0, MAP_HEIGHT):
			
			var cell = Vector2(x, y)
			if _tilemap.get_cellv(cell) == tile and !visited.has(cell):
				var room = generator_room_flood_fill(tile, cell, visited)
				if room.size() > 0:
					rooms.append(room)
	return rooms

func generator_add_passages() -> void:
	var exit:Vector2
	var entrance:Vector2
	var cells = _tilemap.get_used_cells_by_id(TILES.WALL)
	
	cells.shuffle()
	
	for cell in cells:
		var wall_count:int = util_count_nearby_tiles_8(cell, [TILES.WALL])
		var floor_cells:Array = util_get_nearby_tiles_4(cell, [TILES.FLOOR])
		var diagonal_cells:Array = util_get_diagonal_tiles(cell, [TILES.WALL])
		
		if wall_count == 5 and diagonal_cells.size() == 2 and floor_cells.size() == 1:
			
			var floor_cell:Vector2 = floor_cells[0] 
			var diagonal_one:Vector2 = diagonal_cells[0]
			var diagonal_two:Vector2 = diagonal_cells[1]
			var direction:Vector2 = diagonal_one - diagonal_two
			
			var same_axis:bool = (direction.x == 0 or direction.y == 0)
			var distance:bool = (floor_cell.distance_to(diagonal_one) as int == 2 and floor_cell.distance_to(diagonal_two) as int == 2)
			
			if same_axis and distance:
				entrance = cell
				cells.erase(cell)
				generator_add_entrance(cell)
				break
	
	for cell in cells:
		var wall_count:int = util_count_nearby_tiles_8(cell, [TILES.WALL])
		var floor_cells:Array = util_get_nearby_tiles_4(cell, [TILES.FLOOR])
		var diagonal_cells:Array = util_get_diagonal_tiles(cell, [TILES.WALL])
		
		if wall_count == 5 and diagonal_cells.size() == 2 and floor_cells.size() == 1 and cell.distance_to(entrance) >= 8:
			
			var floor_cell:Vector2 = floor_cells[0] 
			var diagonal_one:Vector2 = diagonal_cells[0]
			var diagonal_two:Vector2 = diagonal_cells[1]
			var direction:Vector2 = diagonal_one - diagonal_two
			
			var same_axis:bool = (direction.x == 0 or direction.y == 0)
			var distance:bool = (floor_cell.distance_to(diagonal_one) as int == 2 and floor_cell.distance_to(diagonal_two) as int == 2)
			
			if same_axis and distance:
				exit = cell
				cells.erase(cell)
				generator_add_exit(exit)
				break 
	pass

func generator_add_entrance(cell:Vector2) -> void:
	_tilemap.set_cellv(cell, TILES.ENTRANCE)
	pass

func generator_add_exit(cell:Vector2)  -> void:
	_tilemap.set_cellv(cell, TILES.EXIT)
	pass

func generator_get_walls_base() -> Array:
	var cells = _tilemap.get_used_cells_by_id(TILES.WALL)
	var result = []
	for cell in cells:
		result.append_array(util_get_tile_in_directon(cell, [TILES.FLOOR], Vector2.DOWN))
	return result

func generator_room_flood_fill(tile:int, start_cell:Vector2, visited:Array):
	var room = []
	var stack = [start_cell]
	
	while stack:
		var cell = stack.pop_back()
		
		if !visited.has(cell) and _tilemap.get_cellv(cell) == tile:
			visited.append(cell)
			room.append(cell)
			
			for direction in DIRECTIONS:
				var neighbor = cell + direction
				if !visited.has(neighbor) and _tilemap.get_cellv(neighbor) == tile:
					stack.append(neighbor)
	return room
	
func generator_add_room_arches() -> void:
	var doors:Array = _tilemap.get_used_cells_by_id(TILES.DOOR)

	for idx in rand_range(0, 2):
		if doors.size() > 0:
			var door = doors.pick_random()
			_tilemap.set_cellv(door, TILES.FLOOR)
			doors.erase(door)
			
			for direction in DIRECTIONS:
				var cell = door + (direction * 2)
				var floor_tiles:Array = util_get_nearby_tiles_4(cell, [TILES.FLOOR])
				var door_tiles:Array = util_get_nearby_tiles_4(cell, [TILES.DOOR])
				
				if floor_tiles.size() == 2 and door_tiles.size() == 0:
					var direction_to = floor_tiles[0].direction_to(floor_tiles[1])
					if is_horizontal(direction_to) or is_vertical(direction_to):
						_tilemap.set_cellv(cell, TILES.FLOOR)
		else:
			break

func generator_fill_room_centre() -> void:
	var rooms = generator_get_rooms(TILES.FLOOR)
	var fill_cells:Array = []
	
	for idx in rand_range(0, 2):
		
		if rooms.size() > 0:
			var room = rooms.pick_random()
			
			for cell in room:
				var floor_count = util_count_nearby_tiles_8(cell, [TILES.FLOOR])
				if floor_count == 8: fill_cells.append(cell)
		else:
			break
	
	for cell in fill_cells:
		_tilemap.set_cellv(cell, TILES.WALL)
		
func generator_clear_stray_doors():
	var rooms = generator_get_rooms(TILES.FLOOR)
	var doors:Array = tilemap_get_cells_in_array([TILES.DOOR])
	var indexed:Dictionary = {}
	
	for idx in rooms.size():
		var room:Array = rooms[idx]
		for cell in room:
			indexed[cell] = idx
	
	for door in doors:
		var cells = util_get_nearby_tiles_4(door, [TILES.FLOOR])
		var room_idxs:Dictionary = {}
		
		for cell in cells:
			
			var room_idx:int = indexed.get(cell)
	
			if room_idxs.has(indexed.get(cell)):
				_tilemap.set_cellv(door, TILES.FLOOR)
				break
			
			room_idxs[room_idx] = null

func generator_fill_one_way_rooms(tile_check:int, tile_fill:int) -> void:
	var rooms = generator_get_rooms(tile_check)
	rooms = generator_get_one_way_rooms(rooms.duplicate())
	
	for room in rooms:
		for cell in room:
			_tilemap.set_cellv(cell, tile_fill)
	pass

func generator_get_one_way_rooms(rooms:Array) -> Array:
	var output:Array = []
	var door_list:Array = []
	
	for room in rooms:
		door_list = []
		
		for cell in room:
			door_list.append_array(util_get_nearby_tiles_4(cell, [TILES.DOOR]))
		
		if door_list.size() == 1:
			var duplicate = room.duplicate(true)
			duplicate.append_array(door_list)
			output.append(duplicate)
			
	return output

func generator_clear_level() -> void:
	var rect = _tilemap.get_used_rect()
	var rect_start = Vector2(rect.position.x + 1, rect.position.y + 1)
	var rect_end = Vector2(rect.end.x - 2, rect.end.y - 2)
	
	for width in range(int(rect_start.x), int(rect_end.x) + 1):
		for height in range(int(rect_start.y), int(rect_end.y) + 1):
			_tilemap.set_cell(width, height, TILES.FLOOR)
	pass

func tilemap_get_cells_in_array(ids:Array) -> Array:
	var cells = []
	for id in ids:
		cells.append_array(_tilemap.get_used_cells_by_id(id))
	return cells

func util_count_nearby_tiles_4(cell:Vector2, tiles:Array) -> int:
	var count:int = 0
	if _tilemap.get_cell(cell.x, cell.y-1) in tiles:  count += 1
	if _tilemap.get_cell(cell.x, cell.y+1) in tiles:  count += 1
	if _tilemap.get_cell(cell.x-1, cell.y) in tiles:  count += 1
	if _tilemap.get_cell(cell.x+1, cell.y) in tiles:  count += 1
	return count

func util_get_nearby_tiles_4(cell:Vector2, tiles:Array) -> Array:
	var list:Array = []
	if _tilemap.get_cell(cell.x, cell.y-1) in tiles:  list.append(Vector2(cell.x, cell.y-1))
	if _tilemap.get_cell(cell.x, cell.y+1) in tiles:  list.append(Vector2(cell.x, cell.y+1))
	if _tilemap.get_cell(cell.x-1, cell.y) in tiles:  list.append(Vector2(cell.x-1, cell.y))
	if _tilemap.get_cell(cell.x+1, cell.y) in tiles:  list.append(Vector2(cell.x+1, cell.y))
	return list

func util_count_nearby_tiles_8(cell:Vector2, tiles:Array) -> int:
	var count:int = 0
	if _tilemap.get_cell(cell.x, cell.y-1)   in tiles:  count += 1
	if _tilemap.get_cell(cell.x, cell.y+1)   in tiles:  count += 1
	if _tilemap.get_cell(cell.x-1, cell.y)   in tiles:  count += 1
	if _tilemap.get_cell(cell.x+1, cell.y)   in tiles:  count += 1
	if _tilemap.get_cell(cell.x+1, cell.y+1) in tiles:  count += 1
	if _tilemap.get_cell(cell.x+1, cell.y-1) in tiles:  count += 1
	if _tilemap.get_cell(cell.x-1, cell.y+1) in tiles:  count += 1
	if _tilemap.get_cell(cell.x-1, cell.y-1) in tiles:  count += 1
	return count

func util_get_nearby_tiles_8(cell:Vector2, tiles:Array) -> Array:
	var list:Array = []
	if _tilemap.get_cell(cell.x, cell.y-1)   in tiles:  list.append(Vector2(cell.x, cell.y-1))
	if _tilemap.get_cell(cell.x, cell.y+1)   in tiles:  list.append(Vector2(cell.x, cell.y+1))
	if _tilemap.get_cell(cell.x-1, cell.y)   in tiles:  list.append(Vector2(cell.x-1, cell.y))
	if _tilemap.get_cell(cell.x+1, cell.y)   in tiles:  list.append(Vector2(cell.x+1, cell.y))
	if _tilemap.get_cell(cell.x+1, cell.y+1) in tiles:  list.append(Vector2(cell.x+1, cell.y+1))
	if _tilemap.get_cell(cell.x+1, cell.y-1) in tiles:  list.append(Vector2(cell.x+1, cell.y-1))
	if _tilemap.get_cell(cell.x-1, cell.y+1) in tiles:  list.append(Vector2(cell.x-1, cell.y+1))
	if _tilemap.get_cell(cell.x-1, cell.y-1) in tiles:  list.append(Vector2(cell.x-1, cell.y-1))
	return list
	
func util_get_diagonal_tiles(cell:Vector2, tiles:Array) -> Array:
	var list: Array = []
	if _tilemap.get_cell(cell.x + 1, cell.y + 1) in tiles: list.append(Vector2(cell.x + 1, cell.y + 1))
	if _tilemap.get_cell(cell.x + 1, cell.y - 1) in tiles: list.append(Vector2(cell.x + 1, cell.y - 1))
	if _tilemap.get_cell(cell.x - 1, cell.y + 1) in tiles: list.append(Vector2(cell.x - 1, cell.y + 1))
	if _tilemap.get_cell(cell.x - 1, cell.y - 1) in tiles: list.append(Vector2(cell.x - 1, cell.y - 1))
	return list

func util_get_tile_in_directon(cell:Vector2, tiles:Array, direction:Vector2) -> Array:
	var list:Array = []
	var pos:Vector2 = cell + direction
	if _tilemap.get_cellv(pos) in tiles:
		list.append(pos)
	return list

func is_horizontal(direction:Vector2) -> bool:
	return direction in [Vector2.LEFT, Vector2.RIGHT]

func is_vertical(direction:Vector2) -> bool:
	return direction in [Vector2.UP, Vector2.DOWN]
