extends Node3D
# Builds the floor from plan.gd: walls (each side tagged with its room), floors, ceilings,
# windows, stairs, the lift machine platform, the rooftop terrace, lights and collision.

const Plan = preload("res://scripts/plan.gd")
const Mats = preload("res://scripts/mats.gd")

var surf := {}        # room -> {"wall": [[MeshInstance3D, surface]], "floor": [mi], "ceil": [mi]}
var lights := {}      # room -> [SpotLight3D]
var fixtures := {}    # room -> [MeshInstance3D]
var fills := {}       # room -> [OmniLight3D] soft fill light, only used by the bright scenes
var body: StaticBody3D
var roof: Array = []  # roof slab (hidden together with the ceilings for the map view)
var cuts_x: Array = []
var cuts_y: Array = []

func build() -> void:
	body = StaticBody3D.new()
	body.name = "World"
	add_child(body)
	for id in Plan.ROOM_ORDER:
		surf[id] = {"wall": [], "floor": [], "ceil": [], "edge": []}
		lights[id] = []
		fixtures[id] = []
		fills[id] = []
		var r: Dictionary = Plan.ROOMS[id]
		for rc in r["rects"] + r.get("void", []):
			for v in [rc[0], rc[2]]:
				if not cuts_x.has(float(v)): cuts_x.append(float(v))
			for v in [rc[1], rc[3]]:
				if not cuts_y.has(float(v)): cuts_y.append(float(v))
	cuts_x.sort(); cuts_y.sort()
	_walls()
	_floors_ceilings()
	_fixed()
	_terrace()

# ---------------- walls ----------------
func _walls() -> void:
	var O: Dictionary = Plan.OPENINGS
	add_wall(120, 120, 1720, 120, Plan.T_OUT, Plan.DEEP, Plan.H, O["N"])
	add_wall(120, 1210, 1720, 1210, Plan.T_OUT, Plan.DEEP, Plan.H, O["S"])
	add_wall(120, 120, 120, 1210, Plan.T_OUT, Plan.DEEP, Plan.H, O["W"])
	add_wall(1720, 120, 1720, 1210, Plan.T_OUT, Plan.DEEP, Plan.H, O["E"])
	for w in Plan.WALLS:
		var top: float = w[5] if w.size() > 5 else Plan.H
		add_wall(w[0], w[1], w[2], w[3], Plan.T_IN, w[4], top)
	for l in Plan.LINTELS:
		add_wall(l[0], l[1], l[2], l[3], Plan.T_IN, Plan.DOOR_H, Plan.H, [], false)
	for c in Plan.COLUMNS:
		var p := Plan.v3(c[0], c[1], Plan.H * 0.5)
		box_at(p, Vector3(0.5, Plan.H, 0.5), "trim", true)

func add_wall(x0: float, y0: float, x1: float, y1: float, t: float, z0: float, z1: float, openings: Array = [], extend := true) -> void:
	var horiz := is_equal_approx(y0, y1)
	var a0: float = min(x0, x1) if horiz else min(y0, y1)
	var a1: float = max(x0, x1) if horiz else max(y0, y1)
	var c: float = y0 if horiz else x0
	if extend:
		a0 -= t * 0.5 / Plan.S
		a1 += t * 0.5 / Plan.S
	var spans: Array = []
	var cur := a0
	var ops := openings.duplicate()
	ops.sort_custom(func(p, q): return p[0] < q[0])
	for o in ops:
		if o[0] > cur: spans.append([cur, o[0], z0, z1])
		if o[2] > z0: spans.append([o[0], o[1], z0, o[2]])
		if o[3] < z1: spans.append([o[0], o[1], o[3], z1])
		if o[4]: _glass(horiz, c, o[0], o[1], o[2], o[3])
		cur = o[1]
	if cur < a1: spans.append([cur, a1, z0, z1])
	var cuts: Array = cuts_x if horiz else cuts_y
	for sp in spans:
		var pts: Array = [sp[0]]
		for k in cuts:
			if k > sp[0] + 1.0 and k < sp[1] - 1.0: pts.append(k)
		pts.append(sp[1])
		for i in range(pts.size() - 1):
			_wall_piece(horiz, c, pts[i], pts[i + 1], t, sp[2], sp[3])

func _wall_piece(horiz: bool, c: float, a: float, b: float, t: float, z0: float, z1: float) -> void:
	var mid := (a + b) * 0.5
	var ln := (b - a) * Plan.S
	var hy := (z1 - z0) * 0.5
	var hx: float
	var hz: float
	var pos: Vector3
	var room_p: String
	var room_n: String
	var np: Vector3
	if horiz:
		hx = ln * 0.5; hz = t * 0.5
		pos = Vector3(Plan.m(mid), z0 + hy, Plan.m(c))
		room_p = Plan.room_at(mid, c + 22.0); room_n = Plan.room_at(mid, c - 22.0)
		np = Vector3(0, 0, 1)
	else:
		hx = t * 0.5; hz = ln * 0.5
		pos = Vector3(Plan.m(c), z0 + hy, Plan.m(mid))
		room_p = Plan.room_at(c + 22.0, mid); room_n = Plan.room_at(c - 22.0, mid)
		np = Vector3(1, 0, 0)
	var e := Vector3(hx, hy, hz)
	var bits := 0
	for k in 2:
		var room: String = room_p if k == 0 else room_n
		var n: Vector3 = np if k == 0 else -np
		var mesh := ArrayMesh.new()
		_add_surface(mesh, [_face(e, n)])
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = pos
		add_child(mi)
		var bit := room_bit(room)
		mi.layers = 1 | bit
		bits |= bit
		if room == "" or z1 <= 0.0:
			mi.material_override = Mats.get_mat("exterior")
			continue
		surf[room]["wall"].append([mi, 0])
		# line of light along the foot of the wall (shown by the scenes that ask for it)
		var inside := Vector3(pos.x, 0, pos.z) + n * 0.25
		if z0 <= 0.0 and z1 >= 0.5 and room != "passage" and Plan.floor_at(inside.x / Plan.S + 120.0, inside.z / Plan.S + 120.0):
			var sm := BoxMesh.new()
			sm.size = Vector3(ln, 0.018, 0.01) if horiz else Vector3(0.01, 0.018, ln)
			var strip := MeshInstance3D.new()
			strip.mesh = sm
			strip.position = Vector3(pos.x, 0.04, pos.z) + n * (t * 0.5 + 0.005)
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			strip.visible = false
			add_child(strip)
			surf[room]["edge"].append(strip)
	var rest: Array = [_face(e, Vector3.UP), _face(e, Vector3.DOWN)]
	var side := Vector3(1, 0, 0) if horiz else Vector3(0, 0, 1)
	rest.append(_face(e, side)); rest.append(_face(e, -side))
	var rmesh := ArrayMesh.new()
	_add_surface(rmesh, rest)
	var rmi := MeshInstance3D.new()
	rmi.mesh = rmesh
	rmi.position = pos
	rmi.material_override = Mats.get_mat("trim")
	rmi.layers = 1 | bits
	add_child(rmi)
	_collide(pos, e * 2.0)

# Every room has its own light layer: its ceiling lights only light its own walls, floor and exhibits,
# so the colour of one room never shines through a wall into the next one.
static func room_bit(room: String) -> int:
	var i := Plan.ROOM_ORDER.find(room)
	return 0 if i < 0 else 1 << (i + 1)

func bits_at(pos: Vector3, size: Vector3) -> int:
	var bts := 0
	for dx in [-0.49, 0.0, 0.49]:
		for dz in [-0.49, 0.0, 0.49]:
			bts |= room_bit(Plan.room_at_world(pos + Vector3(size.x * dx, 0, size.z * dz)))
	return bts

func _face(e: Vector3, n: Vector3) -> Array:
	# one face of a box with half-extents e, facing n
	var u: Vector3
	var v: Vector3
	if abs(n.x) > 0.5: u = Vector3(0, 0, 1); v = Vector3(0, 1, 0)
	elif abs(n.y) > 0.5: u = Vector3(1, 0, 0); v = Vector3(0, 0, 1)
	else: u = Vector3(1, 0, 0); v = Vector3(0, 1, 0)
	var c := n * e
	var du := u * e
	var dv := v * e
	return [c - du - dv, c + du - dv, c + du + dv, c - du + dv, n]

func _add_surface(mesh: ArrayMesh, quads: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in quads:
		var a: Vector3 = q[0]; var b: Vector3 = q[1]; var c: Vector3 = q[2]; var d: Vector3 = q[3]; var n: Vector3 = q[4]
		if (b - a).cross(c - a).dot(n) > 0.0:   # Godot front faces are clockwise
			var tmp := b; b = d; d = tmp
		for p in [a, b, c, a, c, d]:
			st.set_normal(n)
			st.set_uv(Vector2(p.x + p.z, p.y + p.z * 0.5))
			st.add_vertex(p)
	st.generate_tangents()
	st.commit(mesh)

func _glass(horiz: bool, c: float, a: float, b: float, z0: float, z1: float) -> void:
	var size := Vector3((b - a) * Plan.S, z1 - z0, 0.02) if horiz else Vector3(0.02, z1 - z0, (b - a) * Plan.S)
	var pos := Vector3(Plan.m((a + b) * 0.5), (z0 + z1) * 0.5, Plan.m(c)) if horiz else Vector3(Plan.m(c), (z0 + z1) * 0.5, Plan.m((a + b) * 0.5))
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm; mi.position = pos
	mi.material_override = Mats.glass(Color(0.75, 0.88, 1.0), 0.1)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = 1 | bits_at(pos, Vector3(0.6, 0, 0.6))
	add_child(mi)
	# frame
	var fs := Vector3(size.x + 0.06, 0.06, 0.1) if horiz else Vector3(0.1, 0.06, size.z + 0.06)
	for yy in [z0, z1]:
		box_at(Vector3(pos.x, yy, pos.z), fs, "black_metal", false)
	_collide(pos, Vector3(max(size.x, 0.2), size.y, max(size.z, 0.2)))

# ---------------- floors, ceilings, lights ----------------
func _floors_ceilings() -> void:
	for id in Plan.ROOM_ORDER:
		var r: Dictionary = Plan.ROOMS[id]
		for rc in r["rects"]:
			surf[id]["floor"].append(_plane(rc, 0.0, false, id))
			surf[id]["ceil"].append(_plane(rc, Plan.H, true, id))
			_room_lights(id, rc)
		for rc in r.get("void", []):
			surf[id]["ceil"].append(_plane(rc, Plan.H, true, id))
			_room_lights(id, rc)
	# floor slab (with the stair opening) and roof slab
	for rc in [[120, 120, 1720, 134], [120, 134, 134, 450], [484, 134, 1720, 450], [120, 450, 1720, 1210]]:
		pbox(rc[0], rc[1], rc[2], rc[3], -0.25, -0.004, "exterior", true)
	roof.append(pbox(106, 106, 1734, 1224, Plan.H + 0.004, Plan.H + 0.3, "exterior", true))

# map view: take the lid off the building (roof, ceilings and light fittings)
func show_roof(on: bool) -> void:
	for n in roof: n.visible = on
	for id in surf:
		for c in surf[id]["ceil"]: c.visible = on
		for fx in fixtures[id]: fx.visible = on

func _plane(rc: Array, h: float, flip: bool, room: String) -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = Vector2((rc[2] - rc[0]) * Plan.S, (rc[3] - rc[1]) * Plan.S)
	pm.flip_faces = flip
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.position = Plan.v3((rc[0] + rc[2]) * 0.5, (rc[1] + rc[3]) * 0.5, h)
	mi.layers = 1 | room_bit(room)
	add_child(mi)
	return mi

func _room_lights(id: String, rc: Array) -> void:
	var w: float = (rc[2] - rc[0]) * Plan.S
	var d: float = (rc[3] - rc[1]) * Plan.S
	var nx: int = max(1, int(round(w / 2.3)))
	var nz: int = max(1, int(round(d / 2.3)))
	var disc := CylinderMesh.new()
	disc.top_radius = 0.06; disc.bottom_radius = 0.075; disc.height = 0.03
	for i in nx:
		for j in nz:
			var p := Vector3(Plan.m(rc[0]) + w * (i + 0.5) / nx, Plan.H - 0.02, Plan.m(rc[1]) + d * (j + 0.5) / nz)
			var sl := SpotLight3D.new()
			sl.position = p
			sl.rotation_degrees = Vector3(-90, 0, 0)
			sl.spot_range = 6.5
			sl.spot_angle = 52.0
			sl.spot_angle_attenuation = 1.3
			sl.spot_attenuation = 1.2
			sl.shadow_enabled = false
			sl.shadow_blur = 1.5
			sl.light_size = 0.1                 # soft-edged shadows that widen with distance, as from a real lamp
			sl.light_specular = 0.6
			sl.light_cull_mask = room_bit(id)
			sl.light_indirect_energy = 0.0      # only the lights that cast shadows feed the bounce light (see main.gd)
			sl.light_volumetric_fog_energy = 0.0
			add_child(sl)
			lights[id].append(sl)
			var fx := MeshInstance3D.new()
			fx.mesh = disc
			fx.position = p + Vector3(0, 0.005, 0)
			fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(fx)
			fixtures[id].append(fx)
	# soft, shadowless fill for the scenes that should feel evenly lit (clean lab, arctic, original building)
	var fx_n: int = max(1, int(round(w / 4.5)))
	var fz_n: int = max(1, int(round(d / 4.5)))
	for i in fx_n:
		for j in fz_n:
			var ol := OmniLight3D.new()
			ol.position = Vector3(Plan.m(rc[0]) + w * (i + 0.5) / fx_n, 1.7, Plan.m(rc[1]) + d * (j + 0.5) / fz_n)
			ol.omni_range = 6.0
			ol.omni_attenuation = 0.6
			ol.light_specular = 0.0
			ol.light_cull_mask = room_bit(id)
			ol.light_indirect_energy = 0.0
			ol.light_volumetric_fog_energy = 0.0
			ol.visible = false
			add_child(ol)
			fills[id].append(ol)

# ---------------- generic helpers ----------------
func _collide(pos: Vector3, size: Vector3, rot := Vector3.ZERO) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = size
	cs.shape = bs; cs.position = pos; cs.rotation = rot
	body.add_child(cs)

func box_at(pos: Vector3, size: Vector3, mat: String, collide: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm; mi.position = pos
	mi.material_override = Mats.get_mat(mat)
	mi.layers = 1 | bits_at(pos, size)
	add_child(mi)
	if collide: _collide(pos, size)
	return mi

func pbox(x0: float, y0: float, x1: float, y1: float, z0: float, z1: float, mat: String, collide := true) -> MeshInstance3D:
	# box given in plan pixels and heights in metres
	var size := Vector3(abs(x1 - x0) * Plan.S, z1 - z0, abs(y1 - y0) * Plan.S)
	return box_at(Plan.v3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), size, mat, collide)

func ramp_x(x0: float, x1: float, y0: float, y1: float, h0: float, h1: float) -> void:
	# invisible walking ramp running along plan x from (x0,h0) to (x1,h1)
	var dx := (x1 - x0) * Plan.S
	var rise := h1 - h0
	var ang := atan2(rise * signf(dx), abs(dx))
	var n := Vector3(-sin(ang), cos(ang), 0)
	var mid := Plan.v3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (h0 + h1) * 0.5) - n * 0.1
	_collide(mid, Vector3(sqrt(dx * dx + rise * rise), 0.2, abs(y1 - y0) * Plan.S), Vector3(0, 0, ang))

func ramp_y(y0: float, y1: float, x0: float, x1: float, h0: float, h1: float) -> void:
	var dz := (y1 - y0) * Plan.S
	var rise := h1 - h0
	var ang := atan2(-rise * signf(dz), abs(dz))
	var n := Vector3(0, cos(ang), sin(ang))
	var mid := Plan.v3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (h0 + h1) * 0.5) - n * 0.1
	_collide(mid, Vector3(abs(x1 - x0) * Plan.S, 0.2, sqrt(dz * dz + rise * rise)), Vector3(ang, 0, 0))

# ---------------- fixed structure (same as blockout v5) ----------------
func _fixed() -> void:
	var RISE := 0.17
	var N := 9
	var TREAD := 26.0
	var HX0 := 134.0; var HY0 := 134.0; var HX1 := 484.0; var HY1 := 450.0
	var ZL := -RISE * N
	var YM := (HY0 + HY1) * 0.5
	pbox(HX0, HY0, 250, HY1, ZL - 0.2, ZL, "granite")
	for i in N:
		var z := ZL + RISE * (i + 1)
		pbox(250 + i * TREAD, HY0, 250 + (i + 1) * TREAD, YM - 4, z - 0.22, z, "granite", i == N - 1)
		var z2 := ZL - RISE * i
		pbox(250 + i * TREAD, YM + 4, 250 + (i + 1) * TREAD, HY1, z2 - 0.22 - RISE, z2 - RISE, "granite", false)
	ramp_x(250 - TREAD, 250 + (N - 1) * TREAD, HY0, YM - 4, ZL, 0.0)
	ramp_x(250, 250 + N * TREAD, YM + 4, HY1, ZL, ZL - RISE * N)
	pbox(HX0, HY0, HX1, HY1, ZL - RISE * (N + 1) - 0.25, ZL - RISE * (N + 1) - 0.2, "granite")
	pbox(250, YM - 4, HX1, YM + 4, ZL - 0.2, 0.0, "trim")            # spine wall between the two flights
	for z in [0.5, 0.95]:
		pbox(HX1, YM - 4, HX1 + 4, HY1, z, z + 0.05, "rail_white", false)
		pbox(250, YM - 4, HX1, YM + 4, z, z + 0.05, "rail_white", false)
	for p in [[HX1, HY1 - 4], [HX1, 370], [HX1, YM - 4], [400, YM - 2], [320, YM - 2], [250, YM - 2]]:
		pbox(p[0], p[1], p[0] + 4, p[1] + 4, 0, 1.0, "rail_white", false)
	_collide(Plan.v3(HX1 + 2, (YM + HY1) * 0.5, 0.55), Vector3(0.08, 1.1, (HY1 - YM) * Plan.S))
	_collide(Plan.v3((250 + HX1) * 0.5, YM, 0.55), Vector3((HX1 - 250) * Plan.S, 1.1, 0.1))
	# gym-like room: lift machine platform, machine, railings, steps
	pbox(300, 463, 512, 640, 0, 1.2, "concrete")
	pbox(350, 490, 480, 600, 1.2, 1.55, "machine_grey")
	pbox(385, 510, 440, 570, 1.55, 2.0, "machine_grey")
	pbox(440, 515, 470, 565, 1.55, 2.15, "yellow")
	for z in [1.7, 2.2]:
		pbox(300, 636, 512, 640, z, z + 0.05, "steel_blue", false)
		pbox(300, 520, 304, 640, z, z + 0.05, "steel_blue", false)
	for p in [[300, 636], [370, 636], [440, 636], [508, 636], [300, 550], [300, 520]]:
		pbox(p[0], p[1], p[0] + 4, p[1] + 4, 1.2, 2.2, "steel_blue", false)
	_collide(Plan.v3(406, 638, 1.75), Vector3(212 * Plan.S, 1.1, 0.08))
	_collide(Plan.v3(302, 580, 1.75), Vector3(0.08, 1.1, 120 * Plan.S))
	for i in 5:
		pbox(245, 640 - (i + 1) * 24, 298, 640 - i * 24, 0.24 * i + 0.14, 0.24 * i + 0.24, "steel_blue", false)
	ramp_y(640, 520, 245, 298, 0.0, 1.2)
	pbox(245, 463, 300, 520, 1.1, 1.2, "steel_blue")
	pbox(380, 640, 410, 654, 0.3, 1.0, "steel_blue"); pbox(418, 640, 448, 654, 0.3, 1.0, "steel_blue")
	pbox(320, 640, 362, 672, 0, 0.6, "duct"); pbox(460, 640, 505, 680, 0, 0.9, "duct")
	pbox(505, 700, 516, 740, 1.3, 1.9, "duct", false)
	# storage room ceiling duct
	pbox(940, 128, 1215, 230, 3.08, 3.43, "duct", false)
	# five steps up to the rooftop door
	for i in 5:
		pbox(621, 1060 + i * 26, 684, 1196, 0, 0.17 * (i + 1), "granite", false)
	ramp_y(1034, 1164, 621, 684, 0.0, 0.85)
	_collide(Plan.v3(652, 1195, 0.425), Vector3(63 * Plan.S, 0.85, 62 * Plan.S))

func _terrace() -> void:
	# the big open roof around the top floor, reached through the door at the top of the five steps:
	# deck, orange parapet on a dark base and a steel railing, as on the real roof
	var h := Plan.ROOF_H
	for rc in Plan.TERRACE:
		pbox(rc[0], rc[1], rc[2], rc[3], h - 0.5, h, "roof_deck")
	var t0: Array = Plan.TERRACE[0]
	var t1: Array = Plan.TERRACE[1]
	var edges := [[t0[0], t0[3], t0[2], t0[3]], [t0[0], t0[1], t0[0], t0[3]], [t0[2], t1[1], t0[2], t0[3]], [t1[0], t1[1], t0[2], t1[1]], [t0[0], t0[1], 109.0, t0[1]]]
	for e in edges:
		var a := Plan.v3(e[0], e[1], h)
		var c := Plan.v3(e[2], e[3], h)
		var ln := a.distance_to(c)
		var mid := (a + c) * 0.5
		var along_x: bool = absf(c.x - a.x) > absf(c.z - a.z)
		var sz := Vector3(ln + 0.3, 0.7, 0.3) if along_x else Vector3(0.3, 0.7, ln + 0.3)
		box_at(mid + Vector3(0, 0.41, 0), Vector3(sz.x, 0.58, sz.z), "parapet_orange", false)
		box_at(mid + Vector3(0, 0.06, 0), Vector3(sz.x + 0.04, 0.12, sz.z + 0.04), "concrete_dark", false)
		box_at(mid + Vector3(0, 0.72, 0), Vector3(sz.x + 0.06, 0.04, sz.z + 0.06), "duct", false)
		_collide(mid + Vector3(0, 0.75, 0), Vector3(sz.x, 1.5, sz.z))
		for k in 3:
			var rs := Vector3(ln, 0.025, 0.025) if along_x else Vector3(0.025, 0.025, ln)
			box_at(mid + Vector3(0, 0.86 + k * 0.14, 0), rs, "duct", false)
		var n := int(ln / 1.6) + 1
		for i in n + 1:
			var pp := a.lerp(c, float(i) / n)
			box_at(pp + Vector3(0, 0.95, 0), Vector3(0.045, 0.44, 0.045), "duct", false)
