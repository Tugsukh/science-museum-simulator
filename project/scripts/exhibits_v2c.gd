extends "res://scripts/exhibits_v2b.gd"
# VERSION 2 EXHIBITS, part C: life, the Gobi dig, the rooftop instruments and the Mongolian panels.

const V2C := [
	["holo_anatomy", "life", "Human body hologram", "Хүний биеийн голограмм", "holo_anatomy", null, "floor", 0.6, 2.15, [1.3, 1.6]],
	["dig_site", "earth", "Gobi dinosaur dig", "Говийн үлэг гүрвэлийн малтлага", "dig_site", null, "floor", 0.9, 1.0, [2.7, 2.0]],
	["obs_telescope", "space", "Observatory telescope (35 cm)", "Ажиглалтын дуран (35 см)", "obs_telescope", null, "floor", 0.7, 2.1, [1.6, 1.9]],
	["armillary", "space", "Armillary sundial", "Нарны цаг (огторгуйн бөмбөрцөг)", "armillary", null, "floor", 0.55, 1.75, [1.1, 1.4]],
	["weather_station", "earth", "Weather station", "Цаг уурын станц", "weather_station", null, "floor", 0.8, 3.1, [1.7, 1.6]],
	["mongol_sky", "space", "The Mongolian sky (star names)", "Монгол тэнгэр (оддын нэрс)", "mongol_sky", null, "wall", 1.0, 1.3],
	["gurragchaa", "space", "J. Gurragchaa, first Mongolian in space", "Ж. Гүррагчаа: анхны сансрын нисгэгч", "gurragchaa", null, "wall", 0.8, 1.0],
	# planet walk: true sizes next to a 1.39 m Sun (1 : 1 000 000 000)
	["pw_sun", "space", "Planet walk: the Sun (1.39 m)", "Гарагийн зам: Нар (1.39 м)", "planet_sun", null, "floor", 0.75, 2.0],
	["pw_mercury", "space", "Planet walk: Mercury", "Гарагийн зам: Буд", "planet_post", ["mercury", 0.0049, "БУД", "Mercury", "4 879", "58", "58"], "floor", 0.2, 1.6],
	["pw_venus", "space", "Planet walk: Venus", "Гарагийн зам: Сугар", "planet_post", ["venus", 0.0121, "СУГАР", "Venus", "12 104", "108", "108"], "floor", 0.2, 1.6],
	["pw_earth", "space", "Planet walk: Earth", "Гарагийн зам: Дэлхий", "planet_post", ["earth", 0.0128, "ДЭЛХИЙ", "Earth", "12 756", "150", "150"], "floor", 0.2, 1.6],
	["pw_mars", "space", "Planet walk: Mars", "Гарагийн зам: Ангараг", "planet_post", ["mars", 0.0068, "АНГАРАГ", "Mars", "6 792", "228", "228"], "floor", 0.2, 1.6],
	["pw_jupiter", "space", "Planet walk: Jupiter", "Гарагийн зам: Бархасбадь", "planet_post", ["jupiter", 0.143, "БАРХАСБАДЬ", "Jupiter", "142 984", "779", "779"], "floor", 0.2, 1.6],
	["pw_saturn", "space", "Planet walk: Saturn", "Гарагийн зам: Санчир", "planet_post", ["saturn", 0.1205, "САНЧИР", "Saturn", "120 536", "1 434", "1434"], "floor", 0.2, 1.6],
	["pw_uranus", "space", "Planet walk: Uranus", "Гарагийн зам: Тэнгэрийн ван", "planet_post", ["uranus", 0.0511, "ТЭНГЭРИЙН ВАН", "Uranus", "51 118", "2 873", "2873"], "floor", 0.2, 1.6],
	["pw_neptune", "space", "Planet walk: Neptune", "Гарагийн зам: Далайн ван", "planet_post", ["neptune", 0.0495, "ДАЛАЙН ВАН", "Neptune", "49 528", "4 495", "4495"], "floor", 0.2, 1.6],
]

func _init() -> void:
	super()
	var e := entry("foucault")
	if not e.is_empty():
		e[7] = 1.05; e[8] = preload("res://scripts/plan.gd").H
	add_rows(V2C)

# shimmering see-through material for holograms
func holo(col: Color, gain := 1.0) -> ShaderMaterial:
	var key := "holo:%s:%.2f" % [col.to_html(), gain]
	if Mats.cache.has(key): return Mats.cache[key]
	if not Mats.cache.has("holo_shader"):
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, blend_add;\nuniform vec4 col : source_color = vec4(0.2, 0.8, 1.0, 1.0);\nuniform float gain = 1.0;\nvoid fragment() {\n\tfloat f = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.0);\n\tvec3 w = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;\n\tfloat s = 0.65 + 0.35 * sin(w.y * 240.0 + TIME * 4.0);\n\tALBEDO = col.rgb * (0.06 + f * 1.2) * s * gain;\n}\n"
		Mats.cache["holo_shader"] = sh
	var m := ShaderMaterial.new()
	m.shader = Mats.cache["holo_shader"]
	m.set_shader_parameter("col", col); m.set_shader_parameter("gain", gain)
	Mats.cache[key] = m
	return m

# rounded limb from a to b
func limb(p: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> MeshInstance3D:
	var c := CapsuleMesh.new()
	c.radius = r; c.height = a.distance_to(b) + r * 2.0; c.radial_segments = 16; c.rings = 6
	var mi := M(p, c, mat, (a + b) * 0.5)
	mi.basis = aim((b - a).normalized())
	return mi

func b_holo_anatomy(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.14))
	cyl(p, 0.6, 0.3, Vector3(0, 0.15, 0), dark(), Vector3.ZERO, -1.0, 48)
	ring(p, 0.585, 0.02, Vector3(0, 0.3, 0), steel())
	ring(p, 0.605, 0.006, Vector3(0, 0.1, 0), Mats.glow(Color(0.3, 0.75, 1.0), 1.4))
	cyl(p, 0.42, 0.01, Vector3(0, 0.305, 0), Mats.glow(Color(0.25, 0.8, 1.0), 1.6), Vector3.ZERO, -1.0, 48)
	for k in 3:
		ring(p, 0.14 + k * 0.12, 0.004, Vector3(0, 0.312, 0), Mats.solid(Color(0.01, 0.02, 0.03), 0.3))
	slice(p, 0.42, 0.5, 1.9, Vector3(0, 1.26, 0), mist(Color(0.3, 0.8, 1.0), 0.02))
	var f := anim(node(p, Vector3(0, 0.36, 0)), "spin", Vector3.UP, 0.25)
	var skin := holo(Color(0.2, 0.75, 1.0), 1.0)
	var bone := Mats.glow(Color(0.85, 0.95, 1.0), 1.5)
	# skin: head, neck, chest, hips, arms, legs
	sph(f, 0.105, Vector3(0, 1.61, 0), skin, 24).scale = Vector3(0.9, 1.12, 1.0)
	limb(f, Vector3(0, 1.42, 0), Vector3(0, 1.5, 0), 0.05, skin)
	limb(f, Vector3(0, 0.98, 0), Vector3(0, 1.28, 0), 0.165, skin).scale = Vector3(1, 1, 0.62)
	sph(f, 0.17, Vector3(0, 0.87, 0), skin, 24).scale = Vector3(1, 0.7, 0.65)
	for s: float in [-1.0, 1.0]:
		limb(f, Vector3(s * 0.21, 1.37, 0), Vector3(s * 0.26, 1.09, 0), 0.045, skin)
		limb(f, Vector3(s * 0.26, 1.07, 0), Vector3(s * 0.29, 0.83, 0.03), 0.037, skin)
		sph(f, 0.045, Vector3(s * 0.3, 0.76, 0.04), skin, 14)
		limb(f, Vector3(s * 0.09, 0.82, 0), Vector3(s * 0.1, 0.5, 0), 0.075, skin)
		limb(f, Vector3(s * 0.1, 0.46, 0), Vector3(s * 0.1, 0.11, 0), 0.052, skin)
		limb(f, Vector3(s * 0.1, 0.035, -0.03), Vector3(s * 0.1, 0.035, 0.13), 0.035, skin)
		# bones of the arm and leg with their joints
		for seg: Array in [[Vector3(s * 0.2, 1.38, 0), Vector3(s * 0.26, 1.08, 0)], [Vector3(s * 0.26, 1.08, 0), Vector3(s * 0.29, 0.82, 0.03)],
				[Vector3(s * 0.09, 0.85, 0), Vector3(s * 0.1, 0.48, 0)], [Vector3(s * 0.1, 0.48, 0), Vector3(s * 0.1, 0.08, 0)]]:
			rod(f, seg[0], seg[1], 0.011, bone, 6)
			sph(f, 0.019, seg[0], bone, 8)
		rod(f, Vector3(0, 1.4, 0.02), Vector3(s * 0.2, 1.38, 0), 0.008, bone, 6)       # collar bone
		# ribs
		for i in 9:
			var ry := 1.35 - i * 0.04
			var rx := 0.115 + 0.03 * sin(i / 8.0 * PI)
			var rib := PackedVector3Array()
			for k in 9:
				var t := PI - k / 8.0 * PI * 0.92
				rib.append(Vector3(s * rx * sin(t), ry - 0.035 * (k / 8.0), -0.07 * cos(t) * -1.0 - 0.0))
			tube(f, rib, 0.005, bone, 4)
	# skull, jaw, spine, breast bone, pelvis
	sph(f, 0.085, Vector3(0, 1.625, 0), bone, 20).scale = Vector3(0.88, 1.05, 1.0)
	box(f, Vector3(0.09, 0.03, 0.08), Vector3(0, 1.535, 0.025), bone)
	for i in 22:
		var t := i / 21.0
		box(f, Vector3(0.034, 0.02, 0.03), Vector3(0, 0.88 + t * 0.6, -0.065 + 0.03 * sin(t * TAU)), bone)
	box(f, Vector3(0.03, 0.2, 0.012), Vector3(0, 1.24, 0.085), bone)
	ring(f, 0.105, 0.014, Vector3(0, 0.88, 0), bone, Vector3(15, 0, 0)).scale = Vector3(1, 1, 0.7)
	# organs: beating heart, lungs, brain, main vessels
	var heart := anim(node(f, Vector3(0.025, 1.22, 0.035)), "pulse", Vector3.UP, 7.3, 0.1)
	sph(heart, 0.045, Vector3.ZERO, Mats.glow(Color(1.0, 0.12, 0.12), 3.0), 16).scale = Vector3(1, 1.15, 0.9)
	for s: float in [-1.0, 1.0]:
		sph(f, 0.07, Vector3(s * 0.078, 1.24, 0.01), mist(Color(1.0, 0.5, 0.6), 0.13), 14).scale = Vector3(0.75, 1.3, 0.8)
		tube(f, PackedVector3Array([Vector3(0.02, 1.25, 0.03), Vector3(s * 0.03, 1.4, 0.02), Vector3(s * 0.035, 1.55, 0.03)]), 0.004, Mats.glow(Color(1.0, 0.15, 0.15), 2.0), 4)
		tube(f, PackedVector3Array([Vector3(0.02, 1.27, 0.03), Vector3(s * 0.19, 1.36, 0.02), Vector3(s * 0.25, 1.08, 0.02), Vector3(s * 0.285, 0.82, 0.045)]), 0.0035, Mats.glow(Color(1.0, 0.15, 0.15), 2.0), 4)
		tube(f, PackedVector3Array([Vector3(0.0, 0.92, 0.03), Vector3(s * 0.085, 0.82, 0.03), Vector3(s * 0.1, 0.48, 0.03), Vector3(s * 0.1, 0.1, 0.03)]), 0.004, Mats.glow(Color(1.0, 0.15, 0.15), 2.0), 4)
		tube(f, PackedVector3Array([Vector3(-0.01, 0.95, 0.01), Vector3(s * 0.075, 0.82, 0.0), Vector3(s * 0.085, 0.48, 0.0), Vector3(s * 0.085, 0.1, 0.0)]), 0.004, Mats.glow(Color(0.2, 0.35, 1.0), 2.0), 4)
	tube(f, PackedVector3Array([Vector3(0.02, 1.2, 0.03), Vector3(0.0, 1.05, 0.03), Vector3(0.0, 0.92, 0.03)]), 0.006, Mats.glow(Color(1.0, 0.15, 0.15), 2.0), 4)
	sph(f, 0.065, Vector3(0, 1.64, 0), mist(Color(1.0, 0.6, 0.7), 0.3), 14).scale = Vector3(0.95, 0.85, 1.1)
	# scanning ring
	var scan := anim(node(p, Vector3(0, 1.3, 0)), "bob", Vector3.UP, 0.8, 0.8)
	ring(scan, 0.44, 0.006, Vector3.ZERO, Mats.glow(Color(0.3, 0.9, 1.0), 4.0))
	omni(p, Color(0.3, 0.8, 1.0), 0.8, 2.2, Vector3(0, 1.3, 0.5))
	info(p, Vector3(0, 0.72, 0.86), "Хүний биеийн голограмм", "Human body hologram",
		"Арьсны цаана юу байдгийг давхарга давхаргаар нь үзээрэй: 206 яс, минутад 70 орчим удаа цохилох зүрх, улаан артери, хөх вен. Зүрх өдөрт 7000 орчим литр цус шахдаг.",
		"See what lies under the skin layer by layer: 206 bones, a heart that beats about 70 times a minute, red arteries and blue veins. The heart pumps about 7,000 litres of blood a day.", true)

func b_dig_site(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.14))
	var wood := Mats.get_mat("wood")
	var sand := Mats.get_mat("sand")
	var W := 2.5
	var D := 1.6
	for s: float in [-1.0, 1.0]:
		box(p, Vector3(W + 0.08, 0.3, 0.08), Vector3(0, 0.15, s * D * 0.5), wood)
		box(p, Vector3(0.08, 0.3, D), Vector3(s * W * 0.5, 0.15, 0), wood)
	box(p, Vector3(W - 0.06, 0.22, D - 0.06), Vector3(0, 0.11, 0), sand)
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	for i in 16:
		var rr := rng.randf_range(0.2, 0.42)
		sph(p, rr, Vector3(rng.randf_range(-0.95, 0.95), 0.185, rng.randf_range(-0.5, 0.5)), sand, 14).scale = Vector3(1, 0.22, 1)
	var bone := Mats.noise_mat(Color(0.5, 0.4, 0.28), Color(0.86, 0.78, 0.6), 7.0, 0.85, 2)
	var by := 0.27
	# back bone: neck, body and long tail in a gentle S, each vertebra with its spine
	var spine := PackedVector3Array()
	for i in 34:
		var t := i / 33.0
		spine.append(Vector3(-0.62 + t * 1.75, by + 0.03 * sin(t * PI) + (0.02 if t < 0.2 else 0.0), -0.12 + 0.34 * t * t - 0.1 * sin(t * PI * 1.5) * (1.0 - t)))
	for i in spine.size():
		var t := i / 33.0
		var sc := 1.0 - 0.72 * maxf(0.0, t - 0.35) / 0.65
		var dir := (spine[mini(i + 1, 33)] - spine[maxi(i - 1, 0)]).normalized()
		var bs := Basis(Vector3.UP, atan2(dir.x, dir.z))
		M(p, bxm(Vector3(0.05, 0.045, 0.042) * sc), bone, spine[i]).basis = bs
		if i % 2 == 0 and t < 0.8: M(p, bxm(Vector3(0.012, 0.07 * sc, 0.03 * sc)), bone, spine[i] + Vector3(0, 0.045 * sc, 0)).basis = bs
	# ribs standing out of the sand
	for i in 10:
		var c := spine[8 + i]
		var h := 0.2 + 0.06 * sin(i / 9.0 * PI)
		var rib := PackedVector3Array()
		for k in 9:
			var a := k / 8.0 * PI * 0.8
			rib.append(c + Vector3(0.012 * k, sin(a) * h, (1.0 - cos(a)) * 0.2))
		tube(p, rib, 0.011, bone, 5)
	# skull with beak and neck frill (a Protoceratops, the commonest dinosaur of the Gobi)
	var sk := node(p, Vector3(-0.78, by + 0.04, -0.1), Vector3(0, 0, 8))
	sph(sk, 0.1, Vector3.ZERO, bone, 18).scale = Vector3(1.5, 0.85, 0.85)
	cyl(sk, 0.06, 0.16, Vector3(-0.2, -0.02, 0), bone, Vector3(0, 0, 100), 0.004, 12)
	cyl(sk, 0.17, 0.025, Vector3(0.15, 0.06, 0), bone, Vector3(0, 0, 62), -1.0, 20)
	sph(sk, 0.03, Vector3(-0.05, 0.03, 0.075), Mats.solid(Color(0.1, 0.08, 0.06), 0.9), 10)
	box(sk, Vector3(0.22, 0.025, 0.06), Vector3(-0.1, -0.085, 0.01), bone, Vector3(0, 0, -6))
	# limb bones and claws, half buried
	for l: Array in [[Vector3(-0.2, by, 0.12), Vector3(-0.32, by + 0.02, 0.36), 0.02], [Vector3(-0.32, by + 0.02, 0.36), Vector3(-0.5, by, 0.44), 0.015],
			[Vector3(0.28, by, 0.16), Vector3(0.12, by + 0.03, 0.45), 0.026], [Vector3(0.12, by + 0.03, 0.45), Vector3(0.36, by, 0.6), 0.02],
			[Vector3(0.36, by, 0.6), Vector3(0.5, by, 0.62), 0.012], [Vector3(0.36, by, 0.6), Vector3(0.49, by, 0.66), 0.012]]:
		rod(p, l[0], l[1], l[2], bone, 8)
		sph(p, float(l[2]) * 1.5, l[0], bone, 8)
	# string grid with corner pegs
	var strm := Mats.solid(Color(0.92, 0.92, 0.88), 0.8)
	for i in 6:
		var x := -W * 0.5 + i * W / 5.0
		rod(p, Vector3(x, 0.34, -D * 0.5), Vector3(x, 0.34, D * 0.5), 0.002, strm, 4)
		for s: float in [-1.0, 1.0]:
			rod(p, Vector3(x, 0.3, s * D * 0.5), Vector3(x, 0.4, s * D * 0.5), 0.008, wood, 6)
	for i in 4:
		var z := -D * 0.5 + i * D / 3.0
		rod(p, Vector3(-W * 0.5, 0.34, z), Vector3(W * 0.5, 0.34, z), 0.002, strm, 4)
	# tools: brushes, trowel, bucket, scale bar, number tags, plaster jacket, notebook
	for b: Array in [[Vector3(0.62, by, -0.52), 25.0], [Vector3(-0.3, by, -0.58), -40.0]]:
		var bn := node(p, b[0], Vector3(0, b[1], 0))
		rod(bn, Vector3(0, 0.012, 0), Vector3(0.16, 0.012, 0), 0.009, wood, 8)
		box(bn, Vector3(0.05, 0.016, 0.05), Vector3(0.185, 0.012, 0), Mats.solid(Color(0.75, 0.65, 0.4), 0.9))
	var tw := node(p, Vector3(0.95, by + 0.01, 0.25), Vector3(0, 70, 0))
	box(tw, Vector3(0.12, 0.004, 0.07), Vector3.ZERO, steel())
	rod(tw, Vector3(0.06, 0.01, 0), Vector3(0.17, 0.03, 0), 0.012, wood, 8)
	cyl(p, 0.1, 0.2, Vector3(1.0, by + 0.09, -0.55), paint(Color(0.1, 0.25, 0.6)), Vector3.ZERO, 0.125, 20)
	for i in 5:
		box(p, Vector3(0.1, 0.012, 0.03), Vector3(-0.2 + i * 0.1, by + 0.01, 0.7), white() if i % 2 == 0 else black())
	for t: Array in [[Vector3(-0.55, by + 0.02, 0.05), "1"], [Vector3(0.1, by + 0.02, -0.25), "2"], [Vector3(0.75, by + 0.02, 0.45), "3"]]:
		box(p, Vector3(0.06, 0.05, 0.004), t[0], paint(Color(0.95, 0.8, 0.1)), Vector3(-20, 0, 0))
		label(p, t[1], t[0] + Vector3(0, 0.0, 0.004), 40, Color(0.05, 0.05, 0.05), 0.0009, Vector3(-20, 0, 0))
	sph(p, 0.16, Vector3(-0.92, by + 0.05, 0.5), Mats.solid(Color(0.9, 0.89, 0.85), 0.95), 14).scale = Vector3(1.3, 0.6, 0.9)
	box(p, Vector3(0.16, 0.015, 0.21), Vector3(0.55, by + 0.008, 0.68), Mats.solid(Color(0.3, 0.12, 0.08), 0.8), Vector3(0, 12, 0))
	# work lamp on a tripod
	var top := Vector3(-1.2, 1.5, -0.72)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		rod(p, top, Vector3(top.x + cos(a) * 0.28, 0.0, top.z + sin(a) * 0.28), 0.01, black(), 6)
	var head := node(p, top + Vector3(0, 0.08, 0), Vector3(-40, -125, 0))
	box(head, Vector3(0.24, 0.15, 0.07), Vector3.ZERO, paint(Color(0.9, 0.7, 0.05)))
	box(head, Vector3(0.2, 0.11, 0.01), Vector3(0, 0, 0.036), Mats.glow(Color(1.0, 0.9, 0.7), 4.0))
	omni(p, Color(1.0, 0.88, 0.65), 1.6, 3.2, top + Vector3(0.3, 0.0, 0.25))
	info(p, Vector3(0, 0.72, 1.02), "Говийн малтлага", "Gobi dinosaur dig",
		"Монголын говь бол дэлхийн хамгийн баялаг үлэг гүрвэлийн олдворт газрын нэг. Палеонтологичид утсан тороор талбайг хувааж, ясыг багсаар нямбай ил гаргаад гипсээр бүрж авч явдаг. Энэ бол протоцератопс.",
		"The Mongolian Gobi is one of the richest dinosaur sites on Earth. Palaeontologists divide the ground with a string grid, free the bones with brushes and carry them away in plaster jackets. This one is a Protoceratops.", true)

func b_obs_telescope(root: Node3D) -> void:
	var p := node(root, Vector3(-0.15, 0, -0.1))
	cyl(p, 0.32, 0.06, Vector3(0, 0.03, 0), steel(), Vector3.ZERO, -1.0, 24)
	cyl(p, 0.11, 0.95, Vector3(0, 0.5, 0), paint(Color(0.85, 0.85, 0.83)), Vector3.ZERO, 0.09, 24)
	cyl(p, 0.14, 0.04, Vector3(0, 0.99, 0), black(), Vector3.ZERO, -1.0, 24)
	# the mount turns about an axis that points at the North Star (48 degrees up, towards the back of the exhibit)
	var polar := node(p, Vector3(0, 1.01, 0), Vector3(-42, 0, 0))
	cyl(polar, 0.13, 0.1, Vector3(0, 0.05, 0), black(), Vector3.ZERO, -1.0, 24)
	ring(polar, 0.13, 0.008, Vector3(0, 0.1, 0), brass())
	var fork := node(polar, Vector3(0, 0.1, 0), Vector3(0, 25, 0))
	box(fork, Vector3(0.6, 0.06, 0.2), Vector3(0, 0.03, 0), dark())
	for s: float in [-1.0, 1.0]:
		box(fork, Vector3(0.05, 0.5, 0.16), Vector3(s * 0.275, 0.3, 0), dark())
		cyl(fork, 0.05, 0.03, Vector3(s * 0.31, 0.45, 0), brass(), Vector3(0, 0, 90), -1.0, 20)
	var ota := node(fork, Vector3(0, 0.45, 0), Vector3(65, 0, 0))
	cyl(ota, 0.22, 0.75, Vector3(0, 0.1, 0), paint(Color(0.9, 0.42, 0.08)), Vector3.ZERO, -1.0, 40)
	ring(ota, 0.223, 0.012, Vector3(0, 0.47, 0), black())
	ring(ota, 0.223, 0.012, Vector3(0, -0.27, 0), black())
	cyl(ota, 0.215, 0.006, Vector3(0, 0.474, 0), Mats.glass(Color(0.6, 0.8, 1.0), 0.25), Vector3.ZERO, -1.0, 40)
	cyl(ota, 0.07, 0.02, Vector3(0, 0.48, 0), black(), Vector3.ZERO, -1.0, 24)
	var dew := cym(0.232, 0.3, -1.0, 40)
	dew.cap_top = false; dew.cap_bottom = false
	M(ota, dew, two_sided(Color(0.02, 0.02, 0.022), 0.8), Vector3(0, 0.62, 0))
	cyl(ota, 0.18, 0.04, Vector3(0, -0.29, 0), black(), Vector3.ZERO, -1.0, 32)
	cyl(ota, 0.03, 0.1, Vector3(0, -0.35, 0), chrome(), Vector3.ZERO, -1.0, 16)
	box(ota, Vector3(0.06, 0.06, 0.06), Vector3(0, -0.41, 0), black())
	cyl(ota, 0.022, 0.1, Vector3(0, -0.41, -0.07), black(), Vector3(90, 0, 0), -1.0, 16)
	cyl(ota, 0.025, 0.02, Vector3(0, -0.41, -0.125), Mats.solid(Color(0.02, 0.02, 0.02), 0.9), Vector3(90, 0, 0), -1.0, 16)
	cyl(ota, 0.03, 0.3, Vector3(0.17, 0.18, -0.19), white(), Vector3.ZERO, -1.0, 16)        # finder scope
	for yy: float in [0.08, 0.28]:
		box(ota, Vector3(0.03, 0.02, 0.06), Vector3(0.15, yy, -0.17), black(), Vector3(0, 40, 0))
	# hand controller with cable, red lamp, observer's steps
	box(p, Vector3(0.07, 0.16, 0.03), Vector3(0.05, 0.7, 0.115), black())
	box(p, Vector3(0.05, 0.03, 0.004), Vector3(0.05, 0.74, 0.131), Mats.glow(Color(1.0, 0.15, 0.1), 1.5))
	tube(p, PackedVector3Array([Vector3(0.05, 0.62, 0.115), Vector3(0.06, 0.45, 0.16), Vector3(0.1, 0.5, 0.12), Vector3(0.09, 0.9, 0.1)]), 0.004, black(), 5)
	var wood := Mats.get_mat("wood_dark")
	box(p, Vector3(0.5, 0.2, 0.34), Vector3(0.6, 0.1, 0.38), wood)
	box(p, Vector3(0.5, 0.2, 0.17), Vector3(0.6, 0.3, 0.295), wood)
	info(p, Vector3(0.15, 0.72, 0.84), "Ажиглалтын дуран", "Observatory telescope",
		"35 см толь бүхий дуран хүний нүднээс 2500 дахин их гэрэл цуглуулна. Тэнхлэг нь Алтан гадас руу чиглэсэн тул Дэлхийн эргэлтийг дагаж оддыг хараанд барина. Саран дээрх тогоо, Санчирын цагираг, Бархасбадийн дагуулуудыг хараарай.",
		"With its 35 cm mirror this telescope gathers 2,500 times more light than the eye. Its axis points at the North Star, so it can follow the stars as the Earth turns. Look for lunar craters, Saturn's rings and the moons of Jupiter.", true)

func b_armillary(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.14))
	var stone := Mats.get_mat("granite")
	cyl(p, 0.32, 0.08, Vector3(0, 0.04, 0), stone, Vector3.ZERO, -1.0, 32)
	cyl(p, 0.2, 0.66, Vector3(0, 0.41, 0), stone, Vector3.ZERO, 0.17, 32)
	cyl(p, 0.25, 0.06, Vector3(0, 0.77, 0), stone, Vector3.ZERO, -1.0, 32)
	var br := brass()
	var c := Vector3(0, 1.27, 0)
	var R := 0.4
	cyl(p, 0.03, 0.1, Vector3(0, 0.84, 0), br, Vector3.ZERO, 0.05, 16)
	ring(p, R, 0.012, c, br)                              # horizon
	ring(p, R + 0.014, 0.012, c, br, Vector3(0, 0, 90))  # meridian, north to south
	# everything that belongs to the sky turns about the pole: 47.9 degrees up, pointing north (the back of the exhibit)
	var sky := node(p, c, Vector3(-42.1, 0, 0))
	var band := cym(R - 0.02, 0.06, -1.0, 64)
	band.cap_top = false; band.cap_bottom = false
	M(sky, band, two_sided(Color(0.85, 0.62, 0.25), 0.3, 1.0))        # equator = hour ring
	for i in 24:
		var a := TAU * i / 24.0
		box(sky, Vector3(0.004, 0.05 if i % 6 == 0 else 0.03, 0.006), Vector3(cos(a) * (R - 0.024), 0, sin(a) * (R - 0.024)), black(), Vector3(0, -rad_to_deg(a), 0))
	for s: float in [-1.0, 1.0]:
		ring(sky, R * 0.9178, 0.006, Vector3(0, s * R * 0.397, 0), br)       # tropics
		ring(sky, R * 0.397, 0.006, Vector3(0, s * R * 0.9178, 0), br)       # polar circles
	ring(sky, R - 0.03, 0.008, Vector3.ZERO, br, Vector3(23.4, 0, 0))         # ecliptic, the path of the Sun
	rod(sky, Vector3(0, -R - 0.12, 0), Vector3(0, R + 0.12, 0), 0.006, br)   # the rod whose shadow tells the time
	cyl(sky, 0.02, 0.07, Vector3(0, R + 0.15, 0), br, Vector3.ZERO, 0.0, 12)
	box(sky, Vector3(0.07, 0.07, 0.003), Vector3(0, -R - 0.1, 0), br)
	sph(sky, 0.05, Vector3.ZERO, Mats.solid(Color(0.1, 0.25, 0.5), 0.3, 0.6), 20)
	info(p, Vector3(0, 0.72, 0.72), "Нарны цаг", "Armillary sundial",
		"Савааны сүүдэр цагийн цагираг дээр унаж цаг заана. Саваа нь Алтан гадас од руу, өөрөөр хэлбэл Дэлхийн тэнхлэгийн дагуу чиглэдэг: Улаанбаатарт тэнгэрийн хаяанаас 48 градус өндөрт.",
		"The shadow of the rod falls on the hour ring and tells the time. The rod points at the North Star, along the Earth's own axis: in Ulaanbaatar that is 48 degrees above the horizon.", true, 0.5)

func b_weather_station(root: Node3D) -> void:
	var p := node(root, Vector3(0, 0, -0.12))
	var galv := steel()
	var wh := paint(Color(0.9, 0.9, 0.88))
	box(p, Vector3(0.5, 0.06, 0.5), Vector3(0, 0.03, 0), Mats.get_mat("concrete"))
	rod(p, Vector3(0, 0.06, 0), Vector3(0, 2.9, 0), 0.03, galv, 12)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		rod(p, Vector3(cos(a) * 0.6, 0.02, sin(a) * 0.6), Vector3(0, 1.9, 0), 0.004, galv, 4)
		cyl(p, 0.03, 0.04, Vector3(cos(a) * 0.6, 0.02, sin(a) * 0.6), galv, Vector3.ZERO, -1.0, 10)
	# cross arm with cup anemometer (wind speed) and vane (wind direction), lightning rod
	rod(p, Vector3(-0.45, 2.75, 0), Vector3(0.45, 2.75, 0), 0.015, galv)
	for s: float in [-1.0, 1.0]:
		rod(p, Vector3(s * 0.45, 2.75, 0), Vector3(s * 0.45, 2.95, 0), 0.008, galv)
	var cups := anim(node(p, Vector3(-0.45, 2.96, 0)), "spin", Vector3.UP, 7.0)
	for i in 3:
		var a := TAU * i / 3.0
		rod(cups, Vector3.ZERO, Vector3(cos(a) * 0.12, 0, sin(a) * 0.12), 0.004, black(), 6)
		sph(cups, 0.04, Vector3(cos(a) * 0.14, 0, sin(a) * 0.14), black(), 12)
	var vane := anim(node(p, Vector3(0.45, 2.96, 0)), "swing", Vector3.UP, 0.5, 0.45)
	rod(vane, Vector3(-0.2, 0, 0), Vector3(0.18, 0, 0), 0.005, black(), 6)
	box(vane, Vector3(0.14, 0.1, 0.004), Vector3(-0.2, 0, 0), black())
	cyl(vane, 0.015, 0.05, Vector3(0.2, 0, 0), black(), Vector3(0, 0, -90), 0.0, 8)
	rod(p, Vector3(0, 2.9, 0), Vector3(0, 3.1, 0), 0.004, galv, 6)
	# thermometer and humidity sensor inside a stack of white plates, solar panel, data logger with aerial
	rod(p, Vector3(0, 1.95, 0), Vector3(0.3, 1.95, 0), 0.01, galv)
	for i in 9:
		cyl(p, 0.07, 0.008, Vector3(0.3, 1.8 + i * 0.022, 0), wh, Vector3.ZERO, 0.055, 20)
	box(p, Vector3(0.45, 0.012, 0.32), Vector3(0, 1.55, 0.14), Mats.solid(Color(0.02, 0.03, 0.1), 0.15, 0.4), Vector3(50, 0, 0))
	box(p, Vector3(0.26, 0.32, 0.14), Vector3(0, 1.12, 0.1), wh)
	rod(p, Vector3(0.1, 1.28, 0.1), Vector3(0.1, 1.5, 0.1), 0.003, black(), 4)
	sph(p, 0.006, Vector3(-0.08, 1.2, 0.172), Mats.glow(Color(0.2, 1.0, 0.3), 4.0), 6)
	# rain gauge on its own post
	rod(p, Vector3(0.62, 0, 0.25), Vector3(0.62, 0.5, 0.25), 0.02, galv)
	cyl(p, 0.09, 0.3, Vector3(0.62, 0.65, 0.25), galv, Vector3.ZERO, -1.0, 24)
	ring(p, 0.09, 0.006, Vector3(0.62, 0.8, 0.25), brass())
	# louvred instrument shelter on legs
	var sx := -0.58
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			rod(p, Vector3(sx + a * 0.19, 0, 0.2 + b * 0.19), Vector3(sx + a * 0.19, 1.1, 0.2 + b * 0.19), 0.012, wh)
	box(p, Vector3(0.42, 0.4, 0.42), Vector3(sx, 1.3, 0.2), wh)
	for i in 8:
		box(p, Vector3(0.44, 0.012, 0.44), Vector3(sx, 1.14 + i * 0.045, 0.2), wh, Vector3(0, 0, 0))
	box(p, Vector3(0.5, 0.02, 0.5), Vector3(sx, 1.52, 0.2), wh, Vector3(6, 0, 0))
	info(p, Vector3(0, 0.72, 0.72), "Цаг уурын станц", "Weather station",
		"Аяган хэмжигч салхины хурдыг, сум чиглэлийг, цагаан хавтангийн доторх мэдрэгч агаарын температур, чийгийг, цилиндр сав хур тунадасыг хэмжинэ. Нарны хавтан бүгдийг тэжээнэ.",
		"The spinning cups measure wind speed and the vane its direction, the sensor inside the white plates reads temperature and humidity, and the cylinder collects rain. A solar panel powers it all.", true, 0.5)

func b_planet_post(p: Node3D, a: Array) -> void:
	var d: float = a[1]
	cyl(p, 0.16, 0.015, Vector3(0, 0.0075, 0), steel(), Vector3.ZERO, -1.0, 24)
	cyl(p, 0.02, 1.2, Vector3(0, 0.6, 0), dark(), Vector3.ZERO, -1.0, 12)
	# the planet at its true size next to a 1.39 m Sun, held in a clear disc so that the small ones can be found
	var c := Vector3(0, 1.4, 0)
	cyl(p, 0.17, 0.02, c, clear(), Vector3(90, 0, 0), -1.0, 48)
	ring(p, 0.17, 0.008, c, steel(), Vector3(90, 0, 0))
	sph(p, d * 0.5, c, planet_mat(a[0]), 32)
	if a[0] == "saturn":
		ring(p, d * 0.92, d * 0.24, c, mist(Color(0.85, 0.78, 0.6), 0.55), Vector3(64, 0, 0)).scale = Vector3(1, 0.02, 1)
	if d < 0.03:
		ring(p, 0.03, 0.0015, c + Vector3(0, 0, 0.012), Mats.glow(Color(1.0, 0.85, 0.3), 2.5), Vector3(90, 0, 0))     # marker ring round a tiny planet
	box(p, Vector3(0.03, 0.03, 0.12), Vector3(0, 1.0, 0.07), dark())
	var t := node(p, Vector3(0, 0.96, 0.15), Vector3(-30, 0, 0))
	box(t, Vector3(0.34, 0.22, 0.012), Vector3(0, 0.11, 0), Mats.solid(Color(0.02, 0.022, 0.03), 0.8))
	box(t, Vector3(0.34, 0.006, 0.014), Vector3(0, 0.217, 0), Mats.glow(Color(1.0, 0.85, 0.3), 1.6))
	label(t, a[2], Vector3(0, 0.18, 0.008), 44, Color.WHITE, 0.0006)
	label(t, a[3], Vector3(0, 0.148, 0.008), 30, Color(0.55, 0.8, 1.0), 0.0006)
	label(t, "Диаметр %s км  ·  Diameter %s km" % [a[4], a[4]], Vector3(0, 0.112, 0.008), 22, Color(0.92, 0.92, 0.92), 0.0006)
	label(t, "Нарнаас %s сая км. Энэ масштабаар %s м зайд байх ёстой." % [a[5], a[6]], Vector3(0, 0.072, 0.008), 22, Color(0.92, 0.92, 0.92), 0.0006)
	label(t, "%s million km from the Sun. At this scale it belongs %s m away." % [a[5], a[6]], Vector3(0, 0.04, 0.008), 20, Color(0.62, 0.72, 0.84), 0.0006)

func b_mongol_sky(p: Node3D) -> void:
	box(p, Vector3(2.0, 1.3, 0.04), Vector3(0, 0, 0.02), Mats.solid(Color(0.008, 0.012, 0.035), 0.6))
	box(p, Vector3(2.0, 0.008, 0.045), Vector3(0, 0.646, 0.0225), Mats.glow(Color(0.95, 0.75, 0.3), 1.6))
	var rng := RandomNumberGenerator.new(); rng.seed = 12
	var dots: Array = []
	for i in 140:
		dots.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.25, 0.8)), Vector3(rng.randf_range(-0.3, 0.97), rng.randf_range(-0.62, 0.62), 0.042)))
	mmi(p, spm(0.005, 6), Mats.glow(Color(0.7, 0.8, 1.0), 2.0), dots)
	var pole := Vector3(0.62, 0.3, 0.046)
	var k := 0.022                 # metres per degree of sky
	var rot := deg_to_rad(20.0)
	# right ascension (hours), declination (degrees), brightness (magnitude)
	var stars := [[11.06, 61.75, 1.8], [11.03, 56.38, 2.4], [11.90, 53.69, 2.4], [12.26, 57.03, 3.3], [12.90, 55.96, 1.8], [13.40, 54.93, 2.2], [13.79, 49.31, 1.9],
		[2.53, 89.26, 2.0], [17.54, 86.59, 4.4], [16.77, 82.04, 4.2], [15.73, 77.79, 4.3], [14.85, 74.16, 2.1], [15.35, 71.83, 3.0], [16.29, 75.75, 5.0]]
	var pos: Array = []
	var starm := Mats.glow(Color(0.95, 0.97, 1.0), 6.0)
	for s: Array in stars:
		var th: float = deg_to_rad(float(s[0]) * 15.0) + rot
		var r: float = (90.0 - float(s[1])) * k
		var q := pole + Vector3(cos(th) * r, sin(th) * r, 0)
		pos.append(q)
		sph(p, 0.021 - float(s[2]) * 0.003, q, starm, 10)
	var line := Mats.glow(Color(0.35, 0.6, 1.0), 1.6)
	for ln: Array in [[0, 1], [1, 2], [2, 3], [3, 0], [3, 4], [4, 5], [5, 6], [7, 8], [8, 9], [9, 10], [10, 11], [11, 12], [12, 13], [13, 10]]:
		rod(p, pos[ln[0]], pos[ln[1]], 0.002, line, 4)
	# the pointer stars lead to the Golden Stake
	var a0: Vector3 = pos[0]
	var a7: Vector3 = pos[7]
	for i in 9:
		rod(p, a0.lerp(a7, 0.08 + i * 0.1), a0.lerp(a7, 0.13 + i * 0.1), 0.0015, Mats.glow(Color(1.0, 0.85, 0.3), 2.5), 4)
	ring(p, 0.045, 0.002, a7, Mats.glow(Color(1.0, 0.85, 0.3), 3.0), Vector3(90, 0, 0))
	label(p, "Алтан гадас", a7 + Vector3(0.0, 0.085, 0.004), 34, Color(1.0, 0.85, 0.3), 0.0011)
	label(p, "Долоон бурхан", Vector3(0.2, -0.42, 0.05), 34, Color(0.75, 0.88, 1.0), 0.0011)
	label(p, "Бага долоон бурхан", Vector3(0.67, -0.12, 0.05), 24, Color(0.6, 0.75, 0.95), 0.0011)
	# names
	var lx := -0.94
	var t0 := label(p, "МОНГОЛ ТЭНГЭР", Vector3(lx, 0.52, 0.05), 60, Color.WHITE, 0.0011)
	var t1 := label(p, "The Mongolian sky", Vector3(lx, 0.44, 0.05), 34, Color(0.55, 0.8, 1.0), 0.0011)
	t0.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var rows := [["Алтан гадас", "North Star: the Golden Stake"], ["Долоон бурхан", "Big Dipper: the Seven Gods"], ["Мичид", "Pleiades"],
		["Гурван марал", "Orion's Belt: the Three Deer"], ["Тэнгэрийн заадас", "Milky Way: the Seam of the Sky"], ["Цолмон", "Venus"]]
	for i in rows.size():
		var y := 0.32 - i * 0.105
		var m1 := label(p, rows[i][0], Vector3(lx, y, 0.05), 34, Color(1.0, 0.88, 0.5), 0.0011)
		var m2 := label(p, rows[i][1], Vector3(lx, y - 0.043, 0.05), 22, Color(0.7, 0.78, 0.9), 0.0011)
		m1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; m2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var f1 := label(p, "Нүүдэлчид Алтан гадсаар зүг чигээ олж, Мичидээр улирлаа тогтоодог байв.", Vector3(lx, -0.52, 0.05), 21, Color(0.9, 0.9, 0.9), 0.0011)
	var f2 := label(p, "Nomads found their way by the Golden Stake and told the season by the Pleiades.", Vector3(lx, -0.565, 0.05), 20, Color(0.62, 0.72, 0.84), 0.0011)
	f1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; f2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	omni(p, Color(0.7, 0.8, 1.0), 0.4, 2.2, Vector3(0, 0, 0.7))

func b_gurragchaa(p: Node3D) -> void:
	box(p, Vector3(1.6, 1.0, 0.04), Vector3(0, 0, 0.02), Mats.solid(Color(0.01, 0.013, 0.03), 0.6))
	for i in 3:      # red, blue, red: the colours of the Mongolian flag
		box(p, Vector3(1.6 / 3.0, 0.012, 0.045), Vector3(-1.6 / 3.0 + i * 1.6 / 3.0, 0.494, 0.0225), Mats.glow(Color(0.1, 0.35, 1.0) if i == 1 else Color(1.0, 0.12, 0.1), 2.0))
	# the Earth and the orbit of Soyuz 39
	var c := Vector3(0.47, -0.02, 0.2)
	var earth := sph(p, 0.17, c, planet_mat("earth"), 40)
	earth.rotation_degrees = Vector3(20, 160, 0)
	sph(p, 0.176, c, mist(Color(0.4, 0.65, 1.0), 0.1), 24)
	var plane := node(p, c, Vector3(62, 0, 18))
	ring(plane, 0.27, 0.0015, Vector3.ZERO, Mats.glow(Color(0.8, 0.9, 1.0), 2.5))
	var orb := anim(node(plane), "spin", Vector3.UP, 0.6)
	var sz := node(orb, Vector3(0.27, 0, 0))
	sph(sz, 0.011, Vector3(0, 0, 0.02), Mats.solid(Color(0.55, 0.6, 0.55), 0.5), 10)
	cyl(sz, 0.011, 0.014, Vector3.ZERO, Mats.solid(Color(0.4, 0.42, 0.4), 0.5), Vector3(90, 0, 0), 0.007, 10)
	cyl(sz, 0.011, 0.02, Vector3(0, 0, -0.018), white(), Vector3(90, 0, 0), -1.0, 10)
	box(sz, Vector3(0.075, 0.001, 0.012), Vector3(0, 0, -0.018), Mats.solid(Color(0.05, 0.1, 0.4), 0.2, 0.5))
	omni(p, Color(1.0, 0.97, 0.9), 0.7, 1.5, c + Vector3(-0.4, 0.3, 0.5))
	var lx := -0.74
	var px := 0.001
	var rows := [["Ж. ГҮРРАГЧАА", 0.38, 64, Color.WHITE], ["Монголын анхны сансрын нисгэгч", 0.29, 32, Color(1.0, 0.88, 0.5)], ["The first Mongolian in space", 0.235, 26, Color(0.55, 0.8, 1.0)],
		["1981 оны 3-р сарын 22-нд «Союз-39» хөлгөөр хөөрч, «Салют-6» станцад ажиллан, 7 хоног 20 цаг 42 минутын турш Дэлхийг 124 удаа тойрсон. Монгол улс сансарт хүнээ нисгэсэн дэлхийн 10 дахь орон болсон.", 0.17, 24, Color(0.92, 0.92, 0.92)],
		["Launched on Soyuz 39 on 22 March 1981, he worked aboard the Salyut 6 station and circled the Earth 124 times in 7 days 20 hours 42 minutes. Mongolia became the tenth country to send one of its people into space.", -0.13, 22, Color(0.62, 0.72, 0.84)]]
	for r: Array in rows:
		var l := label(p, r[0], Vector3(lx, r[1], 0.05), r[2], r[3], px)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		l.width = 0.9 / px; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func b_planet_sun(p: Node3D) -> void:
	cyl(p, 0.5, 0.08, Vector3(0, 0.04, 0), dark(), Vector3.ZERO, -1.0, 32)
	ring(p, 0.5, 0.006, Vector3(0, 0.08, 0), Mats.glow(Color(1.0, 0.8, 0.3), 2.0))
	cyl(p, 0.06, 0.5, Vector3(0, 0.3, 0), steel(), Vector3.ZERO, -1.0, 12)
	anim(sph(p, 0.695, Vector3(0, 1.22, 0), sun_mat(3), 48), "spin", Vector3.UP, 0.05)
	omni(p, Color(1.0, 0.8, 0.5), 2.2, 7.0, Vector3(0, 1.22, 0))
	cyl(p, 0.018, 0.9, Vector3(0, 0.45, 0.78), black(), Vector3.ZERO, -1.0, 10)
	var t := node(p, Vector3(0, 0.9, 0.8), Vector3(-30, 0, 0))
	box(t, Vector3(0.5, 0.26, 0.012), Vector3(0, 0.13, 0), Mats.solid(Color(0.02, 0.022, 0.03), 0.8))
	box(t, Vector3(0.5, 0.006, 0.014), Vector3(0, 0.257, 0), Mats.glow(Color(1.0, 0.85, 0.3), 1.6))
	label(t, "НАР", Vector3(0, 0.215, 0.008), 48, Color.WHITE, 0.0006)
	label(t, "The Sun", Vector3(0, 0.178, 0.008), 30, Color(0.55, 0.8, 1.0), 0.0006)
	label(t, "Диаметр 1 392 000 км. Энэ загварт 1.39 м.", Vector3(0, 0.138, 0.008), 22, Color(0.92, 0.92, 0.92), 0.0006)
	label(t, "Гарагуудыг мөн ийм масштабаар үзүүлэв: 1 : 1 000 000 000", Vector3(0, 0.108, 0.008), 22, Color(0.92, 0.92, 0.92), 0.0006)
	label(t, "1,392,000 km across. In this model 1.39 m.", Vector3(0, 0.07, 0.008), 20, Color(0.62, 0.72, 0.84), 0.0006)
	label(t, "Every planet on this walk is shown at the same scale.", Vector3(0, 0.043, 0.008), 20, Color(0.62, 0.72, 0.84), 0.0006)

# The version 1 pendulum was made for a lower ceiling. This one hangs from the real ceiling down to a ring of pegs on the floor.
func b_foucault(p: Node3D) -> void:
	var H: float = preload("res://scripts/plan.gd").H
	var br := brass()
	cyl(p, 0.12, 0.04, Vector3(0, -0.02, 0), steel(), Vector3.ZERO, -1.0, 24)
	cyl(p, 0.03, 0.06, Vector3(0, -0.07, 0), br, Vector3.ZERO, -1.0, 12)
	var L := H - 0.08 - 0.37
	# the swing plane turns clockwise at the true rate for Ulaanbaatar: 11.1 degrees an hour
	var turn := anim(node(p, Vector3(0, -0.08, 0)), "spin", Vector3.UP, -deg_to_rad(11.13) / 3600.0)
	var piv := anim(node(turn), "swing", Vector3(0, 0, 1), sqrt(9.81 / L), 0.21)
	cyl(piv, 0.0025, L - 0.1, Vector3(0, -(L - 0.1) * 0.5, 0), chrome(), Vector3.ZERO, -1.0, 6)
	sph(piv, 0.11, Vector3(0, -L, 0), br, 32)
	cyl(piv, 0.03, 0.06, Vector3(0, -L + 0.12, 0), br, Vector3.ZERO, 0.012, 12)
	cyl(piv, 0.012, 0.13, Vector3(0, -L - 0.17, 0), br, Vector3.ZERO, 0.0, 10)
	var fl := node(p, Vector3(0, -H, 0))
	cyl(fl, 0.95, 0.05, Vector3(0, 0.025, 0), Mats.solid(Color(0.02, 0.02, 0.025), 0.25, 0.3), Vector3.ZERO, -1.0, 64)
	ring(fl, 0.94, 0.008, Vector3(0, 0.05, 0), Mats.glow(Color(1.0, 0.8, 0.4), 2.0))
	var ticks: Array = []
	var pegs: Array = []
	var down: Array = []
	for i in 72:
		var a := TAU * i / 72.0
		ticks.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3(1.0 if i % 6 == 0 else 0.5, 1, 1)), Vector3(cos(a) * 0.86, 0.052, sin(a) * 0.86)))
	for i in 36:
		var a := TAU * i / 36.0
		var q := Vector3(cos(a) * 0.72, 0.05, sin(a) * 0.72)
		if absf(sin(a)) < 0.3: down.append(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5 * signf(cos(a))), q + Vector3(cos(a) * 0.05, 0.012, 0)))      # already knocked over
		else: pegs.append(Transform3D(Basis(), q + Vector3(0, 0.045, 0)))
	mmi(fl, bxm(Vector3(0.06, 0.003, 0.006)), Mats.solid(Color(0.85, 0.85, 0.8), 0.5), ticks)
	mmi(fl, cym(0.012, 0.09, -1.0, 8), br, pegs)
	mmi(fl, cym(0.012, 0.09, -1.0, 8), br, down)
	# low guard rail and a body so that nobody walks through the swing
	ring(fl, 1.0, 0.012, Vector3(0, 0.5, 0), steel())
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		cyl(fl, 0.012, 0.5, Vector3(cos(a), 0.25, sin(a)), steel(), Vector3.ZERO, -1.0, 8)
	var sb := StaticBody3D.new()
	sb.collision_layer = 1; sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new(); cy.radius = 1.02; cy.height = 1.0
	cs.shape = cy; cs.position = Vector3(0, 0.5, 0)
	sb.add_child(cs); fl.add_child(sb)
	info(fl, Vector3(0, 0.74, 1.12), "Фукогийн дүүжин", "Foucault pendulum",
		"Дүүжин нэг л хавтгайд савлана, харин түүний доор Дэлхий эргэнэ. Иймээс савлах чиглэл аажмаар эргэж, шонгуудыг нэг нэгээр нь унагана: Улаанбаатарт цагт 11 градус, бүтэн тойрог 32 цагт.",
		"The pendulum keeps swinging in one plane while the Earth turns underneath it. So the swing slowly turns and knocks down the pegs one by one: 11 degrees an hour in Ulaanbaatar, a full circle in 32 hours.", true)
