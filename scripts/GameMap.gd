extends Node2D

## Grille et rendu des bâtiments

# ── Couleurs de la grille ────────────────────────────────
const C_BG:         Color = Color(0.13, 0.16, 0.13)
const C_LINE:       Color = Color(0.21, 0.25, 0.21)
const C_LINE_MAJOR: Color = Color(0.26, 0.31, 0.26)   # toutes les 5 tuiles
const C_HOVER_OK:   Color = Color(1.0, 1.0, 1.0, 0.16)
const C_HOVER_BAD:  Color = Color(1.0, 0.22, 0.22, 0.22)
const C_HOVER_DEL:  Color = Color(0.95, 0.15, 0.15, 0.38)
const C_PREVIEW:    float = 0.52   # alpha du preview de placement

var _hover_tile:  Vector2i = Vector2i(-1, -1)
var _delete_mode: bool     = false
var _font:        Font

func _ready() -> void:
	_font = ThemeDB.fallback_font

# ── Dessin principal ─────────────────────────────────────
func _draw() -> void:
	var W: int = GameManager.GRID_WIDTH
	var H: int = GameManager.GRID_HEIGHT
	var T: int = GameManager.TILE_SIZE

	# Fond
	draw_rect(Rect2(0, 0, W * T, H * T), C_BG)

	# Lignes de grille
	for x in range(W + 1):
		var col := C_LINE_MAJOR if x % 5 == 0 else C_LINE
		draw_line(Vector2(x * T, 0), Vector2(x * T, H * T), col, 1.0)
	for y in range(H + 1):
		var col := C_LINE_MAJOR if y % 5 == 0 else C_LINE
		draw_line(Vector2(0, y * T), Vector2(W * T, y * T), col, 1.0)

	# Bâtiments placés
	for gpos: Vector2i in GameManager.placed_buildings:
		_draw_building(gpos, GameManager.placed_buildings[gpos], 1.0)

	# Hover highlight / preview
	_draw_hover(T)

func _draw_hover(T: int) -> void:
	if not _is_valid(_hover_tile):
		return
	var occupied: bool = GameManager.placed_buildings.has(_hover_tile)
	var sel:      int  = GameManager.selected_building

	if _delete_mode:
		if occupied:
			draw_rect(_tile_rect(_hover_tile, 1), C_HOVER_DEL)
	else:
		if sel != GameManager.BuildingType.NONE and not occupied:
			if GameManager.can_afford(sel):
				# Preview semi-transparent du bâtiment
				_draw_building(_hover_tile, sel, C_PREVIEW)
			else:
				draw_rect(_tile_rect(_hover_tile, 1), C_HOVER_BAD)

func _draw_building(gpos: Vector2i, btype: int, alpha: float) -> void:
	var T:     int    = GameManager.TILE_SIZE
	var color: Color  = GameManager.BUILDING_COLORS.get(btype, Color.WHITE)
	var label: String = GameManager.BUILDING_LABELS.get(btype, "?")

	color.a = alpha

	var rect := _tile_rect(gpos, 3)
	draw_rect(rect, color)

	# Bordure intérieure (légèrement plus foncée)
	var border_color := color.darkened(0.28)
	border_color.a = alpha
	draw_rect(rect, border_color, false, 2.0)

	# Lettre au centre
	var letter_color := Color(1.0, 1.0, 1.0, alpha)
	var center := Vector2(
		gpos.x * T + T * 0.5,
		gpos.y * T + T * 0.5 + 8
	)
	draw_string(_font, center, label,
		HORIZONTAL_ALIGNMENT_CENTER, -1, 20, letter_color)

# ── Utilitaires ──────────────────────────────────────────
func _tile_rect(gpos: Vector2i, margin: int) -> Rect2:
	var T: int = GameManager.TILE_SIZE
	return Rect2(
		gpos.x * T + margin,
		gpos.y * T + margin,
		T - margin * 2,
		T - margin * 2
	)

func _is_valid(gpos: Vector2i) -> bool:
	return (gpos.x >= 0 and gpos.y >= 0
		and gpos.x < GameManager.GRID_WIDTH
		and gpos.y < GameManager.GRID_HEIGHT)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	var T: int = GameManager.TILE_SIZE
	return Vector2i(
		int(floor(world_pos.x / T)),
		int(floor(world_pos.y / T))
	)

# ── API publique (appelée depuis Main.gd) ────────────────
func set_hover(world_pos: Vector2, delete_mode: bool) -> void:
	var new_tile := world_to_grid(world_pos)
	if new_tile != _hover_tile or delete_mode != _delete_mode:
		_hover_tile  = new_tile
		_delete_mode = delete_mode
		queue_redraw()

func handle_left_click(world_pos: Vector2) -> bool:
	var gpos := world_to_grid(world_pos)
	if not _is_valid(gpos): return false
	if GameManager.selected_building == GameManager.BuildingType.NONE: return false
	var ok := GameManager.try_place_building(gpos, GameManager.selected_building)
	if ok: queue_redraw()
	return ok

func handle_right_click(world_pos: Vector2) -> bool:
	var gpos := world_to_grid(world_pos)
	if not _is_valid(gpos): return false
	var ok := GameManager.remove_building(gpos)
	if ok: queue_redraw()
	return ok
