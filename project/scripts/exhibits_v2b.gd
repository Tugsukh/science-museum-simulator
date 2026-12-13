extends "res://scripts/exhibits_v2a.gd"
# VERSION 2 EXHIBITS, part B: more physics, the seismograph and two wall pieces.

const V2B := [
	["seismograph", "earth", "Seismograph with jump pad", "Сейсмограф (үсрэх тавцантай)", "seismograph", null, "floor", 0.5, 1.5, [2.3, 1.1]],
	["pendulum_wave", "physics", "Pendulum wave", "Дүүжингийн долгион", "pendulum_wave", null, "floor", 0.45, 1.85, [2.06, 0.95]],
	["chladni", "physics", "Chladni plate (sound patterns)", "Хладнийн хавтан (дууны хээ)", "chladni", null, "floor", 0.5, 1.1, [0.96, 1.04]],
	["gravity_well", "physics", "Gravity well", "Таталцлын хонхор", "gravity_well", null, "floor", 0.75, 1.0, [1.5, 1.72]],
	["jacobs_ladder", "physics", "Climbing arc (Jacob's ladder)", "Авирагч цахилгаан нум", "jacobs_ladder", null, "floor", 0.4, 2.0, [0.7, 0.86]],
	["plasma_wall", "physics", "Plasma wall", "Плазмын хана", "plasma_wall", null, "wall", 0.95, 1.3],
	["periodic_table", "physics", "Periodic table of the elements", "Элементийн үелэх систем", "periodic_table", null, "wall", 1.25, 1.7],
]

const ELEMENTS := "H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar K Ca Sc Ti V Cr Mn Fe Co Ni Cu Zn Ga Ge As Se Br Kr Rb Sr Y Zr Nb Mo Tc Ru Rh Pd Ag Cd In Sn Sb Te I Xe Cs Ba La Ce Pr Nd Pm Sm Eu Gd Tb Dy Ho Er Tm Yb Lu Hf Ta W Re Os Ir Pt Au Hg Tl Pb Bi Po At Rn Fr Ra Ac Th Pa U Np Pu Am Cm Bk Cf Es Fm Md No Lr Rf Db Sg Bh Hs Mt Ds Rg Cn Nh Fl Mc Lv Ts Og"

func _init() -> void:
	super()
	add_rows(V2B)

func _paper_mat() -> StandardMaterial3D:
	if Mats.cache.has("paper"): return Mats.cache["paper"]
	var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
	img.fill(Color(0.93, 0.91, 0.84))
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	for j in 14:
		var y0 := 12 + j * 17
		var ev := rng.randi_range(20, 230)
		var big := 7.0 if j % 4 == 1 else 1.5
		for x in 256:
			var amp := 0.6 + big * exp(-pow((x - ev) / 14.0, 2.0))
			var yy := y0 + int(round((rng.randf() - 0.5) * 2.0 * amp))
			img.set_pixel(x, clampi(yy, 0, 255), Color(0.08, 0.08, 0.1))
			img.set_pixel(x, clampi(yy + 1, 0, 255), Color(0.3, 0.3, 0.32))
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = ImageTexture.create_from_image(img); mt.roughness = 0.9
	Mats.cache["paper"] = mt
	return mt

func b_seismograph(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.05))
	var px := -0.55
	box(p, Vector3(0.9, 0.7, 0.6), Vector3(px, 0.35, 0), Mats.get_mat("concrete"))
	box(p, Vector3(0.94, 0.03, 0.64), Vector3(px, 0.715, 0), steel())
	var y := 0.73
	# recording drum with its paper trace, turning slowly, and the clockwork that drives it
	var drum := anim(node(p, Vector3(px + 0.12, y + 0.16, -0.05)), "spin", Vector3.RIGHT, 0.25)
	cyl(drum, 0.1, 0.46, Vector3.ZERO, _paper_mat(), Vector3(0, 0, 90), -1.0, 40)
	for s: float in [-1.0, 1.0]:
		cyl(drum, 0.105, 0.012, Vector3(s * 0.235, 0, 0), brass(), Vector3(0, 0, 90), -1.0, 40)
		box(p, Vector3(0.02, 0.2, 0.06), Vector3(px + 0.12 + s * 0.26, y + 0.1, -0.05), black())
	rod(p, Vector3(px - 0.16, y + 0.16, -0.05), Vector3(px + 0.4, y + 0.16, -0.05), 0.008, steel())
	box(p, Vector3(0.1, 0.12, 0.1), Vector3(px + 0.42, y + 0.06, -0.05), brass())
	# horizontal pendulum: post, suspension wire, boom with a heavy mass, pen touching the drum
	rod(p, Vector3(px - 0.33, y, 0.14), Vector3(px - 0.33, y + 0.42, 0.14), 0.012, brass())
	rod(p, Vector3(px - 0.33, y + 0.42, 0.14), Vector3(px - 0.09, y + 0.125, 0.14), 0.0015, steel(), 4)
	var boom := anim(node(p, Vector3(px - 0.33, y + 0.12, 0.14)), "swing", Vector3.UP, 17.0, 0.012)
	rod(boom, Vector3.ZERO, Vector3(0.42, 0, 0), 0.005, brass())
	cyl(boom, 0.05, 0.07, Vector3(0.24, 0, 0), brass(), Vector3(0, 0, 90), -1.0, 24)
	rod(boom, Vector3(0.42, 0, 0), Vector3(0.42, 0.04, -0.09), 0.0025, steel(), 4)
	box(p, Vector3(0.86, 0.5, 0.56), Vector3(px, y + 0.25, 0), clear())
	for s: float in [-1.0, 1.0]:
		box(p, Vector3(0.86, 0.012, 0.012), Vector3(px, y + 0.5, s * 0.28), steel())
		box(p, Vector3(0.012, 0.012, 0.56), Vector3(px + s * 0.43, y + 0.5, 0), steel())
	# jump pad wired to the instrument
	var jx := 0.6
	var yel := paint(Color(0.95, 0.75, 0.05))
	box(p, Vector3(0.9, 0.08, 0.9), Vector3(jx, 0.04, 0), Mats.solid(Color(0.08, 0.08, 0.09), 0.8))
	for s: float in [-1.0, 1.0]:
		box(p, Vector3(0.9, 0.082, 0.04), Vector3(jx, 0.041, s * 0.43), yel)
		box(p, Vector3(0.04, 0.082, 0.9), Vector3(jx + s * 0.43, 0.041, 0), yel)
		cyl(p, 0.05, 0.002, Vector3(jx + s * 0.1, 0.081, -0.05), white(), Vector3.ZERO, -1.0, 20).scale = Vector3(1, 1, 2.3)
	label(p, "ҮСЭР!  ·  JUMP!", Vector3(jx, 0.083, 0.28), 64, Color(0.95, 0.75, 0.05), 0.0018, Vector3(-90, 0, 0))
	tube(p, PackedVector3Array([Vector3(jx - 0.45, 0.02, 0.3), Vector3(jx - 0.6, 0.012, 0.36), Vector3(px + 0.3, 0.012, 0.36), Vector3(px + 0.2, 0.02, 0.3)]), 0.008, black(), 6)
	# live trace on a screen behind the pad
	rod(p, Vector3(jx, 0, -0.44), Vector3(jx, 1.2, -0.44), 0.02, black())
	box(p, Vector3(0.6, 0.36, 0.03), Vector3(jx, 1.35, -0.44), black())
	box(p, Vector3(0.56, 0.32, 0.004), Vector3(jx, 1.35, -0.423), Mats.solid(Color(0.01, 0.03, 0.02), 0.3))
	var rng := RandomNumberGenerator.new(); rng.seed = 8
	var tr := PackedVector3Array()
	for k in 64:
		var amp := 0.006 + 0.1 * exp(-pow((k - 36) / 5.0, 2.0))
		tr.append(Vector3(jx - 0.25 + k * 0.008, 1.33 + (rng.randf() - 0.5) * 2.0 * amp, -0.419))
	tube(p, tr, 0.0018, Mats.glow(Color(0.3, 1.0, 0.5), 4.0), 4)
	label(p, "M 1.2", Vector3(jx + 0.19, 1.47, -0.419), 30, Color(0.3, 1.0, 0.5), 0.0009)
	info(p, Vector3(px, 0.66, 0.5), "Сейсмограф", "Seismograph",
		"Газар хөдлөхөд хүнд ачаа байрандаа үлдэж, үзэг эргэх цаасан дээр чичирхийллийг зурна. Тавцан дээр үсэрч өөрийн «газар хөдлөлт»-ийг үүсгээд дэлгэцээс хараарай.",
		"When the ground shakes the heavy mass stays where it is and the pen draws the tremor on the turning paper. Jump on the pad to make your own earthquake and watch it on the screen.")

func b_pendulum_wave(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	box(p, Vector3(2.0, 0.06, 0.7), Vector3(0, 0.03, 0), Mats.get_mat("wood_dark"))
	var top := 1.8
	for s: float in [-1.0, 1.0]:
		rod(p, Vector3(s * 0.92, 0.06, -0.28), Vector3(s * 0.92, top, 0), 0.02, steel())
		rod(p, Vector3(s * 0.92, 0.06, 0.28), Vector3(s * 0.92, top, 0), 0.02, steel())
		rod(p, Vector3(s * 0.92, 0.7, -0.176), Vector3(s * 0.92, 0.7, 0.176), 0.012, steel())
	rod(p, Vector3(-0.95, top, 0), Vector3(0.95, top, 0), 0.022, steel())
	# fifteen pendulums: number i makes 40 + i swings a minute, so they drift apart and meet again every 60 seconds
	for i in 15:
		var per := 60.0 / (40.0 + i)
		var L := 9.81 * pow(per / TAU, 2.0)
		var piv := anim(node(p, Vector3(-0.77 + i * 0.11, top - 0.022, 0)), "swing", Vector3.RIGHT, TAU / per, 0.32)
		rod(piv, Vector3.ZERO, Vector3(0, -L, 0), 0.0012, black(), 4)
		cyl(piv, 0.008, 0.012, Vector3(0, -0.006, 0), brass(), Vector3.ZERO, -1.0, 8)
		sph(piv, 0.03, Vector3(0, -L - 0.03, 0), brass() if i % 2 == 0 else chrome(), 20)
	info(p, Vector3(0, 0.72, 0.52), "Дүүжингийн долгион", "Pendulum wave",
		"Урт нь бага багаар зөрөх 15 дүүжин өөр өөр хурдаар савлаж, могой шиг долгион, хоёр эгнээ, эмх замбараагүй байдлыг ээлжлэн үүсгээд 60 секунд тутамд дахин нэг эгнээнд орно.",
		"Fifteen pendulums of slightly different lengths swing at different rates. They drift through snaking waves, twin rows and chaos, and line up again every 60 seconds.", true)

func _sand_mat() -> StandardMaterial3D:
	if Mats.cache.has("chladni"): return Mats.cache["chladni"]
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new(); rng.seed = 2
	for yy in 256:
		for xx in 256:
			var u := xx / 255.0 * PI
			var v := yy / 255.0 * PI
			var f := absf(cos(3.0 * u) * cos(5.0 * v) - cos(5.0 * u) * cos(3.0 * v))
			if f < 0.16 and rng.randf() < (1.0 - f / 0.16):
				var c := 0.8 + rng.randf() * 0.2
				img.set_pixel(xx, yy, Color(0.95 * c, 0.9 * c, 0.74 * c, 1.0))
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = ImageTexture.create_from_image(img); mt.roughness = 1.0
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	Mats.cache["chladni"] = mt
	return mt

func b_chladni(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	var y := 0.85
	desk(p, 0.9, 0.8, y)
	var px := -0.14
	cyl(p, 0.09, 0.09, Vector3(px, y + 0.045, 0), black(), Vector3.ZERO, -1.0, 24)       # vibration generator
	ring(p, 0.09, 0.006, Vector3(px, y + 0.075, 0), steel())
	cyl(p, 0.01, 0.06, Vector3(px, y + 0.12, 0), steel(), Vector3.ZERO, -1.0, 10)
	box(p, Vector3(0.48, 0.004, 0.48), Vector3(px, y + 0.152, 0), Mats.solid(Color(0.015, 0.015, 0.02), 0.35, 0.6))
	var pm := PlaneMesh.new(); pm.size = Vector2(0.47, 0.47)
	M(p, pm, _sand_mat(), Vector3(px, y + 0.1548, 0))
	# tone generator with read-out and knob, cable, sand shaker
	box(p, Vector3(0.24, 0.11, 0.2), Vector3(0.3, y + 0.055, 0.14), dark())
	box(p, Vector3(0.14, 0.05, 0.004), Vector3(0.27, y + 0.065, 0.241), black())
	label(p, "1284 Гц", Vector3(0.27, y + 0.065, 0.245), 30, Color(0.4, 1.0, 0.6), 0.0008)
	cyl(p, 0.02, 0.02, Vector3(0.38, y + 0.06, 0.245), steel(), Vector3(90, 0, 0), -1.0, 16)
	tube(p, PackedVector3Array([Vector3(0.18, y + 0.03, 0.14), Vector3(0.1, y + 0.012, 0.16), Vector3(px + 0.12, y + 0.012, 0.1), Vector3(px + 0.08, y + 0.03, 0.03)]), 0.005, black(), 6)
	cyl(p, 0.03, 0.08, Vector3(0.32, y + 0.04, -0.22), Mats.glass(Color(0.9, 0.95, 1.0), 0.15), Vector3.ZERO, -1.0, 20)
	cyl(p, 0.026, 0.045, Vector3(0.32, y + 0.024, -0.22), Mats.solid(Color(0.93, 0.88, 0.72), 1.0), Vector3.ZERO, -1.0, 20)
	cyl(p, 0.031, 0.012, Vector3(0.32, y + 0.086, -0.22), steel(), Vector3.ZERO, -1.0, 20)
	info(p, Vector3(0, 0.71, 0.6), "Хладнийн хавтан", "Chladni plate",
		"Чичирч буй хавтан дээрх элс хөдөлгөөнгүй шугамууд руу үсрэн цуглана. Дууны өндрийг өөрчлөх бүрд шинэ хээ гарна: дуу авиаг нүдээр харж болдог.",
		"Sand on a vibrating plate jumps away to the lines that stay still. Every change of pitch draws a new pattern: sound made visible.")

func b_gravity_well(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.1))
	cyl(p, 0.74, 0.86, Vector3(0, 0.43, 0), dark(), Vector3.ZERO, -1.0, 48)
	ring(p, 0.73, 0.03, Vector3(0, 0.88, 0), steel())
	ring(p, 0.745, 0.006, Vector3(0, 0.3, 0), Mats.glow(Color(0.3, 0.75, 1.0), 1.4))
	var prof := PackedVector2Array()
	for i in 25:
		var r := 0.07 + 0.63 * pow(i / 24.0, 1.5)
		prof.append(Vector2(r, 0.93 - 0.048 / r))
	lathe(p, prof, two_sided(Color(0.02, 0.05, 0.16), 0.12, 0.2), 64)
	var grid := Mats.glow(Color(0.3, 0.7, 1.0), 1.2)
	for r: float in [0.12, 0.2, 0.3, 0.42, 0.56, 0.69]:
		ring(p, r, 0.0025, Vector3(0, 0.933 - 0.048 / r, 0), grid)
	for i in 12:
		var a := TAU * i / 12.0
		var ln := PackedVector3Array()
		for q in prof: ln.append(Vector3(cos(a) * q.x, q.y + 0.003, sin(a) * q.x))
		tube(p, ln, 0.002, grid, 4)
	cyl(p, 0.075, 0.2, Vector3(0, 0.15, 0), black(), Vector3.ZERO, -1.0, 24)
	sph(p, 0.05, Vector3(0, 0.26, 0), Mats.glow(Color(1.0, 0.8, 0.4), 3.0), 16)
	# steel balls in orbit: the closer to the centre, the faster
	for k in 4:
		var r: float = [0.55, 0.4, 0.27, 0.16][k]
		var orb := anim(node(p, Vector3.ZERO, Vector3(0, k * 97.0, 0)), "spin", Vector3.UP, 0.45 * pow(0.55 / r, 1.5))
		sph(orb, 0.018, Vector3(r, 0.93 - 0.048 / r + 0.02, 0), chrome(), 16)
	for s: float in [-1.0, 1.0]:
		box(p, Vector3(0.05, 0.02, 0.24), Vector3(s * 0.6, 0.9, 0.28), steel(), Vector3(-10, s * 40, 0))
	omni(p, Color(0.5, 0.75, 1.0), 0.8, 2.0, Vector3(0, 1.5, 0))
	info(p, Vector3(0, 0.72, 0.94), "Таталцлын хонхор", "Gravity well",
		"Нар шиг хүнд биет орон зайг ингэж хотойлгодог. Бөмбөлгүүд хонхрыг тойрон гарагууд шиг эргэж, төв рүү ойртох тусам хурдална.",
		"A heavy body such as the Sun bends space like this. The balls circle the well as planets do, and the closer they get to the centre the faster they go.", true)

func b_jacobs_ladder(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.14))
	box(p, Vector3(0.56, 0.9, 0.5), Vector3(0, 0.45, 0), dark())
	box(p, Vector3(0.6, 0.03, 0.54), Vector3(0, 0.915, 0), steel())
	for i in 7:
		box(p, Vector3(0.4, 0.01, 0.004), Vector3(0, 0.16 + i * 0.04, 0.252), black())
	box(p, Vector3(0.26, 0.15, 0.004), Vector3(0, 0.66, 0.252), paint(Color(0.95, 0.75, 0.05)))
	label(p, "10 000 V", Vector3(0, 0.66, 0.256), 44, Color(0.03, 0.03, 0.03), 0.0009)
	var cer := Mats.solid(Color(0.9, 0.9, 0.86), 0.3)
	for s: float in [-1.0, 1.0]:
		cyl(p, 0.035, 0.08, Vector3(s * 0.045, 0.97, 0), cer, Vector3.ZERO, 0.022, 16)
		rod(p, Vector3(s * 0.03, 1.0, 0), Vector3(s * 0.15, 1.92, 0), 0.006, copper())
	var tb := cym(0.22, 1.05, -1.0, 40)
	tb.cap_top = false; tb.cap_bottom = false
	M(p, tb, clear(), Vector3(0, 1.455, 0))
	ring(p, 0.22, 0.01, Vector3(0, 0.935, 0), black())
	ring(p, 0.22, 0.008, Vector3(0, 1.98, 0), steel())
	# the arc: strikes at the bottom where the rods are closest, rises with its own hot air, breaks at the top
	var arc := fxn(node(p, Vector3(0, 1.03, 0)), "climb", 0.55)
	arc.set("area", Vector2(0.85, 4.0))
	tube(arc, PackedVector3Array([Vector3(-0.03, 0, 0), Vector3(-0.017, 0.012, 0.004), Vector3(0, 0.02, -0.003), Vector3(0.016, 0.013, 0.003), Vector3(0.03, 0, 0)]), 0.004, Mats.glow(Color(0.8, 0.75, 1.0), 9.0), 5)
	omni(arc, Color(0.75, 0.7, 1.0), 1.2, 1.6, Vector3.ZERO)
	info(p, Vector3(0, 0.72, 0.52), "Авирагч нум", "Climbing arc (Jacob's ladder)",
		"Өндөр хүчдэл хоёр зэс савааны хамгийн ойр хэсэгт агаарыг нэвтлэн нум үүсгэнэ. Нум халсан агаартайгаа хамт дээш авирч, саваа холдох тусам сунаж тасраад, доороос дахин асна.",
		"High voltage breaks through the air where the two copper rods are closest. The arc rises with the air it heats, stretches as the rods spread apart, snaps and strikes again at the bottom.", true, 0.5)

func b_plasma_wall(p: Node3D) -> void:
	box(p, Vector3(1.9, 1.3, 0.05), Vector3(0, 0, 0.025), dark())
	var rng := RandomNumberGenerator.new(); rng.seed = 21
	for j in 2:
		for i in 3:
			var c := Vector3(-0.6 + i * 0.6, 0.36 - j * 0.58, 0.05)
			var col: Color = [Color(1.0, 0.3, 0.9), Color(0.4, 0.5, 1.0), Color(1.0, 0.45, 0.3)][(i + j) % 3]
			cyl(p, 0.25, 0.02, c + Vector3(0, 0, 0.005), Mats.solid(Color(0.01, 0.005, 0.02), 0.2), Vector3(90, 0, 0), -1.0, 48)
			ring(p, 0.25, 0.012, c + Vector3(0, 0, 0.02), steel(), Vector3(90, 0, 0))
			sph(p, 0.03, c + Vector3(0, 0, 0.03), Mats.glow(col.lerp(Color.WHITE, 0.5), 5.0), 12)
			var fil := anim(node(p, c + Vector3(0, 0, 0.03)), "spin", Vector3(0, 0, 1), (0.5 + rng.randf()) * (1.0 if (i + j) % 2 == 0 else -1.0))
			for k in 9:
				var a := TAU * k / 9.0 + rng.randf() * 0.5
				var pts := PackedVector3Array([Vector3.ZERO])
				for s in 6:
					a += rng.randf_range(-0.25, 0.25)
					pts.append(Vector3(cos(a), sin(a), 0.1) * (0.04 * (s + 1)))
				tube(fil, pts, 0.0022, Mats.glow(col, 4.0), 4)
			cyl(p, 0.245, 0.006, c + Vector3(0, 0, 0.042), Mats.glass(col.lerp(Color.WHITE, 0.6), 0.08), Vector3(90, 0, 0), -1.0, 48)
	omni(p, Color(0.9, 0.5, 1.0), 0.8, 2.2, Vector3(0, 0, 0.5))
	label(p, "ПЛАЗМ  ·  PLASMA", Vector3(0, -0.535, 0.052), 48, Color.WHITE, 0.0011)
	label(p, "бодисын дөрөв дэх төлөв  ·  the fourth state of matter", Vector3(0, -0.6, 0.052), 26, Color(0.6, 0.8, 1.0), 0.0011)

func _pt_cell(z: int) -> Vector2i:      # column 1..18, row 1..9 (8 and 9 are the two rows set below the table)
	if z == 1: return Vector2i(1, 1)
	if z == 2: return Vector2i(18, 1)
	if z <= 4: return Vector2i(z - 2, 2)
	if z <= 10: return Vector2i(z + 8, 2)
	if z <= 12: return Vector2i(z - 10, 3)
	if z <= 18: return Vector2i(z, 3)
	if z <= 36: return Vector2i(z - 18, 4)
	if z <= 54: return Vector2i(z - 36, 5)
	if z <= 56: return Vector2i(z - 54, 6)
	if z <= 71: return Vector2i(z - 54, 8)
	if z <= 86: return Vector2i(z - 68, 6)
	if z <= 88: return Vector2i(z - 86, 7)
	if z <= 103: return Vector2i(z - 86, 9)
	return Vector2i(z - 100, 7)

func _pt_cat(z: int) -> int:
	if z in [1, 6, 7, 8, 15, 16, 34]: return 0          # non-metals
	if z in [2, 10, 18, 36, 54, 86, 118]: return 1      # noble gases
	if z in [3, 11, 19, 37, 55, 87]: return 2           # alkali metals
	if z in [4, 12, 20, 38, 56, 88]: return 3           # alkaline earth metals
	if z in [5, 14, 32, 33, 51, 52]: return 4           # metalloids
	if z in [9, 17, 35, 53, 85, 117]: return 5          # halogens
	if z in [13, 31, 49, 50, 81, 82, 83, 84, 113, 114, 115, 116]: return 6      # other metals
	if z >= 57 and z <= 71: return 7                    # lanthanides
	if z >= 89 and z <= 103: return 8                   # actinides
	return 9                                            # transition metals

func b_periodic_table(root: Node3D) -> void:
	box(root, Vector3(2.5, 1.7, 0.04), Vector3(0, 0, 0.02), Mats.solid(Color(0.012, 0.014, 0.02), 0.5))
	var p := node(root, Vector3(0, -0.07, 0))
	var cols := [Color(0.2, 0.8, 0.35), Color(0.3, 0.75, 1.0), Color(1.0, 0.25, 0.2), Color(1.0, 0.55, 0.15), Color(0.15, 0.7, 0.65),
		Color(0.95, 0.85, 0.2), Color(0.55, 0.6, 0.7), Color(1.0, 0.45, 0.7), Color(0.8, 0.3, 0.9), Color(0.25, 0.4, 0.95)]
	var names := ["металл бус · non-metals", "идэвхгүй хий · noble gases", "шүлтийн металл · alkali metals", "шүлтлэг шороон · alkaline earths", "хагас металл · metalloids",
		"галоген · halogens", "бусад металл · other metals", "лантаноид · lanthanides", "актиноид · actinides", "шилжилтийн металл · transition metals"]
	var cw := 0.128
	var ch := 0.128
	var cells: Array = [[], [], [], [], [], [], [], [], [], []]
	var sym := ELEMENTS.split(" ")
	for z in range(1, 119):
		var cr := _pt_cell(z)
		var x := (cr.x - 9.5) * cw
		var y := 0.6 - (cr.y - 1) * ch - (0.05 if cr.y > 7 else 0.0)
		cells[_pt_cat(z)].append(Transform3D(Basis(), Vector3(x, y, 0.046)))
		label(p, sym[z - 1], Vector3(x, y - 0.012, 0.054), 40, Color.WHITE, 0.0011)
		label(p, str(z), Vector3(x - 0.038, y + 0.04, 0.054), 16, Color(0.85, 0.9, 1.0), 0.0011)
		if z in [29, 42, 79]:       # copper, molybdenum and gold: mined in Mongolia
			for s: float in [-1.0, 1.0]:
				box(p, Vector3(cw, 0.006, 0.006), Vector3(x, y + s * ch * 0.5, 0.056), Mats.glow(Color(1.0, 0.85, 0.3), 4.0))
				box(p, Vector3(0.006, ch, 0.006), Vector3(x + s * cw * 0.5, y, 0.056), Mats.glow(Color(1.0, 0.85, 0.3), 4.0))
	for c in 10:
		mmi(p, bxm(Vector3(cw - 0.01, ch - 0.01, 0.012)), Mats.glow(cols[c], 0.5), cells[c])
		var lx := -1.1 + (c % 5) * 0.46
		var ly := 0.64 - (c / 5) * 0.045 + 0.13
		box(p, Vector3(0.03, 0.03, 0.006), Vector3(lx, ly, 0.045), Mats.glow(cols[c], 1.2))
		var ll := label(p, names[c], Vector3(lx + 0.03, ly, 0.05), 17, Color(0.85, 0.88, 0.95), 0.0011)
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label(p, "ЭЛЕМЕНТИЙН ҮЕЛЭХ СИСТЕМ  ·  PERIODIC TABLE OF THE ELEMENTS", Vector3(-0.255, 0.48, 0.05), 30, Color.WHITE, 0.0011)
	label(p, "Монголын баялаг: зэс Cu, молибден Mo, алт Au  ·  Mined in Mongolia: copper, molybdenum, gold", Vector3(0, -0.64, 0.05), 24, Color(1.0, 0.85, 0.3), 0.0011)
	omni(p, Color(0.8, 0.85, 1.0), 0.5, 2.5, Vector3(0, 0, 0.7))
