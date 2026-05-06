extends Node

# ═══════════════════════════════════════════════════════════
#  BuildingType enum  +  données associées
# ═══════════════════════════════════════════════════════════
enum BuildingType { NONE = 0, ROAD = 1, SCHOOL = 2, COMMERCE = 3 }

## Paramètres de la carte (partagés avec GameMap)
const TILE_SIZE:   int = 64
const GRID_WIDTH:  int = 50
const GRID_HEIGHT: int = 50

const BUILDING_COSTS: Dictionary = {
	BuildingType.ROAD:     100,
	BuildingType.SCHOOL:   500,
	BuildingType.COMMERCE: 400,
}

const BUILDING_COLORS: Dictionary = {
	BuildingType.ROAD:     Color(0.55, 0.55, 0.55),
	BuildingType.SCHOOL:   Color(0.28, 0.46, 0.84),
	BuildingType.COMMERCE: Color(0.87, 0.38, 0.60),
}

const BUILDING_LABELS: Dictionary = {
	BuildingType.ROAD:     "R",
	BuildingType.SCHOOL:   "\u00c9",   # É
	BuildingType.COMMERCE: "C",
}

const BUILDING_NAMES: Dictionary = {
	BuildingType.ROAD:     "Route",
	BuildingType.SCHOOL:   "\u00c9cole",
	BuildingType.COMMERCE: "Commerce",
}

# ═══════════════════════════════════════════════════════════
#  État du jeu
# ═══════════════════════════════════════════════════════════
var budget:            int = 10000
var selected_building: int = BuildingType.NONE
var placed_buildings:  Dictionary = {}   # Vector2i -> BuildingType

# ═══════════════════════════════════════════════════════════
#  Temps : 01/01/2026 09:00  |  6 heures de jeu / seconde réelle
# ═══════════════════════════════════════════════════════════
const GAME_HOURS_PER_SECOND: float = 6.0
const _START_MINUTES:        int   = 9 * 60   # 09:00

var elapsed_real_seconds: float = 0.0

# ═══════════════════════════════════════════════════════════
#  Signaux
# ═══════════════════════════════════════════════════════════
signal budget_changed(new_budget: int)
signal selected_building_changed(btype: int)
signal building_placed(grid_pos: Vector2i)
signal building_removed(grid_pos: Vector2i)

# ═══════════════════════════════════════════════════════════
#  Process
# ═══════════════════════════════════════════════════════════
func _process(delta: float) -> void:
	elapsed_real_seconds += delta

# ═══════════════════════════════════════════════════════════
#  Temps
# ═══════════════════════════════════════════════════════════
func get_game_datetime() -> Dictionary:
	var total_min: int = _START_MINUTES + int(elapsed_real_seconds * GAME_HOURS_PER_SECOND * 60.0)
	var minute:    int = total_min % 60
	var total_h:   int = total_min / 60
	var hour:      int = total_h % 24
	var days:      int = total_h / 24

	var day:   int = 1 + days
	var month: int = 1
	var year:  int = 2026
	var dim:   Array = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

	while day > dim[month - 1]:
		day -= dim[month - 1]
		month += 1
		if month > 12:
			month = 1
			year += 1

	return {"year": year, "month": month, "day": day, "hour": hour, "minute": minute}

# ═══════════════════════════════════════════════════════════
#  Actions sur les bâtiments
# ═══════════════════════════════════════════════════════════
func can_afford(btype: int) -> bool:
	return budget >= BUILDING_COSTS.get(btype, 0)

func try_place_building(grid_pos: Vector2i, btype: int) -> bool:
	if btype == BuildingType.NONE:         return false
	if placed_buildings.has(grid_pos):     return false
	if not can_afford(btype):              return false
	budget -= BUILDING_COSTS[btype]
	placed_buildings[grid_pos] = btype
	budget_changed.emit(budget)
	building_placed.emit(grid_pos)
	return true

func remove_building(grid_pos: Vector2i) -> bool:
	if not placed_buildings.has(grid_pos): return false
	placed_buildings.erase(grid_pos)
	building_removed.emit(grid_pos)
	return true

func select_building(btype: int) -> void:
	selected_building = btype
	selected_building_changed.emit(btype)
