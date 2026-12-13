extends RefCounted
# Exhibit and decoration catalogue. CATALOG items are built from code (original work).
# MODELS are real open-licence models (NASA 3D Resources, Smithsonian Open Access CC0) prepared by
# tools/prepare_models.py. Front of every exhibit faces +Z. Sizes in metres.

const Mats = preload("res://scripts/mats.gd")
const Anim = preload("res://scripts/anim.gd")

const CATS := [["space", "Space", "Сансар"], ["craft", "Spacecraft", "Сансрын хөлөг"], ["earth", "Earth", "Дэлхий"], ["life", "Life", "Амьдрал"], ["physics", "Physics", "Физик"],
	["tech", "Technology", "Технологи"], ["math", "Maths", "Математик"], ["photo", "Photos", "Гэрэл зураг"], ["decor", "Decoration", "Чимэглэл"], ["light", "Lighting", "Гэрэлтүүлэг"]]

# id, category, English, Mongolian, builder, argument, mount (floor / wall / ceil), radius, height
const CATALOG := [
	["solar_system", "space", "Solar system orrery", "Нарны аймаг", "solar_system", null, "floor", 1.3, 1.6],
	["earth", "space", "Earth", "Дэлхий", "planet", "earth", "floor", 0.5, 2.0],
	["moon", "space", "Moon", "Сар", "planet", "moon", "floor", 0.45, 1.9],
	["mars", "space", "Mars", "Ангараг", "planet", "mars", "floor", 0.45, 1.9],
	["jupiter", "space", "Jupiter", "Бархасбадь", "planet", "jupiter", "floor", 0.6, 2.1],
	["saturn", "space", "Saturn", "Санчир", "planet", "saturn", "floor", 0.8, 2.0],
	["sun", "space", "The Sun", "Нар", "sun", null, "floor", 0.6, 2.1],
	["black_hole", "space", "Black hole", "Хар нүх", "black_hole", null, "floor", 0.7, 2.0],
	["rocket", "space", "Rocket", "Пуужин", "rocket", null, "floor", 0.6, 2.8],
	["telescope", "space", "Telescope", "Дуран", "telescope", null, "floor", 0.6, 1.7],
	["meteorite", "space", "Meteorite", "Солир", "meteorite", null, "floor", 0.4, 1.5],
	["satellite", "space", "Satellite (hanging)", "Хиймэл дагуул", "satellite", null, "ceil", 0.8, 1.0],
	["space_station", "space", "Space station (hanging)", "Сансрын станц", "space_station", null, "ceil", 1.2, 1.0],
	["planet_mobile", "space", "Planet mobile (hanging)", "Гарагуудын өлгүүр", "planet_mobile", null, "ceil", 0.9, 1.5],
	["star_map", "space", "Constellation panel", "Одны зураг", "star_map", null, "wall", 0.9, 1.1],
	["crystals", "earth", "Glowing crystals", "Гэрэлтэгч талст", "crystals", Color(0.6, 0.3, 1.0), "floor", 0.6, 1.2],
	["crystals_green", "earth", "Emerald crystals", "Маргад талст", "crystals", Color(0.2, 1.0, 0.5), "floor", 0.6, 1.2],
	["mineral_case", "earth", "Mineral showcase", "Эрдсийн үзмэр", "mineral_case", null, "floor", 0.55, 1.6],
	["volcano", "earth", "Volcano model", "Галт уулын загвар", "volcano", null, "floor", 0.9, 1.6],
	["earth_layers", "earth", "Inside the Earth", "Дэлхийн давхарга", "earth_layers", null, "floor", 0.6, 1.9],
	["geode", "earth", "Giant geode", "Аварга жеод", "geode", null, "floor", 0.6, 1.5],
	["dino_skeleton", "earth", "Raptor skeleton", "Велоцираптор", "dino", null, "floor", 1.2, 1.6],
	["dino_eggs", "earth", "Dinosaur nest", "Үлэг гүрвэлийн үүр", "dino_eggs", null, "floor", 0.7, 0.6],
	["fossil_slab", "earth", "Ammonite fossil", "Аммонит чулуужсан", "fossil_slab", null, "floor", 0.6, 1.6],
	["dna", "life", "DNA double helix", "ДНХ-ийн мушгиа", "dna", null, "floor", 0.5, 2.5],
	["cell", "life", "Living cell", "Амьд эс", "cell", null, "floor", 0.7, 1.7],
	["microscopes", "life", "Microscope bench", "Микроскопын ширээ", "microscopes", null, "floor", 1.0, 1.2],
	["terrarium", "life", "Terrarium", "Террариум", "terrarium", null, "floor", 0.6, 1.8],
	["aquarium", "life", "Aquarium", "Аквариум", "aquarium", null, "floor", 1.0, 1.7],
	["brain", "life", "Human brain", "Хүний тархи", "brain", null, "floor", 0.45, 1.6],
	["tree", "life", "Tree", "Мод", "tree", null, "floor", 0.6, 2.6],
	["newton_cradle", "physics", "Newton's cradle", "Ньютоны дүүжин", "newton_cradle", null, "floor", 0.7, 1.7],
	["foucault", "physics", "Foucault pendulum (hanging)", "Фукогийн дүүжин", "foucault", null, "ceil", 1.0, 3.0],
	["plasma_globe", "physics", "Plasma globe", "Плазмын бөмбөлөг", "plasma_globe", null, "floor", 0.45, 1.7],
	["tesla_coil", "physics", "Tesla coil", "Теслагийн ороомог", "tesla_coil", null, "floor", 0.6, 2.2],
	["atom", "physics", "Atom model", "Атомын загвар", "atom", null, "floor", 0.6, 2.0],
	["prism", "physics", "Prism and rainbow", "Призм ба солонго", "prism", null, "floor", 0.9, 1.4],
	["magnet", "physics", "Magnetic field", "Соронзон орон", "magnet", null, "floor", 0.7, 1.7],
	["wave_machine", "physics", "Wave machine", "Долгионы машин", "wave_machine", null, "floor", 1.2, 1.3],
	["van_de_graaff", "physics", "Van de Graaff generator", "Ван де Граафын генератор", "van_de_graaff", null, "floor", 0.45, 1.9],
	["gears", "physics", "Gear wall", "Арааны хана", "gears", null, "wall", 0.9, 1.2],
	["robot_arm", "tech", "Robot arm", "Робот гар", "robot_arm", null, "floor", 0.8, 1.9],
	["humanoid", "tech", "Humanoid robot", "Хүн дүрст робот", "humanoid", null, "floor", 0.4, 1.8],
	["rover", "tech", "Mars rover", "Ангарагийн явагч", "rover", null, "floor", 1.0, 1.4],
	["server_rack", "tech", "AI computer", "Хиймэл оюуны компьютер", "server_rack", null, "floor", 0.5, 2.0],
	["hologram", "tech", "Hologram table", "Голограмм ширээ", "hologram", null, "floor", 0.7, 2.0],
	["info_screen", "tech", "Touch screen", "Мэдрэгчтэй дэлгэц", "info_screen", null, "wall", 0.7, 0.8],
	["platonic", "math", "Platonic solids", "Платоны биетүүд", "platonic", null, "floor", 1.2, 1.5],
	["mobius", "math", "Mobius strip", "Мёбиусын тууз", "mobius", null, "floor", 0.6, 1.9],
	["torus_knot", "math", "Knot", "Зангилаа", "torus_knot", null, "floor", 0.6, 2.0],
	["sierpinski", "math", "Fractal pyramid", "Фрактал пирамид", "sierpinski", null, "floor", 0.8, 1.9],
	["golden_spiral", "math", "Golden spiral", "Алтан мушгиа", "golden_spiral", null, "wall", 0.8, 1.1],
	["pi_sign", "math", "Pi neon sign", "Пи тооны гэрэлт самбар", "neon", ["π = 3.14159…", Color(0.3, 0.9, 1.0)], "wall", 0.8, 0.5],
	["bench", "decor", "Bench", "Сандал", "bench", null, "floor", 0.8, 0.5],
	["plant", "decor", "Potted plant", "Савтай ургамал", "plant", null, "floor", 0.35, 1.5],
	["totem", "decor", "Welcome sign", "Угтах самбар", "totem", null, "floor", 0.35, 2.0],
	["rope", "decor", "Rope barrier", "Хашлага олс", "rope", null, "floor", 0.9, 1.0],
	["glass_case", "decor", "Empty glass case", "Шилэн хорго", "glass_case", null, "floor", 0.5, 1.6],
	["plinth", "decor", "Empty pedestal", "Суурь", "plinth_only", null, "floor", 0.4, 1.0],
	["partition", "decor", "Starry partition wall", "Одот хана", "partition", null, "floor", 1.3, 2.5],
	["arch", "decor", "Neon gate", "Гэрэлт хаалга", "arch", Color(0.2, 0.8, 1.0), "floor", 1.0, 2.6],
	["neon_science", "decor", "Neon: SCIENCE", "Гэрэлт бичиг: ШИНЖЛЭХ УХААН", "neon", ["ШИНЖЛЭХ УХААН", Color(1.0, 0.3, 0.8)], "wall", 1.2, 0.5],
	["neon_wonder", "decor", "Neon: WONDER", "Гэрэлт бичиг: ГАЙХАМШИГ", "neon", ["ГАЙХАМШИГ · WONDER", Color(1.0, 0.75, 0.2)], "wall", 1.2, 0.5],
	["poster_space", "decor", "Poster: Space", "Зурагт хуудас: Сансар", "poster", ["САНСАР", "SPACE", Color(0.1, 0.15, 0.5), Color(0.6, 0.2, 0.7)], "wall", 0.5, 1.3],
	["poster_dino", "decor", "Poster: Dinosaurs", "Зурагт хуудас: Үлэг гүрвэл", "poster", ["ҮЛЭГ ГҮРВЭЛ", "DINOSAURS", Color(0.6, 0.3, 0.08), Color(0.9, 0.7, 0.3)], "wall", 0.5, 1.3],
	["poster_life", "decor", "Poster: Life", "Зурагт хуудас: Амьдрал", "poster", ["АМЬДРАЛ", "LIFE", Color(0.05, 0.35, 0.2), Color(0.5, 0.85, 0.3)], "wall", 0.5, 1.3],
	["light_cyan", "light", "Light column, cyan", "Гэрлэн багана, цэнхэр", "light_column", Color(0.2, 0.85, 1.0), "floor", 0.2, 2.2],
	["light_amber", "light", "Light column, amber", "Гэрлэн багана, шар", "light_column", Color(1.0, 0.65, 0.2), "floor", 0.2, 2.2],
	["light_magenta", "light", "Light column, magenta", "Гэрлэн багана, ягаан", "light_column", Color(1.0, 0.25, 0.75), "floor", 0.2, 2.2],
	["floor_strip", "light", "Floor light strip", "Шалны гэрлэн зурвас", "floor_strip", Color(0.3, 0.8, 1.0), "floor", 1.0, 0.1],
	["spot_stand", "light", "Spotlight on stand", "Тавиуртай прожектор", "spot_stand", null, "floor", 0.4, 2.0],
	["ring_light", "light", "Ring light (ceiling)", "Цагираг гэрэл", "ring_light", Color(1.0, 0.95, 0.85), "ceil", 0.9, 0.4],
	["star_projector", "light", "Star projector (ceiling)", "Одны проектор", "star_projector", null, "ceil", 0.3, 0.4],
]

# Real models. id, category, English, Mongolian, model file, display (floor / hang / stand), plinth height, slow spin
const MODELS := [
	["m_triceratops", "earth", "Triceratops skeleton (real fossil scan)", "Трицератопсын араг яс (жинхэнэ олдвор)", "triceratops", "floor", 0.14],
	["m_mammoth", "life", "Woolly mammoth skeleton (real fossil scan)", "Арслан зааны араг яс (жинхэнэ олдвор)", "mammoth", "floor", 0.14],
	["m_bennu", "space", "Asteroid Bennu", "Бенну астероид", "bennu", "floor", 1.0, true],
	["m_astronaut", "craft", "Astronaut", "Сансрын нисгэгч", "astronaut", "floor", 0.14],
	["m_mercury_suit", "craft", "Mercury spacesuit", "«Меркури» скафандр", "mercury_suit", "floor", 0.14],
	["m_saturn_v", "craft", "Saturn V moon rocket", "«Сатурн V» сарны пуужин", "saturn_v", "floor", 0.12],
	["m_shuttle", "craft", "Space Shuttle", "«Шаттл» сансрын хөлөг", "shuttle", "floor", 0.12],
	["m_gemini", "craft", "Gemini capsule", "«Жемини» сансрын хөлөг", "gemini", "floor", 0.12],
	["m_lunar_module", "craft", "Apollo lunar module", "«Аполлон» саран дээр буух хөлөг", "lunar_module", "floor", 0.12],
	["m_perseverance", "craft", "Perseverance Mars rover", "«Персеверанс» Ангарагийн явагч", "perseverance", "floor", 0.12],
	["m_mer_rover", "craft", "Mars Exploration Rover", "Ангараг судлах явагч", "mer_rover", "floor", 0.6],
	["m_ingenuity", "craft", "Ingenuity Mars helicopter", "«Инженьюити» Ангарагийн нисдэг тэрэг", "ingenuity", "floor", 0.8],
	["m_viking", "craft", "Viking Mars lander", "«Викинг» Ангарагт буух төхөөрөмж", "viking", "floor", 0.35],
	["m_dsn_dish", "craft", "Deep space antenna", "Алсын сансрын холбооны антенн", "dsn_dish", "floor", 0.3],
	["m_hubble", "craft", "Hubble telescope (hanging)", "«Хаббл» дуран (дүүжин)", "hubble", "hang", 0.0],
	["m_hubble_stand", "craft", "Hubble telescope (on a stand)", "«Хаббл» дуран (тавиуртай)", "hubble", "stand", 0.0],
	["m_jwst", "craft", "James Webb telescope (hanging)", "«Жеймс Уэбб» дуран (дүүжин)", "jwst", "hang", 0.0],
	["m_jwst_stand", "craft", "James Webb telescope (on a stand)", "«Жеймс Уэбб» дуран (тавиуртай)", "jwst", "stand", 0.0],
	["m_iss", "craft", "International Space Station (hanging)", "Олон улсын сансрын станц (дүүжин)", "iss", "hang", 0.0],
	["m_skylab", "craft", "Skylab station (hanging)", "«Скайлаб» станц (дүүжин)", "skylab", "hang", 0.0],
	["m_voyager", "craft", "Voyager probe (hanging)", "«Вояжер» зонд (дүүжин)", "voyager", "hang", 0.0],
	["m_voyager_stand", "craft", "Voyager probe (on a stand)", "«Вояжер» зонд (тавиуртай)", "voyager", "stand", 0.0],
	["m_cassini", "craft", "Cassini Saturn probe (hanging)", "«Кассини» зонд (дүүжин)", "cassini", "hang", 0.0],
	["m_cassini_stand", "craft", "Cassini Saturn probe (on a stand)", "«Кассини» зонд (тавиуртай)", "cassini", "stand", 0.0],
	["m_juno", "craft", "Juno Jupiter probe (hanging)", "«Жуно» зонд (дүүжин)", "juno", "hang", 0.0],
	["m_pioneer", "craft", "Pioneer probe (hanging)", "«Пионер» зонд (дүүжин)", "pioneer", "hang", 0.0],
	["m_parker", "craft", "Parker Solar Probe (hanging)", "«Паркер» нарны зонд (дүүжин)", "parker", "hang", 0.0],
	["m_parker_stand", "craft", "Parker Solar Probe (on a stand)", "«Паркер» нарны зонд (тавиуртай)", "parker", "stand", 0.0],
	["m_mms", "craft", "MMS satellite (hanging)", "MMS хиймэл дагуул (дүүжин)", "mms", "hang", 0.0],
	["m_robonaut", "tech", "Robonaut 2 (NASA robot)", "«Робонавт 2» робот", "robonaut", "floor", 0.14],
]
# footprint [x, z] of long procedural exhibits (everything else is treated as round)
const FOOT := {"dino_skeleton": [2.4, 1.3], "microscopes": [1.9, 1.5], "aquarium": [1.85, 0.65], "wave_machine": [2.25, 0.55], "bench": [1.65, 0.5],
	"rope": [1.9, 0.3], "partition": [2.45, 0.2], "floor_strip": [2.0, 0.08], "rover": [1.95, 1.45], "prism": [1.75, 0.65], "arch": [2.0, 0.2],
	"newton_cradle": [1.35, 0.75], "platonic": [2.35, 0.55], "totem": [0.65, 0.15], "mineral_case": [0.95, 0.55], "server_rack": [0.75, 0.95], "fossil_slab": [0.95, 0.5]}
const WALK_THROUGH := ["arch", "floor_strip"]     # can be picked up, but do not stop the visitor
const HANG_MAX := 0.9     # hanging models are scaled down to at most this height, so heads stay clear
const HANG_SPAN := 2.3    # ... and to at most this width
const HANG_DROP := 0.15

static var font: Font
static var manifest := {}     # model file -> {size: [x, height, z], tris}
static var proto := {}        # model file -> loaded scene (copied for every placed exhibit)

var catalog: Array = []       # CATALOG plus the real models that are present on disk
var no_plaque := {}           # builders that bring their own explanation panel (version 2 exhibits)

func _init() -> void:
	for row in CATALOG:
		var r2: Array = row.duplicate()
		if FOOT.has(r2[0]): r2.append(FOOT[r2[0]])
		catalog.append(r2)
	var mp := "res://assets/models/manifest.json"
	if manifest.is_empty() and FileAccess.file_exists(Mats.real(mp)):
		var d = JSON.parse_string(FileAccess.get_file_as_string(Mats.real(mp)))
		if typeof(d) == TYPE_DICTIONARY: manifest = d
	for md in MODELS:
		var file: String = md[4]
		if not manifest.has(file) or not FileAccess.file_exists(Mats.real("res://assets/models/%s.glb" % file)): continue
		var sz: Array = manifest[file]["size"]
		var sx: float = sz[0]
		var h: float = sz[1]
		var sd: float = sz[2]
		var mode: String = md[5]
		var a := {"file": file, "mode": mode, "sx": sx, "h": h, "sz": sd, "base": float(md[6]), "spin": md.size() > 7 and md[7], "s": 1.0}
		match mode:
			"hang":
				var s: float = minf(1.0, minf(HANG_MAX / h, HANG_SPAN / maxf(sx, sd)))
				a["s"] = s
				catalog.append([md[0], md[1], md[2], md[3], "model", a, "ceil", maxf(sx, sd) * s * 0.5, h * s + HANG_DROP])
			"stand":
				var b: float = maxf(0.75, 1.55 - h * 0.5)
				a["base"] = b
				catalog.append([md[0], md[1], md[2], md[3], "model", a, "floor", minf(sx, sd) * 0.5, b + h, [sx, sd]])
			_:
				var pl := platform_size(sx, sd, a["base"])
				catalog.append([md[0], md[1], md[2], md[3], "model", a, "floor", minf(pl.x, pl.y) * 0.5, a["base"] + h, [maxf(sx, pl.x), maxf(sd, pl.y)]])

	# real NASA photographs as framed wall pictures (assets/pictures, credits in the manifest)
	var pp := "res://assets/pictures/manifest.json"
	if FileAccess.file_exists(Mats.real(pp)):
		var pd = JSON.parse_string(FileAccess.get_file_as_string(Mats.real(pp)))
		if typeof(pd) == TYPE_ARRAY:
			for r in pd:
				var asp: float = float(r["w"]) / float(r["h"])
				var w: float = minf(sqrt(0.8 * asp), 1.5)
				var a2 := {"file": r["file"], "w": w, "h": w / asp, "en": r["en"], "mn": r["mn"], "credit": r["credit"]}
				catalog.append(["pic_" + r["file"], "photo", r["en"], r["mn"], "picture", a2, "wall", w * 0.5 + 0.05, w / asp + 0.34])

# footprint of the platform under a floor model: a low stage is wider than the object, a tall plinth is narrower
static func platform_size(sx: float, sd: float, base: float) -> Vector2:
	if base < 0.5: return Vector2(sx + 0.3, sd + 0.3)
	return Vector2(maxf(sx * 0.8, 0.45), maxf(sd * 0.8, 0.45))

func entry(id: String) -> Array:
	for e in catalog:
		if e[0] == id: return e
	return []

# picture for the catalogue menu (null when there is none yet)
func thumb_path(e: Array) -> String:
	var key: String = e[5]["file"] if e[4] == "model" else e[0]
	return "res://assets/thumbs/%s.png" % key

func build(id: String) -> Node3D:
	var e := entry(id)
	if e.is_empty(): return null
	var root := Node3D.new()
	root.set_meta("id", id)
	if e[5] == null: call("b_" + e[4], root)
	else: call("b_" + e[4], root, e[5])
	var mount: String = e[6]
	var boxed: bool = e.size() > 9      # long exhibits carry a box footprint [x, z] instead of a circle
	if mount == "floor" and e[1] != "decor" and e[1] != "light" and not no_plaque.has(e[4]):
		if boxed: _plaque(root, e[3], e[2], e[9][0] * 0.5, e[9][1] * 0.5)
		else: _plaque(root, e[3], e[2], e[7])
	# collider: blocks the player (layer 1) and can be picked (layer 2)
	var sb := StaticBody3D.new()
	sb.collision_layer = 3 if mount == "floor" and not WALK_THROUGH.has(id) else 2
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	if mount == "wall":
		var bs := BoxShape3D.new(); bs.size = Vector3(e[7] * 2.0, e[8], 0.15)
		cs.shape = bs; cs.position = Vector3(0, 0, 0.07)
	elif boxed:
		var bx := BoxShape3D.new(); bx.size = Vector3(e[9][0], e[8], e[9][1])
		cs.shape = bx; cs.position = Vector3(0, e[8] * 0.5, 0)
	else:
		var cy := CylinderShape3D.new(); cy.radius = e[7]; cy.height = e[8]
		cs.shape = cy; cs.position = Vector3(0, e[8] * (0.5 if mount == "floor" else -0.5), 0)
	sb.add_child(cs); root.add_child(sb)
	return root

# ---------------- helpers ----------------
func M(p: Node3D, mesh: Mesh, mat: Material, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mat; mi.position = pos; mi.rotation_degrees = rot
	p.add_child(mi)
	return mi

func box(p: Node3D, size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size
	return M(p, b, mat, pos, rot)

func cyl(p: Node3D, r: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, r_top := -1.0, segs := 32) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = r; c.top_radius = r if r_top < 0.0 else r_top; c.height = h; c.radial_segments = segs
	return M(p, c, mat, pos, rot)

func sph(p: Node3D, r: float, pos: Vector3, mat: Material, segs := 48) -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = segs; s.rings = segs / 2
	return M(p, s, mat, pos)

func tor(p: Node3D, r_in: float, r_out: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new(); t.inner_radius = r_in; t.outer_radius = r_out; t.rings = 64; t.ring_segments = 16
	return M(p, t, mat, pos, rot)

func node(p: Node3D, pos := Vector3.ZERO, rot := Vector3.ZERO) -> Node3D:
	var n := Node3D.new(); n.position = pos; n.rotation_degrees = rot
	p.add_child(n)
	return n

func anim(n: Node3D, mode: String, axis := Vector3.UP, speed := 1.0, amp := 0.5, phase := 0.0) -> Node3D:
	n.set_script(Anim)
	n.set("mode", mode); n.set("axis", axis); n.set("speed", speed); n.set("amp", amp); n.set("phase", phase)
	return n

func omni(p: Node3D, color: Color, energy: float, rng: float, pos: Vector3) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color; l.light_energy = energy; l.omni_range = rng; l.position = pos
	l.omni_attenuation = 1.5
	p.add_child(l)
	return l

func label(p: Node3D, text: String, pos: Vector3, size := 48, color := Color.WHITE, px := 0.002, rot := Vector3.ZERO) -> Label3D:
	var l := Label3D.new()
	l.text = text; l.font_size = size; l.pixel_size = px; l.modulate = color
	l.outline_size = 0; l.position = pos; l.rotation_degrees = rot
	if font: l.font = font
	p.add_child(l)
	return l

func plinth(p: Node3D, w: float, h: float, d := -1.0, round := false) -> float:
	var mat := Mats.get_mat("marble_dark")
	if round: cyl(p, w * 0.5, h, Vector3(0, h * 0.5, 0), mat, Vector3.ZERO, -1.0, 48)
	else: box(p, Vector3(w, h, w if d < 0.0 else d), Vector3(0, h * 0.5, 0), mat)
	return h

func _plaque(p: Node3D, mn: String, en: String, r: float, front := -1.0) -> void:
	var n := node(p, Vector3(minf(r, 0.9) * 0.75, 0, (minf(r, 1.0) if front < 0.0 else front) + 0.12))
	cyl(n, 0.012, 0.85, Vector3(0, 0.425, 0), Mats.solid(Color(0.02, 0.02, 0.02), 0.3, 0.8))
	var t := node(n, Vector3(0, 0.88, 0), Vector3(-35, 0, 0))
	box(t, Vector3(0.42, 0.25, 0.012), Vector3.ZERO, Mats.solid(Color(0.02, 0.02, 0.024), 0.4))
	box(t, Vector3(0.42, 0.006, 0.014), Vector3(0, 0.122, 0), Mats.glow(Color(0.55, 0.8, 1.0), 1.6))
	var l1 := label(t, mn, Vector3(0, 0.045, 0.008), 48, Color(1, 1, 1), 0.0008)
	l1.width = 480; l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var l2 := label(t, en, Vector3(0, -0.062, 0.008), 34, Color(0.6, 0.8, 1.0), 0.0008)
	l2.width = 480; l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func tube(p: Node3D, pts: PackedVector3Array, r: float, mat: Material, segs := 8, closed := false) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var rings: Array = []
	var prev := Vector3.ZERO
	for i in n:
		var t: Vector3
		if closed: t = (pts[(i + 1) % n] - pts[(i - 1 + n) % n]).normalized()
		else: t = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var nn: Vector3
		if i == 0: nn = t.cross(Vector3.UP if abs(t.y) < 0.9 else Vector3.RIGHT).normalized()
		else: nn = (prev - t * prev.dot(t)).normalized()
		prev = nn
		var bb := t.cross(nn)
		var ring: Array = []
		for k in segs:
			var a := TAU * k / segs
			var d := nn * cos(a) + bb * sin(a)
			ring.append([pts[i] + d * r, d])
		rings.append(ring)
	var last := n if closed else n - 1
	for i in last:
		var r0: Array = rings[i]
		var r1: Array = rings[(i + 1) % n]
		for k in segs:
			var k2 := (k + 1) % segs
			for v in [r0[k], r1[k], r1[k2], r0[k], r1[k2], r0[k2], r0[k], r1[k2], r1[k], r0[k], r0[k2], r1[k2]]:
				st.set_normal(v[1]); st.add_vertex(v[0])
	return M(p, st.commit(), mat)

func planet_mat(kind: String) -> Material:
	var path := "res://assets/planets/%s.jpg" % kind
	var tex := Mats.load_tex(path, true)
	if tex:
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = tex; mt.roughness = 0.75
		return mt
	match kind:
		"earth": return Mats.noise_mat(Color(0.03, 0.12, 0.4), Color(0.2, 0.5, 0.2), 1.6, 0.55, 3)
		"moon": return Mats.noise_mat(Color(0.25, 0.25, 0.26), Color(0.7, 0.7, 0.68), 4.0, 0.95, 9)
		"mars": return Mats.noise_mat(Color(0.35, 0.12, 0.05), Color(0.8, 0.4, 0.2), 2.5, 0.9, 4)
		"jupiter": return bands([Color(0.75, 0.6, 0.45), Color(0.9, 0.82, 0.7), Color(0.6, 0.4, 0.28), Color(0.92, 0.85, 0.72), Color(0.7, 0.5, 0.35), Color(0.88, 0.8, 0.66), Color(0.6, 0.45, 0.35)])
		"saturn": return bands([Color(0.8, 0.72, 0.5), Color(0.9, 0.84, 0.62), Color(0.75, 0.66, 0.45), Color(0.88, 0.8, 0.6), Color(0.8, 0.7, 0.5)])
		"venus": return Mats.noise_mat(Color(0.75, 0.6, 0.3), Color(0.95, 0.85, 0.6), 1.2, 0.8, 6)
		"mercury": return Mats.noise_mat(Color(0.3, 0.28, 0.27), Color(0.6, 0.58, 0.55), 5.0, 0.9, 2)
		"uranus": return Mats.solid(Color(0.55, 0.85, 0.9), 0.6)
		"neptune": return Mats.noise_mat(Color(0.1, 0.2, 0.7), Color(0.25, 0.45, 0.95), 1.0, 0.6, 12)
	return Mats.solid(Color(0.5, 0.5, 0.5))

func bands(cols: Array) -> Material:
	var g := Gradient.new()
	var offs := PackedFloat32Array(); var cs := PackedColorArray()
	for i in cols.size():
		offs.append(float(i) / (cols.size() - 1)); cs.append(cols[i])
	g.offsets = offs; g.colors = cs
	var gt := GradientTexture2D.new()
	gt.gradient = g; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1); gt.width = 8; gt.height = 256
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = gt; mt.roughness = 0.7
	return mt

func sun_mat(seed_n: int) -> Material:
	var tex := Mats.load_tex("res://assets/planets/sun.jpg", true)
	if tex == null:
		return Mats.noise_mat(Color(1.0, 0.3, 0.02), Color(1.0, 0.85, 0.3), 7.0, 1.0, seed_n, 4.0)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color.BLACK
	mt.emission_enabled = true; mt.emission_texture = tex; mt.emission_energy_multiplier = 3.2
	return mt

func clouds_mat() -> Material:
	var tex := Mats.load_tex("res://assets/planets/earth_clouds.jpg", true)
	if tex == null: return null
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = tex; mt.roughness = 1.0
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.albedo_color = Color(0.9, 0.9, 0.9)
	return mt

func chrome() -> Material: return Mats.solid(Color(0.85, 0.86, 0.88), 0.12, 1.0)
func brass() -> Material: return Mats.solid(Color(0.85, 0.62, 0.25), 0.25, 1.0)
func copper() -> Material: return Mats.solid(Color(0.8, 0.42, 0.25), 0.3, 1.0)
func black() -> Material: return Mats.solid(Color(0.02, 0.02, 0.022), 0.35, 0.6)
func white() -> Material: return Mats.solid(Color(0.92, 0.92, 0.92), 0.35)

# ---------------- REAL MODELS ----------------
func load_model(file: String) -> Node3D:
	if not proto.has(file):
		var scene: Node3D = null
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(Mats.real("res://assets/models/%s.glb" % file), st) == OK:
			scene = doc.generate_scene(st) as Node3D
		if scene:
			var plain := Mats.solid(Color(0.74, 0.75, 0.78), 0.4, 0.7)
			for mi in scene.find_children("*", "MeshInstance3D", true, false):
				var mesh: Mesh = mi.mesh
				if mesh == null: continue
				for i in mesh.get_surface_count():
					if mesh.surface_get_material(i) == null: mi.set_surface_override_material(i, plain)
		proto[file] = scene
	var src: Node3D = proto[file]
	if src == null: return null
	return src.duplicate() as Node3D

func b_model(p: Node3D, a: Dictionary) -> void:
	var mdl := load_model(a["file"])
	var sx: float = a["sx"]
	var h: float = a["h"]
	var sd: float = a["sz"]
	var base: float = a["base"]
	var holder := node(p)
	p.set_meta("obj", holder)      # the experiments move this, never the stand
	var dark := Mats.solid(Color(0.02, 0.02, 0.023), 0.22)
	match a["mode"]:
		"hang":
			var s: float = a["s"]
			holder.position = Vector3(0, -(HANG_DROP + h * s), 0)
			holder.scale = Vector3(s, s, s)
			var wire: float = HANG_DROP + h * s * 0.5
			cyl(p, 0.004, wire, Vector3(0, -wire * 0.5, 0), black(), Vector3.ZERO, -1.0, 6)
			cyl(p, 0.05, 0.02, Vector3(0, -0.01, 0), black(), Vector3.ZERO, -1.0, 16)
		"stand":
			holder.position = Vector3(0, base, 0)
			var pole: float = base + h * 0.5 - 0.04
			cyl(p, 0.3, 0.04, Vector3(0, 0.02, 0), dark, Vector3.ZERO, -1.0, 48)
			cyl(p, 0.025, pole, Vector3(0, 0.04 + pole * 0.5, 0), black(), Vector3.ZERO, -1.0, 12)
		_:
			holder.position = Vector3(0, base, 0)
			var pl := platform_size(sx, sd, base)
			# a dark stage that seems to float on a line of light
			box(p, Vector3(pl.x, base - 0.03, pl.y), Vector3(0, 0.03 + (base - 0.03) * 0.5, 0), dark)
			box(p, Vector3(pl.x - 0.08, 0.03, pl.y - 0.08), Vector3(0, 0.015, 0), Mats.glow(Color(1.0, 0.86, 0.66), 2.5))
	if mdl == null:      # file missing or unreadable: show a marker instead of nothing
		box(holder, Vector3(sx, h, sd), Vector3(0, h * 0.5, 0), Mats.glass(Color(1.0, 0.4, 0.4), 0.25))
		return
	if a["spin"]:
		anim(holder, "spin", Vector3.UP, 0.15)
	holder.add_child(mdl)

# ---------------- SPACE ----------------
func b_solar_system(p: Node3D) -> void:
	plinth(p, 2.3, 0.45, -1.0, true)
	var c := node(p, Vector3(0, 1.15, 0), Vector3(12, 0, 0))
	sph(c, 0.17, Vector3.ZERO, sun_mat(1))
	omni(c, Color(1.0, 0.8, 0.5), 2.5, 4.0, Vector3.ZERO)
	var names := ["mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune"]
	var sizes := [0.022, 0.04, 0.042, 0.03, 0.095, 0.08, 0.058, 0.056]
	for i in 8:
		var rad: float = 0.27 + i * 0.115
		tor(c, rad - 0.002, rad + 0.002, Vector3.ZERO, Mats.glow(Color(0.5, 0.7, 1.0), 0.8))
		var piv := anim(node(c, Vector3.ZERO, Vector3(0, i * 47.0, 0)), "spin", Vector3.UP, 1.3 / pow(i + 1.0, 1.1))
		var pl := sph(piv, sizes[i], Vector3(rad, 0, 0), planet_mat(names[i]), 24)
		if i == 5: tor(pl, sizes[i] * 1.3, sizes[i] * 2.0, Vector3.ZERO, Mats.solid(Color(0.8, 0.72, 0.55), 0.8)).scale = Vector3(1, 0.05, 1)

func b_planet(p: Node3D, kind: String) -> void:
	var r: float = {"earth": 0.42, "moon": 0.34, "mars": 0.36, "jupiter": 0.52, "saturn": 0.4}.get(kind, 0.4)
	plinth(p, 0.5, 0.9, -1.0, true)
	cyl(p, 0.015, 0.25 + r, Vector3(0, 0.9 + (0.25 + r) * 0.5, 0), chrome())
	var tilt := node(p, Vector3(0, 1.15 + r, 0), Vector3(0, 0, 23.0 if kind != "moon" else 6.0))
	var s := sph(tilt, r, Vector3.ZERO, planet_mat(kind), 64)
	anim(s, "spin", Vector3.UP, 0.25)
	if kind == "saturn":
		var ring := tor(tilt, r * 1.3, r * 2.1, Vector3.ZERO, bands([Color(0.7, 0.62, 0.45), Color(0.9, 0.82, 0.6), Color(0.5, 0.45, 0.35), Color(0.85, 0.78, 0.6)]))
		ring.scale = Vector3(1, 0.02, 1)
	if kind == "earth":
		var cm := clouds_mat()
		if cm: anim(sph(tilt, r * 1.012, Vector3.ZERO, cm, 64), "spin", Vector3.UP, 0.31)
		var atm := Mats.glass(Color(0.4, 0.7, 1.0), 0.07)
		sph(tilt, r * 1.035, Vector3.ZERO, atm, 48)

func b_sun(p: Node3D) -> void:
	plinth(p, 0.6, 0.8, -1.0, true)
	var s := sph(p, 0.5, Vector3(0, 1.5, 0), sun_mat(21), 64)
	anim(s, "spin", Vector3.UP, 0.15)
	omni(p, Color(1.0, 0.7, 0.35), 4.0, 6.0, Vector3(0, 1.5, 0.0))

func b_black_hole(p: Node3D) -> void:
	plinth(p, 0.7, 0.8, -1.0, true)
	var c := node(p, Vector3(0, 1.45, 0), Vector3(18, 0, 8))
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color.BLACK; bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sph(c, 0.24, Vector3.ZERO, bm)
	var disc := anim(node(c), "spin", Vector3.UP, 1.2)
	for i in 5:
		var t := tor(disc, 0.3 + i * 0.07, 0.36 + i * 0.07, Vector3.ZERO, Mats.glow(Color(1.0, 0.55 - i * 0.08, 0.15), 4.5 - i * 0.7))
		t.scale = Vector3(1, 0.04, 1)
	tor(c, 0.245, 0.27, Vector3.ZERO, Mats.glow(Color(1.0, 0.8, 0.5), 5.0), Vector3(90, 0, 0)).scale = Vector3(1, 0.3, 1)
	omni(p, Color(1.0, 0.55, 0.2), 1.5, 3.0, Vector3(0, 1.45, 0.5))

func b_rocket(p: Node3D) -> void:
	plinth(p, 1.1, 0.25, -1.0, true)
	var w := white()
	cyl(p, 0.2, 1.7, Vector3(0, 1.35, 0), w)
	cyl(p, 0.2, 0.5, Vector3(0, 2.45, 0), Mats.solid(Color(0.8, 0.08, 0.06), 0.3), Vector3.ZERO, 0.0)
	cyl(p, 0.202, 0.12, Vector3(0, 1.9, 0), Mats.solid(Color(0.8, 0.08, 0.06), 0.3))
	cyl(p, 0.202, 0.3, Vector3(0, 0.7, 0), black())
	cyl(p, 0.17, 0.25, Vector3(0, 0.38, 0), Mats.solid(Color(0.3, 0.3, 0.32), 0.3, 1.0), Vector3.ZERO, 0.1)
	for i in 4:
		var f := node(p, Vector3(0, 0.75, 0), Vector3(0, i * 90.0, 0))
		box(f, Vector3(0.03, 0.55, 0.3), Vector3(0, 0, 0.32), Mats.solid(Color(0.8, 0.08, 0.06), 0.3), Vector3(-18, 0, 0))
	sph(p, 0.07, Vector3(0, 1.6, 0.17), Mats.glass(Color(0.3, 0.6, 1.0), 0.6), 16)
	omni(p, Color(1.0, 0.6, 0.2), 1.5, 2.0, Vector3(0, 0.3, 0))

func b_telescope(p: Node3D) -> void:
	for i in 3:
		var leg := node(p, Vector3(0, 1.0, 0), Vector3(0, i * 120.0, 0))
		cyl(leg, 0.018, 1.1, Vector3(0, -0.5, 0.2), black(), Vector3(22, 0, 0))
	cyl(p, 0.05, 0.12, Vector3(0, 1.05, 0), black())
	var t := node(p, Vector3(0, 1.2, 0), Vector3(38, 0, 0))
	cyl(t, 0.085, 1.1, Vector3(0, 0, 0), white(), Vector3(90, 0, 0))
	cyl(t, 0.09, 0.08, Vector3(0, 0, -0.55), black(), Vector3(90, 0, 0))
	cyl(t, 0.03, 0.18, Vector3(0, 0, 0.63), black(), Vector3(90, 0, 0))
	cyl(t, 0.022, 0.3, Vector3(0, 0.12, 0.2), black(), Vector3(90, 0, 0))

func b_meteorite(p: Node3D) -> void:
	plinth(p, 0.6, 0.95)
	var r := sph(p, 0.17, Vector3(0, 1.13, 0), Mats.noise_mat(Color(0.03, 0.03, 0.03), Color(0.3, 0.22, 0.18), 6.0, 0.5, 31), 24)
	r.scale = Vector3(1.2, 0.8, 0.95)
	box(p, Vector3(0.55, 0.5, 0.55), Vector3(0, 1.2, 0), Mats.glass())
	omni(p, Color(1, 0.9, 0.8), 0.6, 1.2, Vector3(0, 1.42, 0))

func b_satellite(p: Node3D) -> void:
	cyl(p, 0.004, 0.6, Vector3(0, -0.3, 0), black())
	var s := anim(node(p, Vector3(0, -0.85, 0), Vector3(15, 0, 10)), "spin", Vector3.UP, 0.2)
	box(s, Vector3(0.35, 0.45, 0.35), Vector3.ZERO, Mats.solid(Color(0.9, 0.7, 0.2), 0.3, 1.0))
	var pan := Mats.solid(Color(0.03, 0.06, 0.3), 0.2, 0.6)
	box(s, Vector3(0.9, 0.02, 0.32), Vector3(0.68, 0, 0), pan); box(s, Vector3(0.9, 0.02, 0.32), Vector3(-0.68, 0, 0), pan)
	cyl(s, 0.2, 0.08, Vector3(0, 0.3, 0), white(), Vector3.ZERO, 0.02)
	cyl(s, 0.006, 0.3, Vector3(0, -0.35, 0.1), chrome())

func b_space_station(p: Node3D) -> void:
	cyl(p, 0.004, 0.5, Vector3(0, -0.25, 0), black())
	var s := anim(node(p, Vector3(0, -0.8, 0)), "spin", Vector3.UP, 0.12)
	for i in 4:
		cyl(s, 0.09, 0.42, Vector3(-0.66 + i * 0.44, 0, 0), white(), Vector3(0, 0, 90))
	cyl(s, 0.07, 0.5, Vector3(0, 0, 0.3), white(), Vector3(90, 0, 0))
	box(s, Vector3(2.2, 0.03, 0.03), Vector3(0, 0.14, 0), chrome())
	var pan := Mats.solid(Color(0.25, 0.14, 0.03), 0.25, 0.8)
	for x in [-1.0, -0.72, 0.72, 1.0]:
		box(s, Vector3(0.22, 0.01, 1.0), Vector3(x, 0.14, 0), pan)

func b_planet_mobile(p: Node3D) -> void:
	var names := ["jupiter", "earth", "mars", "saturn", "moon", "neptune"]
	var hub := anim(node(p), "spin", Vector3.UP, 0.15)
	for i in names.size():
		var a := TAU * i / names.size()
		var rr := 0.35 + 0.35 * (i % 2)
		var ln := 0.5 + 0.18 * ((i * 3) % 4)
		box(hub, Vector3(rr, 0.006, 0.006), Vector3(cos(a) * rr * 0.5, -0.05, sin(a) * rr * 0.5), black(), Vector3(0, -rad_to_deg(a), 0))
		cyl(hub, 0.002, ln, Vector3(cos(a) * rr, -0.05 - ln * 0.5, sin(a) * rr), black())
		sph(hub, 0.07 + 0.03 * (i % 3), Vector3(cos(a) * rr, -0.1 - ln, sin(a) * rr), planet_mat(names[i]), 24)

func b_star_map(p: Node3D) -> void:
	box(p, Vector3(1.7, 1.05, 0.04), Vector3(0, 0, 0.02), black())
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var stars: Array = []
	for i in 26:
		var pos := Vector3(rng.randf_range(-0.78, 0.78), rng.randf_range(-0.45, 0.45), 0.045)
		stars.append(pos)
		sph(p, rng.randf_range(0.006, 0.014), pos, Mats.glow(Color(0.8, 0.9, 1.0), 6.0), 8)
	for i in range(0, 24, 1):
		if i % 4 == 3: continue
		tube(p, PackedVector3Array([stars[i], stars[i + 1]]), 0.0015, Mats.glow(Color(0.3, 0.6, 1.0), 1.5), 4)

# ---------------- EARTH ----------------
func b_crystals(p: Node3D, col: Color) -> void:
	var base := sph(p, 0.45, Vector3(0, 0.05, 0), Mats.noise_mat(Color(0.04, 0.04, 0.045), Color(0.2, 0.19, 0.2), 5.0, 0.9, 14), 20)
	base.scale = Vector3(1.1, 0.35, 1.0)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(col.r, col.g, col.b, 0.75); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.roughness = 0.05; mt.emission_enabled = true; mt.emission = col; mt.emission_energy_multiplier = 1.4
	var rng := RandomNumberGenerator.new(); rng.seed = int(col.r * 100)
	for i in 11:
		var h := rng.randf_range(0.3, 1.0)
		var n := node(p, Vector3(rng.randf_range(-0.25, 0.25), 0.1, rng.randf_range(-0.22, 0.22)), Vector3(rng.randf_range(-28, 28), rng.randf_range(0, 360), rng.randf_range(-28, 28)))
		cyl(n, h * 0.09, h, Vector3(0, h * 0.5, 0), mt, Vector3.ZERO, h * 0.06, 6)
		cyl(n, h * 0.06, h * 0.12, Vector3(0, h * 1.06, 0), mt, Vector3.ZERO, 0.0, 6)
	omni(p, col, 2.0, 3.5, Vector3(0, 0.6, 0))

func b_mineral_case(p: Node3D) -> void:
	plinth(p, 0.9, 0.9, 0.5)
	box(p, Vector3(0.88, 0.5, 0.48), Vector3(0, 1.15, 0), Mats.glass())
	var cols := [Color(0.9, 0.75, 0.1), Color(0.1, 0.5, 0.9), Color(0.1, 0.7, 0.4), Color(0.8, 0.2, 0.3), Color(0.6, 0.6, 0.65)]
	for i in 5:
		var x := -0.32 + i * 0.16
		box(p, Vector3(0.1, 0.03, 0.1), Vector3(x, 0.915, 0), white())
		var m := cyl(p, 0.035, 0.09, Vector3(x, 0.975, 0), Mats.solid(cols[i], 0.15, 0.6 if i % 2 == 0 else 0.0), Vector3(12 * i, 30 * i, 0), 0.02, 5 + i % 3)
		m.scale = Vector3(1, 1 + 0.2 * i, 1)
	box(p, Vector3(0.8, 0.01, 0.02), Vector3(0, 1.39, 0.2), Mats.glow(Color(1, 0.95, 0.85), 3.0))
	omni(p, Color(1, 0.95, 0.85), 0.5, 1.0, Vector3(0, 1.3, 0.1))

func b_volcano(p: Node3D) -> void:
	plinth(p, 1.7, 0.5, -1.0, true)
	var rock := Mats.noise_mat(Color(0.03, 0.03, 0.03), Color(0.25, 0.2, 0.17), 5.0, 0.95, 5)
	cyl(p, 0.8, 0.9, Vector3(0, 0.95, 0), rock, Vector3.ZERO, 0.13, 40)
	var lava := Mats.noise_mat(Color(1.0, 0.15, 0.0), Color(1.0, 0.8, 0.1), 9.0, 1.0, 2, 5.0)
	cyl(p, 0.125, 0.04, Vector3(0, 1.4, 0), lava)
	for i in 5:
		var n := node(p, Vector3(0, 0.95, 0), Vector3(0, i * 72.0 + 20, 0))
		box(n, Vector3(0.035, 0.75, 0.012), Vector3(0, 0.05, 0.445), lava, Vector3(-36.5, 0, 0))
	omni(p, Color(1.0, 0.4, 0.1), 2.5, 3.0, Vector3(0, 1.7, 0))

func b_earth_layers(p: Node3D) -> void:
	plinth(p, 0.6, 0.85, -1.0, true)
	cyl(p, 0.015, 0.3, Vector3(0, 1.0, 0), chrome())
	var c := node(p, Vector3(0, 1.5, 0), Vector3(0, -35, 0))
	var hs := SphereMesh.new(); hs.radius = 0.45; hs.height = 0.45; hs.is_hemisphere = true; hs.radial_segments = 64; hs.rings = 24
	M(c, hs, planet_mat("earth"), Vector3.ZERO, Vector3(-90, 0, 0))
	var layers := [[0.45, Color(0.35, 0.2, 0.1), 0.0], [0.43, Color(0.85, 0.3, 0.05), 0.6], [0.26, Color(1.0, 0.6, 0.1), 1.5], [0.11, Color(1.0, 0.95, 0.6), 3.5]]
	for i in layers.size():
		var mt: Material = Mats.solid(layers[i][1], 0.7) if layers[i][2] == 0.0 else Mats.glow(layers[i][1], layers[i][2])
		cyl(c, layers[i][0], 0.004, Vector3(0, 0, 0.002 + i * 0.003), mt, Vector3(90, 0, 0), -1.0, 64)

func b_geode(p: Node3D) -> void:
	plinth(p, 0.8, 0.5, -1.0, true)
	var c := node(p, Vector3(0, 1.0, 0), Vector3(-20, 0, 0))
	var hs := SphereMesh.new(); hs.radius = 0.5; hs.height = 0.5; hs.is_hemisphere = true
	M(c, hs, Mats.noise_mat(Color(0.05, 0.05, 0.05), Color(0.3, 0.27, 0.25), 6.0, 0.95, 8), Vector3.ZERO, Vector3(-90, 0, 0))
	var am := Mats.glow(Color(0.55, 0.2, 0.9), 1.6)
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	for i in 60:
		var a := rng.randf() * TAU
		var rr := sqrt(rng.randf()) * 0.42
		var h := rng.randf_range(0.05, 0.16) * (1.0 - rr)  + 0.03
		cyl(c, 0.03, h, Vector3(cos(a) * rr, sin(a) * rr, h * 0.5 - 0.01), am, Vector3(90 + rng.randf_range(-15, 15), 0, rng.randf_range(-15, 15)), 0.0, 6)
	omni(c, Color(0.6, 0.3, 1.0), 1.5, 2.5, Vector3(0, 0, 0.4))

func b_dino(p: Node3D) -> void:
	# stylised raptor skeleton about 2 m long, mounted on a sand base
	var base := cyl(p, 1.15, 0.12, Vector3(0, 0.06, 0), Mats.get_mat("sand"), Vector3.ZERO, -1.0, 48)
	base.scale = Vector3(1, 1, 0.55)
	var bone := Mats.solid(Color(0.78, 0.7, 0.55), 0.7)
	var spine := PackedVector3Array()
	for i in 40:
		var t := i / 39.0
		var x := lerpf(-1.05, 0.75, t)
		var y := 0.95 + 0.16 * sin(t * PI) - 0.5 * pow(max(0.0, 0.35 - t) / 0.35, 2.0) * 0.6 + 0.35 * pow(max(0.0, t - 0.78) / 0.22, 1.5)
		spine.append(Vector3(x, y, 0))
	tube(p, spine, 0.022, bone, 8)
	for i in range(2, 38, 2):
		sph(p, 0.032, spine[i] + Vector3(0, 0.02, 0), bone, 8)
	for i in 8:    # ribs
		var c := spine[18 + i * 2]
		var rr := 0.17 - absf(i - 3.5) * 0.02
		for s in [-1.0, 1.0]:
			var pts := PackedVector3Array()
			for k in 9:
				var a := k / 8.0 * PI * 0.85
				pts.append(c + Vector3(0, -rr * 1.5 * (1.0 - cos(a)) * 0.6, s * rr * sin(a)))
			tube(p, pts, 0.008, bone, 5)
	var head := node(p, spine[39] + Vector3(0.02, 0.02, 0), Vector3(0, 0, -18))
	box(head, Vector3(0.3, 0.09, 0.1), Vector3(0.14, 0.03, 0), bone)
	box(head, Vector3(0.26, 0.03, 0.08), Vector3(0.13, -0.06, 0), bone, Vector3(0, 0, -10))
	sph(head, 0.022, Vector3(0.05, 0.045, 0.052), black(), 8); sph(head, 0.022, Vector3(0.05, 0.045, -0.052), black(), 8)
	for i in 7:
		cyl(head, 0.007, 0.03, Vector3(0.05 + i * 0.035, -0.025, 0.04), white(), Vector3(180, 0, 0), 0.0, 5)
		cyl(head, 0.007, 0.03, Vector3(0.05 + i * 0.035, -0.025, -0.04), white(), Vector3(180, 0, 0), 0.0, 5)
	for s in [-1.0, 1.0]:   # legs and arms
		var hip := spine[15] + Vector3(0, -0.03, s * 0.1)
		tube(p, PackedVector3Array([hip, hip + Vector3(0.2, -0.33, s * 0.02), hip + Vector3(-0.02, -0.66, s * 0.02), hip + Vector3(0.1, -0.93, s * 0.02), hip + Vector3(0.3, -0.95, s * 0.02)]), 0.02, bone, 6)
		var sh := spine[31] + Vector3(0, -0.08, s * 0.09)
		tube(p, PackedVector3Array([sh, sh + Vector3(-0.05, -0.2, s * 0.02), sh + Vector3(0.14, -0.3, s * 0.02), sh + Vector3(0.22, -0.38, s * 0.02)]), 0.012, bone, 5)
	cyl(p, 0.015, 0.9, Vector3(-0.1, 0.5, 0), black()); cyl(p, 0.015, 0.95, Vector3(0.45, 0.55, 0), black())

func b_dino_eggs(p: Node3D) -> void:
	var sand := Mats.get_mat("sand")
	var m := sph(p, 0.7, Vector3(0, 0.0, 0), sand, 24); m.scale = Vector3(1, 0.3, 1)
	tor(p, 0.38, 0.62, Vector3(0, 0.17, 0), sand).scale = Vector3(1, 0.6, 1)
	var egg := Mats.noise_mat(Color(0.55, 0.45, 0.35), Color(0.85, 0.78, 0.65), 12.0, 0.8, 17)
	for i in 7:
		var a := TAU * i / 6.0
		var pos := Vector3(cos(a) * 0.2, 0.23, sin(a) * 0.2) if i < 6 else Vector3(0, 0.25, 0)
		var e := sph(p, 0.075, pos, egg, 16)
		e.scale = Vector3(1, 1.7, 1); e.rotation_degrees = Vector3(35, -rad_to_deg(a) + 90, 0) if i < 6 else Vector3.ZERO

func b_fossil_slab(p: Node3D) -> void:
	plinth(p, 0.9, 0.7, 0.4)
	var s := node(p, Vector3(0, 1.15, 0), Vector3(-15, 0, 0))
	box(s, Vector3(0.85, 0.85, 0.08), Vector3.ZERO, Mats.get_mat("sandstone"))
	var pts := PackedVector3Array()
	for i in 90:
		var a := i * 0.21
		var rr := 0.02 * exp(0.155 * a)
		pts.append(Vector3(cos(a) * rr, sin(a) * rr, 0.045))
	var fm := Mats.solid(Color(0.35, 0.25, 0.18), 0.6)
	for i in range(0, 88, 1):
		var rr2 := 0.008 + 0.0011 * i
		sph(s, rr2, pts[i], fm, 8)

# ---------------- LIFE ----------------
func b_dna(p: Node3D) -> void:
	plinth(p, 0.7, 0.3, -1.0, true)
	var h := anim(node(p, Vector3(0, 0.35, 0)), "spin", Vector3.UP, 0.35)
	var a_pts := PackedVector3Array(); var b_pts := PackedVector3Array()
	var cols := [Color(1.0, 0.25, 0.25), Color(0.25, 0.6, 1.0), Color(1.0, 0.85, 0.2), Color(0.3, 0.9, 0.4)]
	for i in 61:
		var y := i * 0.034
		var a := i * 0.21
		a_pts.append(Vector3(cos(a) * 0.24, y, sin(a) * 0.24)); b_pts.append(Vector3(-cos(a) * 0.24, y, -sin(a) * 0.24))
		if i % 3 == 1:
			var c1: Color = cols[(i / 3) % 4]; var c2: Color = cols[((i / 3) + 2) % 4]
			tube(h, PackedVector3Array([a_pts[i], a_pts[i] * Vector3(0.02, 1, 0.02)]), 0.016, Mats.glow(c1, 0.9), 6)
			tube(h, PackedVector3Array([b_pts[i], b_pts[i] * Vector3(0.02, 1, 0.02)]), 0.016, Mats.glow(c2, 0.9), 6)
	var strand := Mats.solid(Color(0.85, 0.9, 1.0), 0.2, 0.3)
	tube(h, a_pts, 0.03, strand, 10); tube(h, b_pts, 0.03, strand, 10)
	omni(p, Color(0.6, 0.8, 1.0), 1.0, 3.0, Vector3(0, 1.3, 0.6))

func b_cell(p: Node3D) -> void:
	plinth(p, 1.2, 0.75, -1.0, true)
	var c := node(p, Vector3(0, 0.76, 0))
	var hs := SphereMesh.new(); hs.radius = 0.55; hs.height = 0.55; hs.is_hemisphere = true; hs.radial_segments = 48
	M(c, hs, Mats.glass(Color(0.5, 0.9, 0.7), 0.22))
	sph(c, 0.17, Vector3(0, 0.17, 0), Mats.noise_mat(Color(0.3, 0.1, 0.5), Color(0.7, 0.4, 0.9), 8.0, 0.5, 5), 32)
	var rng := RandomNumberGenerator.new(); rng.seed = 12
	for i in 9:
		var a := rng.randf() * TAU; var rr := rng.randf_range(0.26, 0.42)
		var cm := CapsuleMesh.new(); cm.radius = 0.03; cm.height = 0.13
		M(c, cm, Mats.solid(Color(1.0, 0.5, 0.15), 0.4), Vector3(cos(a) * rr, 0.05, sin(a) * rr), Vector3(90, rng.randf() * 360, 0))
	for i in 14:
		var a := rng.randf() * TAU; var rr := rng.randf_range(0.2, 0.45)
		sph(c, 0.018, Vector3(cos(a) * rr, 0.03 + rng.randf() * 0.12, sin(a) * rr), Mats.glow(Color(0.3, 1.0, 0.5), 1.0), 8)
	omni(c, Color(0.6, 1.0, 0.8), 0.8, 2.0, Vector3(0, 0.3, 0))

func b_microscopes(p: Node3D) -> void:
	box(p, Vector3(1.8, 0.04, 0.7), Vector3(0, 0.9, 0), white())
	for x in [-0.82, 0.82]:
		for z in [-0.28, 0.28]:
			cyl(p, 0.02, 0.88, Vector3(x, 0.44, z), chrome())
	for x in [-0.5, 0.5]:
		var m := node(p, Vector3(x, 0.92, 0))
		box(m, Vector3(0.16, 0.025, 0.2), Vector3(0, 0.012, 0), black())
		box(m, Vector3(0.04, 0.3, 0.05), Vector3(0, 0.16, -0.07), white(), Vector3(-10, 0, 0))
		cyl(m, 0.022, 0.2, Vector3(0, 0.3, 0.0), white(), Vector3(-25, 0, 0))
		box(m, Vector3(0.12, 0.008, 0.12), Vector3(0, 0.12, 0.01), black())
		cyl(m, 0.012, 0.05, Vector3(0, 0.17, 0.03), chrome())
		cyl(m, 0.02, 0.006, Vector3(0, 0.03, 0.02), Mats.glow(Color(1, 1, 0.9), 3.0))
		cyl(p, 0.16, 0.04, Vector3(x, 0.5, 0.6), black()); cyl(p, 0.02, 0.5, Vector3(x, 0.25, 0.6), chrome())

func leaf_mesh(l: float, w: float, bend: float) -> ArrayMesh:
	# one curved, pointed leaf growing from the origin along +Y and arching towards +Z
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 7
	var mid: Array = []
	var edge: Array = []
	for i in n + 1:
		var t := i / float(n)
		var ang := bend * t
		var c := Vector3(0, l * t * cos(ang * 0.5), l * t * sin(ang * 0.5))
		var hw := w * sin(PI * pow(t, 0.75)) * 0.5
		mid.append(c + Vector3(0, 0, -hw * 0.25))       # shallow fold along the mid rib
		edge.append([c + Vector3(-hw, 0, 0), c + Vector3(hw, 0, 0)])
	for i in n:
		for s in 2:
			var a: Vector3 = mid[i]
			var b: Vector3 = mid[i + 1]
			var c0: Vector3 = edge[i][s]
			var c1: Vector3 = edge[i + 1][s]
			for tri in [[a, c0, c1], [a, c1, b]]:
				for v in tri: st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func leaf_mat(col: Color) -> StandardMaterial3D:
	var mt := Mats.solid(col, 0.45)
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.backlight_enabled = true
	mt.backlight = Color(0.25, 0.4, 0.1)
	return mt

func foliage(p: Node3D, at: Vector3, rng: RandomNumberGenerator, count: int, l: float, w: float, bend: float) -> void:
	# a rosette of leaves (fern, agave or grass depending on the proportions)
	var root := node(p, at)
	var mesh := leaf_mesh(l, w, bend)
	var mt := leaf_mat(Color(0.05 + rng.randf() * 0.07, 0.24 + rng.randf() * 0.22, 0.05 + rng.randf() * 0.04))
	for i in count:
		var ring := float(i) / count
		var n := node(root, Vector3.ZERO, Vector3(0, rng.randf() * 360.0, 0))
		var lf := M(n, mesh, mt, Vector3.ZERO, Vector3(lerpf(4.0, 55.0, ring) + rng.randf_range(-6, 6), 0, 0))
		var sc := rng.randf_range(0.7, 1.1) * lerpf(1.0, 0.75, ring)
		lf.scale = Vector3(sc, sc, sc)

func b_terrarium(p: Node3D) -> void:
	plinth(p, 0.9, 0.7)
	box(p, Vector3(0.86, 0.9, 0.86), Vector3(0, 1.16, 0), Mats.glass(Color(0.85, 1.0, 0.9), 0.08))
	for x in [-0.43, 0.43]:
		for z in [-0.43, 0.43]:
			box(p, Vector3(0.012, 0.9, 0.012), Vector3(x, 1.16, z), black())
	box(p, Vector3(0.87, 0.012, 0.87), Vector3(0, 1.61, 0), black())
	box(p, Vector3(0.84, 0.1, 0.84), Vector3(0, 0.76, 0), Mats.noise_mat(Color(0.05, 0.035, 0.02), Color(0.16, 0.11, 0.06), 9.0, 0.95, 3))
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	var moss := Mats.noise_mat(Color(0.05, 0.16, 0.03), Color(0.2, 0.42, 0.08), 14.0, 0.9, 12)
	for i in 7:
		var ms := sph(p, rng.randf_range(0.08, 0.17), Vector3(rng.randf_range(-0.3, 0.3), 0.8, rng.randf_range(-0.3, 0.3)), moss, 12)
		ms.scale = Vector3(1, 0.35, 1)
	var stone := Mats.noise_mat(Color(0.12, 0.11, 0.1), Color(0.4, 0.38, 0.35), 5.0, 0.85, 7)
	for i in 3:
		var rk := sph(p, rng.randf_range(0.06, 0.1), Vector3(rng.randf_range(-0.3, 0.3), 0.83, rng.randf_range(-0.3, 0.3)), stone, 10)
		rk.scale = Vector3(1.2, 0.7, 0.9)
	foliage(p, Vector3(-0.12, 0.81, -0.1), rng, 16, 0.5, 0.11, 1.5)        # fern
	foliage(p, Vector3(0.2, 0.81, 0.12), rng, 12, 0.3, 0.09, 0.9)          # low rosette
	foliage(p, Vector3(0.18, 0.81, -0.24), rng, 22, 0.42, 0.022, 1.2)      # grass
	foliage(p, Vector3(-0.24, 0.81, 0.22), rng, 9, 0.2, 0.1, 0.6)
	omni(p, Color(0.95, 1.0, 0.85), 1.2, 1.5, Vector3(0, 1.52, 0))
	box(p, Vector3(0.5, 0.012, 0.05), Vector3(0, 1.6, 0), Mats.glow(Color(1.0, 0.98, 0.9), 3.0))

func b_aquarium(p: Node3D) -> void:
	box(p, Vector3(1.8, 0.8, 0.6), Vector3(0, 0.4, 0), black())
	box(p, Vector3(1.78, 0.8, 0.58), Vector3(0, 1.2, 0), Mats.glass(Color(0.3, 0.7, 1.0), 0.28))
	box(p, Vector3(1.76, 0.06, 0.56), Vector3(0, 0.83, 0), Mats.get_mat("sand"))
	var rng := RandomNumberGenerator.new(); rng.seed = 2
	for i in 9:
		var f := node(p, Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.95, 1.5), rng.randf_range(-0.18, 0.18)))
		anim(f, "bob", Vector3(1, 0.15, 0), rng.randf_range(0.4, 0.9), rng.randf_range(0.08, 0.2), rng.randf() * 6.0)
		var body := sph(f, 0.045, Vector3.ZERO, Mats.solid(Color(1.0, 0.4 + rng.randf() * 0.4, 0.05), 0.3), 12)
		body.scale = Vector3(1.6, 0.9, 0.5)
		cyl(f, 0.035, 0.05, Vector3(-0.08, 0, 0), Mats.solid(Color(1.0, 0.6, 0.1), 0.3), Vector3(0, 0, -90), 0.0, 4).scale = Vector3(1, 1, 0.3)
	for i in 7:      # water plants
		foliage(p, Vector3(rng.randf_range(-0.8, 0.8), 0.86, rng.randf_range(-0.2, 0.2)), rng, 7, rng.randf_range(0.3, 0.6), 0.035, 0.5)
	var pebble := Mats.noise_mat(Color(0.2, 0.18, 0.16), Color(0.55, 0.5, 0.45), 6.0, 0.6, 4)
	for i in 6:
		sph(p, rng.randf_range(0.03, 0.07), Vector3(rng.randf_range(-0.8, 0.8), 0.87, rng.randf_range(-0.22, 0.22)), pebble, 10).scale = Vector3(1.3, 0.6, 1.0)
	box(p, Vector3(1.7, 0.02, 0.5), Vector3(0, 1.61, 0), Mats.glow(Color(0.6, 0.85, 1.0), 2.5))
	omni(p, Color(0.4, 0.75, 1.0), 1.6, 3.0, Vector3(0, 1.3, 0.5))

func b_brain(p: Node3D) -> void:
	plinth(p, 0.6, 0.95)
	var bm := Mats.noise_mat(Color(0.75, 0.45, 0.45), Color(0.95, 0.72, 0.7), 14.0, 0.45, 9)
	for s in [-1.0, 1.0]:
		var h := sph(p, 0.13, Vector3(s * 0.075, 1.16, 0), bm, 32)
		h.scale = Vector3(0.75, 0.85, 1.25)
	sph(p, 0.06, Vector3(0, 1.07, -0.1), bm, 16)
	box(p, Vector3(0.55, 0.5, 0.55), Vector3(0, 1.2, 0), Mats.glass())
	omni(p, Color(1, 0.9, 0.9), 0.6, 1.2, Vector3(0, 1.42, 0.1))

func b_tree(p: Node3D) -> void:
	cyl(p, 0.45, 0.4, Vector3(0, 0.2, 0), black(), Vector3.ZERO, 0.4)
	cyl(p, 0.4, 0.02, Vector3(0, 0.4, 0), Mats.solid(Color(0.1, 0.07, 0.04), 0.95))
	var bark := Mats.noise_mat(Color(0.1, 0.07, 0.04), Color(0.3, 0.21, 0.13), 12.0, 0.9, 6)
	cyl(p, 0.075, 1.25, Vector3(0, 1.0, 0), bark, Vector3.ZERO, 0.05, 10)
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	var top := Vector3(0, 1.6, 0)
	for i in 7:
		# a branch reaching out from the top of the trunk, with leaf clusters along it
		var yaw := i * 51.0 + rng.randf_range(-12, 12)
		var lean := rng.randf_range(25.0, 62.0) if i < 6 else 4.0
		var ln := rng.randf_range(0.55, 0.85)
		var br := node(p, top, Vector3(0, yaw, 0))
		var arm := node(br, Vector3.ZERO, Vector3(lean, 0, 0))
		cyl(arm, 0.028, ln, Vector3(0, ln * 0.5, 0), bark, Vector3.ZERO, 0.012, 6)
		for k in 3:
			foliage(arm, Vector3(0, ln * (0.5 + 0.25 * k), 0), rng, 12, rng.randf_range(0.26, 0.36), 0.13, 0.9)

# ---------------- PHYSICS ----------------
func b_newton_cradle(p: Node3D) -> void:
	plinth(p, 1.3, 0.75, 0.7)
	var c := node(p, Vector3(0, 0.75, 0))
	var ch := chrome()
	for x in [-0.5, 0.5]:
		for z in [-0.22, 0.22]:
			cyl(c, 0.012, 0.75, Vector3(x, 0.375, z), ch)
	for z in [-0.22, 0.22]:
		cyl(c, 0.012, 1.02, Vector3(0, 0.75, z), ch, Vector3(0, 0, 90))
	for i in 5:
		var piv := node(c, Vector3(-0.28 + i * 0.14, 0.75, 0))
		if i == 0: anim(piv, "swing_half", Vector3(0, 0, 1), 3.2, -0.6, 0.0)
		if i == 4: anim(piv, "swing_half", Vector3(0, 0, 1), 3.2, 0.6, PI)
		sph(piv, 0.07, Vector3(0, -0.5, 0), ch, 32)
		for z in [-0.22, 0.22]:
			tube(piv, PackedVector3Array([Vector3(0, 0, z), Vector3(0, -0.45, 0)]), 0.002, black(), 4)

func b_foucault(p: Node3D) -> void:
	var piv := anim(node(p), "swing", Vector3(0, 0, 1), 1.9, 0.2)
	cyl(piv, 0.003, 2.45, Vector3(0, -1.225, 0), chrome())
	sph(piv, 0.11, Vector3(0, -2.5, 0), brass(), 32)
	cyl(piv, 0.01, 0.12, Vector3(0, -2.65, 0), brass(), Vector3.ZERO, 0.0)
	cyl(p, 0.9, 0.03, Vector3(0, -2.985, 0), black(), Vector3.ZERO, -1.0, 64)
	tor(p, 0.86, 0.9, Vector3(0, -2.97, 0), Mats.glow(Color(1.0, 0.8, 0.4), 2.0)).scale = Vector3(1, 0.3, 1)
	for i in 24:
		var a := TAU * i / 24.0
		cyl(p, 0.012, 0.09, Vector3(cos(a) * 0.75, -2.93, sin(a) * 0.75), brass())

func b_plasma_globe(p: Node3D) -> void:
	plinth(p, 0.5, 0.95, -1.0, true)
	cyl(p, 0.14, 0.12, Vector3(0, 1.01, 0), black(), Vector3.ZERO, 0.1)
	var c := node(p, Vector3(0, 1.35, 0))
	sph(c, 0.3, Vector3.ZERO, Mats.glass(Color(0.8, 0.6, 1.0), 0.12))
	sph(c, 0.045, Vector3.ZERO, Mats.glow(Color(0.9, 0.7, 1.0), 6.0), 16)
	var rng := RandomNumberGenerator.new(); rng.seed = 6
	for k in 3:
		var grp := anim(node(c), "spin", Vector3(rng.randf() - 0.5, 1, rng.randf() - 0.5).normalized(), rng.randf_range(0.6, 1.6) * (1 if k % 2 == 0 else -1))
		for i in 5:
			var d := Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5).normalized()
			var mid := d * 0.16 + Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.08
			tube(grp, PackedVector3Array([Vector3.ZERO, mid * 0.5, mid, d * 0.29]), 0.004, Mats.glow(Color(0.75, 0.4, 1.0), 5.0), 4)
	omni(c, Color(0.7, 0.4, 1.0), 2.0, 3.0, Vector3.ZERO)

func b_tesla_coil(p: Node3D) -> void:
	cyl(p, 0.5, 0.25, Vector3(0, 0.125, 0), black())
	for i in 6:
		tor(p, 0.2 + i * 0.035, 0.225 + i * 0.035, Vector3(0, 0.3 + i * 0.012, 0), copper())
	cyl(p, 0.09, 1.3, Vector3(0, 0.95, 0), copper())
	tor(p, 0.14, 0.34, Vector3(0, 1.68, 0), chrome())
	var rng := RandomNumberGenerator.new(); rng.seed = 9
	var arcs := anim(node(p, Vector3(0, 1.68, 0)), "spin", Vector3.UP, 2.5)
	for i in 6:
		var a := TAU * i / 6.0
		var pts := PackedVector3Array([Vector3(cos(a), 0, sin(a)) * 0.33])
		for k in 4:
			pts.append(pts[k] + Vector3(cos(a), 0.2, sin(a)) * 0.08 + Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.1)
		tube(arcs, pts, 0.004, Mats.glow(Color(0.6, 0.7, 1.0), 7.0), 4)
	omni(p, Color(0.6, 0.7, 1.0), 2.0, 3.5, Vector3(0, 1.8, 0))

func b_atom(p: Node3D) -> void:
	plinth(p, 0.6, 0.8, -1.0, true)
	var c := node(p, Vector3(0, 1.45, 0))
	var rng := RandomNumberGenerator.new(); rng.seed = 1
	for i in 12:
		var d := Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5).normalized() * 0.07
		sph(c, 0.045, d, Mats.solid(Color(0.9, 0.15, 0.15) if i % 2 == 0 else Color(0.2, 0.4, 0.95), 0.3), 16)
	for i in 3:
		var o := node(c, Vector3.ZERO, Vector3(60.0 * i - 60.0, 0, 90.0 if i == 1 else 30.0 * i))
		tor(o, 0.445, 0.455, Vector3.ZERO, Mats.glow(Color(0.4, 0.8, 1.0), 2.0))
		var e := anim(node(o), "spin", Vector3.UP, 2.2 + i * 0.6)
		sph(e, 0.03, Vector3(0.45, 0, 0), Mats.glow(Color(0.5, 0.9, 1.0), 6.0), 12)
	omni(c, Color(0.5, 0.8, 1.0), 0.8, 2.5, Vector3.ZERO)

func b_prism(p: Node3D) -> void:
	plinth(p, 1.7, 0.9, 0.6)
	var pr := PrismMesh.new(); pr.size = Vector3(0.3, 0.28, 0.3)
	M(p, pr, Mats.glass(Color(0.9, 0.95, 1.0), 0.25), Vector3(0, 1.05, 0))
	box(p, Vector3(0.7, 0.012, 0.012), Vector3(-0.45, 1.02, 0), Mats.glow(Color(1, 1, 1), 6.0), Vector3(0, 0, 8))
	var cols := [Color(1, 0, 0), Color(1, 0.5, 0), Color(1, 1, 0), Color(0, 1, 0), Color(0, 0.6, 1), Color(0.2, 0.1, 1), Color(0.6, 0, 1)]
	for i in 7:
		var n := node(p, Vector3(0.08, 1.07, 0), Vector3(0, 0, -8.0 - i * 3.0))
		box(n, Vector3(0.7, 0.01, 0.014), Vector3(0.36, 0, 0), Mats.glow(cols[i], 5.0))

func b_magnet(p: Node3D) -> void:
	plinth(p, 0.9, 0.85)
	var c := node(p, Vector3(0, 1.3, 0))
	box(c, Vector3(0.3, 0.12, 0.12), Vector3(-0.15, 0, 0), Mats.solid(Color(0.85, 0.08, 0.08), 0.3))
	box(c, Vector3(0.3, 0.12, 0.12), Vector3(0.15, 0, 0), Mats.solid(Color(0.1, 0.25, 0.9), 0.3))
	label(c, "N", Vector3(-0.15, 0, 0.062), 64, Color.WHITE, 0.001); label(c, "S", Vector3(0.15, 0, 0.062), 64, Color.WHITE, 0.001)
	for k in 6:
		var roll := node(c, Vector3.ZERO, Vector3(k * 60.0, 0, 0))
		for j in 3:
			var pts := PackedVector3Array()
			var h := 0.12 + j * 0.1
			for i in 25:
				var a := PI * i / 24.0
				pts.append(Vector3(-cos(a) * (0.3 + j * 0.06), sin(a) * h + 0.06, 0))
			tube(roll, pts, 0.003, Mats.glow(Color(0.3, 0.9, 1.0), 2.5 - j * 0.6), 4)

func b_wave_machine(p: Node3D) -> void:
	plinth(p, 2.2, 0.8, 0.5)
	var c := node(p, Vector3(0, 1.05, 0))
	for x in [-1.0, 1.0]:
		box(c, Vector3(0.03, 0.26, 0.2), Vector3(x, -0.12, 0), black())
	cyl(c, 0.006, 2.0, Vector3.ZERO, chrome(), Vector3(0, 0, 90))
	for i in 28:
		var rod := anim(node(c, Vector3(-0.95 + i * 0.07, 0, 0)), "swing", Vector3(1, 0, 0), 2.4, 0.55, -i * 0.42)
		cyl(rod, 0.005, 0.4, Vector3.ZERO, chrome(), Vector3(90, 0, 0))
		var col := Color.from_hsv(i / 28.0, 0.85, 1.0)
		sph(rod, 0.018, Vector3(0, 0, 0.2), Mats.glow(col, 2.0), 8); sph(rod, 0.018, Vector3(0, 0, -0.2), Mats.glow(col, 2.0), 8)

func b_van_de_graaff(p: Node3D) -> void:
	cyl(p, 0.3, 0.3, Vector3(0, 0.15, 0), black())
	cyl(p, 0.07, 1.1, Vector3(0, 0.85, 0), Mats.glass(Color(0.9, 0.95, 1.0), 0.3))
	cyl(p, 0.02, 1.1, Vector3(0, 0.85, 0), Mats.solid(Color(0.8, 0.6, 0.1), 0.6))
	sph(p, 0.3, Vector3(0, 1.6, 0), chrome(), 64)

func b_gears(p: Node3D) -> void:
	box(p, Vector3(1.8, 1.2, 0.04), Vector3(0, 0, 0.02), black())
	var specs := [[-0.45, -0.1, 0.36, 18, 0.5, brass()], [0.2, 0.17, 0.26, 13, -0.6923, chrome()], [0.62, -0.2, 0.2, 10, 0.9, copper()]]
	for s in specs:
		var g := anim(node(p, Vector3(s[0], s[1], 0.09)), "spin", Vector3(0, 0, 1), s[4])
		cyl(g, s[2] * 0.86, 0.05, Vector3.ZERO, s[5], Vector3(90, 0, 0))
		cyl(g, 0.04, 0.09, Vector3.ZERO, black(), Vector3(90, 0, 0))
		for i in s[3]:
			var a: float = TAU * i / s[3]
			box(g, Vector3(s[2] * 0.2, s[2] * 0.2, 0.05), Vector3(cos(a), sin(a), 0) * s[2] * 0.93, s[5], Vector3(0, 0, rad_to_deg(a)))

# ---------------- TECHNOLOGY ----------------
func b_robot_arm(p: Node3D) -> void:
	plinth(p, 1.0, 0.5, -1.0, true)
	var orange := Mats.solid(Color(1.0, 0.42, 0.05), 0.35)
	var base := anim(node(p, Vector3(0, 0.5, 0)), "swing", Vector3.UP, 0.5, 0.9)
	cyl(base, 0.2, 0.2, Vector3(0, 0.1, 0), black())
	var a1 := anim(node(base, Vector3(0, 0.25, 0)), "swing", Vector3(0, 0, 1), 0.7, 0.35, 1.0)
	cyl(a1, 0.09, 0.22, Vector3.ZERO, black(), Vector3(90, 0, 0))
	box(a1, Vector3(0.13, 0.7, 0.13), Vector3(0, 0.35, 0), orange)
	var a2 := anim(node(a1, Vector3(0, 0.7, 0), Vector3(0, 0, -70)), "swing", Vector3(0, 0, 1), 0.9, 0.45, 2.0)
	cyl(a2, 0.075, 0.2, Vector3.ZERO, black(), Vector3(90, 0, 0))
	box(a2, Vector3(0.1, 0.6, 0.1), Vector3(0, 0.3, 0), orange)
	var hnd := node(a2, Vector3(0, 0.62, 0))
	cyl(hnd, 0.05, 0.08, Vector3.ZERO, black())
	box(hnd, Vector3(0.02, 0.14, 0.04), Vector3(-0.04, 0.1, 0), chrome()); box(hnd, Vector3(0.02, 0.14, 0.04), Vector3(0.04, 0.1, 0), chrome())

func b_humanoid(p: Node3D) -> void:
	var w := white()
	cyl(p, 0.3, 0.05, Vector3(0, 0.025, 0), black())
	for s in [-1.0, 1.0]:
		cyl(p, 0.055, 0.8, Vector3(s * 0.1, 0.45, 0), w); sph(p, 0.06, Vector3(s * 0.1, 0.45, 0), black(), 12)
		box(p, Vector3(0.1, 0.06, 0.2), Vector3(s * 0.1, 0.08, 0.04), black())
		cyl(p, 0.04, 0.55, Vector3(s * 0.27, 1.12, 0), w, Vector3(0, 0, s * 6.0)); sph(p, 0.05, Vector3(s * 0.3, 0.82, 0), black(), 12)
	var cm := CapsuleMesh.new(); cm.radius = 0.17; cm.height = 0.62
	M(p, cm, w, Vector3(0, 1.15, 0))
	box(p, Vector3(0.18, 0.1, 0.01), Vector3(0, 1.22, 0.165), Mats.glow(Color(0.2, 0.8, 1.0), 2.5))
	cyl(p, 0.04, 0.08, Vector3(0, 1.5, 0), black())
	sph(p, 0.13, Vector3(0, 1.65, 0), w, 32)
	box(p, Vector3(0.19, 0.06, 0.1), Vector3(0, 1.67, 0.08), Mats.glow(Color(0.2, 0.8, 1.0), 3.0))

func b_rover(p: Node3D) -> void:
	box(p, Vector3(1.9, 0.08, 1.4), Vector3(0, 0.04, 0), Mats.get_mat("sand"))
	var r := node(p, Vector3(0, 0.08, 0))
	box(r, Vector3(1.1, 0.25, 0.7), Vector3(0, 0.5, 0), white())
	box(r, Vector3(1.0, 0.02, 0.8), Vector3(0, 0.65, 0), Mats.solid(Color(0.03, 0.05, 0.25), 0.2, 0.6))
	for x in [-0.5, 0.0, 0.5]:
		for z in [-0.45, 0.45]:
			cyl(r, 0.16, 0.12, Vector3(x, 0.16, z), black(), Vector3(90, 0, 0), -1.0, 20)
			box(r, Vector3(0.03, 0.3, 0.03), Vector3(x, 0.32, z * 0.85), chrome())
	cyl(r, 0.02, 0.6, Vector3(0.4, 0.95, 0.15), chrome())
	box(r, Vector3(0.14, 0.1, 0.22), Vector3(0.4, 1.28, 0.15), white())
	sph(r, 0.03, Vector3(0.47, 1.28, 0.2), Mats.glass(Color(0.2, 0.3, 0.5), 0.8), 12); sph(r, 0.03, Vector3(0.47, 1.28, 0.1), Mats.glass(Color(0.2, 0.3, 0.5), 0.8), 12)
	cyl(r, 0.18, 0.04, Vector3(-0.35, 0.82, -0.1), white(), Vector3(20, 0, 0), 0.04)

func b_server_rack(p: Node3D) -> void:
	box(p, Vector3(0.7, 2.0, 0.9), Vector3(0, 1.0, 0), black())
	box(p, Vector3(0.62, 1.9, 0.01), Vector3(0, 1.0, 0.452), Mats.glass(Color(0.1, 0.1, 0.12), 0.5))
	var rng := RandomNumberGenerator.new(); rng.seed = 8
	for i in 20:
		var y := 0.14 + i * 0.09
		box(p, Vector3(0.58, 0.07, 0.01), Vector3(0, y, 0.44), Mats.solid(Color(0.06, 0.06, 0.07), 0.4, 0.8))
		for k in 6:
			if rng.randf() < 0.7:
				var col := Color(0.1, 1.0, 0.4) if rng.randf() < 0.6 else (Color(0.2, 0.6, 1.0) if rng.randf() < 0.7 else Color(1.0, 0.5, 0.1))
				box(p, Vector3(0.012, 0.012, 0.004), Vector3(-0.24 + k * 0.035, y, 0.447), Mats.glow(col, 5.0))
	omni(p, Color(0.2, 0.8, 0.6), 0.6, 2.0, Vector3(0, 1.0, 0.8))

func b_hologram(p: Node3D) -> void:
	cyl(p, 0.6, 0.85, Vector3(0, 0.425, 0), black(), Vector3.ZERO, 0.5)
	tor(p, 0.5, 0.56, Vector3(0, 0.86, 0), Mats.glow(Color(0.2, 0.9, 1.0), 4.0)).scale = Vector3(1, 0.3, 1)
	var cone := Mats.glass(Color(0.2, 0.9, 1.0), 0.07)
	cyl(p, 0.1, 0.9, Vector3(0, 1.32, 0), cone, Vector3.ZERO, 0.5)
	var g := anim(node(p, Vector3(0, 1.45, 0)), "spin", Vector3.UP, 0.6)
	var wire := Mats.glow(Color(0.3, 0.95, 1.0), 3.0)
	for i in 6:
		tor(g, 0.296, 0.3, Vector3.ZERO, wire, Vector3(90, i * 30.0, 0))
	for i in 5:
		var la := deg_to_rad(-60.0 + i * 30.0)
		tor(g, 0.3 * cos(la) - 0.002, 0.3 * cos(la) + 0.002, Vector3(0, 0.3 * sin(la), 0), wire)
	omni(p, Color(0.2, 0.9, 1.0), 1.5, 3.0, Vector3(0, 1.4, 0))

func b_info_screen(p: Node3D) -> void:
	box(p, Vector3(1.3, 0.78, 0.04), Vector3(0, 0, 0.02), black())
	var g := Gradient.new(); g.set_color(0, Color(0.02, 0.1, 0.35)); g.set_color(1, Color(0.3, 0.05, 0.4))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_to = Vector2(1, 1)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color.BLACK; mt.emission_enabled = true; mt.emission_texture = gt; mt.emission_energy_multiplier = 1.6
	box(p, Vector3(1.24, 0.72, 0.01), Vector3(0, 0, 0.042), mt)
	label(p, "ШИНЖЛЭХ УХААНЫ МУЗЕЙ", Vector3(0, 0.12, 0.05), 56, Color.WHITE, 0.0012)
	label(p, "Science Museum", Vector3(0, -0.02, 0.05), 44, Color(0.7, 0.9, 1.0), 0.0012)
	label(p, "Хүрч үзээрэй  ·  Touch to explore", Vector3(0, -0.2, 0.05), 28, Color(0.9, 0.9, 0.9), 0.0012)

# ---------------- MATHS ----------------
func b_platonic(p: Node3D) -> void:
	plinth(p, 2.3, 0.85, 0.5)
	var cols := [Color(0.9, 0.2, 0.2), Color(0.95, 0.65, 0.1), Color(0.2, 0.75, 0.3), Color(0.2, 0.5, 0.95), Color(0.65, 0.3, 0.9)]
	for i in 5:
		var n := anim(node(p, Vector3(-0.88 + i * 0.44, 1.1, 0)), "spin", Vector3.UP, 0.5)
		var mt := Mats.solid(cols[i], 0.2, 0.7)
		match i:
			0: cyl(n, 0.16, 0.22, Vector3.ZERO, mt, Vector3.ZERO, 0.0, 3)
			1: box(n, Vector3(0.2, 0.2, 0.2), Vector3.ZERO, mt, Vector3(35, 0, 45))
			2:
				cyl(n, 0.15, 0.15, Vector3(0, 0.075, 0), mt, Vector3.ZERO, 0.0, 4)
				cyl(n, 0.15, 0.15, Vector3(0, -0.075, 0), mt, Vector3(180, 0, 0), 0.0, 4)
			3:
				var s := SphereMesh.new(); s.radius = 0.15; s.height = 0.3; s.radial_segments = 5; s.rings = 3
				M(n, s, mt)
			4:
				var s2 := SphereMesh.new(); s2.radius = 0.15; s2.height = 0.3; s2.radial_segments = 6; s2.rings = 4
				M(n, s2, mt)

func b_mobius(p: Node3D) -> void:
	plinth(p, 0.6, 0.85, -1.0, true)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 96; var R := 0.36; var W := 0.1
	var pt := func(u: float, v: float) -> Vector3:
		return Vector3((R + v * cos(u * 0.5)) * cos(u), v * sin(u * 0.5), (R + v * cos(u * 0.5)) * sin(u))
	for i in N:
		var u0 := TAU * i / N; var u1 := TAU * (i + 1) / N
		var q := [pt.call(u0, -W), pt.call(u1, -W), pt.call(u1, W), pt.call(u0, W)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(q[k])
	st.generate_normals()
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.95, 0.7, 0.25); mt.metallic = 1.0; mt.roughness = 0.2; mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := anim(node(p, Vector3(0, 1.45, 0), Vector3(70, 0, 0)), "spin", Vector3(0, 1, 0), 0.4)
	M(n, st.commit(), mt)

func b_torus_knot(p: Node3D) -> void:
	plinth(p, 0.6, 0.85, -1.0, true)
	var pts := PackedVector3Array()
	for i in 240:
		var t := TAU * i / 240.0
		var r := 0.26 + 0.11 * cos(3.0 * t)
		pts.append(Vector3(r * cos(2.0 * t), 0.11 * sin(3.0 * t), r * sin(2.0 * t)))
	var n := anim(node(p, Vector3(0, 1.5, 0), Vector3(65, 0, 0)), "spin", Vector3.UP, 0.4)
	tube(n, pts, 0.035, Mats.solid(Color(0.2, 0.6, 1.0), 0.15, 0.9), 12, true)

func b_sierpinski(p: Node3D) -> void:
	plinth(p, 1.3, 0.6)
	var mesh := CylinderMesh.new(); mesh.top_radius = 0.0; mesh.radial_segments = 4
	var mt := Mats.solid(Color(0.95, 0.75, 0.2), 0.25, 0.9)
	var size := 1.1
	var lv := 3
	var s: float = size / pow(2.0, lv)
	mesh.bottom_radius = s * 0.7071; mesh.height = s * 0.75
	var root := node(p, Vector3(0, 0.6, 0), Vector3(0, 45, 0))
	_sier(root, mesh, mt, Vector3.ZERO, size, lv, s)

func _sier(root: Node3D, mesh: Mesh, mt: Material, base: Vector3, size: float, lv: int, unit: float) -> void:
	if lv == 0:
		M(root, mesh, mt, base + Vector3(0, unit * 0.375, 0), Vector3(0, 45, 0))
		return
	var h := size * 0.5
	for o in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1)]:
		_sier(root, mesh, mt, base + o * h * 0.5, h, lv - 1, unit)
	_sier(root, mesh, mt, base + Vector3(0, h * 0.75, 0), h, lv - 1, unit)

func b_golden_spiral(p: Node3D) -> void:
	box(p, Vector3(1.6, 1.05, 0.04), Vector3(0, 0, 0.02), black())
	var pts := PackedVector3Array()
	for i in 120:
		var a := i * 0.1
		var r := 0.011 * exp(0.3063 * a)
		pts.append(Vector3(cos(a) * r - 0.15, sin(a) * r - 0.05, 0.06))
	tube(p, pts, 0.008, Mats.glow(Color(1.0, 0.75, 0.2), 4.0), 6)
	label(p, "φ = 1.618…", Vector3(0.5, -0.4, 0.045), 48, Color(1.0, 0.85, 0.5), 0.0012)

# ---------------- DECORATION ----------------
func b_neon(p: Node3D, arg: Array) -> void:
	var col: Color = arg[1]
	box(p, Vector3(arg[0].length() * 0.12 + 0.3, 0.4, 0.03), Vector3(0, 0, 0.015), black())
	var l := label(p, arg[0], Vector3(0, 0, 0.035), 96, Color(col.r * 3.0, col.g * 3.0, col.b * 3.0), 0.002)
	l.outline_size = 6; l.outline_modulate = Color(col.r, col.g, col.b, 0.5)
	omni(p, col, 1.2, 3.0, Vector3(0, 0, 0.4))

func b_poster(p: Node3D, arg: Array) -> void:
	box(p, Vector3(0.94, 1.34, 0.03), Vector3(0, 0, 0.015), black())
	var g := Gradient.new(); g.set_color(0, arg[2]); g.set_color(1, arg[3])
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_from = Vector2(0, 1); gt.fill_to = Vector2(1, 0)
	var mt := StandardMaterial3D.new(); mt.albedo_texture = gt; mt.roughness = 0.5
	mt.emission_enabled = true; mt.emission_texture = gt; mt.emission_energy_multiplier = 0.35
	box(p, Vector3(0.86, 1.26, 0.01), Vector3(0, 0, 0.032), mt)
	label(p, arg[0], Vector3(0, 0.38, 0.04), 80, Color.WHITE, 0.0014)
	label(p, arg[1], Vector3(0, 0.22, 0.04), 48, Color(1, 1, 1, 0.85), 0.0014)
	tor(p, 0.14, 0.2, Vector3(0, -0.2, 0.04), Mats.glow(Color(1, 1, 1), 1.2), Vector3(90, 0, 0)).scale = Vector3(1, 0.1, 1)

# a real photograph in a black frame, softly back-lit so it reads in the dark rooms, with a caption plate
func b_picture(p: Node3D, a: Dictionary) -> void:
	var w: float = a["w"]
	var h: float = a["h"]
	var up := 0.11      # the picture sits a little above the mount point, the caption below
	box(p, Vector3(w + 0.08, h + 0.08, 0.035), Vector3(0, up, 0.0175), black())
	var tx := Mats.load_tex("res://assets/pictures/%s.jpg" % a["file"], true)
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = tx; mt.roughness = 0.4
	mt.emission_enabled = true; mt.emission_texture = tx; mt.emission_energy_multiplier = 0.6
	var q := QuadMesh.new(); q.size = Vector2(w, h)
	M(p, q, mt, Vector3(0, up, 0.036))
	var cw: float = minf(w + 0.08, 1.0)
	var cy: float = up - h * 0.5 - 0.04 - 0.085
	box(p, Vector3(cw, 0.13, 0.012), Vector3(0, cy, 0.006), Mats.solid(Color(0.02, 0.02, 0.024), 0.4))
	var l1 := label(p, a["mn"], Vector3(0, cy + 0.03, 0.014), 40, Color(1, 1, 1), 0.0007)
	l1.width = cw / 0.0007 - 40; l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label(p, a["en"], Vector3(0, cy - 0.018, 0.014), 30, Color(0.6, 0.8, 1.0), 0.0007)
	label(p, a["credit"], Vector3(0, cy - 0.047, 0.014), 22, Color(0.55, 0.55, 0.6), 0.0007)

func b_bench(p: Node3D) -> void:
	box(p, Vector3(1.6, 0.06, 0.45), Vector3(0, 0.45, 0), Mats.get_mat("wood"))
	for x in [-0.7, 0.7]:
		box(p, Vector3(0.04, 0.42, 0.4), Vector3(x, 0.21, 0), black())

func b_plant(p: Node3D) -> void:
	cyl(p, 0.24, 0.5, Vector3(0, 0.25, 0), white(), Vector3.ZERO, 0.3)
	cyl(p, 0.28, 0.02, Vector3(0, 0.49, 0), Mats.solid(Color(0.1, 0.07, 0.04), 0.95))
	var rng := RandomNumberGenerator.new(); rng.seed = 10
	foliage(p, Vector3(0, 0.5, 0), rng, 18, 1.05, 0.2, 1.3)
	foliage(p, Vector3(0, 0.5, 0), rng, 8, 0.6, 0.16, 1.0)

func b_totem(p: Node3D) -> void:
	box(p, Vector3(0.6, 1.9, 0.08), Vector3(0, 0.95, 0), black())
	box(p, Vector3(0.6, 0.03, 0.085), Vector3(0, 1.75, 0), Mats.glow(Color(0.3, 0.8, 1.0), 4.0))
	label(p, "ТАВТАЙ\nМОРИЛ", Vector3(0, 1.45, 0.045), 72, Color.WHITE, 0.0014)
	label(p, "WELCOME", Vector3(0, 1.15, 0.045), 48, Color(0.6, 0.85, 1.0), 0.0014)
	label(p, "Шинжлэх ухааны музей\nScience Museum", Vector3(0, 0.8, 0.045), 28, Color(0.8, 0.8, 0.8), 0.0014)

func b_rope(p: Node3D) -> void:
	for x in [-0.8, 0.8]:
		cyl(p, 0.15, 0.03, Vector3(x, 0.015, 0), brass()); cyl(p, 0.02, 0.9, Vector3(x, 0.47, 0), brass()); sph(p, 0.04, Vector3(x, 0.94, 0), brass(), 12)
	var pts := PackedVector3Array()
	for i in 21:
		var t := i / 20.0
		pts.append(Vector3(lerpf(-0.8, 0.8, t), 0.86 - 0.22 * sin(t * PI), 0))
	tube(p, pts, 0.016, Mats.solid(Color(0.5, 0.02, 0.05), 0.9), 8)

func b_glass_case(p: Node3D) -> void:
	plinth(p, 0.8, 0.9)
	box(p, Vector3(0.76, 0.7, 0.76), Vector3(0, 1.26, 0), Mats.glass())
	omni(p, Color(1, 0.95, 0.85), 0.6, 1.2, Vector3(0, 1.55, 0))

func b_plinth_only(p: Node3D) -> void:
	plinth(p, 0.7, 1.0)

func b_partition(p: Node3D) -> void:
	var mi := box(p, Vector3(2.4, 2.5, 0.12), Vector3(0, 1.25, 0), Mats.get_mat("stars"))
	mi.material_override = Mats.get_mat("stars")
	box(p, Vector3(2.44, 0.06, 0.16), Vector3(0, 0.03, 0), black())

func b_arch(p: Node3D, col: Color) -> void:
	var g := Mats.glow(col, 4.0)
	for x in [-0.9, 0.9]:
		box(p, Vector3(0.12, 2.5, 0.12), Vector3(x, 1.25, 0), black())
		box(p, Vector3(0.02, 2.5, 0.125), Vector3(x * 0.94, 1.25, 0), g)
	box(p, Vector3(1.92, 0.12, 0.12), Vector3(0, 2.56, 0), black())
	box(p, Vector3(1.7, 0.02, 0.125), Vector3(0, 2.5, 0), g)
	omni(p, col, 1.5, 3.5, Vector3(0, 2.0, 0))

# ---------------- LIGHTING ----------------
func b_light_column(p: Node3D, col: Color) -> void:
	cyl(p, 0.14, 0.05, Vector3(0, 0.025, 0), black())
	cyl(p, 0.045, 2.1, Vector3(0, 1.1, 0), Mats.glow(col, 3.5), Vector3.ZERO, -1.0, 16)
	cyl(p, 0.06, 0.04, Vector3(0, 2.17, 0), black())
	omni(p, col, 2.5, 5.0, Vector3(0, 1.2, 0))

func b_floor_strip(p: Node3D, col: Color) -> void:
	box(p, Vector3(2.0, 0.015, 0.04), Vector3(0, 0.008, 0), Mats.glow(col, 4.0))
	omni(p, col, 0.8, 2.5, Vector3(0, 0.2, 0))

func b_spot_stand(p: Node3D) -> void:
	for i in 3:
		var leg := node(p, Vector3(0, 0.6, 0), Vector3(0, i * 120.0, 0))
		cyl(leg, 0.012, 0.7, Vector3(0, -0.3, 0.14), black(), Vector3(24, 0, 0))
	cyl(p, 0.015, 1.3, Vector3(0, 1.25, 0), black())
	var hd := node(p, Vector3(0, 1.9, 0), Vector3(30, 0, 0))
	cyl(hd, 0.07, 0.22, Vector3.ZERO, black(), Vector3(90, 0, 0), 0.1)
	cyl(hd, 0.09, 0.01, Vector3(0, 0, 0.112), Mats.glow(Color(1.0, 0.9, 0.75), 6.0), Vector3(90, 0, 0))
	var sl := SpotLight3D.new()
	sl.rotation_degrees = Vector3(0, 180, 0); sl.position = Vector3(0, 0, 0.13)
	sl.light_color = Color(1.0, 0.9, 0.75); sl.light_energy = 8.0; sl.spot_range = 8.0; sl.spot_angle = 30.0
	sl.shadow_enabled = true
	hd.add_child(sl)

func b_ring_light(p: Node3D, col: Color) -> void:
	for i in 3:
		var a := TAU * i / 3.0
		cyl(p, 0.003, 0.35, Vector3(cos(a) * 0.8, -0.175, sin(a) * 0.8), black())
	tor(p, 0.77, 0.83, Vector3(0, -0.36, 0), Mats.glow(col, 5.0)).scale = Vector3(1, 0.5, 1)
	omni(p, col, 3.0, 6.0, Vector3(0, -0.5, 0))

func b_star_projector(p: Node3D) -> void:
	cyl(p, 0.01, 0.3, Vector3(0, -0.15, 0), black())
	sph(p, 0.12, Vector3(0, -0.4, 0), black(), 24)
	var rng := RandomNumberGenerator.new(); rng.seed = 13
	for i in 40:
		var d := Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5).normalized()
		sph(p, 0.006, Vector3(0, -0.4, 0) + d * 0.12, Mats.glow(Color(0.7, 0.8, 1.0), 8.0), 6)
	omni(p, Color(0.4, 0.5, 1.0), 1.5, 5.0, Vector3(0, -0.6, 0))
