extends TileMapLayer
# World map: renders tiles, owns pathfinding, handles ghost preview

const ATLAS_COORDS = {
	GameState.T_ROCK: Vector2i(0, 0),
	GameState.T_CLEARING: Vector2i(1, 0),
	GameState.T_CAVE: Vector2i(2, 0),
}

var astar: AStarGrid2D
var ghost_tile: Vector2i = Vector2i(-1, -1)
var ghost_valid: bool = false
var active_ability: String = ""

# Ghost overlay layer (drawn on top)
var ghost_color_valid := Color(0.3, 0.9, 0.3, 0.45)
var ghost_color_invalid := Color(0.9, 0.2, 0.2, 0.45)
var ghost_color_dig := Color(0.9, 0.6, 0.1, 0.45)

func _ready() -> void:
	_build_tilemap()
	_build_astar()
	GameState.map_tile_changed.connect(_on_tile_changed)

func _build_tilemap() -> void:
	for y in range(GameState.MAP_H):
		for x in range(GameState.MAP_W):
			var t = GameState.get_tile(x, y)
			set_cell(Vector2i(x, y), 0, ATLAS_COORDS[t])

func _build_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, GameState.MAP_W, GameState.MAP_H)
	astar.cell_size = Vector2(GameState.TILE_SIZE, GameState.TILE_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	_refresh_astar_all()

func _refresh_astar_all() -> void:
	for y in range(GameState.MAP_H):
		for x in range(GameState.MAP_W):
			astar.set_point_solid(Vector2i(x, y), not GameState.can_walk(x, y))

func _on_tile_changed(tx: int, ty: int, new_type: int) -> void:
	set_cell(Vector2i(tx, ty), 0, ATLAS_COORDS[new_type])
	astar.set_point_solid(Vector2i(tx, ty), not GameState.can_walk(tx, ty))

func get_walkable_path(from_world: Vector2, to_world: Vector2) -> PackedVector2Array:
	var from_tile = world_to_map(from_world)
	var to_tile = world_to_map(to_world)
	if not GameState.can_walk(to_tile.x, to_tile.y):
		return PackedVector2Array()
	var tile_path = astar.get_point_path(from_tile, to_tile)
	# Convert tile centers to world positions
	var world_path = PackedVector2Array()
	for tp in tile_path:
		world_path.append(map_to_local(Vector2i(tp.x / GameState.TILE_SIZE, tp.y / GameState.TILE_SIZE)) + Vector2(GameState.TILE_SIZE * 0.5, GameState.TILE_SIZE * 0.5))
	return world_path

func get_adjacent_walkable_world(tx: int, ty: int) -> Vector2:
	var dirs = [
		Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0),
		Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1),
	]
	for d in dirs:
		var nx = tx + d.x
		var ny = ty + d.y
		if GameState.can_walk(nx, ny):
			return map_to_local(Vector2i(nx, ny)) + Vector2(GameState.TILE_SIZE * 0.5, GameState.TILE_SIZE * 0.5)
	return Vector2(-1, -1)

func set_ghost(tile: Vector2i, ability: String) -> void:
	ghost_tile = tile
	active_ability = ability
	_update_ghost_valid()
	queue_redraw()

func clear_ghost() -> void:
	ghost_tile = Vector2i(-1, -1)
	active_ability = ""
	queue_redraw()

func _update_ghost_valid() -> void:
	var tx = ghost_tile.x
	var ty = ghost_tile.y
	var t = GameState.get_tile(tx, ty)
	if active_ability == "dig":
		ghost_valid = (t == GameState.T_ROCK)
	elif active_ability == "farm":
		ghost_valid = (t == GameState.T_CAVE) and not GameState.has_building_at(tx, ty)
	else:
		ghost_valid = false

func _draw() -> void:
	if ghost_tile.x < 0 or active_ability == "":
		return
	var sx = ghost_tile.x * GameState.TILE_SIZE
	var sy = ghost_tile.y * GameState.TILE_SIZE
	var rect = Rect2(sx, sy, GameState.TILE_SIZE, GameState.TILE_SIZE)

	var col: Color
	if active_ability == "dig":
		col = ghost_color_dig if ghost_valid else ghost_color_invalid
	else:
		col = ghost_color_valid if ghost_valid else ghost_color_invalid

	draw_rect(rect, col)
	var border_col = col
	border_col.a = 0.9
	draw_rect(rect, border_col, false, 2.0)
