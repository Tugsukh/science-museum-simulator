extends Node3D
# Science Museum Simulator: walk the floor, switch room scenes instantly, place exhibits.

const Plan = preload("res://scripts/plan.gd")
const Mats = preload("res://scripts/mats.gd")
const Themes = preload("res://scripts/themes.gd")
const Building = preload("res://scripts/building.gd")
const Player = preload("res://scripts/player.gd")
const Exhibits = preload("res://scripts/exhibits.gd")
const UI = preload("res://scripts/ui.gd")
const Interact = preload("res://scripts/interact.gd")
var interact
const SAVE := "user://museum_layout.json"
const Roof = preload("res://scripts/roof.gd")
var roofnode: Node3D
var roof_mode := "planetarium"      # or "deck": the open sky deck without the dome

var building
var player
var ui
var exhibits
var env: Environment
var sky_mat: ProceduralSkyMaterial
var sun: DirectionalLight3D
var sky_res: Sky
var pano := {}              # time of day -> panorama texture (or null)
var themes := {}            # room -> theme id
var items: Array = []       # placed exhibit root nodes
var current_room := "stairs"
var menu_open := false
var ghost: Node3D = null
var ghost_entry: Array = []
var ghost_yaw := 0.0
var ghost_ok := false
var tod := "night"
var quality := 2
var scripted := false
var _tick := 0.0

# first-run museum: [id, plan x, plan y, yaw degrees, height (walls and the sky deck), wall offset]
const DEFAULT_ITEMS := [
	# VERSION 2 LAYOUT. Plan pixels (1 px = 1.35 cm); floor rows [id, x, y, yaw], wall rows [id, x, y, yaw, height, offset],
	# rooftop rows carry the deck height 0.85. Checked by the scripted command "planmap" (no overlaps, route clear)
	# and walked by the command "tour". The map picture is plan/LAYOUT_MAP.png.
	# A arrival stairs
	["totem", 650, 150, 0], ["neon_science", 598, 131.5, 0, 3.08, 0.01], ["planet_mobile", 300, 290, 0], ["light_cyan", 500, 150, 0], ["light_magenta", 692, 150, 0],
	["gurragchaa", 712, 245, -90, 1.6, 0.065], ["m_mercury_suit", 668, 365, -90],
	# B timeline hall: photographs in the order they were taken, the Mongolian sky opposite
	["pic_earthrise", 518, 510, 90, 1.55, 0.065], ["pic_aldrin", 518, 610, 90, 1.55, 0.065], ["pic_blue_marble", 518, 710, 90, 1.55, 0.065],
	["mongol_sky", 712, 580, -90, 1.65, 0.065], ["m_voyager", 615, 560, 0], ["m_pioneer", 615, 745, 90],
	["pic_pale_blue_dot", 615, 1045, -90, 1.55, 0.065], ["pic_pillars", 566, 1198.5, 180, 1.55, 0.01],
	# C dinosaurs of the Gobi: skeleton along the west wall, the dig on the east side, a clear aisle to Deep Earth between them
	["m_triceratops", 790, 500, 90], ["dig_site", 1148, 432, -90], ["fossil_slab", 1202, 580, -90], ["dino_eggs", 1128, 636, 0],
	["light_amber", 885, 312, 0], ["light_amber", 1085, 311, 0],
	# D deep Earth
	["crystals", 768, 180, 0], ["meteorite", 750, 259, 0], ["geode", 880, 180, 0], ["mineral_case", 995, 162, 0], ["seismograph", 1120, 186, 0],
	# E robotics and AI lab
	["robot_arm", 1310, 215, 0], ["server_rack", 1403, 180, 0], ["m_robonaut", 1272, 380, 90], ["m_mer_rover", 1395, 540, 180],
	["info_screen", 1440, 400, -90, 1.55, 0.065], ["pic_mars_selfie", 1440, 275, -90, 1.55, 0.065],
	# F life lab
	["microscopes", 1618, 205, 0], ["poster_life", 1530, 320, 90, 1.6, 0.065], ["holo_anatomy", 1506, 500, 90], ["aquarium", 1680, 540, -90],
	["terrarium", 1492, 632, 0], ["plant", 1678, 442, 0],
	# G living planet hall: Earth and life in the west half, space and gravity in the east half
	["periodic_table", 690, 1010, 90, 1.75, 0.065], ["chladni", 745, 1150, 90], ["m_mammoth", 1005, 1120, 180], ["earth", 900, 880, 180], ["bench", 1035, 975, 0],
	["foucault", 1215, 860, 0], ["m_perseverance", 1290, 1100, 90], ["humanoid", 1252, 722, 0],
	["quantum_levitation", 1467, 743, 0], ["gravity_well", 1470, 935, 180], ["jacobs_ladder", 1668, 760, -90], ["sun", 1645, 880, -90],
	["newton_cradle", 1675, 1005, -90], ["black_hole", 1560, 1130, 180], ["m_saturn_v", 1668, 1158, 180],
	["m_iss", 1040, 850, 0], ["m_hubble", 1590, 1000, 30],
	# H machines and forces
	["tornado", 190, 541, 0], ["van_de_graaff", 178, 716, 90], ["tesla_coil", 215, 855, 90], ["wind_tunnel", 392, 898, 180], ["pendulum_wave", 430, 722, 0],
	["gears", 392, 940, 180, 2.4, 0.065],
	# I dark sky room: everything that glows
	["cloud_chamber", 328, 1055, 90], ["ferrofluid", 175, 990, 0], ["terrella", 172, 1150, 180], ["plasma_wall", 350, 940, 0, 1.6, 0.065],
	["plasma_globe", 470, 1150, -135], ["star_projector", 326, 1068, 0], ["m_jwst", 215, 1075, 90],
	# rooftop, west: observing deck, Moon landing, weather station and antenna
	["obs_telescope", 250, 1480, 0, 0.85], ["armillary", 430, 1400, 0, 0.85], ["telescope", 80, 1420, 150, 0.85], ["bench", 130, 1640, 180, 0.85],
	["m_lunar_module", 150, 1900, 90, 0.85], ["m_astronaut", 380, 1905, 90, 0.85], ["weather_station", 330, 2380, 135, 0.85], ["m_dsn_dish", 60, 2340, 45, 0.85],
	["light_cyan", 560, 1290, 0, 0.85], ["light_amber", 520, 1700, 0, 0.85], ["light_cyan", 470, 2140, 0, 0.85],
	# rooftop, east: Mars yard and the planet walk (true sizes next to a 1.39 m Sun)
	["m_viking", 2060, 1720, -90, 0.85], ["m_ingenuity", 1830, 1560, -60, 0.85], ["bench", 2150, 2000, -90, 0.85], ["light_amber", 1790, 1240, 0, 0.85],
	["pw_sun", 2015, 1300, 0, 0.85], ["pw_mercury", 2015, 1185, 0, 0.85], ["pw_venus", 2015, 1085, 0, 0.85], ["pw_earth", 2015, 985, 0, 0.85],
	["pw_mars", 2015, 885, 0, 0.85], ["pw_jupiter", 2015, 735, 0, 0.85], ["pw_saturn", 2015, 585, 0, 0.85], ["pw_uranus", 2015, 435, 0, 0.85],
	["pw_neptune", 2015, 300, 0, 0.85], ["bench", 2015, 170, 0, 0.85], ["telescope", 2170, 230, -160, 0.85]
]

# Suggested visitor route through the whole museum (plan pixels). Drawn on the layout map, checked against every
# exhibit footprint there, and walked on foot by the scripted command "tour".
const TOUR := [
	[590, 415], [600, 470], [600, 760], [560, 840], [480, 808], [326, 808], [312, 705], [240, 655], [312, 705], [326, 808], [480, 808], [560, 840],
	[566, 940], [566, 1045], [470, 1045], [425, 1000], [420, 976], [240, 976], [240, 1085], [247, 1125], [262, 1152], [400, 1152], [425, 1075], [470, 1045], [566, 1045],
	[566, 940], [620, 800], [760, 790], [900, 760], [960, 700], [960, 400], [1000, 320], [1000, 260], [835, 260], [1000, 260], [1125, 258], [1000, 260], [1000, 320],
	[1012, 500], [1020, 600], [1060, 770], [990, 880], [930, 960], [860, 1000], [800, 1040], [820, 1100], [815, 1022], [880, 1025], [1110, 1025], [1160, 995],
	[1170, 982], [1340, 972], [1345, 830], [1332, 720], [1300, 540], [1335, 440], [1340, 310], [1335, 440], [1300, 540], [1332, 720], [1345, 830], [1565, 830],
	[1563, 1040], [1450, 1040], [1450, 1140], [1450, 1040], [1563, 1040], [1563, 830], [1595, 720], [1605, 640], [1610, 560], [1612, 440], [1618, 330], [1612, 440],
	[1610, 560], [1605, 640], [1595, 720], [1563, 830], [1345, 830], [1340, 972], [1170, 982], [1160, 995], [1115, 930], [1095, 800], [760, 790], [620, 800],
	[600, 900], [652, 935], [652, 1000], [652, 1215],
	[652, 1270], [560, 1420], [400, 1560], [300, 1625], [297, 1760], [297, 2050], [260, 2190], [450, 2230], [640, 2340], [900, 2442],
	[1180, 2441], [1460, 2442], [1720, 2340], [1900, 2100], [1930, 1820], [1930, 1450], [1925, 1300], [1940, 1221], [1940, 250], [1940, 1221], [1925, 1300],
	[1800, 1330], [1700, 1285], [1180, 1285], [760, 1290], [600, 1480], [575, 1573], [713, 1640], [900, 1730], [1066, 1810],
]

# number keys jump straight to a place: key, plan x, plan y, floor height, direction, name
const PLACES := [
	[KEY_1, 600, 470, 0.0, 0.0, "1  Орц  ·  Entrance"],
	[KEY_2, 480, 808, 0.0, 90.0, "2  Эрчим хүчний танхим  ·  Energy hall"],
	[KEY_3, 470, 1045, 0.0, 90.0, "3  Харанхуй тэнгэрийн өрөө  ·  Dark sky room"],
	[KEY_4, 960, 700, 0.0, 30.0, "4  Үлэг гүрвэлийн танхим  ·  Dinosaur bay"],
	[KEY_5, 1000, 260, 0.0, 60.0, "5  Газрын гүн  ·  Deep Earth"],
	[KEY_6, 1300, 540, 0.0, 0.0, "6  Роботын лаборатори  ·  Robot lab"],
	[KEY_7, 1605, 640, 0.0, 0.0, "7  Амьдралын лаборатори  ·  Life lab"],
	[KEY_8, 1110, 1025, 0.0, -90.0, "8  Гол танхим  ·  Main hall"],
	[KEY_9, 300, 1625, 0.85, 0.0, "9  Дээвэр  ·  Rooftop"],
	[KEY_0, 900, 1730, 0.85, -116.0, "0  Планетари  ·  Planetarium"],
]

func _ready() -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI", "Arial", "Noto Sans"])
	Exhibits.font = font
	exhibits = load("res://scripts/exhibits_v2.gd").new()
	_environment()
	building = Building.new()
	add_child(building)
	building.build()
	roofnode = Roof.new()
	roofnode.font = font
	add_child(roofnode)
	roofnode.build()
	_probes()
	_film()
	player = Player.new()
	add_child(player)
	player.set_view(Plan.v3(Plan.START[0], Plan.START[1], 0.05), Plan.START[2], 0.0)
	ui = UI.new()
	add_child(ui)
	ui.setup(self, font)
	interact = Interact.new()
	add_child(interact)
	interact.setup(self, font)
	var cmds := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cmds="): cmds = a.substr(7)
	scripted = cmds != ""
	if scripted or not _load():
		_defaults()
	set_tod(tod)
	set_quality(quality)
	_update_room(true)
	if scripted:
		player.enabled = false
		_run_cmds(cmds)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---------------- environment ----------------
func _environment() -> void:
	env = Environment.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_res = Sky.new()
	sky_res.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky_res
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.35
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.set("tonemap_mode", 4)          # AgX
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 0.8
	env.ssao_intensity = 2.0
	env.ssil_enabled = true
	env.ssr_enabled = true
	env.set("ssr_max_steps", 96)
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.1
	env.sdfgi_use_occlusion = true
	env.sdfgi_energy = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.9, 0.93, 1.0)
	env.volumetric_fog_sky_affect = 0.0      # keep the sky photograph crisp
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.light_angular_distance = 0.6
	add_child(sun)

# One reflection box per room: glossy floors, glass and metal mirror their own room, including what is
# behind the visitor. Taken once after the museum is laid out and again when something is placed or removed.
var probes: Array = []
func _probes() -> void:
	for id in Plan.ROOM_ORDER:
		var x0 := 1e9; var y0 := 1e9; var x1 := -1e9; var y1 := -1e9
		for r: Array in Plan.ROOMS[id]["rects"]:
			x0 = minf(x0, r[0]); y0 = minf(y0, r[1]); x1 = maxf(x1, r[2]); y1 = maxf(y1, r[3])
		var p := ReflectionProbe.new()
		p.size = Vector3((x1 - x0) * Plan.S, Plan.H, (y1 - y0) * Plan.S)
		p.position = Plan.v3((x0 + x1) * 0.5, (y0 + y1) * 0.5, Plan.H * 0.5)
		p.box_projection = true
		p.interior = true
		p.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		p.update_mode = ReflectionProbe.UPDATE_ONCE
		p.max_distance = 25.0
		p.blend_distance = 0.3
		add_child(p)
		probes.append(p)

func refresh_probes() -> void:
	for p: ReflectionProbe in probes:
		p.position.y += 0.0001          # moving a probe makes it take its picture again
		p.position.y -= 0.0001

# Lens look over the whole picture: slightly darker corners and a very fine film grain.
const FILM_SHADER := """shader_type canvas_item;
uniform float vig = 0.3;
uniform float grain = 0.022;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 q = (UV - 0.5) * vec2(1.0, 0.82);
	float av = smoothstep(0.38, 1.0, length(q) * 1.45) * vig;
	float n = h(FRAGCOORD.xy + fract(TIME * 7.13) * 91.7) - 0.5;
	float ag = abs(n) * 2.0 * grain;
	COLOR = vec4(vec3(step(0.0, n)) * ag / max(av + ag, 0.0001), av + ag);
}
"""
var film: CanvasLayer
func _film() -> void:
	film = CanvasLayer.new()
	film.layer = -1
	var cr := ColorRect.new()
	cr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new(); sh.code = FILM_SHADER
	var sm := ShaderMaterial.new(); sm.shader = sh
	cr.material = sm
	film.add_child(cr)
	add_child(film)

func set_tod(t: String) -> void:
	tod = t
	var from := Vector3(-14, 9, 30)
	match t:
		"day":
			sky_mat.sky_top_color = Color(0.2, 0.42, 0.85); sky_mat.sky_horizon_color = Color(0.66, 0.76, 0.86)
			sky_mat.ground_bottom_color = Color(0.25, 0.25, 0.26); sky_mat.ground_horizon_color = Color(0.66, 0.76, 0.86)
			sun.light_color = Color(1.0, 0.96, 0.9); sun.light_energy = 3.2
			from = Vector3(-10, 16, 26); sky_mat.set("energy_multiplier", 1.0)
		"dusk":
			sky_mat.sky_top_color = Color(0.08, 0.1, 0.28); sky_mat.sky_horizon_color = Color(0.95, 0.45, 0.2)
			sky_mat.ground_bottom_color = Color(0.03, 0.03, 0.05); sky_mat.ground_horizon_color = Color(0.9, 0.4, 0.2)
			sun.light_color = Color(1.0, 0.6, 0.36); sun.light_energy = 1.6
			from = Vector3(-22, 4.5, 24); sky_mat.set("energy_multiplier", 0.7)
		_:
			sky_mat.sky_top_color = Color(0.004, 0.006, 0.02); sky_mat.sky_horizon_color = Color(0.03, 0.045, 0.09)
			sky_mat.ground_bottom_color = Color(0.004, 0.004, 0.006); sky_mat.ground_horizon_color = Color(0.03, 0.045, 0.09)
			sun.light_color = Color(0.6, 0.7, 1.0); sun.light_energy = 0.12
			from = Vector3(-12, 14, 22); sky_mat.set("energy_multiplier", 1.0)
	sun.position = from
	sun.look_at(Vector3(9, 0, 6), Vector3.UP)
	# real sky photograph (Poly Haven, CC0) when present, else the simple generated sky
	if not pano.has(t):
		var tex: Texture2D = null
		var path := "res://assets/hdri/%s.hdr" % t
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img: tex = ImageTexture.create_from_image(img)
		pano[t] = tex
	if pano[t]:
		var pm := PanoramaSkyMaterial.new()
		pm.panorama = pano[t]
		pm.set("energy_multiplier", {"night": 1.3, "dusk": 0.42, "day": 0.85}.get(t, 1.0))
		sky_res.sky_material = pm
	else:
		sky_res.sky_material = sky_mat

func cycle_tod() -> void:
	var order := ["night", "dusk", "day"]
	set_tod(order[(order.find(tod) + 1) % 3])
	ui.toast({"night": "Шөнө  ·  Night", "dusk": "Үдэш  ·  Dusk", "day": "Өдөр  ·  Day"}[tod])
	_save()

func set_quality(q: int) -> void:
	quality = q
	var vp := get_viewport()
	env.sdfgi_enabled = q >= 1
	env.ssil_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 2
	env.ssr_enabled = q >= 1
	vp.scaling_3d_scale = [0.67, 0.85, 1.0][q]
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X][q]

func cycle_quality() -> void:
	set_quality((quality + 1) % 3)
	ui.toast(["Хурдан  ·  Fast", "Дунд  ·  Balanced", "Өндөр  ·  High"][quality])
	_save()

# ---------------- themes ----------------
func apply_theme(room: String, tid: String, announce := false) -> void:
	if announce: refresh_probes()
	if not building.surf.has(room): return
	var t: Dictionary = Themes.by_id(tid)
	themes[room] = t["id"]
	var s: Dictionary = building.surf[room]
	var wm := Mats.get_mat(t["wall"])
	var fm := Mats.get_mat(t["floor"])
	var cm := Mats.get_mat(t["ceil"])
	for w in s["wall"]: w[0].set_surface_override_material(w[1], wm)
	for f in s["floor"]: f.material_override = fm
	for c in s["ceil"]: c.material_override = cm
	var col: Color = t["light"]
	for l in building.lights[room]:
		l.light_color = col
		l.light_energy = t["energy"]
	var fxm := Mats.glow(col, 5.0)
	for fx in building.fixtures[room]: fx.material_override = fxm
	var fill: float = t.get("fill", 0.0)
	for ol in building.fills[room]:
		ol.visible = fill > 0.0
		ol.light_color = col
		ol.light_energy = fill
	var em: Material = Mats.glow(t["edge"], 2.6) if t.has("edge") else null
	for s2 in s["edge"]:
		s2.visible = em != null
		s2.material_override = em
	if announce:
		ui.toast("%s  ·  %s" % [t["mn"], t["en"]])
		ui.set_room(current_room, themes.get(current_room, ""))
		_save()

func apply_theme_all() -> void:
	var tid: String = themes.get(current_room, "deep_space")
	for r in Plan.ROOM_ORDER: apply_theme(r, tid)
	ui.toast("Бүх өрөө  ·  All rooms")
	_save()

func step_theme(d: int) -> void:
	if current_room == "": return
	var i := Themes.index_of(themes.get(current_room, "deep_space"))
	i = (i + d + Themes.LIST.size()) % Themes.LIST.size()
	apply_theme(current_room, Themes.LIST[i]["id"], true)

# ---------------- items ----------------
func spawn(id: String, xf: Transform3D) -> Node3D:
	var n: Node3D = exhibits.build(id)
	if n == null: return null
	n.transform = xf
	add_child(n)
	items.append(n)
	_room_layers(n)
	return n

# an exhibit is lit by the lights of the room it stands in, and its own lamps only light that room
func _room_layers(n: Node3D) -> void:
	var p: Vector3 = n.global_position
	var room := Plan.room_at_world(p)
	if room == "": room = Plan.room_at_world(p + n.global_transform.basis.z * 0.3)
	var bit: int = Building.room_bit(room)
	if bit == 0 and roofnode and roofnode.inside(p): bit = Roof.LAYER
	if n.get_meta("bit", -1) == bit: return
	n.set_meta("bit", bit)
	for c in n.find_children("*", "VisualInstance3D", true, false):
		if c is Light3D:
			c.light_cull_mask = bit if bit != 0 else 0xFFFFF
			c.light_indirect_energy = 0.0
		else:
			c.layers = 1 | bit

func _defaults() -> void:
	for n in items: n.queue_free()
	items.clear()
	for r in Plan.ROOM_ORDER:
		apply_theme(r, Plan.ROOMS[r]["theme"])
	for d in DEFAULT_ITEMS:
		var e: Array = exhibits.entry(d[0])
		if e.is_empty(): continue
		var b := Basis(Vector3.UP, deg_to_rad(d[3]))
		var h := 0.0
		var pos: Vector3
		match e[6]:
			"wall":
				pos = Plan.v3(d[1], d[2], d[4]) + b.z * d[5]
			"ceil":
				pos = Plan.v3(d[1], d[2], Plan.H)
			_:
				if d.size() > 4: h = d[4]
				pos = Plan.v3(d[1], d[2], h)
		spawn(d[0], Transform3D(b, pos))

func reset_layout() -> void:
	_defaults()
	ui.toast("Анхны музей  ·  Museum reset")
	_save()

func clear_room() -> void:
	for n in items.duplicate():
		if Plan.room_at_world(n.global_position) == current_room:
			items.erase(n); n.queue_free()
	_save()

func _body_of(n: Node3D) -> StaticBody3D:
	for c in n.get_children():
		if c is StaticBody3D: return c
	return null

func start_place(id: String, existing: Node3D = null) -> void:
	cancel_place()
	ghost_entry = exhibits.entry(id)
	if ghost_entry.is_empty(): return
	if existing:
		ghost = existing
		items.erase(existing)
		ghost_yaw = existing.rotation.y
	else:
		ghost = exhibits.build(id)
		add_child(ghost)
		ghost_yaw = player.yaw
	var sb := _body_of(ghost)
	if sb:
		sb.set_meta("layer", sb.collision_layer if sb.collision_layer != 0 else sb.get_meta("layer", 3))
		sb.collision_layer = 0
	set_menu(false)
	ui.set_hint(true)

func cancel_place() -> void:
	if ghost:
		ghost.queue_free()
		ghost = null
		ui.set_hint(false)

func finish_place() -> void:
	refresh_probes()
	if not ghost or not ghost_ok: return
	var sb := _body_of(ghost)
	if sb: sb.collision_layer = sb.get_meta("layer", 3)
	items.append(ghost)
	var id: String = ghost_entry[0]
	ghost = null
	ui.set_hint(false)
	_save()
	if Input.is_physical_key_pressed(KEY_CTRL): start_place(id)   # hold Ctrl to keep placing

func _ray(mask: int, dist := 9.0) -> Dictionary:
	var cam: Camera3D = player.cam
	var from := cam.global_position
	var to := from - cam.global_transform.basis.z * dist
	var q := PhysicsRayQueryParameters3D.create(from, to, mask)
	q.exclude = [player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func _update_ghost() -> void:
	var hit := _ray(1)
	ghost_ok = false
	ghost.visible = not hit.is_empty()
	if hit.is_empty(): return
	var pos: Vector3 = hit["position"]
	var nrm: Vector3 = hit["normal"]
	var mount: String = ghost_entry[6]
	var space := get_world_3d().direct_space_state
	if mount == "wall":
		if abs(nrm.y) > 0.3: return
		nrm.y = 0.0; nrm = nrm.normalized()
		var hh: float = ghost_entry[8] * 0.5
		pos.y = clampf(pos.y, hh + 0.15, 100.0)
		ghost.transform = Transform3D(Basis(Vector3.UP.cross(nrm), Vector3.UP, nrm), pos + nrm * 0.006)
		ghost_ok = true
		_room_layers(ghost)
		return
	if nrm.y < 0.7:      # looking at a wall: stand the exhibit in front of it
		var off: float = ghost_entry[7]
		if ghost_entry.size() > 9:      # long exhibit: how far it reaches towards the wall at this rotation
			var gb := Basis(Vector3.UP, ghost_yaw)
			off = absf(nrm.dot(gb.x)) * float(ghost_entry[9][0]) * 0.5 + absf(nrm.dot(gb.z)) * float(ghost_entry[9][1]) * 0.5
		pos += nrm * (off + 0.05)
	var up := 1.0 if mount == "ceil" else -1.0
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.3, 0), pos + Vector3(0, 0.3 + up * 6.0, 0), 1)
	q.exclude = [player.get_rid()]
	var h2 := space.intersect_ray(q)
	if h2.is_empty(): return
	var p2: Vector3 = h2["position"]
	ghost.transform = Transform3D(Basis(Vector3.UP, ghost_yaw), p2)
	ghost_ok = true
	_room_layers(ghost)

func pick_or_remove(remove: bool) -> void:
	refresh_probes()
	var hit := _ray(2, 7.0)
	if hit.is_empty(): return
	var n = hit["collider"].get_parent()
	if not items.has(n): return
	if remove:
		items.erase(n); n.queue_free()
		_save()
	else:
		start_place(n.get_meta("id"), n)

# ---------------- save / load ----------------
func _save() -> void:
	if scripted: return
	var arr: Array = []
	for n in items:
		var t: Transform3D = n.transform
		arr.append({"id": n.get_meta("id"), "t": [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]})
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"v": 2, "themes": themes, "items": arr, "tod": tod, "quality": quality, "roof": roof_mode}))

func _load() -> bool:
	if not FileAccess.file_exists(SAVE): return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if typeof(d) != TYPE_DICTIONARY or not d.has("items"): return false
	for r in Plan.ROOM_ORDER:
		apply_theme(r, d.get("themes", {}).get(r, Plan.ROOMS[r]["theme"]))
	for it in d["items"]:
		var a: Array = it["t"]
		var xf := Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))
		if int(d.get("v", 1)) < 2: xf = _unturn(it["id"], xf)
		spawn(it["id"], xf)
	tod = d.get("tod", "night")
	quality = int(d.get("quality", 2))
	roof_mode = d.get("roof", "planetarium")
	roofnode.set_on(roof_mode == "planetarium")
	if int(d.get("v", 1)) < 2: _save.call_deferred()
	return true

# Saves made before the turntable was fixed may hold exhibits that were left turned. Any exhibit that still stands
# on its original spot gets its original direction back.
func _unturn(id: String, t: Transform3D) -> Transform3D:
	var e: Array = exhibits.entry(id)
	if e.is_empty(): return t
	for dd in DEFAULT_ITEMS:
		if dd[0] != id: continue
		var b := Basis(Vector3.UP, deg_to_rad(dd[3]))
		var pos: Vector3
		match e[6]:
			"wall": pos = Plan.v3(dd[1], dd[2], dd[4]) + b.z * dd[5]
			"ceil": pos = Plan.v3(dd[1], dd[2], Plan.H)
			_: pos = Plan.v3(dd[1], dd[2], dd[4] if dd.size() > 4 else 0.0)
		if pos.distance_to(t.origin) < 0.05: return Transform3D(b, pos)
	return t

func set_roof_mode(mode: String) -> void:
	roof_mode = mode
	roofnode.set_on(mode == "planetarium")
	for n in items: n.set_meta("bit", -1)
	for n in items: _room_layers(n)
	_save()

func cycle_roof() -> void:
	set_roof_mode("deck" if roof_mode == "planetarium" else "planetarium")
	ui.toast("Дээвэр: планетари  ·  Rooftop: planetarium" if roof_mode == "planetarium" else "Дээвэр: задгай талбай  ·  Rooftop: open sky deck")

# ---------------- input and loop ----------------
func quit_game() -> void:
	_save()
	get_tree().quit()

func set_menu(on: bool) -> void:
	menu_open = on
	ui.show_menu(on)
	if not scripted:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	player.enabled = not on and not scripted

func _unhandled_input(ev: InputEvent) -> void:
	if scripted: return
	if ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.look(ev.relative)
	elif ev is InputEventMouseButton and ev.pressed:
		if menu_open: return
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif ghost:
			match ev.button_index:
				MOUSE_BUTTON_LEFT: finish_place()
				MOUSE_BUTTON_RIGHT: cancel_place()
				MOUSE_BUTTON_WHEEL_UP: ghost_yaw += deg_to_rad(15)
				MOUSE_BUTTON_WHEEL_DOWN: ghost_yaw -= deg_to_rad(15)
		elif ev.button_index == MOUSE_BUTTON_LEFT: interact.use()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_TAB: set_menu(not menu_open)
			KEY_ESCAPE:
				if interact.eye.visible: interact.eye_close()
				elif ghost: cancel_place()
				elif menu_open: set_menu(false)
				else: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_BRACKETLEFT: step_theme(-1)
			KEY_BRACKETRIGHT: step_theme(1)
			KEY_E:
				if not ghost and not menu_open: interact.use()
			KEY_G:
				if not ghost and not menu_open: pick_or_remove(false)
			KEY_X, KEY_DELETE:
				if ghost: cancel_place()
				elif not menu_open: pick_or_remove(true)
			KEY_Q: ghost_yaw += deg_to_rad(15)
			KEY_R: ghost_yaw -= deg_to_rad(15)
			KEY_F: player.torch.visible = not player.torch.visible
			KEY_T: cycle_tod()
			KEY_N: player.fly = not player.fly
			KEY_P: cycle_roof()
			KEY_M:
				AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
				ui.toast("Дуу хаалттай  ·  Sound off" if AudioServer.is_bus_mute(0) else "Дуу нээлттэй  ·  Sound on")
			KEY_F11:
				var w := get_window()
				w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_F5:
				_shot("user://screenshot_%d.png" % Time.get_unix_time_from_system())
				ui.toast("Зураг хадгаллаа  ·  Screenshot saved")
			_:
				if not ghost and not menu_open:
					for pl: Array in PLACES:
						if ev.physical_keycode == pl[0]:
							player.set_view(Plan.v3(pl[1], pl[2], pl[3]), pl[4], 0.0)
							_update_room(false)
							_update_shadows()
							ui.toast(pl[5])

func _process(dt: float) -> void:
	if ghost: _update_ghost()
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.3
		_update_room(false)
		_update_shadows()

func _update_room(force: bool) -> void:
	var r := Plan.room_at_world(player.global_position)
	if player.global_position.z > Plan.m(1215.0): r = ""
	elif r == "": r = current_room
	if force or r != current_room:
		current_room = r
		ui.set_room(r, themes.get(r, ""))

func _update_shadows() -> void:
	# Only the ceiling lights nearest to the visitor (their own room first) cast shadows and feed the
	# bounce light. Lights without shadows would bounce through walls, so theirs is switched off.
	var all: Array = []
	var p: Vector3 = player.global_position
	for r in building.lights:
		var far := 0.0 if r == current_room else 400.0
		for l in building.lights[r]:
			all.append([l.global_position.distance_squared_to(p) + far, l])
	all.sort_custom(func(a, b): return a[0] < b[0])
	var n: int = [0, 5, 10][quality]
	for i in all.size():
		var l: SpotLight3D = all[i][1]
		var on := i < n
		if l.shadow_enabled == on: continue
		l.shadow_enabled = on
		l.light_indirect_energy = 1.0 if on else 0.0
		l.light_volumetric_fog_energy = 1.0 if on else 0.0

# ---------------- scripted screenshots (used for testing) ----------------
func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path).get_base_dir())
	img.save_png(path)

# Renders a small preview picture of every code-built exhibit for the catalogue menu
# (the real models already have previews made by tools/prepare_models.py).
func _make_thumbs(redo_all: bool, only: Array = [], size := 256, outdir := "") -> void:
	var studio := Vector3(0, 200, 0)
	if film: film.visible = false
	interact.layer.visible = false
	building.visible = false
	for n in items: n.visible = false
	ui.root.visible = false
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.055, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.65, 0.75)
	env.ambient_light_energy = 0.55
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	env.ssr_enabled = false
	env.ssil_enabled = false
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.light_energy = 2.0
	sun.position = studio + Vector3(-3, 6, 5)
	sun.look_at(studio, Vector3.UP)
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.05
	add_child(cam)
	cam.current = true
	var dir := Vector3(0.55, 0.38, 1.0).normalized()
	var count := 0
	for e in exhibits.catalog:
		if e[4] == "model": continue
		if not only.is_empty() and not only.has(e[0]): continue
		var path: String = "res://assets/thumbs/%s.png" % e[0]
		if outdir != "": path = outdir + e[0] + ".png"
		if not redo_all and FileAccess.file_exists(path): continue
		var n: Node3D = exhibits.build(e[0])
		if n == null: continue
		add_child(n)
		n.position = studio
		var h: float = e[8]
		var half: float = e[7]
		if e.size() > 9: half = Vector2(e[9][0], e[9][1]).length() * 0.5
		var centre := studio
		match e[6]:
			"floor": centre += Vector3(0, h * 0.5, 0)
			"ceil": centre += Vector3(0, -h * 0.5, 0)
		var rad := sqrt(half * half + h * h * 0.25)
		cam.position = centre + dir * rad * 4.1
		cam.look_at(centre, Vector3.UP)
		await _frames(6)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var side := mini(img.get_width(), img.get_height())
		img = img.get_region(Rect2i((img.get_width() - side) / 2, (img.get_height() - side) / 2, side, side))
		img.resize(size, size, Image.INTERPOLATE_LANCZOS)
		img.save_png(ProjectSettings.globalize_path(path))
		n.queue_free()
		count += 1
	print("THUMBS ", count)

func _run_cmds(path: String) -> void:
	var arr = JSON.parse_string(FileAccess.get_file_as_string(path))
	await _frames(20)
	for c in arr:
		match c[0]:
			"theme": apply_theme(c[1], c[2])
			"all":
				for r in Plan.ROOM_ORDER: apply_theme(r, c[1])
			"tod": set_tod(c[1])
			"quality": set_quality(int(c[1]))
			"clear":
				for n in items: n.queue_free()
				items.clear()
			"place":
				spawn(c[1], Transform3D(Basis(Vector3.UP, deg_to_rad(c[4])), Plan.v3(c[2], c[3], c[5] if c.size() > 5 else 0.0)))
			"view":
				player.set_view(Plan.v3(c[1], c[2], c[3]), c[4], c[5])
				_update_room(false)
				_update_shadows()
			"menu": ui.show_menu(c[1])
			"cat": ui.show_cat(c[1])
			"roof":
				building.show_roof(c[1])
				roofnode.show_shell(c[1])
			"roofmode": set_roof_mode(c[1])
			"fov": player.cam.fov = float(c[1])
			"hud":
				ui.root.visible = c[1]
				interact.panel.visible = c[1]
			"use":       # ["use", id, times]: operate an exhibit as a visitor would
				var un: Node3D = interact._find(c[1])
				if un == null: print("USE %s: not in the museum" % c[1])
				else:
					for k in (int(c[2]) if c.size() > 2 else 1):
						print("USE %s -> %s" % [c[1], interact.use_node(un)])
			"useon":     # switch every placed exhibit to its first action and leave it running (worst case for speed)
				for it in items:
					if int(it.get_meta("st", 0)) == 0 and not interact.EYE_IDS.has(it.get_meta("id")) and it.get_meta("id") != "bench": interact.use_node(it)
			"sit": interact.sit(c[1])
			"usekey":    # press E on whatever is under the crosshair
				interact._tick = 0.0
				await _frames(2)
				print("PROMPT [%s]" % interact.prompt.text.replace("\n", " | "))
				interact.use()
			"useall":    # operate every exhibit through all of its states and report what each one offers
				var seen := {}
				var none: Array = []
				var fpp: int = int(c[3]) if c.size() > 3 else 0      # frames to let each step play
				for it in items.duplicate():
					var iid: String = it.get_meta("id")
					if seen.has(iid): continue
					seen[iid] = true
					var stn: int = interact.states(iid).size()
					if interact.EYE_IDS.has(iid) or iid == "bench": stn = 2
					if stn < 2: none.append(iid)
					var lvd: Dictionary = interact._gather(it)
					if c.size() > 1 and c[1]: print("PROBE %s states=%d anim=%d fx=%d light=%d glow=%d" % [iid, stn, lvd["anim"].size(), lvd["fx"].size(), lvd["light"].size(), lvd["mat"].size()])
					for k in maxi(stn, 1):
						interact.use_node(it)
						if fpp > 0: await _frames(fpp)
					if interact.eye.visible: interact.eye_close()
				# the rest of the catalogue: build each one aside, operate it, and take it away again
				var extra := 0
				for ce: Array in exhibits.catalog:
					if c.size() < 3 or not c[2]: break
					if seen.has(ce[0]): continue
					seen[ce[0]] = true
					var tmp: Node3D = exhibits.build(ce[0])
					if tmp == null: continue
					add_child(tmp)
					tmp.position = Vector3(0, -40, 0)
					var st2: int = interact.states(ce[0]).size()
					if interact.EYE_IDS.has(ce[0]) or ce[0] == "bench": st2 = 2
					if st2 < 2: none.append(ce[0])
					for k in maxi(st2, 1):
						interact.use_node(tmp)
						if fpp > 0: await _frames(fpp)
					if interact.eye.visible: interact.eye_close()
					tmp.queue_free()
					extra += 1
				print("USEALL catalogue: %d more kinds built and operated" % extra)
				interact.seated = false
				print("USEALL %d kinds of exhibit operated, %d without an action: %s" % [seen.size(), none.size(), str(none)])
			"torch": player.torch.visible = c[1]
			"timescale": Engine.time_scale = float(c[1])
			"keys":      # which experiment each kind of exhibit gets
				var byk := {}
				for ce: Array in exhibits.catalog:
					var kk: String = interact._key(ce[0])
					if not byk.has(kk): byk[kk] = []
					byk[kk].append(ce[0])
				for kk in byk: print("KEY %s (%d): %s" % [kk, byk[kk].size(), " ".join(byk[kk])])
			"waits": await get_tree().create_timer(float(c[1])).timeout      # wait real seconds
			"unturn":    # dry run on the saved museum: which exhibits would get their original direction back
				if not FileAccess.file_exists(SAVE): print("UNTURN no saved museum")
				else:
					var sd = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
					var turned: Array = []
					var same := 0
					var elsewhere: Array = []
					for sit in sd["items"]:
						var sa: Array = sit["t"]
						var sx := Transform3D(Basis(Vector3(sa[0], sa[1], sa[2]), Vector3(sa[3], sa[4], sa[5]), Vector3(sa[6], sa[7], sa[8])), Vector3(sa[9], sa[10], sa[11]))
						var fx := _unturn(sit["id"], sx)
						if fx == sx: elsewhere.append(sit["id"])
						elif fx.basis.is_equal_approx(sx.basis): same += 1
						else: turned.append("%s %.0f°" % [sit["id"], rad_to_deg(sx.basis.get_euler().y - fx.basis.get_euler().y)])
					print("UNTURN v=%s items=%d unchanged=%d turned back=%d: %s" % [str(sd.get("v", 1)), sd["items"].size(), same, turned.size(), str(turned)])
					print("UNTURN not on a default spot (left as saved): %s" % str(elsewhere))
			"wait": await _frames(int(c[1]))
			"walk":      # walking test: ["walk", plan x, plan y, seconds]; prints whether the visitor got there on foot
				player.enabled = true
				player.auto_target = Plan.v3(c[1], c[2])
				var left: float = float(c[3]) if c.size() > 3 else 8.0
				while left > 0.0 and player.auto_target != null:
					await get_tree().physics_frame
					left -= get_physics_process_delta_time()
				var pp: Vector3 = player.global_position
				print("WALK to %d,%d: %s (at %d,%d height %.2f)" % [c[1], c[2], "ok" if player.auto_target == null else "BLOCKED", pp.x / Plan.S + 120.0, pp.z / Plan.S + 120.0, pp.y])
				player.auto_target = null
				player.enabled = false
			"planmap":   # draws the layout map and checks clearances: ["planmap", file]
				await load("res://scripts/planmap.gd").new().render(self, c[1])
			"tour":      # walks the whole visitor route on foot and reports every leg that does not arrive
				player.enabled = true
				var legs_ok := 0
				for k in range(1, TOUR.size()):
					var goal := Plan.v3(TOUR[k][0], TOUR[k][1])
					var from: Vector3 = player.global_position
					var tleft: float = Vector2(goal.x - from.x, goal.z - from.z).length() / 2.6 * 1.8 + 2.5
					player.auto_target = goal
					while tleft > 0.0 and player.auto_target != null:
						await get_tree().physics_frame
						tleft -= get_physics_process_delta_time()
					if player.auto_target == null: legs_ok += 1
					else:
						var q: Vector3 = player.global_position
						print("TOUR leg %d to %d,%d BLOCKED at %d,%d height %.2f" % [k, TOUR[k][0], TOUR[k][1], q.x / Plan.S + 120.0, q.z / Plan.S + 120.0, q.y])
						player.auto_target = null
						player.global_position = Vector3(goal.x, q.y + 0.05, goal.z)
				print("TOUR: %d of %d legs walked on foot" % [legs_ok, TOUR.size() - 1])
				player.enabled = false
			"fps":      # speed test: ["fps", label]
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				await _frames(30)
				var t0 := Time.get_ticks_usec()
				await _frames(120)
				var ms := (Time.get_ticks_usec() - t0) / 120000.0
				print("FPS %s: %.1f fps (%.1f ms), %d triangles, %d draw calls, %d MB video memory" % [c[1], 1000.0 / ms, ms, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
			"thumbs": await _make_thumbs(c.size() > 1 and c[1], c[2] if c.size() > 2 else [], int(c[3]) if c.size() > 3 else 256, c[4] if c.size() > 4 else "")      # leaves the scene in studio mode: use as the last command
			"shot":
				await _frames(int(c[2]) if c.size() > 2 else 90)
				await _shot(c[1])
				print("SHOT ", c[1])
	get_tree().quit()
