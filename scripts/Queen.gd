extends CharacterBody2D
# The Ant Queen unit

signal selected
signal deselected

const SPEED: float = 120.0
const DIG_COST_ENERGY: float = 20.0
const FARM_COST_FOOD: float = 20.0
const ENERGY_REGEN_RATE: float = 2.0 # per second

var is_selected: bool = false
var path: PackedVector2Array = []
var path_index: int = 0
var current_action: Dictionary = {} # {type, tx, ty}

var _energy_accum: float = 0.0

# Reference to world (set by Main)
var world: Node2D = null

func _ready() -> void:
	z_index = 10

func _physics_process(delta: float) -> void:
	_regen_energy(delta)
	_follow_path(delta)

func _regen_energy(delta: float) -> void:
	if GameState.queen_energy < GameState.queen_max_energy:
		_energy_accum += delta
		var ticks = int(_energy_accum / 0.5)
		if ticks > 0:
			GameState.regen_energy(float(ticks) * 1.0)
			_energy_accum -= ticks * 0.5

func _follow_path(delta: float) -> void:
	if path.is_empty():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var target = path[path_index]
	var to_target = target - global_position
	var dist = to_target.length()

	if dist < 3.0:
		path_index += 1
		if path_index >= path.size():
			# Arrived at destination
			global_position = target
			path = PackedVector2Array()
			path_index = 0
			velocity = Vector2.ZERO
			move_and_slide()
			_execute_action()
			return

	velocity = to_target.normalized() * SPEED
	move_and_slide()

func _execute_action() -> void:
	if current_action.is_empty():
		return
	var a = current_action
	current_action = {}

	if a.type == "dig":
		if GameState.spend_energy(DIG_COST_ENERGY):
			GameState.set_tile(a.tx, a.ty, GameState.T_CAVE)
	elif a.type == "farm":
		if GameState.spend_food(FARM_COST_FOOD):
			GameState.add_building("farm", a.tx, a.ty)

func order_move(dest_world: Vector2) -> void:
	if world == null:
		return
	var p = world.get_world_path(global_position, dest_world)
	if p.size() > 0:
		path = p
		path_index = 0
		current_action = {}

func order_dig(tx: int, ty: int) -> void:
	if world == null:
		return
	var adj = world.get_adjacent_walkable_world(tx, ty)
	if adj.x < 0:
		return
	var p = world.get_world_path(global_position, adj)
	if p.size() > 0:
		path = p
		path_index = 0
		current_action = {"type": "dig", "tx": tx, "ty": ty}

func order_farm(tx: int, ty: int) -> void:
	if world == null:
		return
	# Walk to the cave tile itself
	var dest = world.map_to_local(Vector2i(tx, ty)) + Vector2(GameState.TILE_SIZE * 0.5, GameState.TILE_SIZE * 0.5)
	var p = world.get_world_path(global_position, dest)
	if p.size() > 0:
		path = p
		path_index = 0
		current_action = {"type": "farm", "tx": tx, "ty": ty}

func select() -> void:
	is_selected = true
	queue_redraw()
	emit_signal("selected")

func deselect() -> void:
	is_selected = false
	queue_redraw()
	emit_signal("deselected")

func _draw() -> void:
	# Selection ring
	if is_selected:
		draw_arc(Vector2.ZERO, 16, 0, TAU, 32, Color(0.91, 0.75, 0.31, 0.9), 1.5)

	# Body (abdomen)
	draw_ellipse_approx(Vector2(0, 3), Vector2(9, 12), Color(0.55, 0.31, 0.06))

	# Head
	draw_circle(Vector2(0, -10), 6, Color(0.82, 0.53, 0.16))

	# Crown points
	var crown_color = Color(0.91, 0.75, 0.31)
	var crown_pts = PackedVector2Array([
		Vector2(-5, -14), Vector2(-3, -19), Vector2(0, -15),
		Vector2(3, -19), Vector2(5, -14)
	])
	draw_polyline(crown_pts, crown_color, 2.0)

	# Antennae
	draw_line(Vector2(-3, -15), Vector2(-7, -23), Color(0.63, 0.41, 0.13), 1.0)
	draw_line(Vector2(3, -15), Vector2(7, -23), Color(0.63, 0.41, 0.13), 1.0)

	# Legs
	for i in range(3):
		var ly = -4 + i * 5
		draw_line(Vector2(-9, ly), Vector2(-16, ly + 5), Color(0.42, 0.22, 0.03), 1.0)
		draw_line(Vector2(9, ly), Vector2(16, ly + 5), Color(0.42, 0.22, 0.03), 1.0)

func draw_ellipse_approx(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts = PackedVector2Array()
	var steps = 24
	for i in range(steps + 1):
		var angle = (float(i) / steps) * TAU
		pts.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(pts, color)
