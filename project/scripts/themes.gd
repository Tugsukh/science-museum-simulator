extends RefCounted
# Room scenes. Each one sets wall / floor / ceiling materials (keys from mats.gd) and the light rig.
# light: colour, energy of the ceiling spots. edge (optional): colour of a line of light along the foot of the walls.
# fill (optional): strength of a soft even light for the bright scenes.

const LIST := [
	{"id": "deep_space", "en": "Deep space", "mn": "Сансар огторгуй", "wall": "stars", "floor": "marble_dark", "ceil": "stars", "light": Color(0.86, 0.92, 1.0), "energy": 5.0, "edge": Color(0.3, 0.55, 1.0)},
	{"id": "nebula", "en": "Nebula", "mn": "Мананцар", "wall": "nebula", "floor": "terrazzo_dark", "ceil": "stars", "light": Color(0.85, 0.8, 1.0), "energy": 4.5, "edge": Color(0.65, 0.4, 1.0)},
	{"id": "milky_way", "en": "Milky Way", "mn": "Сүүн зам", "wall": "milky_way", "floor": "marble_dark", "ceil": "milky_way", "light": Color(0.9, 0.9, 1.0), "energy": 4.0, "edge": Color(0.75, 0.82, 1.0)},
	{"id": "aurora", "en": "Aurora", "mn": "Туйлын туяа", "wall": "nebula_teal", "floor": "terrazzo_dark", "ceil": "stars", "light": Color(0.7, 1.0, 0.9), "energy": 4.5, "edge": Color(0.25, 1.0, 0.7)},
	{"id": "void", "en": "Black gallery", "mn": "Хар галерей", "wall": "matte_black", "floor": "concrete_dark", "ceil": "matte_black", "light": Color(1.0, 0.9, 0.78), "energy": 6.0, "edge": Color(1.0, 0.8, 0.58)},
	{"id": "dark_sky", "en": "Dark sky", "mn": "Одот тэнгэр", "wall": "stars_dense", "floor": "carpet_dark", "ceil": "stars_dense", "light": Color(0.5, 0.6, 1.0), "energy": 1.2},
	{"id": "gobi", "en": "Gobi desert", "mn": "Говь цөл", "wall": "matte_black", "floor": "sand", "ceil": "matte_black", "light": Color(1.0, 0.78, 0.52), "energy": 7.0, "edge": Color(1.0, 0.6, 0.25), "fill": 0.25},
	{"id": "canyon", "en": "Flaming cliffs", "mn": "Баянзаг", "wall": "sandstone", "floor": "sand", "ceil": "matte_black", "light": Color(1.0, 0.72, 0.45), "energy": 6.5, "fill": 0.5},
	{"id": "deep_earth", "en": "Deep Earth cave", "mn": "Дэлхийн гүн", "wall": "rock_dark", "floor": "rock", "ceil": "rock_dark", "light": Color(0.62, 0.45, 1.0), "energy": 3.5},
	{"id": "volcano", "en": "Volcano", "mn": "Галт уул", "wall": "rock_dark", "floor": "rock", "ceil": "rock_dark", "light": Color(1.0, 0.35, 0.12), "energy": 4.5, "edge": Color(1.0, 0.25, 0.05)},
	{"id": "robotics", "en": "Robotics lab", "mn": "Роботын лаборатори", "wall": "grid_cyan", "floor": "metal_plate", "ceil": "matte_black", "light": Color(0.75, 0.95, 1.0), "energy": 5.5, "edge": Color(0.1, 0.85, 1.0)},
	{"id": "cyber", "en": "Data core", "mn": "Өгөгдлийн цөм", "wall": "grid_amber", "floor": "terrazzo_dark", "ceil": "matte_black", "light": Color(1.0, 0.8, 0.55), "energy": 4.5, "edge": Color(1.0, 0.6, 0.12)},
	{"id": "biolab", "en": "Clean lab", "mn": "Цэвэр лаборатори", "wall": "tiles_white", "floor": "tiles_white", "ceil": "white", "light": Color(0.95, 0.98, 1.0), "energy": 6.5, "fill": 1.5},
	{"id": "living", "en": "Living planet", "mn": "Амьд гараг", "wall": "forest_dark", "floor": "wood", "ceil": "matte_black", "light": Color(1.0, 0.95, 0.82), "energy": 6.0, "edge": Color(0.45, 1.0, 0.5), "fill": 0.3},
	{"id": "ocean", "en": "Deep ocean", "mn": "Далайн гүн", "wall": "deep_blue", "floor": "marble_dark", "ceil": "deep_blue", "light": Color(0.3, 0.7, 1.0), "energy": 4.5, "edge": Color(0.15, 0.6, 1.0), "fill": 0.35},
	{"id": "arctic", "en": "Arctic ice", "mn": "Хойд туйл", "wall": "ice", "floor": "ice", "ceil": "white", "light": Color(0.82, 0.93, 1.0), "energy": 6.0, "fill": 1.2},
	{"id": "machines", "en": "Machine hall", "mn": "Машины танхим", "wall": "matte_black", "floor": "concrete", "ceil": "matte_black", "light": Color(1.0, 0.82, 0.6), "energy": 6.5, "edge": Color(1.0, 0.5, 0.12)},
	{"id": "body", "en": "Human body", "mn": "Хүний бие", "wall": "oxblood", "floor": "wood_dark", "ceil": "matte_black", "light": Color(1.0, 0.85, 0.8), "energy": 5.5, "edge": Color(1.0, 0.3, 0.38), "fill": 0.3},
	{"id": "wood_gallery", "en": "Warm gallery", "mn": "Дулаан галерей", "wall": "matte_black", "floor": "wood", "ceil": "matte_black", "light": Color(1.0, 0.88, 0.72), "energy": 6.5, "edge": Color(1.0, 0.8, 0.58)},
	{"id": "granite_hall", "en": "Granite hall", "mn": "Боржин танхим", "wall": "black_gloss", "floor": "granite", "ceil": "matte_black", "light": Color(0.95, 0.95, 1.0), "energy": 5.5, "edge": Color(0.9, 0.93, 1.0)},
	{"id": "terrazzo_gallery", "en": "Terrazzo gallery", "mn": "Терраццо галерей", "wall": "plaster", "floor": "terrazzo", "ceil": "white", "light": Color(1.0, 0.96, 0.9), "energy": 5.5, "fill": 1.0},
	{"id": "marble_hall", "en": "Marble hall", "mn": "Гантиг танхим", "wall": "matte_black", "floor": "marble", "ceil": "matte_black", "light": Color(1.0, 0.93, 0.82), "energy": 6.0, "edge": Color(1.0, 0.85, 0.6)},
	{"id": "walnut_room", "en": "Walnut room", "mn": "Хушган өрөө", "wall": "walnut", "floor": "wood_dark", "ceil": "matte_black", "light": Color(1.0, 0.86, 0.68), "energy": 6.0, "edge": Color(1.0, 0.75, 0.45)},
	{"id": "workshop", "en": "Concrete workshop", "mn": "Бетон урлан", "wall": "concrete_wall", "floor": "rubber", "ceil": "concrete_wall_dark", "light": Color(0.95, 0.97, 1.0), "energy": 6.0, "fill": 0.6},
	{"id": "original", "en": "Original building", "mn": "Анхны барилга", "wall": "plaster", "floor": "wood", "ceil": "white", "light": Color(1.0, 0.96, 0.9), "energy": 5.0, "fill": 1.2},
]

static func by_id(id: String) -> Dictionary:
	for t in LIST:
		if t["id"] == id: return t
	return LIST[0]

static func index_of(id: String) -> int:
	for i in LIST.size():
		if LIST[i]["id"] == id: return i
	return 0
