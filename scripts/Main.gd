extends Node2D

## Point d'entrée principal : caméra + gestion des inputs

# ═══════════════════════════════════════════════════════════
#  Paramètres
# ═══════════════════════════════════════════════════════════
const CAMERA_SPEED:   float = 480.0
const ZOOM_STEP:      float = 0.08
const MIN_ZOOM:       float = 0.20
const MAX_ZOOM:       float = 4.00
const DRAG_THRESHOLD: float = 7.0

# ═══════════════════════════════════════════════════════════
#  Noeuds
# ═══════════════════════════════════════════════════════════
var _camera:   Camera2D
var _game_map              # Node2D + GameMap.gd (duck-typing)
var _ui_layer              # CanvasLayer + UI.gd

# ═══════════════════════════════════════════════════════════
#  État drag
# ═══════════════════════════════════════════════════════════
var _dragging:       bool    = false
var _drag_initiated: bool    = false
var _drag_start_mouse:  Vector2
var _drag_start_camera: Vector2

# ═══════════════════════════════════════════════════════════
#  Setup
# ═══════════════════════════════════════════════════════════
func _ready() -> void:
	_setup_input_map()
	_setup_camera()
	_setup_game_map()
	_setup_ui()

func _setup_input_map() -> void:
	var binds: Dictionary = {
		"move_left":  KEY_Q,
		"move_right": KEY_D,
		"move_up":    KEY_Z,
		"move_down":  KEY_S,
	}
	for action: String in binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var ev := InputEventKey.new()
			ev.keycode = binds[action]
			InputMap.action_add_event(action, ev)

func _setup_camera() -> void:
	_camera = Camera2D.new()
	_camera.name = "Camera"
	_camera.position = Vector2(
		GameManager.TILE_SIZE * GameManager.GRID_WIDTH  * 0.5,
		GameManager.TILE_SIZE * GameManager.GRID_HEIGHT * 0.5
	)
	add_child(_camera)

func _setup_game_map() -> void:
	_game_map = Node2D.new()
	_game_map.name = "GameMap"
	_game_map.set_script(load("res://scripts/GameMap.gd"))
	add_child(_game_map)

func _setup_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "UI"
	_ui_layer.set_script(load("res://scripts/UI.gd"))
	add_child(_ui_layer)

# ═══════════════════════════════════════════════════════════
#  Per-frame
# ═══════════════════════════════════════════════════════════
func _process(delta: float) -> void:
	# Déplacement clavier ZQSD
	var dir := Vector2.ZERO
	if Input.is_action_pressed("move_left"):  dir.x -= 1.0
	if Input.is_action_pressed("move_right"): dir.x += 1.0
	if Input.is_action_pressed("move_up"):    dir.y -= 1.0
	if Input.is_action_pressed("move_down"):  dir.y += 1.0
	if dir != Vector2.ZERO:
		_camera.position += dir.normalized() * CAMERA_SPEED * delta / _camera.zoom.x

	# Mise à jour du hover (survol de la grille)
	var wpos := get_global_mouse_position()
	var del_mode := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	_game_map.set_hover(wpos, del_mode)

# ═══════════════════════════════════════════════════════════
#  Input
# ═══════════════════════════════════════════════════════════
func _unhandled_input(event: InputEvent) -> void:
	# Échap → désélectionner
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			GameManager.select_building(GameManager.BuildingType.NONE)
			return

	if event is InputEventMouseButton:
		match event.button_index:

			MOUSE_BUTTON_LEFT:
				if event.pressed:
					_dragging           = true
					_drag_initiated     = false
					_drag_start_mouse   = event.global_position
					_drag_start_camera  = _camera.position
				else:
					if not _drag_initiated:
						# Simple clic → placer un bâtiment
						_game_map.handle_left_click(get_global_mouse_position())
					_dragging       = false
					_drag_initiated = false

			MOUSE_BUTTON_RIGHT:
				if event.pressed:
					# Clic droit → supprimer
					_game_map.handle_right_click(get_global_mouse_position())

			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed: _zoom(ZOOM_STEP)

			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed: _zoom(-ZOOM_STEP)

	# Drag → déplacer la caméra
	if event is InputEventMouseMotion and _dragging:
		var delta: Vector2 = event.global_position - _drag_start_mouse
		if not _drag_initiated and delta.length() > DRAG_THRESHOLD:
			_drag_initiated = true
		if _drag_initiated:
			_camera.position = _drag_start_camera - delta / _camera.zoom.x

func _zoom(amount: float) -> void:
	_camera.zoom = (_camera.zoom + Vector2(amount, amount)).clamp(
		Vector2(MIN_ZOOM, MIN_ZOOM),
		Vector2(MAX_ZOOM, MAX_ZOOM)
	)
