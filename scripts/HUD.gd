extends CanvasLayer
# Bottom HUD - shows queen stats and ability buttons

var queen_ref: CharacterBody2D = null
var active_ability: String = ""

# Ability costs
const DIG_ENERGY_COST := 20.0
const FARM_FOOD_COST  := 20.0

signal ability_selected(name: String)
signal ability_cancelled

func _ready() -> void:
	GameState.energy_changed.connect(_on_energy_changed)
	GameState.food_changed.connect(_on_food_changed)
	GameState.health_changed.connect(_on_health_changed)
	_set_panel_visible(false)
	_update_all()

func set_queen(q: CharacterBody2D) -> void:
	queen_ref = q
	q.selected.connect(func(): _set_panel_visible(true))
	q.deselected.connect(func(): _set_panel_visible(false))

func _set_panel_visible(v: bool) -> void:
	$Panel.visible = v

func _update_all() -> void:
	_on_health_changed(GameState.queen_health)
	_on_energy_changed(GameState.queen_energy)
	_on_food_changed(GameState.food)

func _on_health_changed(val: float) -> void:
	var bar: ProgressBar = $Panel/HBox/Left/HealthRow/Bar
	bar.value = val / GameState.queen_max_health * 100.0
	$Panel/HBox/Left/HealthRow/Val.text = str(int(val))

func _on_energy_changed(val: float) -> void:
	var bar: ProgressBar = $Panel/HBox/Left/EnergyRow/Bar
	bar.value = val / GameState.queen_max_energy * 100.0
	$Panel/HBox/Left/EnergyRow/Val.text = str(int(val))

func _on_food_changed(val: float) -> void:
	$Panel/HBox/Left/FoodRow/Val.text = str(int(val))

func set_active_ability(name: String) -> void:
	active_ability = name
	_refresh_buttons()
	emit_signal("ability_selected", name)

func cancel_ability() -> void:
	active_ability = ""
	_refresh_buttons()
	emit_signal("ability_cancelled")

func _refresh_buttons() -> void:
	var dig_btn: Button = $Panel/HBox/Right/DigBtn
	var farm_btn: Button = $Panel/HBox/Right/FarmBtn
	dig_btn.button_pressed = (active_ability == "dig")
	farm_btn.button_pressed = (active_ability == "farm")

func _on_dig_btn_pressed() -> void:
	if active_ability == "dig":
		cancel_ability()
	else:
		set_active_ability("dig")

func _on_farm_btn_pressed() -> void:
	if active_ability == "farm":
		cancel_ability()
	else:
		set_active_ability("farm")
