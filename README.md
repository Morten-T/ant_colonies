# Ant Colonies — Godot Project

**Engine:** Godot 4.3+  
**Renderer:** GL Compatibility (runs everywhere)  
**Version:** MVP v1.0

---

## Setup

1. Open Godot 4.3 or later
2. Click **Import** and point it at this folder's `project.godot`
3. Hit **Run** (F5) — no extra steps needed

---

## Controls

| Action          | Input                                      |
| --------------- | ------------------------------------------ |
| Select Queen    | Left-click her                             |
| Move Queen      | Right-click walkable tile (while selected) |
| Dig mode        | D key or HUD button                        |
| Farm build mode | F key or HUD button                        |
| Execute ability | Left-click the target tile                 |
| Cancel mode     | Escape                                     |
| Pan camera      | Arrow keys / WASD / mouse to screen edge   |

---

## Project Structure

```
ant_colonies/
├── project.godot          # Engine config + input map + autoloads
├── icon.svg
├── scenes/
│   └── Main.tscn          # Root scene: world + queen + HUD wired together
├── scripts/
│   ├── GameState.gd       # Autoload singleton — all shared state & signals
│   ├── Main.gd            # Scene controller, input routing
│   ├── World.gd           # TileMapLayer — renders map, owns AStarGrid2D
│   ├── Queen.gd           # CharacterBody2D — movement, actions, drawing
│   ├── Buildings.gd       # Node2D — manages building visuals + food ticks
│   ├── HUD.gd             # CanvasLayer — stat bars + ability buttons
│   └── GameCamera.gd      # Camera2D — WASD + edge scroll + clamp
└── assets/
    └── tileset.tres       # TileSet resource (used by World.gd)
```

---

## Architecture Notes

- **GameState** is an autoload singleton. All game data lives here. Scripts talk to each other via GameState signals rather than direct references, which keeps coupling low.
- **World.gd** owns the `AStarGrid2D` and exposes `get_world_path()` and `get_adjacent_walkable_world()`. When a tile changes (dig), it updates the AStar solid state automatically.
- **Queen.gd** follows a `PackedVector2Array` path waypoint-by-waypoint using `move_and_slide()`. On arrival it calls `_execute_action()` which spends resources and mutates GameState.
- **Buildings.gd** spawns an inner-class `BuildingVisual` node when `building_placed` fires, and accumulates food-per-second in `_process`.

---

## GDD — MVP Scope

### Implemented

- [x] 100×100 tile map (Clearing 20×20 center, Rock surrounds, Cave when dug)
- [x] Queen selection, right-click movement with A\* pathfinding
- [x] Dig ability (20 energy, queen walks to rock, removes it → cave)
- [x] Build Farm (20 food, queen walks to cave, places farm, +1 food/sec)
- [x] Energy regeneration (2/sec when not full)
- [x] Camera pan (keys + edge scroll)
- [x] HUD: health/energy/food bars, ability buttons with shortcut keys
- [x] Ghost preview (green = valid, red = invalid)
- [x] Mode indicator label at top of screen

### Deferred (next iteration)

- [ ] Animals spawning in clearing (roaming AI)
- [ ] Hunting mechanic (click animal → queen attacks → food drops)
- [ ] Hunter Lab building
- [ ] Fog of war
- [ ] Multiple unit support / worker ants
- [ ] Save/load

---

## Key Constants (GameState.gd)

| Constant           | Value      | Notes                           |
| ------------------ | ---------- | ------------------------------- |
| MAP_W / MAP_H      | 100 / 100  | tiles                           |
| TILE_SIZE          | 32         | pixels                          |
| CLEARING_HALF      | 10         | half-width of starting clearing |
| Queen start energy | 100        |                                 |
| Queen start food   | 40         |                                 |
| Dig cost           | 20 energy  |                                 |
| Farm cost          | 20 food    |                                 |
| Farm yield         | 1 food/sec | per farm                        |
| Energy regen       | 2/sec      |                                 |
| Queen speed        | 120 px/sec | in Queen.gd                     |
