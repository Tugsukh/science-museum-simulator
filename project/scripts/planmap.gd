extends Control
# Draws the top-down layout plan of the museum (every exhibit of the default layout with its real
# footprint, the walls, the rooftop and the suggested visitor route) and checks the clearances.
# Used by the scripted command ["planmap", "<file.png>"].

const Plan = preload("res://scripts/plan.gd")
const Exhibits = preload("res://scripts/exhibits.gd")
const W := 3600
const HT := 2300
const K := 0.9          # image pixels per plan pixel
const ROOM_COL := {"stairs": "2a3050", "corridor": "3a2a55", "bay": "4d3b22", "storage": "40302c", "ceo": "1f3c47", "breakroom": "1f4332",
	"office": "262e52", "gym": "4a332b", "conf": "1b1f38", "passage": "244550"}
const CAT_COL := {"space": "5aa9ff", "craft": "b8c4d6", "earth": "e0a050", "life": "5fd08a", "physics": "ff6b6b", "tech": "4fd6d6", "math": "c08cff",
	"decor": "8a93a3", "light": "ffe27a", "photo": "ff9ad5"}
const CAT_NAME := {"space": "сансар · space", "craft": "сансрын хөлөг · spacecraft", "earth": "дэлхий · Earth", "life": "амьдрал · life", "physics": "физик · physics",
	"tech": "техник · technology", "decor": "чимэглэл · decoration", "light": "гэрэл · lights", "photo": "гэрэл зураг · photographs"}
const LETTERS := "ABCDEFGHIJ"

var main
var rows: Array = []      # [number, layout row, catalogue entry, room id, footprint polygon in plan pixels]
var problems := 0

func P(x: float, y: float) -> Vector2:
	return Vector2((x + 130.0) * K + 40.0, (y - 90.0) * K + 70.0)

func render(m, path: String) -> void:
	main = m
	_collect()
	_check()
	var vp := SubViewport.new()
	vp.size = Vector2i(W, HT); vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	m.add_child(vp)
	size = Vector2(W, HT)
	vp.add_child(self)
	queue_redraw()
	for i in 5: await m.get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(path)
	print("PLANMAP %s: %d exhibits, %d problems" % [path, rows.size(), problems])
	vp.queue_free()

func _poly(d: Array, e: Array) -> PackedVector2Array:
	var c := Vector2(d[1], d[2])
	var yaw := deg_to_rad(float(d[3]))
	var k := 1.0 / Plan.S
	var loc: Array = []
	if e[6] == "wall":
		var hw: float = float(e[7]) * k
		loc = [Vector2(-hw, -0.03 * k), Vector2(hw, -0.03 * k), Vector2(hw, 0.1 * k), Vector2(-hw, 0.1 * k)]
	elif e.size() > 9:
		var hx: float = float(e[9][0]) * 0.5 * k
		var hz: float = float(e[9][1]) * 0.5 * k
		loc = [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(hx, hz), Vector2(-hx, hz)]
	else:
		for i in 20:
			var a := TAU * i / 20.0
			loc.append(Vector2(cos(a), sin(a)) * float(e[7]) * k)
	var pts := PackedVector2Array()
	for q: Vector2 in loc:
		pts.append(c + Vector2(q.x * cos(yaw) + q.y * sin(yaw), -q.x * sin(yaw) + q.y * cos(yaw)))
	return pts

func _collect() -> void:
	var groups := {}
	for d: Array in main.DEFAULT_ITEMS:
		var e: Array = main.exhibits.entry(d[0])
		if e.is_empty():
			print("PLANCHECK missing exhibit: ", d[0]); problems += 1
			continue
		var yaw := deg_to_rad(float(d[3]))
		var c := Vector2(d[1], d[2])
		if e[6] == "wall": c += Vector2(sin(yaw), cos(yaw)) * (0.3 / Plan.S)
		var room := Plan.room_at(c.x, c.y)
		if room == "": room = "roof"
		if not groups.has(room): groups[room] = []
		groups[room].append([d, e])
	var n := 0
	for r: String in Plan.ROOM_ORDER + ["roof"]:
		for it: Array in groups.get(r, []):
			n += 1
			rows.append([n, it[0], it[1], r, _poly(it[0], it[1])])

# stands on the floor and stops the visitor (the Foucault pendulum hangs from the ceiling but has a ring on the floor)
func _blocks(a: Array) -> bool:
	return a[2][6] == "floor" or a[1][0] == "foucault"

func _walkable(t: Vector2) -> bool:
	if Plan.floor_at(t.x, t.y): return true
	for rc: Array in Plan.TERRACE:
		if t.x >= rc[0] + 15.0 and t.x <= rc[2] - 15.0 and t.y >= rc[1] and t.y <= rc[3] - 15.0:
			return t.distance_to(Vector2(Plan.DOME[0], Plan.DOME[1])) > Plan.DOME[2] / Plan.S + 20.0
	return false

func _gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	if not Geometry2D.intersect_polygons(a, b).is_empty(): return -1.0
	var best := 1e9
	for i in a.size():
		for j in b.size():
			var cp := Geometry2D.get_closest_points_between_segments(a[i], a[(i + 1) % a.size()], b[j], b[(j + 1) % b.size()])
			best = minf(best, cp[0].distance_to(cp[1]))
	return best

# every floor exhibit stands on a floor, none overlaps another, and the visitor route keeps clear of all of them
func _check() -> void:
	var s := Plan.S
	var tight: Array = []
	for i in rows.size():
		var a: Array = rows[i]
		if not _blocks(a): continue
		var pa: PackedVector2Array = a[4]
		var cen := Vector2(a[1][1], a[1][2])
		for q: Vector2 in pa:
			if not _walkable(cen.lerp(q, 0.93)):
				print("PLANCHECK not on a floor: %s at %d,%d" % [a[1][0], cen.x, cen.y]); problems += 1
				break
		for j in range(i + 1, rows.size()):
			var b: Array = rows[j]
			if not _blocks(b): continue
			if absf(cen.x - float(b[1][1])) > 600.0 or absf(cen.y - float(b[1][2])) > 600.0: continue
			var g := _gap(pa, b[4])
			if g < 0.0:
				print("PLANCHECK overlap: %s and %s" % [a[1][0], b[1][0]]); problems += 1
			elif g * s < 0.5 and a[3] == b[3]:
				tight.append("%s|%s %.2f m" % [a[1][0], b[1][0], g * s])
	print("PLANCHECK neighbours closer than 0.5 m (not on the route): ", ", ".join(tight))
	var tour: Array = main.TOUR
	var least := 1e9
	for k in tour.size() - 1:
		var p1 := Vector2(tour[k][0], tour[k][1])
		var p2 := Vector2(tour[k + 1][0], tour[k + 1][1])
		for a: Array in rows:
			if not _blocks(a) or Exhibits.WALK_THROUGH.has(a[1][0]): continue
			var pa: PackedVector2Array = a[4]
			var best := 1e9
			for j in pa.size():
				var cp := Geometry2D.get_closest_points_between_segments(p1, p2, pa[j], pa[(j + 1) % pa.size()])
				best = minf(best, cp[0].distance_to(cp[1]))
			if Geometry2D.is_point_in_polygon(p1, pa): best = 0.0
			least = minf(least, best * s)
			if best * s < 0.4:
				print("PLANCHECK route leg %d (%d,%d to %d,%d) passes %s at %.2f m" % [k, p1.x, p1.y, p2.x, p2.y, a[1][0], best * s]); problems += 1
	print("PLANCHECK route: least distance from the walking line to an exhibit %.2f m (the visitor is 0.28 m wide each side)" % least)

func _text(f: Font, pos: Vector2, t: String, fs: int, col: Color) -> void:
	draw_string(f, pos, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _draw() -> void:
	var f: Font = Exhibits.font if Exhibits.font else ThemeDB.fallback_font
	var s := Plan.S
	draw_rect(Rect2(0, 0, W, HT), Color("0b0d12"))
	for rc: Array in Plan.TERRACE:
		draw_rect(Rect2(P(rc[0], rc[1]), Vector2(rc[2] - rc[0], rc[3] - rc[1]) * K), Color("181d29"))
	# planetarium
	var dc := P(Plan.DOME[0], Plan.DOME[1])
	var dr: float = Plan.DOME[2] / s * K
	draw_circle(dc, dr, Color("232b40"))
	for r: float in [2.6, 3.85, 5.1]:
		draw_arc(dc, r / s * K, 0, TAU, 96, Color(0.35, 0.5, 1.0, 0.45), 11.0)
	var da: float = main.roofnode.door_angle()
	var dv := Vector2(cos(da), sin(da))
	for q in 4:
		var av := dv.rotated(q * PI * 0.5)
		draw_line(dc + av * 30.0, dc + av * (dr - 6.0), Color("232b40"), 16.0)
	draw_arc(dc, dr, 0, TAU, 128, Color("e8ecf4"), 6.0)
	draw_line(dc + dv * (dr - 8.0), dc + dv * (dr + 1.6 / s * K), Color("ffd9a0"), 28.0)
	draw_circle(dc, 0.4 / s * K, Color("b9c8ff"))
	_text(f, dc + Vector2(-205, -dr * 0.66), "ПЛАНЕТАРИ · PLANETARIUM", 30, Color(1, 1, 1, 0.92))
	_text(f, dc + Vector2(-232, -dr * 0.66 + 28), "бөмбөгөр Ø 14 м, 95 суудал · dome Ø 14 m, 95 seats", 18, Color(0.75, 0.82, 1.0, 0.9))
	_text(f, dc + Vector2(-70, 52), "одны проектор · star projector", 14, Color(0.75, 0.82, 1.0, 0.9))
	# rooms
	var li := 0
	for id: String in Plan.ROOM_ORDER:
		var r: Dictionary = Plan.ROOMS[id]
		var col := Color(ROOM_COL[id])
		for rc: Array in r["rects"]:
			draw_rect(Rect2(P(rc[0], rc[1]), Vector2(rc[2] - rc[0], rc[3] - rc[1]) * K), col)
		for rc: Array in r.get("void", []):
			draw_rect(Rect2(P(rc[0], rc[1]), Vector2(rc[2] - rc[0], rc[3] - rc[1]) * K), col.darkened(0.55))
		var r0: Array = r["rects"][0]
		_text(f, P(r0[0], r0[1]) + Vector2(10, 44), LETTERS[li], 42, Color(1, 1, 1, 0.3))
		li += 1
	# one metre grid
	var step := 1.0 / s
	var n := 0
	var gx := 120.0 - 3.0 * step
	while gx < 2310.0:
		draw_line(P(gx, 100), P(gx, 2510), Color(1, 1, 1, 0.1 if (n - 3) % 5 == 0 else 0.04), 1.0)
		gx += step; n += 1
	n = 0
	var gy := 120.0
	while gy < 2510.0:
		draw_line(P(-110, gy), P(2310, gy), Color(1, 1, 1, 0.1 if n % 5 == 0 else 0.04), 1.0)
		gy += step; n += 1
	# fixed parts of the building
	draw_rect(Rect2(P(300, 463), Vector2(212, 177) * K), Color("596070"))
	draw_rect(Rect2(P(245, 463), Vector2(55, 57) * K), Color("596070"))
	_text(f, P(308, 560), "лифтийн машин (1.2 м өндөр)", 13, Color(1, 1, 1, 0.85))
	_text(f, P(308, 582), "lift machine platform", 13, Color(1, 1, 1, 0.85))
	for i in 5:
		draw_rect(Rect2(P(245, 640 - (i + 1) * 24), Vector2(53, 24) * K), Color(0.6, 0.7, 0.85), false, 1.5)
		draw_rect(Rect2(P(621, 1060 + i * 26), Vector2(63, 26) * K), Color(0.75, 0.78, 0.82), false, 1.5)
	_text(f, P(170, 250), "шат уруудах · stairs down", 15, Color(1, 1, 1, 0.55))
	for c: Array in Plan.COLUMNS:
		draw_rect(Rect2(P(c[0] - 14, c[1] - 14), Vector2(28, 28) * K), Color("c9ced8"))
	# walls, doors, windows, parapet
	var wc := Color("c9ced8")
	var to: float = Plan.T_OUT / s * K
	var ti: float = Plan.T_IN / s * K
	draw_line(P(109, 120), P(1731, 120), wc, to); draw_line(P(109, 1210), P(1731, 1210), wc, to)
	draw_line(P(120, 109), P(120, 1221), wc, to); draw_line(P(1720, 109), P(1720, 1221), wc, to)
	for w: Array in Plan.WALLS:
		if w.size() > 5: continue
		draw_line(P(w[0], w[1]), P(w[2], w[3]), wc, ti)
	for l: Array in Plan.LINTELS:
		draw_dashed_line(P(l[0], l[1]), P(l[2], l[3]), Color(0.85, 0.87, 0.9, 0.55), 2.0, 9.0)
	for side: String in Plan.OPENINGS:
		for o: Array in Plan.OPENINGS[side]:
			var a := P(o[0], 120)
			var b := P(o[1], 120)
			match side:
				"S": a = P(o[0], 1210); b = P(o[1], 1210)
				"W": a = P(120, o[0]); b = P(120, o[1])
				"E": a = P(1720, o[0]); b = P(1720, o[1])
			draw_line(a, b, Color("58c0ff") if o[4] else Color("244550"), to * (0.5 if o[4] else 1.1))
	for e: Array in [[-100, 1221, -100, 2500], [-100, 2500, 2300, 2500], [2300, 2500, 2300, 120], [2300, 120, 1731, 120], [-100, 1221, 109, 1221]]:
		draw_line(P(e[0], e[1]), P(e[2], e[3]), Color("ff8a3c"), 6.0)
	# zones of the rooftop
	for z: Array in [[-70, 1290, "Ажиглалтын талбай · Observing deck"], [-70, 2060, "Саран дээр буусан нь · Moon landing"], [150, 2490, "Цаг уур ба холбоо · Weather and deep-space dish"],
			[1760, 1900, "Ангарагийн талбай · Mars yard"], [2095, 1290, "Гарагийн зам · Planet walk"], [2095, 1316, "1 : 1 000 000 000"],
			[700, 1262, "дээвэр рүү гарах хаалга · door to the roof"], [1180, 2478, "улбар шар хашлага · orange parapet"]]:
		_text(f, P(z[0], z[1]), z[2], 17, Color(1, 1, 1, 0.6))
	# suggested visitor route
	var tour: Array = main.TOUR
	for i in tour.size() - 1:
		draw_dashed_line(P(tour[i][0], tour[i][1]), P(tour[i + 1][0], tour[i + 1][1]), Color(0.3, 1.0, 0.9, 0.5), 3.0, 9.0)
	# exhibits
	for a: Array in rows:
		var d: Array = a[1]
		var e: Array = a[2]
		var col := Color(CAT_COL.get(e[1], "ffffff"))
		var pts := PackedVector2Array()
		for q: Vector2 in a[4]: pts.append(P(q.x, q.y))
		var closed := pts.duplicate(); closed.append(pts[0])
		var cen := P(d[1], d[2])
		var yaw := deg_to_rad(float(d[3]))
		var fwd := Vector2(sin(yaw), cos(yaw))
		var tp := cen
		match e[6]:
			"wall":
				draw_colored_polygon(pts, col)
				tp = cen + fwd * 20.0
			"ceil":
				draw_polyline(closed, col, 2.0)
				draw_line(cen - Vector2(7, 0), cen + Vector2(7, 0), col, 1.5); draw_line(cen - Vector2(0, 7), cen + Vector2(0, 7), col, 1.5)
				tp = cen + Vector2(0, -15)
			_:
				draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.4))
				draw_polyline(closed, col, 2.0)
				if e.size() > 9: draw_line(pts[2], pts[3], Color.WHITE, 3.5)
				else: draw_line(cen + fwd * (float(e[7]) / s * K * 0.6), cen + fwd * (float(e[7]) / s * K), Color.WHITE, 3.5)
		var t := str(a[0])
		var sz := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
		draw_rect(Rect2(tp - Vector2(sz.x * 0.5 + 3, 10), Vector2(sz.x + 6, 20)), Color(0, 0, 0, 0.62))
		draw_string(f, tp + Vector2(-sz.x * 0.5, 5.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	# north arrow and scale bar (in the empty corner west of the building)
	var na := Vector2(150, 200)
	draw_line(na + Vector2(0, 70), na + Vector2(0, -60), Color.WHITE, 3.0)
	draw_colored_polygon(PackedVector2Array([na + Vector2(0, -84), na + Vector2(-13, -52), na + Vector2(13, -52)]), Color.WHITE)
	_text(f, na + Vector2(-34, -96), "N · хойд", 20, Color.WHITE)
	var sb := Vector2(60, 330)
	draw_line(sb, sb + Vector2(2.0 / s * K, 0), Color.WHITE, 4.0)
	for q: float in [0.0, 1.0, 2.0]:
		draw_line(sb + Vector2(q / s * K, -8), sb + Vector2(q / s * K, 8), Color.WHITE, 2.0)
	_text(f, sb + Vector2(0, 30), "0        1        2 м", 17, Color.WHITE)
	# legend
	var lx := 2292.0
	var y := 60.0
	var grey := Color("aab3c2")
	_text(f, Vector2(lx, y), "ШИНЖЛЭХ УХААНЫ МУЗЕЙ · 2-р хувилбар · байршлын зураг", 30, Color.WHITE); y += 32
	_text(f, Vector2(lx, y), "Science museum, version 2: layout plan seen from above (north is up, grid 1 m)", 21, Color("9fc4ff")); y += 30
	_text(f, Vector2(lx, y), "Барилга 21.6 × 14.7 м, тааз 3.5 м. Дээвэр 32.4 × 17.3 м + зүүн жигүүр 7.7 × 14.9 м. Видеоноос хэмжсэн, алдаа ±12 % орчим.", 15, grey); y += 21
	_text(f, Vector2(lx, y), "Building 21.6 × 14.7 m, ceilings 3.5 m. Rooftop 32.4 × 17.3 m plus east strip 7.7 × 14.9 m. Measured from the video, about ±12 %.", 15, grey); y += 28
	var kx := lx
	for cat: String in CAT_NAME:
		draw_rect(Rect2(kx, y - 13, 15, 15), Color(CAT_COL[cat]))
		_text(f, Vector2(kx + 21, y), CAT_NAME[cat], 14, grey)
		kx += 36.0 + f.get_string_size(CAT_NAME[cat], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		if kx > 3380.0:
			kx = lx; y += 22
	y += 26
	draw_rect(Rect2(lx, y - 13, 26, 15), Color(1, 1, 1, 0.3)); draw_line(Vector2(lx, y + 2), Vector2(lx + 26, y + 2), Color.WHITE, 3.5)
	_text(f, Vector2(lx + 34, y), "шалан дээр, цагаан ирмэг = нүүр тал · on the floor, white edge = front", 14, grey)
	draw_rect(Rect2(lx + 560, y - 9, 26, 7), Color("ff9ad5"))
	_text(f, Vector2(lx + 594, y), "хананд · on the wall", 14, grey)
	draw_arc(Vector2(lx + 770, y - 5), 9, 0, TAU, 24, Color("b8c4d6"), 2.0)
	_text(f, Vector2(lx + 788, y), "таазнаас дүүжин · hanging", 14, grey)
	draw_dashed_line(Vector2(lx + 1010, y - 5), Vector2(lx + 1060, y - 5), Color(0.3, 1.0, 0.9, 0.8), 3.0, 9.0)
	_text(f, Vector2(lx + 1068, y), "үзэх зам · visitor route", 14, grey)
	y += 34
	var y0 := y
	var cx := lx
	var cur := ""
	var gi := 0
	for a: Array in rows:
		var e: Array = a[2]
		if a[3] != cur:
			cur = a[3]
			if y > HT - 330.0 and cx == lx:
				cx = lx + 655.0; y = y0
			y += 10
			var head := "Дээвэр · Rooftop (0.85 m above the floor inside)"
			if cur != "roof":
				var r: Dictionary = Plan.ROOMS[cur]
				var x0 := 1e9; var x1 := -1e9; var y1 := 1e9; var y2 := -1e9
				for rc: Array in r["rects"]:
					x0 = minf(x0, rc[0]); x1 = maxf(x1, rc[2]); y1 = minf(y1, rc[1]); y2 = maxf(y2, rc[3])
				head = "%s   %s · %s   %.1f × %.1f м" % [LETTERS[Plan.ROOM_ORDER.find(cur)], r["mn"], r["en"], (x1 - x0) * s, (y2 - y1) * s]
			_text(f, Vector2(cx, y), head, 18, Color("ffd27a")); y += 24
			gi += 1
		if y > HT - 24.0 and cx == lx:
			cx = lx + 655.0; y = y0 + 10
		draw_rect(Rect2(cx, y - 11, 11, 11), Color(CAT_COL.get(e[1], "ffffff")))
		_text(f, Vector2(cx + 18, y), "%d   %s · %s" % [a[0], e[3], e[2]], 14, Color("e6e9ef"))
		y += 19
