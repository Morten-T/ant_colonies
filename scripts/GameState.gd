extends Node
# GameState singleton - shared data between scenes

# Queen stats
var queen_health: float = 100.0
var queen_max_health: float = 100.0
var queen_energy: float = 100.0
var queen_max_energy: float = 100.0
var food: float = 40.0

# Map constants
const MAP_W: int = 100
const MAP_H: int = 100
const TILE_SIZE: int = 32
const CLEARING_HALF: int = 10

# Tile types
const T_ROCK: int = 0
const T_CLEARING: int = 1
const T_CAVE: int = 2

# The map data - flat array [y * MAP_W + x]
var map_data: PackedInt32Array

# Buildings list: Array of {type, tx, ty}
var buildings: Array = []

# Signals
signal food_changed(new_val: float)
signal energy_changed(new_val: float)
signal health_changed(new_val: float)
signal map_tile_changed(tx: int, ty: int, new_type: int)
signal building_placed(building: Dictionary)

func _ready() -> void:
	_init_map()

func _init_map() -> void:
	map_data.resize(MAP_W * MAP_H)
	var cx = MAP_W / 2
	var cy = MAP_H / 2
	for y in range(MAP_H):
		for x in range(MAP_W):
			var dx = abs(x - cx)
			var dy = abs(y - cy)
			if dx <= CLEARING_HALF and dy <= CLEARING_HALF:
				map_data[y * MAP_W + x] = T_CLEARING
			else:
				map_data[y * MAP_W + x] = T_ROCK

func get_tile(tx: int, ty: int) -> int:
	if tx < 0 or ty < 0 or tx >= MAP_W or ty >= MAP_H:
		return T_ROCK
	return map_data[ty * MAP_W + tx]

func set_tile(tx: int, ty: int, type: int) -> void:
	if tx < 0 or ty < 0 or tx >= MAP_W or ty >= MAP_H:
		return
	map_data[ty * MAP_W + tx] = type
	emit_signal("map_tile_changed", tx, ty, type)

func can_walk(tx: int, ty: int) -> bool:
	var t = get_tile(tx, ty)
	return t == T_CLEARING or t == T_CAVE

func has_building_at(tx: int, ty: int) -> bool:
	for b in buildings:
		if b.tx == tx and b.ty == ty:
			return true
	return false

func add_building(type: String, tx: int, ty: int) -> void:
	var b = {"type": type, "tx": tx, "ty": ty}
	buildings.append(b)
	emit_signal("building_placed", b)

func spend_energy(amount: float) -> bool:
	if queen_energy < amount:
		return false
	queen_energy -= amount
	emit_signal("energy_changed", queen_energy)
	return true

func spend_food(amount: float) -> bool:
	if food < amount:
		return false
	food -= amount
	emit_signal("food_changed", food)
	return true

func add_food(amount: float) -> void:
	food += amount
	emit_signal("food_changed", food)

func regen_energy(amount: float) -> void:
	queen_energy = min(queen_max_energy, queen_energy + amount)
	emit_signal("energy_changed", queen_energy)
