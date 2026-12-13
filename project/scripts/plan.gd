extends RefCounted
# Floor plan data. Coordinates are the same plan pixels as blockout/blockout_v5.py
# (building outline x 120..1720, y 120..1210, y grows to the south).
# Godot: X = east, Z = south, Y = up. Change S when a real wall is measured.

const S := 0.0135     # metres per plan pixel (measured from the video, see plan/SIZE_MEASUREMENT.md; about +-12 %)
const H := 3.5        # ceiling height (from the video)
const ROOF_H := 0.85  # the roof terrace lies this much above the floor inside (five steps up to the door)
# open roof terrace around the top floor: south part and east strip, plan pixels [x0, y0, x1, y1]
const TERRACE := [[-100.0, 1221.0, 2300.0, 2500.0], [1731.0, 120.0, 2300.0, 1221.0]]
const DOME := [1180.0, 1865.0, 7.0]      # planetarium: centre x, centre y (plan pixels), radius (metres)
const T_OUT := 0.30
const T_IN := 0.12
const DEEP := -3.6    # outer walls continue down around the stairwell

static func m(v: float) -> float:
	return (v - 120.0) * S

static func v3(x: float, y: float, h: float = 0.0) -> Vector3:
	return Vector3(m(x), h, m(y))

# rects: floor + ceiling + lookup. void: ceiling + lookup only (stair opening).
const ROOMS := {
	"stairs": {"en": "Arrival stairs", "mn": "Угтах шат", "rects": [[484, 134, 712, 457]], "void": [[134, 134, 484, 457]], "theme": "deep_space"},
	"corridor": {"en": "Timeline hall", "mn": "Он цагийн хонгил", "rects": [[518, 457, 712, 870], [518, 870, 690, 950], [518, 950, 615, 1196]], "theme": "nebula"},
	"bay": {"en": "Dinosaurs of the Gobi", "mn": "Говийн үлэг гүрвэл", "rects": [[712, 293, 1228, 690]], "theme": "gobi"},
	"storage": {"en": "Deep Earth", "mn": "Дэлхийн гүн", "rects": [[712, 134, 1228, 293]], "theme": "deep_earth"},
	"ceo": {"en": "Robotics and AI lab", "mn": "Робот ба хиймэл оюун", "rects": [[1228, 134, 1440, 690]], "theme": "robotics"},
	"breakroom": {"en": "Life lab", "mn": "Амьдралын лаборатори", "rects": [[1530, 134, 1706, 410], [1440, 410, 1706, 690]], "theme": "biolab"},
	"office": {"en": "Living Planet hall", "mn": "Амьд гараг танхим", "rects": [[712, 690, 1706, 870], [690, 870, 1706, 1196]], "theme": "deep_space"},
	"gym": {"en": "Machines and Forces", "mn": "Машин ба хүч", "rects": [[134, 457, 518, 940]], "theme": "machines"},
	"conf": {"en": "Dark sky room", "mn": "Одот тэнгэрийн өрөө", "rects": [[134, 940, 518, 1196]], "theme": "dark_sky"},
	"passage": {"en": "Climb to the sky", "mn": "Тэнгэр өөд", "rects": [[615, 950, 690, 1196]], "theme": "ocean"},
}
const ROOM_ORDER := ["stairs", "corridor", "bay", "storage", "ceo", "breakroom", "office", "gym", "conf", "passage"]

# interior walls: [x0, y0, x1, y1, z0]
const WALLS := [
	[134, 457, 484, 457, DEEP], [484, 457, 570, 457, 0.0],
	[712, 120, 712, 690, 0.0],
	[518, 457, 518, 790, 0.0], [518, 890, 518, 1000, 0.0], [518, 1090, 518, 1210, 0.0],
	[120, 940, 518, 940, 0.0],
	[690, 870, 690, 1210, 0.0],
	[615, 950, 615, 1210, 0.0],
	[1440, 120, 1440, 690, 0.0],
	[1530, 120, 1530, 410, 0.0], [1440, 410, 1530, 410, 0.0],
	[712, 293, 934, 293, 0.0], [1066, 293, 1228, 293, 0.0],
	[1228, 120, 1228, 690, 0.0],
	[1228, 690, 1275, 690, 0.0], [1390, 690, 1440, 690, 0.0],
	[1440, 690, 1545, 690, 0.0],
	[484, 134, 484, 450, DEEP, -0.15],          # under the landing edge, below floor only
]
# pieces of wall above door openings (from 2.15 m up)
const LINTELS := [
	[570, 457, 712, 457], [518, 790, 518, 890], [518, 1000, 518, 1090],
	[934, 293, 1066, 293], [1275, 690, 1390, 690], [1545, 690, 1706, 690],
]
const DOOR_H := 2.3
# outer wall openings: side -> [from, to, sill, head, has_glass]
const OPENINGS := {
	"N": [[520, 610, 0.9, 2.75, true], [880, 980, 0.9, 2.75, true], [1290, 1380, 0.9, 2.75, true], [1590, 1680, 0.9, 2.75, true]],
	"S": [[621, 684, 0.85, 3.1, false], [790, 900, 0.9, 2.75, true], [990, 1100, 0.9, 2.75, true], [1190, 1300, 0.9, 2.75, true], [1390, 1500, 0.9, 2.75, true], [1580, 1680, 0.9, 2.75, true]],
	"W": [[250, 340, -0.6, 1.0, true], [650, 760, 0.9, 2.75, true], [1030, 1130, 0.9, 2.75, true]],
	"E": [[820, 930, 0.9, 2.75, true], [1010, 1120, 0.9, 2.75, true]],
}
const COLUMNS := [[682, 672], [1230, 672], [1700, 695]]
const START := [590.0, 415.0, 0.0]   # player start: plan x, plan y, yaw degrees

static func room_at(x: float, y: float) -> String:
	for id in ROOM_ORDER:
		var r: Dictionary = ROOMS[id]
		for rc in r["rects"] + r.get("void", []):
			if x >= rc[0] and x <= rc[2] and y >= rc[1] and y <= rc[3]:
				return id
	return ""

# true where a room has a walkable floor at the main level (not over the stair opening)
static func floor_at(x: float, y: float) -> bool:
	for id in ROOM_ORDER:
		for rc in ROOMS[id]["rects"]:
			if x >= rc[0] and x <= rc[2] and y >= rc[1] and y <= rc[3]:
				return true
	return false

static func room_at_world(p: Vector3) -> String:
	return room_at(p.x / S + 120.0, p.z / S + 120.0)
