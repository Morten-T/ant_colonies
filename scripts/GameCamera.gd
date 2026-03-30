extends Camera2D
# Handles panning via arrow keys, WASD, and screen-edge scrolling

const PAN_SPEED: float = 400.0
const EDGE_SIZE: float = 40.0
const EDGE_MULTIPLIER: float = 1.5

var map_bounds: Rect2 = Rect2()

func _ready() -> void:
	var map_px_w = GameState.MAP_W * GameState.TILE_SIZE
	var map_px_h = GameState.MAP_H * GameState.TILE_SIZE
	map_bounds = Rect2(
		get_viewport_rect().size * 0.5,
		Vector2(map_px_w, map_px_h) - get_viewport_rect().size
	)
	# Start centered on clearing
	var cx = GameState.MAP_W / 2 * GameState.TILE_SIZE
	var cy = GameState.MAP_H / 2 * GameState.TILE_SIZE
	position = Vector2(cx, cy)

func _process(delta: float) -> void:
	var move = Vector2.ZERO

	# Key input
	if Input.is_action_pressed("move_left"):  move.x -= 1
	if Input.is_action_pressed("move_right"): move.x += 1
	if Input.is_action_pressed("move_up"):    move.y -= 1
	if Input.is_action_pressed("move_down"):  move.y += 1

	# Edge scrolling
	var mouse = get_viewport().get_mouse_position()
	var vp_size = get_viewport_rect().size
	if mouse.x < EDGE_SIZE:
		move.x -= (1.0 - mouse.x / EDGE_SIZE) * EDGE_MULTIPLIER
	if mouse.x > vp_size.x - EDGE_SIZE:
		move.x += (1.0 - (vp_size.x - mouse.x) / EDGE_SIZE) * EDGE_MULTIPLIER
	if mouse.y < EDGE_SIZE:
		move.y -= (1.0 - mouse.y / EDGE_SIZE) * EDGE_MULTIPLIER
	if mouse.y > vp_size.y - EDGE_SIZE:
		move.y += (1.0 - (vp_size.y - mouse.y) / EDGE_SIZE) * EDGE_MULTIPLIER

	if move != Vector2.ZERO:
		position += move.normalized() * PAN_SPEED * delta
		_clamp_to_map()

func _clamp_to_map() -> void:
	var half = get_viewport_rect().size * 0.5
	var map_px = Vector2(GameState.MAP_W * GameState.TILE_SIZE, GameState.MAP_H * GameState.TILE_SIZE)
	position.x = clamp(position.x, half.x, map_px.x - half.x)
	position.y = clamp(position.y, half.y, map_px.y - half.y)
