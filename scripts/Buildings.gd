extends Node2D
# Manages building visuals and food generation

const FARM_FOOD_PER_SEC: float = 1.0

var _farm_accum: float = 0.0

func _ready() -> void:
	GameState.building_placed.connect(_on_building_placed)

func _process(delta: float) -> void:
	var farm_count = 0
	for b in GameState.buildings:
		if b.type == "farm":
			farm_count += 1

	if farm_count > 0:
		_farm_accum += delta
		var ticks = int(_farm_accum)
		if ticks > 0:
			GameState.add_food(float(ticks) * float(farm_count) * FARM_FOOD_PER_SEC)
			_farm_accum -= ticks

func _on_building_placed(b: Dictionary) -> void:
	_spawn_building_visual(b)

func _spawn_building_visual(b: Dictionary) -> void:
	var vis = BuildingVisual.new(b.type, b.tx, b.ty)
	add_child(vis)

# Inner class for building visuals
class BuildingVisual extends Node2D:
	var btype: String
	var tx: int
	var ty: int

	func _init(type: String, _tx: int, _ty: int) -> void:
		btype = type
		tx = _tx
		ty = _ty
		position = Vector2(tx * GameState.TILE_SIZE, ty * GameState.TILE_SIZE)
		z_index = 5

	func _draw() -> void:
		var ts = GameState.TILE_SIZE
		if btype == "farm":
			# Dark green background
			draw_rect(Rect2(2, 2, ts - 4, ts - 4), Color(0.16, 0.25, 0.06))
			# Green border
			draw_rect(Rect2(2, 2, ts - 4, ts - 4), Color(0.42, 0.67, 0.23), false, 1.5)
			# Stalk
			draw_line(Vector2(ts * 0.5, ts * 0.65), Vector2(ts * 0.5, ts * 0.2), Color(0.3, 0.55, 0.1), 2.0)
			# Grain heads
			for i in range(3):
				var ox = (i - 1) * 5
				draw_circle(Vector2(ts * 0.5 + ox, ts * 0.18), 3.5, Color(0.85, 0.72, 0.2))
			# Leaves
			draw_line(Vector2(ts * 0.5, ts * 0.45), Vector2(ts * 0.5 - 6, ts * 0.35), Color(0.35, 0.6, 0.15), 1.5)
			draw_line(Vector2(ts * 0.5, ts * 0.38), Vector2(ts * 0.5 + 6, ts * 0.28), Color(0.35, 0.6, 0.15), 1.5)
