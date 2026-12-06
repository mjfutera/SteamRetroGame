extends Control

const INK := Color("14100c")
const PAPER := Color("fffaf0")
const RED := Color("d4372a")
const GOLD := Color("f2c230")
const TEAL := Color("1fa59b")
const BG := Color("2a1a12")

const ALL_CAT := "All"

var games: Array = []
var cat: String = ALL_CAT
var pick: Dictionary = {}
var sel := {"mode": "", "char": "Rudy", "lvl": "Medium", "len": "Medium"}

var stack: Array[String] = ["title"]
var screens: Dictionary = {}
var back_btn: Button
var title_logo_label: Label
var mode_card_keys: Dictionary = {}

const PAGE_COLS := 4
const PAGE_ROWS := 2
const PAGE_SIZE := PAGE_COLS * PAGE_ROWS

# refs that get rebuilt
var chips_box: HBoxContainer
var grid_box: GridContainer
var count_label: Label
var page_label: Label
var prev_page_btn: Button
var next_page_btn: Button
var page: int = 0
var mode_header_icon: TextureRect
var mode_header_name: Label
var mode_btns: Dictionary = {}
var opts_panel: Control
var row_char: HBoxContainer
var row_lvl: HBoxContainer
var char_btns: Dictionary = {}
var lvl_btns: Dictionary = {}
var len_btns: Dictionary = {}
var ready_title: Label
var ready_icon: TextureRect
var ready_list: GridContainer
var ready_note: Label
var ready_start_btn: Button
var set_sliders: Dictionary = {}
var set_value_labels: Dictionary = {}
var set_opt_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	games = _load_games()

	var bg_color := ColorRect.new()
	bg_color.color = BG
	bg_color.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg_color)

	var bg_tex := TextureRect.new()
	bg_tex.name = "Backdrop"
	bg_tex.texture = load("res://assets/ui/menu_bg.webp")
	bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bg_tex.modulate = Color(1, 1, 1, 0.85)
	add_child(bg_tex)
	_animate_breathe(bg_tex)

	var screens_root := Control.new()
	screens_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screens_root)

	screens["title"] = _build_title_screen()
	screens["games"] = _build_games_screen()
	screens["mode"] = _build_mode_screen()
	screens["ready"] = _build_ready_screen()
	screens["settings"] = _build_settings_screen()
	for key in screens.keys():
		screens_root.add_child(screens[key])

	back_btn = _make_button("‹ Back", back)
	back_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	back_btn.position = Vector2(16, 16)
	add_child(back_btn)

	var hint := Label.new()
	hint.text = "Arrows/Pad – select  ·  Enter/A – confirm  ·  Esc/B – back"
	hint.add_theme_color_override("font_color", PAPER)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.position.y = -32
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)

	var version_label := Label.new()
	version_label.text = "v" + str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	version_label.add_theme_font_size_override("font_size", 13)
	version_label.add_theme_color_override("font_color", PAPER)
	version_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version_label.position = Vector2(-70, -24)
	add_child(version_label)

	_paint_settings()
	_refresh_static_texts()
	show_screen("title", false)

func _refresh_static_texts() -> void:
	title_logo_label.text = "Rudy i Kuba\n" + tr("Playground Games")
	for m in mode_card_keys.keys():
		var keys: Array = mode_card_keys[m]
		mode_btns[m].text = tr(keys[0]) + "\n" + tr(keys[1])
	if grid_box:
		_render_grid()

# ---------- ambient animation ----------

## Keep the pivot centered on the node's actual size at all times (not just
## a single snapshot) — a Control's size can still change a frame or two
## after _ready (initial layout pass, window going maximized, etc.), and a
## stale pivot makes the scale/rotate tween below visibly pop/skip once that
## catches up instead of animating smoothly in place.
func _sync_pivot_to_center(node: Control) -> void:
	node.pivot_offset = node.size / 2.0
	node.resized.connect(func(): node.pivot_offset = node.size / 2.0)

func _animate_breathe(node: Control) -> void:
	_sync_pivot_to_center(node)
	var tw := create_tween().set_loops()
	tw.tween_property(node, "scale", Vector2(1.015, 1.015), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "scale", Vector2(1.0, 1.0), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _animate_bob(node: Control, delay: float = 0.0) -> void:
	_sync_pivot_to_center(node)
	var base_y := node.position.y
	var tw := create_tween().set_loops()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(node, "position:y", base_y - 10.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position:y", base_y, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _animate_wobble(node: Control) -> void:
	_sync_pivot_to_center(node)
	var tw := create_tween().set_loops()
	tw.tween_property(node, "rotation_degrees", -3.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "rotation_degrees", 2.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()

# ---------- data ----------

func _load_games() -> Array:
	var f := FileAccess.open("res://data/games.json", FileAccess.READ)
	if f == null:
		return []
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Array else []

# ---------- screen stack ----------

func show_screen(id: String, push: bool = true) -> void:
	if push and (stack.is_empty() or stack[stack.size() - 1] != id):
		stack.append(id)
	for key in screens.keys():
		screens[key].visible = (key == id)
	back_btn.visible = stack.size() > 1
	call_deferred("_focus_first", screens[id])

func back() -> void:
	if stack.size() > 1:
		stack.pop_back()
		show_screen(stack[stack.size() - 1], false)

func _focus_first(screen: Control) -> void:
	var f := _find_focusable(screen)
	if f:
		f.grab_focus()

func _find_focusable(node: Node) -> Control:
	if node is Control and node.visible and node.focus_mode != Control.FOCUS_NONE:
		return node
	for child in node.get_children():
		var r := _find_focusable(child)
		if r:
			return r
	return null

# ---------- shared widget helpers ----------

func _panel_style(bg: Color = PAPER, border: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = INK
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _make_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	return p

func _make_button(text: String, cb: Callable, main: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 24 if main else 18)
	b.custom_minimum_size = Vector2(0, 52)
	var normal := _panel_style(RED if main else PAPER, 4)
	var hover := _panel_style(Color("ef4b3c") if main else GOLD, 4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_color_override("font_color", PAPER if main else INK)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_focus_color", INK)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

## Selectable option button. Deliberately NOT Button.toggle_mode: without a
## ButtonGroup every such button toggles independently, so several end up
## stuck "pressed" at once. Selection highlighting is done by hand instead,
## via _set_pressed_style(), driven by our own state (cat, sel, settings).
func _make_toggle(text: String, cb: Callable) -> Button:
	return _make_button(text, cb)

func _set_pressed_style(b: Button, is_on: bool) -> void:
	b.add_theme_stylebox_override("normal", _panel_style(TEAL if is_on else PAPER, 3))
	b.add_theme_color_override("font_color", PAPER if is_on else INK)

func _title_label(text: String, size: int = 32) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", PAPER)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _screen_root() -> Control:
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.visible = false
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)
	return s

func _center_of(screen: Control) -> CenterContainer:
	return screen.get_node("Center") as CenterContainer

# ---------- title screen ----------

func _build_title_screen() -> Control:
	var screen := _screen_root()
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)

	var logo := HBoxContainer.new()
	logo.alignment = BoxContainer.ALIGNMENT_CENTER
	logo.add_theme_constant_override("separation", 12)
	var rudy := TextureRect.new()
	rudy.texture = load("res://assets/ui/rudy_head.webp")
	rudy.custom_minimum_size = Vector2(110, 110)
	rudy.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	rudy.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var kuba := TextureRect.new()
	kuba.texture = load("res://assets/ui/kuba_head.webp")
	kuba.custom_minimum_size = Vector2(110, 110)
	kuba.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	kuba.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kuba.flip_h = true
	title_logo_label = _title_label("", 44)
	logo.add_child(rudy)
	logo.add_child(title_logo_label)
	logo.add_child(kuba)
	vbox.add_child(logo)
	_animate_bob(rudy)
	_animate_bob(kuba, 0.25)
	_animate_wobble(title_logo_label)

	var menu_box := VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 10)
	menu_box.custom_minimum_size = Vector2(360, 0)
	menu_box.add_child(_make_button("Play", func(): show_screen("games"), true))
	menu_box.add_child(_make_button("Random Game", _on_random))
	menu_box.add_child(_make_button("Settings", func(): show_screen("settings")))
	menu_box.add_child(_make_button("Quit", func(): get_tree().quit()))
	vbox.add_child(menu_box)

	_center_of(screen).add_child(vbox)
	return screen

func _on_random() -> void:
	if games.is_empty():
		return
	var g: Dictionary = games[randi() % games.size()]
	open_game(g.id)

# ---------- games screen ----------

func _build_games_screen() -> Control:
	var screen := _screen_root()
	var pick_box := VBoxContainer.new()
	pick_box.custom_minimum_size = Vector2(1000, 560)
	pick_box.add_theme_constant_override("separation", 10)

	pick_box.add_child(_title_label("Choose a Game"))

	chips_box = HBoxContainer.new()
	chips_box.alignment = BoxContainer.ALIGNMENT_CENTER
	chips_box.add_theme_constant_override("separation", 8)
	pick_box.add_child(chips_box)

	var grid_frame := CenterContainer.new()
	grid_box = GridContainer.new()
	grid_box.columns = PAGE_COLS
	grid_box.add_theme_constant_override("h_separation", 14)
	grid_box.add_theme_constant_override("v_separation", 14)
	grid_box.custom_minimum_size = Vector2(
		PAGE_COLS * 220 + (PAGE_COLS - 1) * 14,
		PAGE_ROWS * 150 + (PAGE_ROWS - 1) * 14)
	grid_frame.add_child(grid_box)
	pick_box.add_child(grid_frame)

	var pager := HBoxContainer.new()
	pager.alignment = BoxContainer.ALIGNMENT_CENTER
	pager.add_theme_constant_override("separation", 16)
	prev_page_btn = _make_button("‹", func(): _change_page(-1))
	prev_page_btn.custom_minimum_size = Vector2(48, 44)
	page_label = Label.new()
	page_label.add_theme_color_override("font_color", PAPER)
	page_label.custom_minimum_size = Vector2(140, 0)
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_page_btn = _make_button("›", func(): _change_page(1))
	next_page_btn.custom_minimum_size = Vector2(48, 44)
	pager.add_child(prev_page_btn)
	pager.add_child(page_label)
	pager.add_child(next_page_btn)
	pick_box.add_child(pager)

	count_label = Label.new()
	count_label.add_theme_color_override("font_color", PAPER)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pick_box.add_child(count_label)

	_center_of(screen).add_child(pick_box)
	_render_chips()
	_render_grid()
	return screen

func _render_chips() -> void:
	for c in chips_box.get_children():
		c.queue_free()
	var cats := [ALL_CAT]
	for g in games:
		if not cats.has(g.cat):
			cats.append(g.cat)
	for c in cats:
		var b := _make_toggle(c, func(): _select_cat(c))
		_set_pressed_style(b, c == cat)
		chips_box.add_child(b)

func _select_cat(c: String) -> void:
	cat = c
	page = 0
	_render_chips()
	_render_grid()

func _change_page(delta: int) -> void:
	page += delta
	_render_grid()

func _filtered_games() -> Array:
	return games.filter(func(g): return cat == ALL_CAT or g.cat == cat)

func _render_grid() -> void:
	for c in grid_box.get_children():
		c.queue_free()
	var list: Array = _filtered_games()
	var total_pages: int = max(1, ceili(float(list.size()) / PAGE_SIZE))
	page = clampi(page, 0, total_pages - 1)
	var start: int = page * PAGE_SIZE
	var page_list: Array = list.slice(start, start + PAGE_SIZE)
	for g in page_list:
		var card := _make_button(g.name + ("\n" + tr("(coming soon)") if g.status != "ready" else ""), func(): open_game(g.id))
		card.custom_minimum_size = Vector2(220, 150)
		card.tooltip_text = g.desc
		card.alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.icon = load(g.icon) if ResourceLoader.exists(g.icon) else null
		card.expand_icon = true
		grid_box.add_child(card)

	var show_pager: bool = total_pages > 1
	prev_page_btn.visible = show_pager
	next_page_btn.visible = show_pager
	page_label.visible = show_pager
	prev_page_btn.disabled = page <= 0
	next_page_btn.disabled = page >= total_pages - 1
	page_label.text = tr("Page %d of %d") % [page + 1, total_pages]

	var ready_count := games.filter(func(g): return g.status == "ready").size()
	count_label.text = tr("Games: %d · ready: %d · in progress: %d") % [games.size(), ready_count, games.size() - ready_count]

func open_game(id: String) -> void:
	for g in games:
		if g.id == id:
			pick = g
			break
	if pick.is_empty():
		return
	mode_header_icon.texture = load(pick.icon) if ResourceLoader.exists(pick.icon) else null
	mode_header_name.text = pick.name
	for m in mode_btns.keys():
		var ok: bool = (pick.modes as Array).has(m)
		mode_btns[m].disabled = not ok
		mode_btns[m].modulate.a = 1.0 if ok else 0.45
	sel.mode = ""
	opts_panel.visible = false
	show_screen("mode")

# ---------- mode screen ----------

func _build_mode_screen() -> Control:
	var screen := _screen_root()
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(860, 0)
	box.add_theme_constant_override("separation", 14)

	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 10)
	mode_header_icon = TextureRect.new()
	mode_header_icon.custom_minimum_size = Vector2(56, 56)
	mode_header_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	mode_header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mode_header_name = _title_label("Game", 28)
	header.add_child(mode_header_icon)
	header.add_child(mode_header_name)
	box.add_child(header)

	var modes_row := HBoxContainer.new()
	modes_row.alignment = BoxContainer.ALIGNMENT_CENTER
	modes_row.add_theme_constant_override("separation", 16)
	var mode_texts := {
		"1v1": ["1 vs 1", "Two players on one screen."],
		"1vAI": ["1 vs Computer", "You play alone against the computer."],
	}
	for m in ["1v1", "1vAI"]:
		var keys: Array = mode_texts[m]
		mode_card_keys[m] = keys
		var b := _make_button(tr(keys[0]) + "\n" + tr(keys[1]), func(): _choose_mode(m))
		b.custom_minimum_size = Vector2(380, 110)
		mode_btns[m] = b
		modes_row.add_child(b)
	box.add_child(modes_row)

	opts_panel = _make_panel()
	opts_panel.visible = false
	var opts_box := VBoxContainer.new()
	opts_box.add_theme_constant_override("separation", 10)
	opts_box.custom_minimum_size = Vector2(800, 0)

	row_char = _build_choice_row("Playing as:", ["Rudy", "Kuba"], char_btns, func(v): sel.char = v; _mark())
	opts_box.add_child(row_char)
	row_lvl = _build_choice_row("Computer level:", ["Easy", "Medium", "Hard"], lvl_btns, func(v): sel.lvl = v; _mark())
	opts_box.add_child(row_lvl)
	opts_box.add_child(_build_choice_row("Match length:", ["Short", "Medium", "Long"], len_btns, func(v): sel.len = v; _mark()))

	var start_row := HBoxContainer.new()
	start_row.alignment = BoxContainer.ALIGNMENT_CENTER
	start_row.add_child(_make_button("Start!", _on_start_pressed, true))
	opts_box.add_child(start_row)

	opts_panel.add_child(opts_box)
	box.add_child(opts_panel)

	_center_of(screen).add_child(box)
	return screen

func _build_choice_row(label_text: String, values: Array, store: Dictionary, cb: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var lb := Label.new()
	lb.text = label_text
	lb.add_theme_color_override("font_color", INK)
	row.add_child(lb)
	for v in values:
		var b := _make_toggle(v, cb.bind(v))
		store[v] = b
		row.add_child(b)
	return row

func _choose_mode(m: String) -> void:
	sel.mode = m
	for k in mode_btns.keys():
		_set_pressed_style(mode_btns[k], k == m)
	opts_panel.visible = true
	row_char.visible = (m == "1vAI")
	row_lvl.visible = (m == "1vAI")
	_mark()

func _mark() -> void:
	for k in char_btns.keys():
		_set_pressed_style(char_btns[k], k == sel.char)
	for k in lvl_btns.keys():
		_set_pressed_style(lvl_btns[k], k == sel.lvl)
	for k in len_btns.keys():
		_set_pressed_style(len_btns[k], k == sel.len)

func _on_start_pressed() -> void:
	if sel.mode == "":
		return
	ready_icon.texture = load(pick.icon) if ResourceLoader.exists(pick.icon) else null
	var is_ready: bool = pick.status == "ready"
	ready_title.text = "Ready? Start!" if is_ready else "This game is still in progress"
	ready_note.text = ("The match will start here." if is_ready
		else "This game's mechanics don't exist yet — the menu is already ready for it.")
	ready_start_btn.visible = is_ready

	for c in ready_list.get_children():
		c.queue_free()
	var rows := [["Game", pick.name], ["Mode", tr("1 vs 1 (Rudy vs Kuba)") if sel.mode == "1v1" else tr("1 vs Computer")]]
	if sel.mode == "1vAI":
		rows.append(["Your Character", sel.char])
		rows.append(["Computer", tr("%s, level %s") % [("Kuba" if sel.char == "Rudy" else "Rudy"), tr(sel.lvl)]])
	rows.append(["Match Length", tr(sel.len)])
	for pair in rows:
		var k := Label.new()
		k.text = pair[0]
		k.add_theme_color_override("font_color", INK)
		var vv := Label.new()
		vv.text = pair[1]
		vv.add_theme_color_override("font_color", INK)
		ready_list.add_child(k)
		ready_list.add_child(vv)

	show_screen("ready")

# ---------- ready screen ----------

func _build_ready_screen() -> Control:
	var screen := _screen_root()
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(540, 0)
	box.add_theme_constant_override("separation", 12)

	ready_title = _title_label("Ready?", 30)
	box.add_child(ready_title)

	var plate := _make_panel()
	var plate_box := VBoxContainer.new()
	plate_box.add_theme_constant_override("separation", 10)

	ready_icon = TextureRect.new()
	ready_icon.custom_minimum_size = Vector2(90, 90)
	ready_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	ready_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var icon_center := CenterContainer.new()
	icon_center.add_child(ready_icon)
	plate_box.add_child(icon_center)

	ready_list = GridContainer.new()
	ready_list.columns = 2
	ready_list.add_theme_constant_override("h_separation", 14)
	plate_box.add_child(ready_list)

	ready_note = Label.new()
	ready_note.add_theme_color_override("font_color", INK)
	ready_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	plate_box.add_child(ready_note)

	ready_start_btn = _make_button("Start Match", _on_match_start, true)
	plate_box.add_child(ready_start_btn)

	plate.add_child(plate_box)
	box.add_child(plate)
	_center_of(screen).add_child(box)
	return screen

func _on_match_start() -> void:
	GameState.picked_game = pick
	GameState.selection = sel.duplicate()
	get_tree().change_scene_to_file("res://scenes/match/Match.tscn")

# ---------- settings screen ----------

func _build_settings_screen() -> Control:
	var screen := _screen_root()
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(620, 0)
	box.add_theme_constant_override("separation", 14)
	box.add_child(_title_label("Settings", 30))

	var plate := _make_panel()
	var set_box := VBoxContainer.new()
	set_box.add_theme_constant_override("separation", 12)

	set_box.add_child(_build_slider_row("Music", "music"))
	set_box.add_child(_build_slider_row("Sound Effects", "sfx"))
	set_box.add_child(_build_lang_row())
	set_box.add_child(_build_opt_row("Pranks & Memes", "pranks", [["on", "On"], ["off", "Off"]]))
	set_box.add_child(_build_opt_row("Animate on Twos", "twos", [["on", "Yes"], ["off", "No"]]))
	set_box.add_child(_build_opt_row("Pad Vibration", "rumble", [["on", "Yes"], ["off", "No"]]))

	var controls_note := Label.new()
	controls_note.text = "Controls: move – arrows/left stick, action – Enter/A, menu/back – Esc/B."
	controls_note.add_theme_color_override("font_color", INK)
	controls_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	set_box.add_child(controls_note)

	var reset_row := HBoxContainer.new()
	reset_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reset_row.add_child(_make_button("Reset to Defaults", _on_reset_settings))
	set_box.add_child(reset_row)

	plate.add_child(set_box)
	box.add_child(plate)
	_center_of(screen).add_child(box)
	return screen

func _build_slider_row(label_text: String, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var lb := Label.new()
	lb.text = label_text
	lb.custom_minimum_size = Vector2(170, 0)
	lb.add_theme_color_override("font_color", INK)
	row.add_child(lb)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.custom_minimum_size = Vector2(260, 0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v):
		GameState.settings[key] = v
		GameState.save_settings()
		set_value_labels[key].text = str(int(v))
		if key == "music":
			GameState.apply_music_volume())
	set_sliders[key] = slider
	row.add_child(slider)
	var val_lb := Label.new()
	val_lb.custom_minimum_size = Vector2(36, 0)
	val_lb.add_theme_color_override("font_color", INK)
	set_value_labels[key] = val_lb
	row.add_child(val_lb)
	return row

const LANGUAGES := [
	["en", "English"], ["pl", "Polski"], ["de", "Deutsch"], ["nl", "Nederlands"],
	["fr", "Français"], ["es", "Español"], ["it", "Italiano"], ["pt", "Português"],
]

## Fixed width so a button's own size never depends on how long its text
## happens to be in the current language — otherwise rows below it jump
## up/down (or sideways) every time the language changes.
const LANG_BTN_WIDTH := 135.0
const OPT_BTN_WIDTH := 150.0

func _build_lang_row() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	var lb := Label.new()
	lb.text = "Language"
	lb.add_theme_color_override("font_color", INK)
	col.add_child(lb)
	# Fixed 4-column grid (always 2 rows for our 8 languages), not a flow
	# container — a flow container's row count (and so its height) depends
	# on how wide each label is, which changes per language and pushes
	# every row below it up or down.
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for pair in LANGUAGES:
		var code: String = pair[0]
		var native_name: String = pair[1]
		var b := _make_toggle(native_name, func(): GameState.set_language(code); _refresh_static_texts(); _paint_settings())
		b.custom_minimum_size.x = LANG_BTN_WIDTH
		set_opt_btns["lang:" + code] = b
		grid.add_child(b)
	col.add_child(grid)
	return col

func _build_opt_row(label_text: String, key: String, options: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var lb := Label.new()
	lb.text = label_text
	lb.custom_minimum_size = Vector2(170, 0)
	lb.add_theme_color_override("font_color", INK)
	row.add_child(lb)
	for pair in options:
		var v: String = pair[0]
		var btn_text: String = pair[1]
		var b := _make_toggle(btn_text, func(): GameState.settings[key] = v; GameState.save_settings(); _paint_settings())
		b.custom_minimum_size.x = OPT_BTN_WIDTH
		set_opt_btns[key + ":" + v] = b
		row.add_child(b)
	return row

func _paint_settings() -> void:
	for key in set_sliders.keys():
		set_sliders[key].value = GameState.settings[key]
		set_value_labels[key].text = str(int(GameState.settings[key]))
	for full_key in set_opt_btns.keys():
		var parts: PackedStringArray = String(full_key).split(":")
		_set_pressed_style(set_opt_btns[full_key], GameState.settings[parts[0]] == parts[1])

func _on_reset_settings() -> void:
	GameState.reset_settings()
	_paint_settings()
