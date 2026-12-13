extends "res://scripts/exhibits.gd"
# =====================================================================================
# VERSION 2 EXHIBITS, part A: helpers and the first physics pieces.
# Detailed, real-size exhibits. Each has its own slanted panel with a short explanation
# in Mongolian and English, so the plain name plaque is left out for them.
# Rows: id, category, English, Mongolian, builder, argument, mount, radius, height, footprint [x, z]
# =====================================================================================
const Fx = preload("res://scripts/fx.gd")

const V2A := [
	["cloud_chamber", "physics", "Cloud chamber (particle trails)", "Манан камер (бөөмсийн мөр)", "cloud_chamber", null, "floor", 0.65, 1.1, [1.26, 1.46]],
	["quantum_levitation", "physics", "Quantum locking: superconductor track", "Квант хөөрөлт: хэт дамжуулагч", "quantum_levitation", null, "floor", 0.65, 1.2, [2.06, 1.26]],
	["tornado", "physics", "Tornado vortex", "Хуй салхи", "tornado", null, "floor", 0.75, 2.5, [1.46, 1.7]],
	["wind_tunnel", "physics", "Wind tunnel", "Салхины хонгил", "wind_tunnel", null, "floor", 0.55, 1.65, [2.5, 1.05]],
	["terrella", "physics", "Aurora in a jar (terrella)", "Туйлын туяа (террелла)", "terrella", null, "floor", 0.55, 1.6, [1.06, 1.14]],
	["ferrofluid", "physics", "Ferrofluid", "Соронзон шингэн", "ferrofluid", null, "floor", 0.45, 1.45, [0.86, 1.04]],
]

func _init() -> void:
	if catalog.is_empty(): super()
	var e := entry("tesla_coil")
	if not e.is_empty():
		e[2] = "Tesla coil in a Faraday cage"; e[3] = "Теслагийн ороомог (тортой)"
		e[7] = 0.95; e[8] = 2.5
		if e.size() < 10: e.append([1.84, 2.04])
		no_plaque["tesla_coil"] = true
	add_rows(V2A)

func add_rows(rows: Array) -> void:
	var out: Array = []
	for row in rows:
		out.append(row.duplicate())
		no_plaque[row[4]] = true
	catalog = out + catalog

func fxn(n: Node3D, mode: String, speed := 1.0, phase := 0.0) -> Node3D:
	n.set_script(Fx)
	n.set("mode", mode); n.set("speed", speed); n.set("phase", phase)
	return n

func mmi(p: Node3D, mesh: Mesh, mat: Material, xf: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm; mi.material_override = mat
	p.add_child(mi)
	return mi

func bxm(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new(); b.size = size
	return b

func cym(r: float, h: float, r_top := -1.0, segs := 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r; c.top_radius = r if r_top < 0.0 else r_top; c.height = h; c.radial_segments = segs; c.rings = 1
	return c

func spm(r: float, segs := 12) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = segs; s.rings = maxi(4, segs / 2)
	return s

func mist(col: Color, alpha: float) -> StandardMaterial3D:
	var key := "mist:%s:%.3f" % [col.to_html(), alpha]
	if Mats.cache.has(key): return Mats.cache[key]
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(col.r, col.g, col.b, alpha)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	Mats.cache[key] = mt
	return mt

func steel() -> Material: return Mats.solid(Color(0.55, 0.56, 0.58), 0.32, 0.9)
func dark() -> Material: return Mats.solid(Color(0.045, 0.047, 0.055), 0.45, 0.3)
func paint(c: Color) -> Material: return Mats.solid(c, 0.4, 0.1)
func clear() -> Material: return Mats.glass(Color(0.86, 0.93, 1.0), 0.07)

# basis whose +Y axis points along y
func aim(y: Vector3) -> Basis:
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))

# a round bar from a to b
func rod(p: Node3D, a: Vector3, b: Vector3, r: float, mat: Material, segs := 8) -> MeshInstance3D:
	var d := b - a
	var mi := M(p, cym(r, d.length(), -1.0, segs), mat, (a + b) * 0.5)
	if d.length() > 0.0001: mi.basis = aim(d.normalized())
	return mi

func ring(p: Node3D, r: float, thick: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new(); t.inner_radius = r - thick; t.outer_radius = r + thick; t.rings = 48; t.ring_segments = 6
	return M(p, t, mat, pos, rot)

# open slice of a cone (no caps), for mist columns
func slice(p: Node3D, r0: float, r1: float, h: float, pos: Vector3, mat: Material) -> void:
	var c := cym(r0, h, r1, 20)
	c.cap_top = false; c.cap_bottom = false
	M(p, c, mat, pos)

# surface of revolution from a profile of (radius, height) points
func lathe(p: Node3D, prof: PackedVector2Array, mat: Material, segs := 48) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in prof.size() - 1:
		var a := prof[i]
		var b := prof[i + 1]
		for k in segs:
			var t0 := TAU * k / segs
			var t1 := TAU * (k + 1) / segs
			var p00 := Vector3(cos(t0) * a.x, a.y, sin(t0) * a.x)
			var p01 := Vector3(cos(t1) * a.x, a.y, sin(t1) * a.x)
			var p10 := Vector3(cos(t0) * b.x, b.y, sin(t0) * b.x)
			var p11 := Vector3(cos(t1) * b.x, b.y, sin(t1) * b.x)
			for v: Vector3 in [p00, p10, p11, p00, p11, p01]: st.add_vertex(v)
	st.generate_normals()
	return M(p, st.commit(), mat)

# prism from a convex outline in the XY plane, depth along Z
func extrude(p: Node3D, prof: PackedVector2Array, depth: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := prof.size()
	var h := depth * 0.5
	var o := prof[0]
	for i in n:
		var a := prof[i]
		var b := prof[(i + 1) % n]
		for v: Vector3 in [Vector3(a.x, a.y, -h), Vector3(b.x, b.y, -h), Vector3(b.x, b.y, h), Vector3(a.x, a.y, -h), Vector3(b.x, b.y, h), Vector3(a.x, a.y, h)]: st.add_vertex(v)
		if i > 0 and i < n - 1:
			for v: Vector3 in [Vector3(o.x, o.y, h), Vector3(a.x, a.y, h), Vector3(b.x, b.y, h), Vector3(o.x, o.y, -h), Vector3(b.x, b.y, -h), Vector3(a.x, a.y, -h)]: st.add_vertex(v)
	st.generate_normals()
	return M(p, st.commit(), mat)

func two_sided(c: Color, rough := 0.4, metal := 0.0) -> StandardMaterial3D:
	var key := "2s:%s:%.2f:%.2f" % [c.to_html(), rough, metal]
	if Mats.cache.has(key): return Mats.cache[key]
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c; mt.roughness = rough; mt.metallic = metal
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	Mats.cache[key] = mt
	return mt

# exhibit table: dark cabinet on a recessed plinth, steel top, light line, vent and service door towards the visitor
func desk(p: Node3D, w: float, d: float, h := 0.85) -> void:
	box(p, Vector3(w - 0.08, 0.1, d - 0.08), Vector3(0, 0.05, 0), black())
	box(p, Vector3(w, h - 0.14, d), Vector3(0, 0.1 + (h - 0.14) * 0.5, 0), Mats.get_mat("walnut_dark"))
	box(p, Vector3(w + 0.03, 0.04, d + 0.03), Vector3(0, h - 0.02, 0), steel())
	box(p, Vector3(w + 0.006, 0.012, d + 0.006), Vector3(0, h - 0.075, 0), Mats.glow(Color(0.3, 0.75, 1.0), 1.4))
	for i in 5:
		box(p, Vector3(w * 0.28, 0.008, 0.004), Vector3(-w * 0.27, 0.2 + i * 0.03, d * 0.5 + 0.001), black())
	box(p, Vector3(w * 0.28, 0.34, 0.004), Vector3(w * 0.27, 0.34, d * 0.5 + 0.001), Mats.solid(Color(0.065, 0.068, 0.078), 0.4, 0.3))
	cyl(p, 0.008, 0.012, Vector3(w * 0.38, 0.36, d * 0.5 + 0.006), steel(), Vector3(90, 0, 0), -1.0, 10)

# slanted panel with the name and a short explanation in Mongolian and English. pos = middle of its lower edge.
func info(p: Node3D, pos: Vector3, mn: String, en: String, tmn: String, ten: String, post := false, w := 0.58) -> void:
	if post:
		cyl(p, 0.018, pos.y, Vector3(pos.x, pos.y * 0.5, pos.z - 0.1), black(), Vector3.ZERO, -1.0, 10)
		cyl(p, 0.13, 0.012, Vector3(pos.x, 0.006, pos.z - 0.1), black(), Vector3.ZERO, -1.0, 24)
	else:
		for s: float in [-1.0, 1.0]:
			box(p, Vector3(0.02, 0.03, 0.2), Vector3(pos.x + s * w * 0.3, pos.y + 0.06, pos.z - 0.1), black())
	var t := node(p, pos, Vector3(-38, 0, 0))
	var hh := 0.34
	box(t, Vector3(w, hh, 0.014), Vector3(0, hh * 0.5, 0), Mats.solid(Color(0.02, 0.022, 0.03), 0.8))
	box(t, Vector3(w, 0.006, 0.016), Vector3(0, hh - 0.003, 0), Mats.glow(Color(0.55, 0.8, 1.0), 1.6))
	var px := 0.00055
	var lx := -w * 0.5 + 0.02
	var l1 := label(t, mn, Vector3(lx, hh - 0.04, 0.009), 46, Color(1, 1, 1), px)
	var l2 := label(t, en, Vector3(lx, hh - 0.078, 0.009), 30, Color(0.55, 0.8, 1.0), px)
	var l3 := label(t, tmn, Vector3(lx, hh - 0.105, 0.009), 27, Color(0.92, 0.92, 0.92), px)
	var l4 := label(t, ten, Vector3(lx, hh - 0.215, 0.009), 25, Color(0.62, 0.72, 0.84), px)
	for l: Label3D in [l1, l2, l3, l4]:
		l.width = (w - 0.04) / px; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l3.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l4.vertical_alignment = VERTICAL_ALIGNMENT_TOP

func b_cloud_chamber(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	var w := 1.2
	var y := 0.8
	desk(p, w, w, y)
	var alu := steel()
	# chamber: cold plate, glass walls, frame, alcohol troughs, light bars
	box(p, Vector3(1.04, 0.03, 1.04), Vector3(0, y + 0.015, 0), alu)
	box(p, Vector3(0.96, 0.006, 0.96), Vector3(0, y + 0.033, 0), Mats.solid(Color(0.004, 0.004, 0.005), 0.25))
	box(p, Vector3(1.0, 0.24, 1.0), Vector3(0, y + 0.15, 0), clear())
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			box(p, Vector3(0.025, 0.25, 0.025), Vector3(sx * 0.5, y + 0.155, sz * 0.5), alu)
		box(p, Vector3(0.025, 0.02, 1.02), Vector3(sx * 0.5, y + 0.275, 0), alu)
		box(p, Vector3(1.02, 0.02, 0.025), Vector3(0, y + 0.275, sx * 0.5), alu)
		box(p, Vector3(0.03, 0.025, 0.9), Vector3(sx * 0.46, y + 0.25, 0), Mats.solid(Color(0.03, 0.05, 0.12), 0.3, 0.5))
		box(p, Vector3(0.9, 0.012, 0.012), Vector3(0, y + 0.06, sx * 0.47), Mats.glow(Color(0.8, 0.9, 1.0), 3.0))
	# the sensitive layer: a thin sheet of mist just above the cold plate, and the trails that appear and fade in it
	box(p, Vector3(0.95, 0.02, 0.95), Vector3(0, y + 0.05, 0), mist(Color(0.75, 0.85, 1.0), 0.05))
	var tr := fxn(node(p, Vector3(0, y + 0.05, 0)), "tracks")
	tr.set("area", Vector2(0.6, 0.6))
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	var glowm := Mats.glow(Color(0.85, 0.93, 1.0), 2.6)
	for i in 30:
		var kind := i % 5
		if kind == 0:       # alpha particle: short and thick
			box(tr, Vector3(0.011, 0.006, rng.randf_range(0.03, 0.055)), Vector3.ZERO, glowm)
		elif kind < 3:      # muon: long, thin and straight
			box(tr, Vector3(0.0035, 0.004, rng.randf_range(0.16, 0.34)), Vector3.ZERO, glowm)
		else:               # electron: thin and curly
			var pts := PackedVector3Array()
			var q := Vector3.ZERO
			var a := rng.randf() * TAU
			for k in 14:
				pts.append(q)
				a += rng.randf_range(-0.9, 0.9)
				q += Vector3(cos(a), 0, sin(a)) * 0.014
			tube(tr, pts, 0.0016, glowm, 4)
	# cooling unit read-out
	box(p, Vector3(0.22, 0.07, 0.01), Vector3(-0.32, 0.62, w * 0.5 + 0.004), black())
	label(p, "−35 °C", Vector3(-0.32, 0.62, w * 0.5 + 0.011), 40, Color(0.4, 1.0, 0.6), 0.0009)
	omni(p, Color(0.75, 0.88, 1.0), 0.5, 1.6, Vector3(0, y + 0.5, 0))
	info(p, Vector3(0, 0.66, w * 0.5 + 0.2), "Манан камер", "Cloud chamber",
		"Сансрын туяа болон байгалийн цацрагийн бөөмс хэт хөргөсөн спиртийн ууран дундуур өнгөрөхдөө цагаан мөр үлдээнэ. Урт шулуун нь мюон, богино бүдүүн нь альфа бөөм, нарийн муруй нь электрон.",
		"Cosmic rays and natural radiation leave white trails as they cross a layer of supercooled alcohol vapour. Long straight ones are muons, short thick ones alpha particles, thin curly ones electrons.")

func b_quantum_levitation(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	var w := 2.0
	var d := 1.0
	var y := 0.8
	desk(p, w, d, y)
	# oval magnet track: steel rail carrying three rows of nickel-plated neodymium magnets
	var pts := PackedVector3Array()
	var L := 0.55
	var R := 0.28
	for i in 14: pts.append(Vector3(-L + 2.0 * L * i / 14.0, 0, -R))
	for i in 12: pts.append(Vector3(L + sin(PI * i / 12.0) * R, 0, -cos(PI * i / 12.0) * R))
	for i in 14: pts.append(Vector3(L - 2.0 * L * i / 14.0, 0, R))
	for i in 12: pts.append(Vector3(-L - sin(PI * i / 12.0) * R, 0, cos(PI * i / 12.0) * R))
	var rail: Array = []
	var mags: Array = []
	var path := PackedVector3Array()
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var dir := (b - a).normalized()
		var bs := Basis(Vector3.UP, atan2(dir.x, dir.z))
		rail.append(Transform3D(bs, (a + b) * 0.5 + Vector3(0, y + 0.012, 0)))
		for k in 3:
			mags.append(Transform3D(bs, (a + b) * 0.5 + Vector3(0, y + 0.029, 0) + bs.x * ((k - 1) * 0.021)))
		path.append(a + Vector3(0, y + 0.064, 0))
	mmi(p, bxm(Vector3(0.085, 0.024, 0.09)), Mats.solid(Color(0.1, 0.1, 0.11), 0.5, 0.7), rail)
	mmi(p, bxm(Vector3(0.019, 0.01, 0.062)), chrome(), mags)
	# the superconductor puck gliding round the track, trailing cold fog
	var ybco := Mats.solid(Color(0.015, 0.015, 0.02), 0.5)
	var puck := fxn(node(p), "path", 0.45)
	puck.set("pts", path)
	cyl(puck, 0.036, 0.016, Vector3.ZERO, Mats.solid(Color(0.85, 0.9, 0.95), 0.6), Vector3.ZERO, -1.0, 24)
	cyl(puck, 0.028, 0.018, Vector3.ZERO, ybco, Vector3.ZERO, -1.0, 24)
	for k in 5:
		sph(puck, 0.022 + k * 0.006, Vector3(0, -k * 0.006, -0.03 - k * 0.035), mist(Color(0.9, 0.95, 1.0), 0.16 - k * 0.028), 10)
	# a second puck locked in mid-air, tilted, above a single magnet
	cyl(p, 0.045, 0.03, Vector3(0, y + 0.015, 0), chrome(), Vector3.ZERO, -1.0, 24)
	var lock := anim(node(p, Vector3(0, y + 0.078, 0), Vector3(22, 0, 0)), "spin", Vector3.UP, 0.8)
	cyl(lock, 0.03, 0.014, Vector3.ZERO, ybco, Vector3.ZERO, -1.0, 24)
	sph(lock, 0.05, Vector3(0, -0.012, 0), mist(Color(0.9, 0.95, 1.0), 0.08), 10)
	# liquid nitrogen flask, foam bath with fog, tongs
	var fl := node(p, Vector3(-0.8, y, -0.36))
	cyl(fl, 0.085, 0.26, Vector3(0, 0.13, 0), chrome(), Vector3.ZERO, -1.0, 24)
	cyl(fl, 0.085, 0.05, Vector3(0, 0.285, 0), chrome(), Vector3.ZERO, 0.045, 24)
	cyl(fl, 0.045, 0.05, Vector3(0, 0.335, 0), chrome(), Vector3.ZERO, -1.0, 24)
	cyl(fl, 0.05, 0.02, Vector3(0, 0.37, 0), black(), Vector3.ZERO, -1.0, 24)
	box(fl, Vector3(0.1, 0.05, 0.004), Vector3(0, 0.14, 0.085), Mats.solid(Color(0.9, 0.9, 0.9), 0.5))
	label(fl, "LN2  −196 °C", Vector3(0, 0.14, 0.088), 30, Color(0.05, 0.2, 0.6), 0.0006)
	var bath := node(p, Vector3(0.78, y, -0.37))
	box(bath, Vector3(0.24, 0.07, 0.16), Vector3(0, 0.035, 0), Mats.solid(Color(0.93, 0.94, 0.95), 0.9))
	box(bath, Vector3(0.2, 0.01, 0.12), Vector3(0, 0.068, 0), mist(Color(0.75, 0.88, 1.0), 0.55))
	for k in 4:
		sph(bath, 0.05 + k * 0.012, Vector3(-0.06 + k * 0.04, 0.09 + (k % 2) * 0.015, 0.0), mist(Color(0.92, 0.96, 1.0), 0.1), 10)
	rod(p, Vector3(0.6, y + 0.012, -0.42), Vector3(0.38, y + 0.012, -0.4), 0.004, steel())
	rod(p, Vector3(0.6, y + 0.012, -0.42), Vector3(0.38, y + 0.012, -0.435), 0.004, steel())
	for s: float in [-1.0, 1.0]:
		box(p, Vector3(w - 0.02, 0.2, 0.008), Vector3(0, y + 0.1, s * (d * 0.5 - 0.01)), clear())
		box(p, Vector3(0.008, 0.2, d - 0.02), Vector3(s * (w * 0.5 - 0.01), y + 0.1, 0), clear())
	omni(p, Color(0.8, 0.9, 1.0), 0.6, 1.8, Vector3(0, y + 0.6, 0))
	info(p, Vector3(0, 0.66, d * 0.5 + 0.2), "Квант хөөрөлт", "Quantum locking",
		"Шингэн азотоор −196 °C хүртэл хөргөсөн хэт дамжуулагч соронзон орныг өөртөө «түгжиж», соронзон зам дээгүүр үрэлтгүй хөвнө. Хазайлгасан ч, хөмөрсөн ч замаасаа салахгүй.",
		"Cooled to −196 °C with liquid nitrogen, a superconductor pins the magnetic field inside itself and glides above the magnet track without friction. Tilted or even upside down, it stays locked to the track.")

func b_tornado(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.12))
	cyl(p, 0.7, 0.42, Vector3(0, 0.21, 0), dark(), Vector3.ZERO, -1.0, 48)
	ring(p, 0.685, 0.025, Vector3(0, 0.42, 0), steel())
	cyl(p, 0.5, 0.012, Vector3(0, 0.426, 0), Mats.solid(Color(0.02, 0.02, 0.025), 0.3, 0.6), Vector3.ZERO, -1.0, 48)
	ring(p, 0.485, 0.012, Vector3(0, 0.432, 0), Mats.glow(Color(0.5, 0.8, 1.0), 2.0))
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var q := Vector3(cos(a) * 0.6, 0, sin(a) * 0.6)
		cyl(p, 0.045, 1.8, q + Vector3(0, 1.32, 0), steel(), Vector3.ZERO, -1.0, 16)
		box(p, Vector3(0.006, 1.5, 0.014), q * 0.925 + Vector3(0, 1.3, 0), black(), Vector3(0, -rad_to_deg(a), 0))   # air slot
	cyl(p, 0.7, 0.3, Vector3(0, 2.37, 0), dark(), Vector3.ZERO, -1.0, 48)
	ring(p, 0.685, 0.025, Vector3(0, 2.22, 0), steel())
	cyl(p, 0.32, 0.02, Vector3(0, 2.215, 0), black(), Vector3.ZERO, -1.0, 32)
	var fan := anim(node(p, Vector3(0, 2.2, 0)), "spin", Vector3.UP, 9.0)
	for i in 6:
		var a := TAU * i / 6.0
		box(fan, Vector3(0.26, 0.004, 0.07), Vector3(cos(a) * 0.15, 0, sin(a) * 0.15), steel(), Vector3(0, -rad_to_deg(a), 14))
	# the vortex: stacked slices of mist around a wandering centre line; the whole column turns
	var vx := anim(node(p, Vector3(0, 0.44, 0)), "spin", Vector3.UP, 2.6)
	var core := mist(Color(0.86, 0.92, 1.0), 0.2)
	var veil := mist(Color(0.8, 0.9, 1.0), 0.07)
	var sl := 24
	var hs := 1.74 / sl
	for i in sl:
		var t := float(i) / sl
		var t1 := float(i + 1) / sl
		var off := Vector3(sin(t * 7.0) * 0.07 * (0.3 + t), (t + 0.5 / sl) * 1.74, cos(t * 5.0) * 0.06 * (0.3 + t))
		var r0 := 0.035 + 0.16 * pow(t, 1.8)
		var r1 := 0.035 + 0.16 * pow(t1, 1.8)
		slice(vx, r0, r1, hs, off, core)
		slice(vx, r0 * 1.7 + 0.02, r1 * 1.7 + 0.02, hs, off, veil)
	for i in 7:
		var a := TAU * i / 7.0
		sph(vx, 0.13, Vector3(cos(a) * 0.25, 0.03, sin(a) * 0.25), mist(Color(0.85, 0.92, 1.0), 0.09), 10).scale = Vector3(1, 0.35, 1)
	omni(p, Color(0.6, 0.85, 1.0), 1.4, 2.6, Vector3(0, 0.75, 0))
	info(p, Vector3(0, 0.72, 0.95), "Хуй салхи", "Tornado",
		"Дээрх сэнс агаарыг дээш сорж, багануудын завсраар хажуу тийш үлээх агаар түүнийг эргүүлснээр манан хуй болон босно. Гараа хийж тасалж үзээрэй: хуй өөрөө дахин бүрэлдэнэ.",
		"A fan on top pulls air upwards while air blown sideways from the columns sets it spinning, and the mist rises as a vortex. Break it with your hand: it forms again by itself.", true)

func _naca(x: float) -> float:
	return 0.21 * (0.2969 * sqrt(x) - 0.126 * x - 0.3516 * x * x + 0.2843 * x * x * x - 0.1036 * pow(x, 4.0))

func b_wind_tunnel(root: Node3D) -> void:
	var p := node(root, Vector3(0.07, 0, -0.155))
	var y := 1.25      # height of the tunnel axis
	var whitep := paint(Color(0.86, 0.87, 0.88))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			box(p, Vector3(0.05, 0.92, 0.05), Vector3(sx * 1.05, 0.46, sz * 0.26), steel())
		box(p, Vector3(0.05, 0.05, 0.52), Vector3(sx * 1.05, 0.2, 0), steel())
	box(p, Vector3(2.3, 0.05, 0.62), Vector3(0, 0.945, 0), dark())
	box(p, Vector3(2.1, 0.03, 0.5), Vector3(0, 0.2, 0), dark())
	# intake with honeycomb, contraction, glass test section, diffuser, fan
	cyl(p, 0.3111, 0.5, Vector3(-1.0, y, 0), whitep, Vector3(45, 0, 90), 0.5, 4)
	box(p, Vector3(0.012, 0.69, 0.69), Vector3(-1.248, y, 0), Mats.solid(Color(0.02, 0.02, 0.025), 0.6))
	for i in 11:
		var o := -0.3 + i * 0.06
		box(p, Vector3(0.016, 0.006, 0.69), Vector3(-1.252, y + o, 0), steel())
		box(p, Vector3(0.016, 0.69, 0.006), Vector3(-1.252, y, o), steel())
	box(p, Vector3(0.9, 0.44, 0.44), Vector3(-0.3, y, 0), clear())
	box(p, Vector3(0.9, 0.012, 0.44), Vector3(-0.3, y - 0.214, 0), Mats.solid(Color(0.03, 0.03, 0.035), 0.5))
	for xx: float in [-0.75, 0.15]:
		for s: float in [-1.0, 1.0]:
			box(p, Vector3(0.03, 0.03, 0.5), Vector3(xx, y + s * 0.235, 0), steel())
			box(p, Vector3(0.03, 0.5, 0.03), Vector3(xx, y, s * 0.235), steel())
	cyl(p, 0.4, 0.6, Vector3(0.45, y, 0), whitep, Vector3(45, 0, 90), 0.3111, 4)
	cyl(p, 0.36, 0.36, Vector3(0.93, y, 0), dark(), Vector3(0, 0, 90), -1.0, 32)
	for xx: float in [-1.0, 0.45, 0.93]:
		box(p, Vector3(0.06, 0.08, 0.4), Vector3(xx, 1.01, 0), steel())
	var fan := anim(node(p, Vector3(1.08, y, 0)), "spin", Vector3.RIGHT, 14.0)
	cyl(fan, 0.06, 0.1, Vector3.ZERO, steel(), Vector3(0, 0, 90), -1.0, 16)
	for i in 5:
		var a := TAU * i / 5.0
		box(fan, Vector3(0.02, 0.27, 0.08), Vector3(0, cos(a) * 0.17, sin(a) * 0.17), Mats.solid(Color(0.1, 0.1, 0.11), 0.4, 0.5), Vector3(rad_to_deg(a), 0, 0))
	for r: float in [0.12, 0.22, 0.32]:
		ring(p, r, 0.005, Vector3(1.115, y, 0), steel(), Vector3(0, 0, 90))
	box(p, Vector3(0.008, 0.66, 0.01), Vector3(1.115, y, 0), steel())
	box(p, Vector3(0.008, 0.01, 0.66), Vector3(1.115, y, 0), steel())
	# wing section on a force balance, smoke rake and smoke lines
	var prof := PackedVector2Array()
	for i in 15:
		var x := pow(float(i) / 14.0, 1.6)
		prof.append(Vector2((x - 0.4) * 0.3, _naca(x)))
	for i in range(13, 0, -1):
		var x := pow(float(i) / 14.0, 1.6)
		prof.append(Vector2((x - 0.4) * 0.3, -_naca(x)))
	var wing := node(p, Vector3(-0.3, y, 0), Vector3(0, 0, -8))
	wing.name = "wing"
	extrude(wing, prof, 0.36, two_sided(Color(0.75, 0.08, 0.06), 0.3))
	rod(p, Vector3(-0.3, y - 0.21, 0), Vector3(-0.3, y - 0.01, 0), 0.006, steel())
	box(p, Vector3(0.14, 0.05, 0.14), Vector3(-0.3, 0.995, 0), black())
	rod(p, Vector3(-0.735, y - 0.21, 0), Vector3(-0.735, y + 0.21, 0), 0.006, steel())
	var smoke := mist(Color(0.93, 0.96, 1.0), 0.6)
	for j in 7:
		var h0 := -0.15 + j * 0.05
		var sp := PackedVector3Array()
		for k in 31:
			var x := -0.73 + k * 0.0285
			var xr := x + 0.3
			var side := 1.0 if h0 > -0.01 else -1.0
			var bump := side * 0.05 * exp(-absf(h0) / 0.07) * exp(-xr * xr / 0.02)
			var wash := -0.05 * exp(-absf(h0) / 0.12) * smoothstep(-0.05, 0.3, xr)
			sp.append(Vector3(x, y + h0 + bump + wash, 0))
		tube(p, sp, 0.0035, smoke, 5)
	# control panel: air speed gauge, read-out, speed knob, stop button
	var cp := node(p, Vector3(0.62, 0.78, 0.33), Vector3(-15, 0, 0))
	box(cp, Vector3(0.56, 0.26, 0.05), Vector3.ZERO, dark())
	cyl(cp, 0.075, 0.012, Vector3(-0.16, 0.02, 0.03), Mats.solid(Color(0.92, 0.92, 0.9), 0.5), Vector3(90, 0, 0), -1.0, 32)
	ring(cp, 0.075, 0.006, Vector3(-0.16, 0.02, 0.034), steel(), Vector3(90, 0, 0))
	box(cp, Vector3(0.006, 0.06, 0.004), Vector3(-0.145, 0.04, 0.04), Mats.solid(Color(0.8, 0.05, 0.05), 0.4), Vector3(0, 0, -35))
	box(cp, Vector3(0.16, 0.06, 0.006), Vector3(0.05, 0.05, 0.027), black())
	label(cp, "18 м/с", Vector3(0.05, 0.05, 0.032), 36, Color(0.4, 1.0, 0.6), 0.0009)
	cyl(cp, 0.025, 0.03, Vector3(0.02, -0.06, 0.035), steel(), Vector3(90, 0, 0), -1.0, 20)
	cyl(cp, 0.022, 0.025, Vector3(0.2, -0.02, 0.035), Mats.solid(Color(0.8, 0.05, 0.05), 0.4), Vector3(90, 0, 0), -1.0, 20)
	info(p, Vector3(-0.5, 0.72, 0.66), "Салхины хонгил", "Wind tunnel",
		"Утааны зураас агаарын урсгалыг харуулна. Далавчны дээгүүр агаар хурдан урсаж даралт буурахад далавч дээш өргөгдөнө. Онгоц ингэж нисдэг.",
		"The smoke lines show how the air flows. Air speeds up over the wing, the pressure there drops and the wing is pushed upwards. This is how aircraft fly.", true)

func b_terrella(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	var y := 0.85
	desk(p, 1.0, 0.9, y)
	var jx := -0.14
	cyl(p, 0.36, 0.04, Vector3(jx, y + 0.02, 0), steel(), Vector3.ZERO, -1.0, 48)
	ring(p, 0.335, 0.012, Vector3(jx, y + 0.045, 0), Mats.solid(Color(0.02, 0.02, 0.02), 0.8))
	var glass := Mats.glass(Color(0.85, 0.9, 1.0), 0.08)
	var wall := cym(0.33, 0.32, -1.0, 48)
	wall.cap_top = false; wall.cap_bottom = false
	M(p, wall, glass, Vector3(jx, y + 0.2, 0))
	var dome := SphereMesh.new(); dome.radius = 0.33; dome.height = 0.33; dome.is_hemisphere = true; dome.radial_segments = 48; dome.rings = 16
	M(p, dome, glass, Vector3(jx, y + 0.36, 0))
	cyl(p, 0.035, 0.04, Vector3(jx, y + 0.705, 0), black(), Vector3.ZERO, -1.0, 16)
	# magnetised sphere on an insulating post; glowing rings where the electrons spiral in around the poles
	var c := Vector3(jx, y + 0.34, 0)
	cyl(p, 0.008, 0.3, Vector3(jx, y + 0.19, 0), Mats.solid(Color(0.9, 0.9, 0.86), 0.5), Vector3.ZERO, -1.0, 10)
	sph(p, 0.085, c, Mats.solid(Color(0.5, 0.52, 0.56), 0.22, 1.0), 40)
	var ax := node(p, c, Vector3(0, 0, 20))
	for s: float in [-1.0, 1.0]:
		var rg := anim(node(ax, Vector3(0, s * 0.078, 0)), "pulse", Vector3.UP, 2.3 + s * 0.4, 0.07)
		tor(rg, 0.03, 0.044, Vector3.ZERO, Mats.glow(Color(1.0, 0.35, 0.95), 5.0))
		tor(rg, 0.046, 0.056, Vector3(0, -s * 0.012, 0), Mats.glow(Color(0.35, 1.0, 0.55), 2.2))
		sph(rg, 0.07, Vector3(0, s * 0.02, 0), mist(Color(0.9, 0.4, 1.0), 0.09), 12)
	tor(ax, 0.136, 0.146, Vector3.ZERO, mist(Color(0.75, 0.4, 1.0), 0.1))
	var gun := Vector3(jx + 0.27, y + 0.3, 0)
	cyl(p, 0.022, 0.1, gun + Vector3(0.03, 0, 0), brass(), Vector3(0, 0, 90), -1.0, 12)
	cyl(p, 0.03, 0.02, gun + Vector3(0.062, 0, 0), Mats.solid(Color(0.9, 0.9, 0.86), 0.5), Vector3(0, 0, 90), -1.0, 12)
	rod(p, gun, c + Vector3(0.09, 0.0, 0), 0.012, mist(Color(0.85, 0.5, 1.0), 0.3))
	sph(p, 0.3, Vector3(jx, y + 0.33, 0), mist(Color(0.55, 0.25, 0.9), 0.035), 16)
	omni(p, Color(0.8, 0.4, 1.0), 0.9, 1.8, c + Vector3(0, 0.15, 0))
	# vacuum pump with hose, pressure gauge, high voltage supply
	var sx := 0.34
	box(p, Vector3(0.2, 0.1, 0.2), Vector3(sx, y + 0.05, -0.24), paint(Color(0.08, 0.18, 0.42)))
	cyl(p, 0.055, 0.2, Vector3(sx, y + 0.155, -0.24), steel(), Vector3(0, 0, 90), -1.0, 20)
	for i in 5:
		ring(p, 0.06, 0.004, Vector3(sx - 0.06 + i * 0.03, y + 0.155, -0.24), black(), Vector3(0, 0, 90))
	tube(p, PackedVector3Array([Vector3(sx - 0.1, y + 0.155, -0.24), Vector3(sx - 0.17, y + 0.16, -0.22), Vector3(sx - 0.2, y + 0.1, -0.16), Vector3(sx - 0.2, y + 0.03, -0.1), Vector3(jx + 0.3, y + 0.03, -0.05)]), 0.012, black(), 8)
	cyl(p, 0.006, 0.1, Vector3(sx, y + 0.05, 0.02), steel(), Vector3.ZERO, -1.0, 8)
	var gauge := node(p, Vector3(sx, y + 0.13, 0.02), Vector3(-25, 0, 0))
	cyl(gauge, 0.05, 0.02, Vector3.ZERO, Mats.solid(Color(0.92, 0.92, 0.9), 0.5), Vector3(90, 0, 0), -1.0, 28)
	ring(gauge, 0.05, 0.005, Vector3(0, 0, 0.008), steel(), Vector3(90, 0, 0))
	box(gauge, Vector3(0.004, 0.04, 0.003), Vector3(-0.008, 0.012, 0.012), Mats.solid(Color(0.8, 0.05, 0.05), 0.4), Vector3(0, 0, 40))
	box(p, Vector3(0.24, 0.1, 0.18), Vector3(sx, y + 0.05, 0.28), dark())
	box(p, Vector3(0.1, 0.045, 0.004), Vector3(sx - 0.05, y + 0.055, 0.371), black())
	label(p, "600 V", Vector3(sx - 0.05, y + 0.055, 0.375), 30, Color(1.0, 0.45, 0.3), 0.0008)
	cyl(p, 0.018, 0.02, Vector3(sx + 0.07, y + 0.055, 0.375), steel(), Vector3(90, 0, 0), -1.0, 16)
	sph(p, 0.006, Vector3(sx + 0.03, y + 0.085, 0.372), Mats.glow(Color(1.0, 0.1, 0.1), 5.0), 8)
	info(p, Vector3(0, 0.71, 0.65), "Туйлын туяа", "Aurora in a jar (terrella)",
		"Вакуум доторх соронзон бөмбөрцөг рүү электрон цацахад туйлуудыг тойрсон гэрэлт цагираг үүснэ. Нарны салхи Дэлхийн соронзон оронтой мөргөлдөхөд туйлын туяа яг ингэж төрдөг.",
		"Electrons fired at a magnetised sphere in a vacuum make glowing rings around its poles. Auroras are born the same way when the solar wind meets Earth's magnetic field.")

func b_ferrofluid(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	var y := 0.9
	desk(p, 0.8, 0.8, y)
	box(p, Vector3(0.6, 0.5, 0.6), Vector3(0, y + 0.25, 0), clear())
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			box(p, Vector3(0.012, 0.5, 0.012), Vector3(sx * 0.3, y + 0.25, sz * 0.3), steel())
	box(p, Vector3(0.62, 0.015, 0.62), Vector3(0, y + 0.507, 0), steel())
	box(p, Vector3(0.3, 0.008, 0.3), Vector3(0, y + 0.497, 0), Mats.glow(Color(1, 0.96, 0.9), 2.5))
	cyl(p, 0.25, 0.02, Vector3(0, y + 0.01, 0), copper(), Vector3.ZERO, -1.0, 48)        # electromagnet coil under the dish
	cyl(p, 0.24, 0.03, Vector3(0, y + 0.033, 0), Mats.solid(Color(0.93, 0.93, 0.9), 0.25), Vector3.ZERO, -1.0, 48)
	var ff := Mats.solid(Color(0.004, 0.004, 0.006), 0.04, 0.3)      # glossy black ferrofluid
	cyl(p, 0.215, 0.008, Vector3(0, y + 0.05, 0), ff, Vector3.ZERO, -1.0, 48)
	# steel cone: the fluid climbs it in spirals and bristles along the field lines
	cyl(p, 0.07, 0.24, Vector3(0, y + 0.17, 0), ff, Vector3.ZERO, 0.006, 32)
	var sn := anim(node(p, Vector3(0, y + 0.052, 0)), "pulse", Vector3.UP, 1.7, 0.06)
	var spikes: Array = []
	for arm in 3:
		for k in 46:
			var t := k / 46.0
			var rr := 0.07 * (1.0 - t * 0.914) + 0.002
			var a := TAU * arm / 3.0 + t * 9.0
			var out := Vector3(cos(a), 0.3, sin(a)).normalized()
			var s := 1.0 - t * 0.55
			spikes.append(Transform3D(aim(out).scaled(Vector3(s, s, s)), Vector3(cos(a) * rr, 0.01 + t * 0.215, sin(a) * rr) + out * 0.012 * s))
	for ix in range(-9, 10):
		for iz in range(-9, 10):
			var q := Vector3(ix * 0.022 + (iz % 2) * 0.011, 0, iz * 0.019)
			var r := q.length()
			if r < 0.078 or r > 0.2: continue
			var s := clampf(1.25 - r * 5.0, 0.2, 1.0)
			spikes.append(Transform3D(Basis().scaled(Vector3(s, s * 1.3, s)), q + Vector3(0, 0.0195 * s, 0)))
	mmi(sn, cym(0.0085, 0.03, 0.0, 6), ff, spikes)
	omni(p, Color(1.0, 0.96, 0.9), 1.0, 1.4, Vector3(0, y + 0.42, 0))
	cyl(p, 0.03, 0.03, Vector3(0.3, y + 0.015, 0.35), steel(), Vector3.ZERO, -1.0, 20)
	box(p, Vector3(0.004, 0.004, 0.028), Vector3(0.3, y + 0.032, 0.34), Mats.glow(Color(0.3, 0.8, 1.0), 3.0))
	info(p, Vector3(-0.05, 0.76, 0.6), "Соронзон шингэн", "Ferrofluid",
		"Төмрийн нано ширхэг агуулсан тос соронзон орны шугамыг даган өргөс болон босно. Бариулыг эргүүлж соронзон орныг өөрчлөөрэй.",
		"Oil filled with iron nanoparticles rises into spikes along the magnetic field lines. Turn the knob to change the field.", false, 0.5)

func b_tesla_coil(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	# cabinet with capacitor bank, flat spiral primary, wound secondary, toroid, all inside a Faraday cage
	cyl(p, 0.42, 0.3, Vector3(0, 0.15, 0), dark(), Vector3.ZERO, -1.0, 32)
	ring(p, 0.415, 0.015, Vector3(0, 0.3, 0), steel())
	for i in 6:
		var a := TAU * i / 6.0
		cyl(p, 0.04, 0.16, Vector3(cos(a) * 0.3, 0.38, sin(a) * 0.3), paint(Color(0.75, 0.6, 0.1)), Vector3.ZERO, -1.0, 12)
		cyl(p, 0.008, 0.02, Vector3(cos(a) * 0.3, 0.47, sin(a) * 0.3), brass(), Vector3.ZERO, -1.0, 8)
	for i in 4:
		var a := TAU * i / 4.0
		box(p, Vector3(0.38, 0.03, 0.012), Vector3(cos(a) * 0.21, 0.505, sin(a) * 0.21), Mats.solid(Color(0.9, 0.9, 0.88), 0.4), Vector3(0, -rad_to_deg(a), 0))
	var sp := PackedVector3Array()
	for k in 130:
		var a := k * 0.2
		var r := 0.12 + k * 0.0017
		sp.append(Vector3(cos(a) * r, 0.528 + k * 0.0003, sin(a) * r))
	tube(p, sp, 0.007, copper(), 6)
	cyl(p, 0.08, 0.03, Vector3(0, 0.515, 0), white(), Vector3.ZERO, -1.0, 24)
	cyl(p, 0.075, 1.08, Vector3(0, 1.07, 0), Mats.solid(Color(0.72, 0.36, 0.16), 0.33, 0.85), Vector3.ZERO, -1.0, 32)
	cyl(p, 0.08, 0.03, Vector3(0, 1.625, 0), white(), Vector3.ZERO, -1.0, 24)
	tor(p, 0.13, 0.36, Vector3(0, 1.72, 0), chrome())
	rod(p, Vector3(0.34, 1.72, 0), Vector3(0.47, 1.75, 0), 0.004, chrome())
	# streamers that flicker round the toroid, and one arc striking the grounded ball
	var rng := RandomNumberGenerator.new(); rng.seed = 9
	var arcm := Mats.glow(Color(0.65, 0.72, 1.0), 8.0)
	for g in 2:
		var arcs := anim(node(p, Vector3(0, 1.72, 0)), "spin", Vector3.UP, 3.1 if g == 0 else -4.3)
		for i in 4:
			var a := TAU * i / 4.0 + g * 0.7
			var pts := PackedVector3Array([Vector3(cos(a), 0, sin(a)) * 0.35])
			for k in 6:
				pts.append(pts[k] + Vector3(cos(a), 0.25, sin(a)) * 0.07 + Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.09)
			tube(arcs, pts, 0.0035, arcm, 4)
			tube(arcs, PackedVector3Array([pts[3], pts[3] + Vector3(rng.randf() - 0.5, 0.4, rng.randf() - 0.5) * 0.2, pts[3] + Vector3(rng.randf() - 0.5, 0.7, rng.randf() - 0.5) * 0.3]), 0.002, arcm, 4)
	rod(p, Vector3(-0.58, 0.0, 0.1), Vector3(-0.58, 1.45, 0.1), 0.012, steel())
	sph(p, 0.05, Vector3(-0.58, 1.5, 0.1), chrome(), 20)
	var strike := anim(node(p, Vector3(-0.44, 1.61, 0.05)), "pulse", Vector3.UP, 23.0, 0.05)
	var sa := Vector3(0.1, 0.1, -0.03)
	var sb := Vector3(-0.1, -0.08, 0.04)
	tube(strike, PackedVector3Array([sa, sa.lerp(sb, 0.25) + Vector3(0.0, 0.03, 0.02), sa.lerp(sb, 0.5) + Vector3(0.01, -0.03, -0.02), sa.lerp(sb, 0.75) + Vector3(-0.01, 0.02, 0.01), sb]), 0.005, Mats.glow(Color(0.8, 0.85, 1.0), 10.0), 4)
	omni(p, Color(0.6, 0.7, 1.0), 2.2, 4.0, Vector3(0, 1.9, 0))
	# Faraday cage
	var bar := Mats.solid(Color(0.3, 0.31, 0.33), 0.4, 0.9)
	for i in 16:
		var a := TAU * i / 16.0
		rod(p, Vector3(cos(a) * 0.9, 0, sin(a) * 0.9), Vector3(cos(a) * 0.9, 2.35, sin(a) * 0.9), 0.007, bar, 6)
		if i % 2 == 0: rod(p, Vector3(cos(a) * 0.9, 2.35, sin(a) * 0.9), Vector3(0, 2.5, 0), 0.006, bar, 6)
	for k in 9:
		ring(p, 0.9, 0.006, Vector3(0, 0.05 + k * 0.2875, 0), bar)
	ring(p, 0.45, 0.005, Vector3(0, 2.425, 0), bar)
	box(p, Vector3(0.34, 0.2, 0.006), Vector3(0, 1.25, 0.905), paint(Color(0.95, 0.75, 0.05)))
	label(p, "АЮУЛТАЙ\nӨНДӨР ХҮЧДЭЛ", Vector3(0, 1.28, 0.91), 40, Color(0.03, 0.03, 0.03), 0.0009)
	label(p, "DANGER · 500 000 V", Vector3(0, 1.19, 0.91), 28, Color(0.03, 0.03, 0.03), 0.0009)
	info(p, Vector3(0.45, 0.72, 1.1), "Теслагийн ороомог", "Tesla coil",
		"Хоёр ороомог ижил давтамжаар «дуулж» эхлэхэд хүчдэл хагас сая вольт хүрч, агаар өөрөө цахилгаан дамжуулан аянга шиг оч үсэрнэ. Төмөр тор үзэгчдийг хамгаална.",
		"When its two coils ring at the same frequency the voltage climbs to half a million volts, the air itself conducts and sparks leap like lightning. The metal cage keeps visitors safe.", true)
