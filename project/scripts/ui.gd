extends CanvasLayer
const Mats := preload("res://scripts/mats.gd")
# Heads-up display and the Tab menu (scene picker on the left, catalogue on the right).

const Themes = preload("res://scripts/themes.gd")
const Plan = preload("res://scripts/plan.gd")

var main
var root: Control
var hud_room: Label
var hud_hint: Label
var hud_toast: Label
var cross: ColorRect
var menu: Control
var room_title: Label
var theme_grid: GridContainer
var item_grid: GridContainer
var cat_box: HBoxContainer
var cat := "space"
var toast_t := 0.0
var thumbs := {}            # picture path -> texture (or null)

func setup(m, font: Font) -> void:
	main = m
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = 15
	root.theme = th
	add_child(root)
	hud_room = _label("", 20, Color(1, 1, 1, 0.92))
	hud_room.position = Vector2(24, 18)
	hud_hint = _label("", 14, Color(1, 1, 1, 0.6))
	hud_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hud_hint.offset_top = -34
	hud_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_toast = _label("", 24, Color(1, 1, 1, 1))
	hud_toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hud_toast.offset_top = 70
	hud_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross = ColorRect.new()
	cross.color = Color(1, 1, 1, 0.7)
	cross.size = Vector2(4, 4)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cross)
	_build_menu()
	set_hint(false)

func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	return l

func _sb(col: Color, radius := 8, border := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	if border.a > 0.0:
		s.set_border_width_all(1)
		s.border_color = border
	return s

func _button(text: String, cb: Callable, min_h := 44) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", _sb(Color(0.1, 0.11, 0.14, 0.9), 6, Color(1, 1, 1, 0.08)))
	b.add_theme_stylebox_override("hover", _sb(Color(0.16, 0.22, 0.32, 0.95), 6, Color(0.4, 0.75, 1.0, 0.7)))
	b.add_theme_stylebox_override("pressed", _sb(Color(0.1, 0.35, 0.6, 1.0), 6, Color(0.5, 0.85, 1.0, 1.0)))
	b.pressed.connect(cb)
	return b

func _panel(left: bool, width: float) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(Color(0.02, 0.025, 0.035, 0.86), 12, Color(1, 1, 1, 0.1)))
	pc.anchor_top = 0.0; pc.anchor_bottom = 1.0
	pc.anchor_left = 0.0 if left else 1.0
	pc.anchor_right = 0.0 if left else 1.0
	pc.offset_top = 16; pc.offset_bottom = -16
	pc.offset_left = 16.0 if left else -width - 16.0
	pc.offset_right = width + 16.0 if left else -16.0
	menu.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	return vb

func _heading(parent: Control, text: String, size := 20, col := Color(1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _scroll_grid(parent: Control, cols: int) -> GridContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)
	var g := GridContainer.new()
	g.columns = cols
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	sc.add_child(g)
	return g

func _build_menu() -> void:
	menu = Control.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.visible = false
	root.add_child(menu)
	# left: scenes
	var lv := _panel(true, 400)
	_heading(lv, "Өрөөний орчин  ·  Room scene", 14, Color(0.6, 0.8, 1.0))
	room_title = _heading(lv, "", 22)
	theme_grid = _scroll_grid(lv, 2)
	for t in Themes.LIST:
		var id: String = t["id"]
		theme_grid.add_child(_button("%s\n%s" % [t["mn"], t["en"]], func(): main.apply_theme(main.current_room, id, true), 56))
	lv.add_child(_button("Бүх өрөөнд хэрэглэх  ·  Use this scene in every room", func(): main.apply_theme_all()))
	# right: catalogue
	var rv := _panel(false, 560)
	_heading(rv, "Үзмэр ба чимэглэл  ·  Exhibits and decorations", 14, Color(0.6, 0.8, 1.0))
	cat_box = HBoxContainer.new()
	cat_box.add_theme_constant_override("separation", 4)
	rv.add_child(cat_box)
	var cats2 := HBoxContainer.new()
	cats2.add_theme_constant_override("separation", 4)
	rv.add_child(cats2)
	var i := 0
	for c in main.exhibits.CATS:
		var cid: String = c[0]
		var b := _button("%s\n%s" % [c[2], c[1]], func(): show_cat(cid), 48)
		b.add_theme_font_size_override("font_size", 13)
		(cat_box if i < 5 else cats2).add_child(b)
		i += 1
	item_grid = _scroll_grid(rv, 3)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	rv.add_child(row)
	row.add_child(_button("Цаг  ·  Time of day", func(): main.cycle_tod()))
	row.add_child(_button("Чанар  ·  Quality", func(): main.cycle_quality()))
	row.add_child(_button("Дээвэр  ·  Rooftop", func(): main.cycle_roof()))
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	rv.add_child(row2)
	row2.add_child(_button("Анхны байдал  ·  Reset museum", func(): main.reset_layout()))
	row2.add_child(_button("Өрөөг хоослох  ·  Empty this room", func(): main.clear_room()))
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 6)
	rv.add_child(row3)
	var back := _button("Үргэлжлүүлэх  ·  Back to the museum (Tab)", func(): main.set_menu(false))
	back.size_flags_stretch_ratio = 3.0
	row3.add_child(back)
	row3.add_child(_button("Гарах  ·  Quit", func(): main.quit_game()))
	show_cat(cat)

func show_cat(c: String) -> void:
	cat = c
	for ch in item_grid.get_children():
		ch.queue_free()
	for e in main.exhibits.catalog:
		if e[1] != c: continue
		item_grid.add_child(_tile(e))

# one catalogue entry: a picture when there is one, with the Mongolian and English names under it
func _tile(e: Array) -> Button:
	var id: String = e[0]
	var tex := _thumb(main.exhibits.thumb_path(e))
	var b := _button("" if tex else "%s\n%s" % [e[3], e[2]], func(): main.start_place(id), 60)
	b.add_theme_font_size_override("font_size", 13)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(170, 60)
	b.clip_contents = true
	if tex == null: return b
	b.custom_minimum_size = Vector2(170, 176)
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 6; vb.offset_right = -6; vb.offset_top = 4; vb.offset_bottom = -6
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 2)
	b.add_child(vb)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tr)
	var l := Label.new()
	l.text = "%s\n%s" % [e[3], e[2]]
	l.add_theme_font_size_override("font_size", 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible = 4
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(l)
	return b

func _thumb(path: String) -> Texture2D:
	if thumbs.has(path): return thumbs[path]
	var tex: Texture2D = null
	if FileAccess.file_exists(Mats.real(path)):
		var img := Image.load_from_file(Mats.real(path))
		if img:
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
	thumbs[path] = tex
	return tex

func show_menu(on: bool) -> void:
	menu.visible = on
	cross.visible = not on
	hud_hint.visible = not on
	hud_room.visible = not on

func set_room(room: String, theme_id: String) -> void:
	if room == "":
		hud_room.text = "Тэнгэрийн тавцан  ·  Sky deck"
		room_title.text = "Тэнгэрийн тавцан\nSky deck (no scene)"
		return
	var r: Dictionary = Plan.ROOMS[room]
	var t := Themes.by_id(theme_id)
	hud_room.text = "%s  ·  %s\n%s  ·  %s" % [r["mn"], r["en"], t["mn"], t["en"]]
	room_title.text = "%s\n%s" % [r["mn"], r["en"]]

func set_hint(placing: bool) -> void:
	if placing:
		hud_hint.text = "Зүүн товч: байрлуулах  ·  Left click: place     Дугуй / Q / R: эргүүлэх  ·  Wheel / Q / R: rotate     Баруун товч: болих  ·  Right click: cancel"
	else:
		hud_hint.text = "Tab: цэс · menu     1-9, 0: газар руу үсрэх · jump to a place     [ ]: орчин · scene     E / click: ажиллуулах · use     G: зөөх · move     X: устгах · remove     F: чийдэн · torch     T: цаг · time     P: дээвэр · rooftop"

func toast(text: String) -> void:
	hud_toast.text = text
	hud_toast.modulate.a = 1.0
	toast_t = 2.2

func _process(dt: float) -> void:
	if toast_t > 0.0:
		toast_t -= dt
		hud_toast.modulate.a = clampf(toast_t, 0.0, 1.0)
