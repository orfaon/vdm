extends CanvasLayer

## Interface utilisateur du City Builder

# ── Palette ──────────────────────────────────────────────
const C_PANEL:     Color = Color(0.10, 0.13, 0.10, 0.93)
const C_PANEL_BOR: Color = Color(0.27, 0.37, 0.27)
const C_PANEL_ACC: Color = Color(0.30, 0.48, 0.30)
const C_TEXT:      Color = Color(0.84, 0.91, 0.84)
const C_TEXT_DIM:  Color = Color(0.55, 0.63, 0.55)
const C_BUDGET:    Color = Color(1.00, 0.84, 0.22)
const C_TIME:      Color = Color(0.60, 0.75, 1.00)
const C_BTN_BG:    Color = Color(0.17, 0.22, 0.17)
const C_BTN_HOV:   Color = Color(0.23, 0.32, 0.23)
const C_BTN_SEL:   Color = Color(0.26, 0.46, 0.26)
const C_DANGER:    Color = Color(0.60, 0.10, 0.10)
const C_OVERLAY:   Color = Color(0.0,  0.0,  0.0,  0.68)

# Couleurs des boutons de bâtiment
const BTN_COLORS: Dictionary = {
	GameManager.BuildingType.ROAD:     Color(0.50, 0.50, 0.50),
	GameManager.BuildingType.SCHOOL:   Color(0.23, 0.40, 0.80),
	GameManager.BuildingType.COMMERCE: Color(0.80, 0.28, 0.55),
}

# ── Références UI ────────────────────────────────────────
var _budget_lbl:    Label
var _time_lbl:      Label
var _selection_lbl: Label
var _modal:         Control
var _btns:          Dictionary = {}   # BuildingType -> Button

# ── Init ─────────────────────────────────────────────────
func _ready() -> void:
	_build_top_bar()
	_build_bottom_bar()
	_build_modal()
	GameManager.budget_changed.connect(_on_budget_changed)
	GameManager.selected_building_changed.connect(_on_selected_changed)

func _process(_delta: float) -> void:
	_update_time()

# ═══════════════════════════════════════════════════════════
#  Top bar
# ═══════════════════════════════════════════════════════════
func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	bar.anchor_right  = 1.0
	bar.offset_bottom = 54
	bar.add_theme_stylebox_override("panel", _panel_style(C_PANEL, C_PANEL_BOR, 0, 0))
	add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	bar.add_child(hbox)

	# ── Menu button ──
	var mc_menu := _margin_wrap(6, 8, 0, 8)
	hbox.add_child(mc_menu)
	var menu_btn := _make_btn("\u2630  Menu", C_BTN_BG, 13)
	menu_btn.custom_minimum_size = Vector2(96, 36)
	menu_btn.pressed.connect(_toggle_modal)
	mc_menu.add_child(menu_btn)

	# ── Spacer ──
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(sp)

	# ── Budget + Temps ──
	var mc_info := _margin_wrap(0, 6, 12, 6)
	hbox.add_child(mc_info)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	mc_info.add_child(vb)

	_budget_lbl = _make_lbl("Budget : 10 000 \u20ac", C_BUDGET, 15, true)
	_budget_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_budget_lbl)

	_time_lbl = _make_lbl("01/01/2026  09:00", C_TIME, 12)
	_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_time_lbl)

# ═══════════════════════════════════════════════════════════
#  Bottom bar
# ═══════════════════════════════════════════════════════════
func _build_bottom_bar() -> void:
	var bar := PanelContainer.new()
	bar.anchor_top    = 1.0
	bar.anchor_right  = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_top    = -82
	bar.add_theme_stylebox_override("panel", _panel_style(C_PANEL, C_PANEL_BOR, 0, 0))
	add_child(bar)

	var mc := _margin_wrap(10, 4, 10, 4)
	bar.add_child(mc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	mc.add_child(vb)

	# En-tête de la barre
	var header := _make_lbl("  \u25c8  Construire", C_TEXT_DIM, 11)
	vb.add_child(header)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)

	# Label de sélection
	_selection_lbl = _make_lbl("  Aucune s\u00e9lection  \u2014  \u00c9chap pour d\u00e9s\u00e9lectionner", C_TEXT_DIM, 11)
	row.add_child(_selection_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)

	# Boutons de construction
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	row.add_child(btn_row)

	for btype: int in [
		GameManager.BuildingType.ROAD,
		GameManager.BuildingType.SCHOOL,
		GameManager.BuildingType.COMMERCE,
	]:
		_add_building_btn(btn_row, btype)

func _add_building_btn(parent: Node, btype: int) -> void:
	var bname:  String = GameManager.BUILDING_NAMES.get(btype,  "?")
	var blabel: String = GameManager.BUILDING_LABELS.get(btype, "?")
	var bcost:  int    = GameManager.BUILDING_COSTS.get(btype,   0)
	var bcolor: Color  = BTN_COLORS.get(btype, C_BTN_BG)

	var btn := Button.new()
	btn.text = "[%s]  %s\n%d \u20ac" % [blabel, bname, bcost]
	btn.custom_minimum_size = Vector2(118, 58)
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", C_TEXT)
	btn.add_theme_stylebox_override("normal",  _panel_style(C_BTN_BG,  bcolor.darkened(0.25), 7, 7))
	btn.add_theme_stylebox_override("hover",   _panel_style(C_BTN_HOV, bcolor,                7, 7))
	btn.add_theme_stylebox_override("pressed", _panel_style(C_BTN_SEL, bcolor.lightened(0.1), 7, 7))
	btn.pressed.connect(_on_building_btn.bind(btype))
	parent.add_child(btn)
	_btns[btype] = btn

# ═══════════════════════════════════════════════════════════
#  Modale menu
# ═══════════════════════════════════════════════════════════
func _build_modal() -> void:
	_modal = Control.new()
	_modal.anchor_right  = 1.0
	_modal.anchor_bottom = 1.0
	_modal.visible       = false
	_modal.mouse_filter  = Control.MOUSE_FILTER_STOP
	add_child(_modal)

	# Overlay sombre
	var overlay := ColorRect.new()
	overlay.anchor_right  = 1.0
	overlay.anchor_bottom = 1.0
	overlay.color         = C_OVERLAY
	overlay.mouse_filter  = Control.MOUSE_FILTER_STOP
	_modal.add_child(overlay)
	overlay.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			_modal.visible = false
	)

	# Panneau central
	var panel := PanelContainer.new()
	panel.anchor_left   = 0.5
	panel.anchor_top    = 0.5
	panel.anchor_right  = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left   = -160
	panel.offset_top    = -140
	panel.offset_right  =  160
	panel.offset_bottom =  140
	panel.add_theme_stylebox_override(
		"panel",
		_panel_style(Color(0.09, 0.12, 0.09, 0.98), C_PANEL_ACC, 14, 14)
	)
	_modal.add_child(panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var mc_top := _margin_wrap(20, 22, 20, 8)
	vb.add_child(mc_top)
	var title := _make_lbl("MENU", C_TEXT, 24, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc_top.add_child(title)

	var sep := HSeparator.new()
	vb.add_child(sep)

	var mc_btns := _margin_wrap(20, 8, 20, 20)
	vb.add_child(mc_btns)
	var btn_vb := VBoxContainer.new()
	btn_vb.add_theme_constant_override("separation", 10)
	mc_btns.add_child(btn_vb)

	var resume_btn := _make_btn("\u25b6  Reprendre la partie", C_BTN_BG, 14)
	resume_btn.custom_minimum_size = Vector2(260, 44)
	resume_btn.pressed.connect(_toggle_modal)
	btn_vb.add_child(resume_btn)

	var quit_btn := _make_btn("\u2715  Quitter le jeu", C_DANGER, 14)
	quit_btn.custom_minimum_size = Vector2(260, 44)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	btn_vb.add_child(quit_btn)

# ═══════════════════════════════════════════════════════════
#  Callbacks
# ═══════════════════════════════════════════════════════════
func _toggle_modal() -> void:
	_modal.visible = not _modal.visible

func _on_building_btn(btype: int) -> void:
	if GameManager.selected_building == btype:
		GameManager.select_building(GameManager.BuildingType.NONE)
	else:
		GameManager.select_building(btype)

func _on_budget_changed(new_budget: int) -> void:
	_budget_lbl.text = "Budget : %s \u20ac" % _fmt(new_budget)

func _on_selected_changed(btype: int) -> void:
	_refresh_btn_styles(btype)
	if btype == GameManager.BuildingType.NONE:
		_selection_lbl.text = (
			"  Aucune s\u00e9lection  \u2014  \u00c9chap pour d\u00e9s\u00e9lectionner"
		)
	else:
		var bname: String = GameManager.BUILDING_NAMES.get(btype, "?")
		var bcost: int    = GameManager.BUILDING_COSTS.get(btype, 0)
		_selection_lbl.text = (
			"  \u2726 %s s\u00e9lectionn\u00e9(e)  \u2014  %d \u20ac / tuile" % [bname, bcost]
		)

func _refresh_btn_styles(selected_btype: int) -> void:
	for btype: int in _btns:
		var btn: Button = _btns[btype]
		var bcolor: Color = BTN_COLORS.get(btype, C_BTN_BG)
		if btype == selected_btype:
			btn.add_theme_stylebox_override("normal", _panel_style(C_BTN_SEL, bcolor, 7, 7))
		else:
			btn.add_theme_stylebox_override("normal", _panel_style(C_BTN_BG, bcolor.darkened(0.25), 7, 7))

func _update_time() -> void:
	var dt := GameManager.get_game_datetime()
	_time_lbl.text = "%02d/%02d/%04d  %02d:%02d" % [
		dt.day, dt.month, dt.year, dt.hour, dt.minute
	]

# ═══════════════════════════════════════════════════════════
#  Helpers
# ═══════════════════════════════════════════════════════════
func _fmt(n: int) -> String:
	var s := str(abs(n))
	var r := ""
	var c := 0
	for i: int in range(s.length() - 1, -1, -1):
		if c > 0 and c % 3 == 0: r = " " + r
		r = s[i] + r
		c += 1
	return ("-" if n < 0 else "") + r

func _make_lbl(txt: String, color: Color, size: int, bold: bool = false) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", size)
	return lbl

func _make_btn(txt: String, bg: Color, size: int) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.add_theme_font_size_override("font_size", size)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal",  _panel_style(bg, bg.lightened(0.15), 8, 8))
	btn.add_theme_stylebox_override("hover",   _panel_style(bg.lightened(0.12), bg.lightened(0.3), 8, 8))
	btn.add_theme_stylebox_override("pressed", _panel_style(bg.darkened(0.08),  bg, 8, 8))
	return btn

func _panel_style(bg: Color, border: Color, radius_top: int, radius_bot: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color              = bg
	s.border_color          = border
	s.border_width_left     = 1
	s.border_width_right    = 1
	s.border_width_top      = 1
	s.border_width_bottom   = 1
	s.corner_radius_top_left     = radius_top
	s.corner_radius_top_right    = radius_top
	s.corner_radius_bottom_left  = radius_bot
	s.corner_radius_bottom_right = radius_bot
	s.content_margin_left   = 8
	s.content_margin_right  = 8
	s.content_margin_top    = 5
	s.content_margin_bottom = 5
	return s

func _margin_wrap(ml: int, mt: int, mr: int, mb: int) -> MarginContainer:
	var mc := MarginContainer.new()
	mc.add_theme_constant_override("margin_left",   ml)
	mc.add_theme_constant_override("margin_top",    mt)
	mc.add_theme_constant_override("margin_right",  mr)
	mc.add_theme_constant_override("margin_bottom", mb)
	return mc
