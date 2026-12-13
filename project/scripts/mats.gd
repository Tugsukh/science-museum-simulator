extends RefCounted
# Material library. Every material is world-space triplanar so walls and floors need no UVs.
# "tex" names a folder in res://assets/tex/<name>/ holding diff.jpg, nor.jpg, arm.jpg (CC0, Poly Haven).
# If the folder is missing the plain colour is used.

const DEF := {
	# --- space-like blacks (default museum walls) ---
	"stars": {"detail": "plaster_grey", "color": Color(0.012, 0.012, 0.016), "rough": 0.55, "gen": "stars", "size": 5.0, "emit": 1.6},
	"stars_dense": {"detail": "plaster_grey", "color": Color(0.01, 0.01, 0.014), "rough": 0.6, "gen": "stars_dense", "size": 4.0, "emit": 2.0},
	"nebula": {"detail": "plaster_grey", "color": Color(0.012, 0.01, 0.02), "rough": 0.6, "gen": "nebula", "size": 7.0, "emit": 1.3},
	"nebula_teal": {"detail": "plaster_grey", "color": Color(0.008, 0.014, 0.018), "rough": 0.6, "gen": "nebula_teal", "size": 7.0, "emit": 1.3},
	"milky_way": {"detail": "plaster_grey", "color": Color(0.01, 0.01, 0.014), "rough": 0.6, "gen": "stars_dense", "emit_tex": "res://assets/planets/stars_milky_way.jpg", "size": 9.0, "emit": 1.8},
	"matte_black": {"detail": "plaster_grey", "color": Color(0.018, 0.018, 0.02), "rough": 0.92},
	"black_gloss": {"color": Color(0.01, 0.01, 0.012), "rough": 0.08, "metal": 0.0},
	"grid_cyan": {"detail": "plaster_grey", "color": Color(0.012, 0.014, 0.018), "rough": 0.4, "gen": "grid_cyan", "size": 1.0, "emit": 2.2},
	"grid_amber": {"detail": "plaster_grey", "color": Color(0.016, 0.013, 0.01), "rough": 0.4, "gen": "grid_amber", "size": 1.0, "emit": 2.0},
	"deep_blue": {"detail": "plaster_grey", "color": Color(0.008, 0.03, 0.07), "rough": 0.5},
	"forest_dark": {"detail": "plaster_grey", "color": Color(0.012, 0.035, 0.02), "rough": 0.7},
	"oxblood": {"detail": "plaster_grey", "color": Color(0.06, 0.008, 0.01), "rough": 0.6},
	# --- textured (photo-scanned when downloaded) ---
	"plaster": {"color": Color(0.86, 0.85, 0.81), "rough": 0.85, "tex": "plaster", "size": 2.0},
	"concrete": {"color": Color(0.42, 0.42, 0.4), "rough": 0.7, "tex": "concrete", "size": 2.5},
	"concrete_dark": {"color": Color(0.13, 0.13, 0.135), "rough": 0.6, "tex": "concrete", "size": 2.5, "tint": Color(0.3, 0.3, 0.32)},
	"wood": {"color": Color(0.5, 0.36, 0.24), "rough": 0.45, "tex": "wood", "size": 2.0},
	"wood_dark": {"color": Color(0.14, 0.09, 0.06), "rough": 0.35, "tex": "wood", "size": 2.0, "tint": Color(0.32, 0.26, 0.22)},
	"sand": {"color": Color(0.72, 0.58, 0.4), "rough": 0.95, "tex": "sand", "size": 2.0},
	"sandstone": {"color": Color(0.55, 0.4, 0.28), "rough": 0.9, "tex": "sandstone", "size": 2.5},
	"rock": {"color": Color(0.2, 0.19, 0.18), "rough": 0.85, "tex": "rock", "size": 2.5},
	"rock_dark": {"color": Color(0.07, 0.07, 0.075), "rough": 0.8, "tex": "rock", "size": 2.5, "tint": Color(0.35, 0.35, 0.38)},
	"metal_plate": {"color": Color(0.3, 0.31, 0.33), "rough": 0.35, "metal": 0.9, "tex": "metal", "size": 1.5},
	"tiles_white": {"color": Color(0.88, 0.89, 0.9), "rough": 0.2, "tex": "tiles", "size": 1.2},
	"granite": {"color": Color(0.1, 0.11, 0.11), "rough": 0.2, "tex": "granite", "size": 1.5},
	"carpet_dark": {"color": Color(0.05, 0.055, 0.09), "rough": 1.0, "tex": "carpet", "size": 1.0, "tint": Color(0.35, 0.38, 0.6)},
	"ice": {"color": Color(0.75, 0.86, 0.92), "rough": 0.15, "tex": "ice", "size": 2.0},
	"white": {"detail": "plaster_grey", "color": Color(0.9, 0.9, 0.9), "rough": 0.6},
	# --- building parts ---
	"trim": {"color": Color(0.03, 0.03, 0.033), "rough": 0.5, "detail": "plaster_grey", "detail_size": 1.0},
	"exterior": {"color": Color(0.5, 0.5, 0.5), "rough": 0.9, "tex": "concrete_wall", "size": 3.0},
	"steel_blue": {"color": Color(0.08, 0.2, 0.6), "rough": 0.4, "metal": 0.6},
	"machine_grey": {"color": Color(0.26, 0.28, 0.3), "rough": 0.45, "metal": 0.7},
	"yellow": {"color": Color(0.9, 0.7, 0.08), "rough": 0.5, "metal": 0.2},
	"duct": {"color": Color(0.7, 0.72, 0.74), "rough": 0.3, "metal": 0.9},
	"rail_white": {"color": Color(0.9, 0.9, 0.88), "rough": 0.4},
	"parapet_orange": {"color": Color(0.8, 0.3, 0.1), "rough": 0.7, "detail": "concrete_wall", "detail_size": 2.5},
	"roof_deck": {"color": Color(0.2, 0.2, 0.21), "rough": 0.85, "tex": "asphalt", "size": 3.0, "tint": Color(0.62, 0.63, 0.66)},
	# --- more scanned surfaces (version 3) ---
	"asphalt": {"color": Color(0.2, 0.2, 0.21), "rough": 0.9, "tex": "asphalt", "size": 3.0},
	"walnut": {"color": Color(0.22, 0.13, 0.08), "rough": 0.4, "tex": "walnut", "size": 1.6},
	"walnut_dark": {"color": Color(0.1, 0.06, 0.04), "rough": 0.4, "tex": "walnut", "size": 1.6, "tint": Color(0.5, 0.48, 0.47)},
	"plywood": {"color": Color(0.7, 0.55, 0.36), "rough": 0.6, "tex": "plywood", "size": 1.6},
	"terrazzo": {"color": Color(0.7, 0.69, 0.66), "rough": 0.25, "tex": "terrazzo", "size": 2.0},
	"terrazzo_dark": {"color": Color(0.1, 0.1, 0.1), "rough": 0.25, "tex": "terrazzo", "size": 2.0, "tint": Color(0.3, 0.3, 0.32)},
	"marble": {"color": Color(0.85, 0.85, 0.83), "rough": 0.15, "tex": "marble", "size": 2.5},
	"marble_dark": {"color": Color(0.1, 0.1, 0.1), "rough": 0.12, "tex": "marble", "size": 2.5, "tint": Color(0.2, 0.2, 0.22)},
	"rubber": {"color": Color(0.08, 0.08, 0.08), "rough": 0.8, "tex": "rubber", "size": 1.5, "tint": Color(0.55, 0.55, 0.58)},
	"concrete_wall": {"color": Color(0.5, 0.5, 0.5), "rough": 0.85, "tex": "concrete_wall", "size": 3.0},
	"concrete_wall_dark": {"color": Color(0.1, 0.1, 0.1), "rough": 0.8, "tex": "concrete_wall", "size": 3.0, "tint": Color(0.3, 0.3, 0.32)},
	"velvet_navy": {"color": Color(0.1, 0.16, 0.42), "rough": 0.95, "detail": "velvet", "detail_size": 0.5, "detail_n": 1.0},
	"leather_black": {"color": Color(0.03, 0.03, 0.035), "rough": 0.55, "detail": "leather", "detail_size": 0.4, "detail_n": 1.0},
	"dome_white": {"color": Color(0.8, 0.81, 0.83), "rough": 0.5, "metal": 0.1},
	"black_metal": {"color": Color(0.02, 0.02, 0.022), "rough": 0.35, "metal": 0.8},
}

static var cache := {}
static var tex_cache := {}

static func has(key: String) -> bool:
	return DEF.has(key)

static func get_mat(key: String) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	var d: Dictionary = DEF.get(key, DEF["matte_black"])
	var mt := StandardMaterial3D.new()
	mt.albedo_color = d["color"]
	mt.roughness = d.get("rough", 0.6)
	mt.metallic = d.get("metal", 0.0)
	mt.uv1_triplanar = true
	mt.uv1_world_triplanar = true
	var size: float = d.get("size", 2.0)
	mt.uv1_scale = Vector3.ONE / size
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if d.has("gen"):
		mt.emission_enabled = true
		var et: Texture2D = null
		if d.has("emit_tex"):
			et = load_tex(d["emit_tex"], true)
		mt.emission_texture = et if et else gen_tex(d["gen"])
		mt.emission = Color.BLACK
		mt.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
		mt.emission_energy_multiplier = d.get("emit", 1.0)
	if d.has("tex"):
		var dir := "res://assets/tex/%s/" % d["tex"]
		var diff := load_tex(dir + "diff.jpg", true)
		if diff:
			mt.albedo_texture = diff
			mt.albedo_color = d.get("tint", Color.WHITE)
			var nor := load_tex(dir + "nor.jpg", false)
			if nor:
				mt.normal_enabled = true
				mt.normal_texture = nor
			var arm := load_tex(dir + "arm.jpg", false)
			if arm:
				mt.ao_enabled = true
				mt.ao_texture = arm
				mt.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				mt.roughness_texture = arm
				mt.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				mt.roughness = d.get("rough_mul", 1.0)
				if d.get("metal", 0.0) > 0.5:
					mt.metallic_texture = arm
					mt.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
					mt.metallic = 1.0
	if not d.has("tex") and not d.has("detail") and not d.has("gen"):
		mt.uv1_world_triplanar = false
		add_detail(mt, mt.roughness, mt.metallic)
	if d.has("detail") and not mt.normal_enabled and OS.get_environment("MATS_NOWALL") == "":
		var ddir := "res://assets/tex/%s/" % d["detail"]
		var dn := load_tex(ddir + "nor.jpg", false)
		if dn:
			mt.normal_enabled = true
			mt.normal_texture = dn
			mt.normal_scale = d.get("detail_n", 0.4)
			var da := load_tex(ddir + "arm.jpg", false)
			if d["detail"] == "plaster_grey":      # clean painted wall: keep the relief, not the stains
				if mt.roughness < 0.8 and not d.has("gen"):
					mt.roughness_texture = detail_tex("smudge")
					mt.roughness = minf(1.0, mt.roughness * 1.12)
			elif da:
				mt.roughness_texture = da
				mt.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				mt.roughness = minf(1.0, mt.roughness * 1.15)
				mt.ao_enabled = true
				mt.ao_texture = da
				mt.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				mt.ao_light_affect = 0.3
			if d.has("detail_size"): mt.uv1_scale = Vector3.ONE / float(d["detail_size"])
	cache[key] = mt
	return mt

# Generated fine surface detail for plain painted, plastic and metal parts: no real object is perfectly
# smooth, so every plain material gets a faint relief and uneven gloss (smudges), which is what makes
# highlights look photographed instead of computed.
static func detail_tex(kind: String) -> Texture2D:
	var key := "detail:" + kind
	if tex_cache.has(key): return tex_cache[key]
	var fn := FastNoiseLite.new()
	var img: Image
	match kind:
		"paint":       # orange peel of sprayed paint and moulded plastic
			fn.seed = 7; fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; fn.frequency = 0.09; fn.fractal_octaves = 3
			img = fn.get_seamless_image(512, 512, false, false, 0.1)
			img.bump_map_to_normal_map(3.0)
		"brushed":     # fine lines of brushed or rolled metal
			fn.seed = 3; fn.noise_type = FastNoiseLite.TYPE_SIMPLEX; fn.frequency = 0.22; fn.fractal_octaves = 2
			img = fn.get_seamless_image(1024, 32, false, false, 0.1)
			img.resize(1024, 1024, Image.INTERPOLATE_BILINEAR)
			img.bump_map_to_normal_map(2.0)
		_:             # smudges: uneven gloss, from 0.7 to 1.0 of the material's roughness
			fn.seed = 19; fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; fn.frequency = 0.012; fn.fractal_octaves = 5; fn.fractal_gain = 0.6
			var src := fn.get_seamless_image(512, 512, false, false, 0.1)
			img = Image.create(512, 512, false, Image.FORMAT_L8)
			for y in 512:
				for x in 512:
					var v: float = src.get_pixel(x, y).r
					img.set_pixel(x, y, Color.from_hsv(0, 0, 0.7 + 0.3 * smoothstep(0.25, 0.8, v)))
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	tex_cache[key] = t
	return t

static func add_detail(mt: StandardMaterial3D, rough: float, metal: float, scale := 2.5) -> void:
	if OS.get_environment("MATS_NOSOLID") != "": return
	mt.uv1_triplanar = true
	mt.uv1_scale = Vector3.ONE * scale
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mt.normal_enabled = true
	mt.normal_texture = detail_tex("brushed" if metal >= 0.5 else "paint")
	mt.normal_scale = 0.22 if metal >= 0.5 else (0.3 if rough < 0.7 else 0.5)
	mt.roughness_texture = detail_tex("smudge")
	mt.roughness = minf(1.0, rough * 1.12)

# Where a file of the project really is on disk. In the ready-to-run apps the assets folder lies beside the
# program (Windows) or inside the app's Resources folder (Mac).
static func real(path: String) -> String:
	if not path.begins_with("res://") or OS.has_feature("editor"): return ProjectSettings.globalize_path(path)
	var base := OS.get_executable_path().get_base_dir()
	if OS.get_name() == "macOS":      # inside the app, or in the folder that holds the app
		base = base.path_join("../Resources").simplify_path()
		if not DirAccess.dir_exists_absolute(base.path_join("assets")): base = base.path_join("../../..").simplify_path()
	return base.path_join(path.trim_prefix("res://"))

static func load_tex(path: String, srgb: bool) -> Texture2D:
	if tex_cache.has(path):
		return tex_cache[path]
	var t: Texture2D = null
	if FileAccess.file_exists(real(path)):
		var img := Image.load_from_file(real(path))
		if img:
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	tex_cache[path] = t
	return t

# ---------- generated textures ----------
static func gen_tex(kind: String) -> Texture2D:
	var key := "gen:" + kind
	if tex_cache.has(key):
		return tex_cache[key]
	var img: Image
	match kind:
		"stars": img = stars_image(1024, 1400, Color(0, 0, 0), null, 11)
		"stars_dense": img = stars_image(1024, 5000, Color(0, 0, 0), null, 23)
		"nebula": img = stars_image(512, 700, Color(0, 0, 0), [Color(0.0, 0.0, 0.0), Color(0.10, 0.02, 0.22), Color(0.05, 0.12, 0.45), Color(0.6, 0.25, 0.5)], 5)
		"nebula_teal": img = stars_image(512, 700, Color(0, 0, 0), [Color(0.0, 0.0, 0.0), Color(0.0, 0.10, 0.14), Color(0.02, 0.32, 0.36), Color(0.5, 0.75, 0.6)], 8)
		"grid_cyan": img = grid_image(Color(0.1, 0.85, 1.0))
		"grid_amber": img = grid_image(Color(1.0, 0.6, 0.12))
		_: img = stars_image(512, 500, Color(0, 0, 0), null, 1)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	tex_cache[key] = t
	return t

static func stars_image(n: int, count: int, _bg: Color, ramp, rng_seed: int) -> Image:
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	img.fill(Color.BLACK)
	if ramp != null:
		var noise := FastNoiseLite.new()
		noise.seed = rng_seed
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.fractal_octaves = 5
		noise.frequency = 1.0
		var noise2 := FastNoiseLite.new()
		noise2.seed = rng_seed + 77
		noise2.fractal_octaves = 3
		noise2.frequency = 1.0
		for y in n:
			for x in n:
				# sample on a torus so the texture tiles
				var a := TAU * x / n
				var b := TAU * y / n
				var p := Vector3(cos(a), sin(a), cos(b)) * 0.9
				var q := sin(b) * 0.9
				var v := noise.get_noise_3d(p.x + q * 0.31, p.y - q * 0.27, p.z + q) * 0.5 + 0.5
				var w := noise2.get_noise_3d(p.x * 2.0 - q, p.y * 2.0, p.z * 2.0 + q * 0.5) * 0.5 + 0.5
				v = clamp((v - 0.42) * 2.4, 0.0, 1.0) * (0.5 + 0.5 * w)
				var f: float = v * (ramp.size() - 1)
				var i: int = int(min(floor(f), ramp.size() - 2))
				var c: Color = ramp[i].lerp(ramp[i + 1], f - i)
				img.set_pixel(x, y, c * 0.55)
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	for s in count:
		var x := rng.randi_range(1, n - 2)
		var y := rng.randi_range(1, n - 2)
		var b := pow(rng.randf(), 3.5)
		var tint := Color(1, 1, 1)
		var k := rng.randf()
		if k < 0.2: tint = Color(0.7, 0.8, 1.0)
		elif k < 0.35: tint = Color(1.0, 0.85, 0.65)
		var c := tint * (0.25 + 0.75 * b)
		_add_px(img, x, y, c)
		if b > 0.55:
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				_add_px(img, x + o.x, y + o.y, c * 0.35)
	return img

static func _add_px(img: Image, x: int, y: int, c: Color) -> void:
	var o := img.get_pixel(x, y)
	img.set_pixel(x, y, Color(min(o.r + c.r, 1.0), min(o.g + c.g, 1.0), min(o.b + c.b, 1.0)))

static func grid_image(line: Color) -> Image:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	img.fill(Color.BLACK)
	for i in n:
		for w in 3:
			var c := line * (1.0 if w < 2 else 0.4)
			img.set_pixel(i, w, c); img.set_pixel(w, i, c)
		if i % 64 < 1:
			for j in n:
				_add_px(img, i, j, line * 0.12); _add_px(img, j, i, line * 0.12)
	return img

# ---------- quick one-off materials for exhibits ----------
static func solid(color: Color, rough := 0.5, metal := 0.0) -> StandardMaterial3D:
	var key := "s:%s:%.2f:%.2f" % [color.to_html(), rough, metal]
	if cache.has(key): return cache[key]
	var mt := StandardMaterial3D.new()
	mt.albedo_color = color; mt.roughness = rough; mt.metallic = metal
	add_detail(mt, rough, metal)
	cache[key] = mt
	return mt

static func glow(color: Color, energy := 3.0) -> StandardMaterial3D:
	var key := "g:%s:%.2f" % [color.to_html(), energy]
	if cache.has(key): return cache[key]
	var mt := StandardMaterial3D.new()
	mt.albedo_color = color * 0.2
	mt.emission_enabled = true; mt.emission = color; mt.emission_energy_multiplier = energy
	cache[key] = mt
	return mt

static func glass(tint := Color(0.8, 0.9, 1.0), alpha := 0.12) -> StandardMaterial3D:
	var key := "gl:%s:%.2f" % [tint.to_html(), alpha]
	if cache.has(key): return cache[key]
	var mt := StandardMaterial3D.new()
	var k: float = clampf(alpha * 2.2, 0.12, 1.0)      # the clearer the glass, the less it catches light like paint
	mt.albedo_color = Color(tint.r * k, tint.g * k, tint.b * k, alpha)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.roughness = 0.03; mt.metallic = 0.0; mt.metallic_specular = 0.8
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	cache[key] = mt
	return mt

static func noise_mat(c1: Color, c2: Color, freq := 2.0, rough := 0.7, sd := 0, emit := 0.0) -> StandardMaterial3D:
	# sphere-friendly procedural surface (planets, rocks)
	var nt := NoiseTexture2D.new()
	nt.width = 512; nt.height = 256; nt.seamless = true
	var fn := FastNoiseLite.new()
	fn.seed = sd; fn.frequency = freq / 100.0; fn.fractal_octaves = 5
	nt.noise = fn
	var g := Gradient.new()
	g.set_color(0, c1); g.set_color(1, c2)
	nt.color_ramp = g
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = nt; mt.roughness = rough
	if emit > 0.0:
		mt.emission_enabled = true; mt.emission_texture = nt; mt.emission_energy_multiplier = emit
	return mt
