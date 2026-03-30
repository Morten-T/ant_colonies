extends Node2D
# Main scene - wires everything together and handles input

var active_ability: String = ""
var queen: CharacterBody2D
var world: TileMapLayer
var hud: CanvasLayer
var mode_label: Label

func _ready() -> void:
	world = $World
	queen = $Queen
	hud   = $HUD
	mode_label = $ModeLabel

	queen.world = world
	hud.set_queen(queen)

	hud.ability_selected.connect(_on_ability_selected)
	hud.ability_cancelled.connect(_on_ability_cancelled)

	# Position queen in center of clearing
	var cx = GameState.MAP_W / 2 * GameState.TILE_SIZE + GameState.TILE_SIZE * 0.5
	var cy = GameState.MAP_H / 2 * GameState.TILE_SIZE + GameState.TILE_SIZE * 0.5
	queen.global_position = Vector2(cx, cy)

	mode_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	# Keyboard shortcuts
	if event.is_action_pressed("cancel"):
		_cancel_ability()
		return

	if queen.is_selected:
		if event.is_action_pressed("ability_dig"):
			_toggle_ability("dig")
			return
		if event.is_action_pressed("ability_farm"):
			_toggle_ability("farm")
			return

	# Mouse input
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_handle_left_click(mb.position)
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_handle_right_click(mb.position)

	# Ghost preview on mouse move
	if event is InputEventMouseMotion:
		_update_ghost(event.position)

func _handle_left_click(screen_pos: Vector2) -> void:
	var world_pos = _screen_to_world(screen_pos)
	var tile = world.world_to_map(world_pos)
	var tx = int(tile.x)
	var ty = int(tile.y)

	if active_ability == "dig":
		if GameState.get_tile(tx, ty) == GameState.T_ROCK:
			if GameState.queen_energy < 20.0:
				_show_toast("Not enough energy! (need 20)")
				return
			queen.order_dig(tx, ty)
		return

	if active_ability == "farm":
		if GameState.get_tile(tx, ty) == GameState.T_CAVE and not GameState.has_building_at(tx, ty):
			if GameState.food < 20.0:
				_show_toast("Not enough food! (need 20)")
				return
			queen.order_farm(tx, ty)
		return

	# Check if clicking the queen
	var queen_screen = $GameCamera.unproject_position(queen.global_position)
	# unproject doesn't exist on Camera2D; use get_viewport transform instead
	var cam: Camera2D = $GameCamera
	var queen_screen2 = cam.get_screen_center_position() - cam.global_position + queen.global_position
	# Simpler: just compare world positions
	if world_pos.distance_to(queen.global_position) < 20.0:
		queen.select()
		return

	# Click on empty = deselect
	queen.deselect()
	_cancel_ability()

func _handle_right_click(screen_pos: Vector2) -> void:
	if not queen.is_selected:
		return
	var world_pos = _screen_to_world(screen_pos)
	var tile = world.world_to_map(world_pos)
	if GameState.can_walk(int(tile.x), int(tile.y)):
		queen.order_move(world_pos)
		_cancel_ability()

func _update_ghost(screen_pos: Vector2) -> void:
	if active_ability == "":
		world.clear_ghost()
		return
	var world_pos = _screen_to_world(screen_pos)
	var tile = world.world_to_map(world_pos)
	world.set_ghost(Vector2i(int(tile.x), int(tile.y)), active_ability)

func _screen_to_world(screen_pos: Vector2) -> Vector2:
	var cam: Camera2D = $GameCamera
	return screen_pos + cam.global_position - get_viewport_rect().size * 0.5

func _toggle_ability(name: String) -> void:
	if active_ability == name:
		_cancel_ability()
	else:
		_set_ability(name)

func _set_ability(name: String) -> void:
	active_ability = name
	hud.set_active_ability(name)
	_update_mode_label()

func _cancel_ability() -> void:
	active_ability = ""
	hud.cancel_ability()
	world.clear_ghost()
	_update_mode_label()

func _on_ability_selected(name: String) -> void:
	active_ability = name
	_update_mode_label()

func _on_ability_cancelled() -> void:
	active_ability = ""
	world.clear_ghost()
	_update_mode_label()

func _update_mode_label() -> void:
	if active_ability == "dig":
		mode_label.text = "⛏  DIG MODE — Left-click a rock tile"
		mode_label.visible = true
	elif active_ability == "farm":
		mode_label.text = "🌾  BUILD FARM — Left-click a cave tile"
		mode_label.visible = true
	else:
		mode_label.visible = false

# Simple toast notification
var _toast_timer: SceneTreeTimer = null
func _show_toast(msg: String) -> void:
	var toast: Label = $ToastLabel
	toast.text = msg
	toast.visible = true
	if _toast_timer:
		_toast_timer.timeout.disconnect(func(): toast.visible = false)
	_toast_timer = get_tree().create_timer(2.0)
	_toast_timer.timeout.connect(func(): toast.visible = false)
