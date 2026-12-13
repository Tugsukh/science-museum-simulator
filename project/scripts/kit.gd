extends Node3D
# Effect kit for the experiments: wave rings, particles, number readouts, a wave display, beams and generated sounds.
const Mats := preload("res://scripts/mats.gd")
var mode := ""
var period := 1.6
var max_r := 1.5
var _t := 0.0
static var _cache := {}

func _process(dt: float) -> void:
	_t += dt
	if mode == "rings":
		var n := get_child_count()
		for i in n:
			var c: GeometryInstance3D = get_child(i)
			var k := fposmod(_t / period + float(i) / n, 1.0)
			c.scale = Vector3.ONE * maxf(0.01, k * max_r)
			c.transparency = clampf(k * k, 0.0, 1.0)

static func facing(dir: Vector3) -> Basis:
	var d := dir.normalized()
	if d.y > 0.999: return Basis()
	if d.y < -0.999: return Basis(Vector3.RIGHT, PI)
	return Basis(Quaternion(Vector3.UP, d))

# rings that grow and fade: sound, radio and shock waves
static func rings(parent: Node3D, pos: Vector3, dir: Vector3, col: Color, max_radius := 1.5, per := 1.6, count := 3) -> Node3D:
	var k: Node3D = new()
	k.mode = "rings"; k.max_r = max_radius; k.period = per
	k.transform = Transform3D(facing(dir), pos)
	var tm := TorusMesh.new(); tm.inner_radius = 0.975; tm.outer_radius = 1.0; tm.rings = 48; tm.ring_segments = 6
	var mt: StandardMaterial3D = Mats.glow(col, 3.0)
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = tm; mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k.add_child(mi)
	parent.add_child(k)
	return k

static func soft() -> Texture2D:
	if _cache.has("soft"): return _cache["soft"]
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g; t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); t.width = 64; t.height = 64
	_cache["soft"] = t
	return t

# kind: [direction, spread, speed min, speed max, gravity, size at birth, size at death, colour at birth, colour at death, life, glowing, source radius]
const P := {
	"smoke": [Vector3.UP, 28.0, 0.3, 0.8, Vector3(0, 0.25, 0), 0.25, 0.9, Color(0.75, 0.75, 0.78, 0.5), Color(0.5, 0.5, 0.52, 0.0), 2.6, false, 0.12],
	"fire": [Vector3.DOWN, 14.0, 2.0, 3.6, Vector3(0, 0.5, 0), 0.34, 0.06, Color(1.0, 0.85, 0.4, 0.95), Color(1.0, 0.25, 0.02, 0.0), 0.55, true, 0.08],
	"sparks": [Vector3.UP, 180.0, 1.2, 3.2, Vector3(0, -5.0, 0), 0.035, 0.02, Color(1.0, 0.9, 0.6, 1), Color(1.0, 0.4, 0.1, 0), 0.7, true, 0.03],
	"dust": [Vector3.UP, 80.0, 0.2, 0.7, Vector3(0, -0.3, 0), 0.12, 0.5, Color(0.72, 0.62, 0.48, 0.45), Color(0.72, 0.62, 0.48, 0), 1.8, false, 0.25],
	"mist": [Vector3.DOWN, 60.0, 0.05, 0.3, Vector3(0, -0.35, 0), 0.2, 0.6, Color(0.92, 0.96, 1.0, 0.35), Color(0.92, 0.96, 1.0, 0), 2.4, false, 0.2],
	"bubbles": [Vector3.UP, 12.0, 0.15, 0.35, Vector3(0, 0.2, 0), 0.03, 0.045, Color(0.8, 0.95, 1.0, 0.7), Color(0.8, 0.95, 1.0, 0.0), 2.2, true, 0.25],
	"snow": [Vector3.DOWN, 20.0, 0.3, 0.6, Vector3(0.15, -0.2, 0), 0.03, 0.03, Color(1, 1, 1, 0.9), Color(1, 1, 1, 0), 3.2, false, 1.2],
	"flakes": [Vector3.DOWN, 35.0, 0.03, 0.1, Vector3(0, -0.05, 0), 0.02, 0.02, Color(0.9, 0.6, 0.25, 1), Color(0.9, 0.6, 0.25, 0), 3.0, false, 0.2],
	"stream": [Vector3.RIGHT, 2.0, 1.4, 1.8, Vector3.ZERO, 0.05, 0.09, Color(0.95, 0.97, 1.0, 0.5), Color(0.95, 0.97, 1.0, 0), 0.9, false, 0.16],
	"wake": [Vector3.RIGHT, 28.0, 0.5, 1.0, Vector3.ZERO, 0.05, 0.2, Color(0.9, 0.92, 0.95, 0.55), Color(0.9, 0.92, 0.95, 0), 0.7, false, 0.04],
	"filings": [Vector3.DOWN, 40.0, 0.1, 0.4, Vector3(0, -0.6, 0), 0.018, 0.018, Color(0.2, 0.2, 0.22, 1), Color(0.2, 0.2, 0.22, 0), 1.6, false, 0.3],
	"embers": [Vector3.UP, 30.0, 0.8, 2.5, Vector3(0, -1.5, 0), 0.05, 0.02, Color(1.0, 0.6, 0.2, 1), Color(1.0, 0.2, 0.0, 0), 1.6, true, 0.1],
	"stars": [Vector3.UP, 180.0, 0.3, 0.9, Vector3.ZERO, 0.04, 0.01, Color(0.8, 0.9, 1.0, 1), Color(0.6, 0.7, 1.0, 0), 1.2, true, 0.05],
	"leaves": [Vector3.DOWN, 50.0, 0.1, 0.4, Vector3(0.1, -0.5, 0), 0.05, 0.05, Color(0.95, 0.55, 0.1, 1), Color(0.7, 0.3, 0.05, 0), 3.0, false, 0.6],
	"rain": [Vector3.DOWN, 4.0, 2.5, 3.2, Vector3(0, -3.0, 0), 0.02, 0.02, Color(0.7, 0.85, 1.0, 0.8), Color(0.7, 0.85, 1.0, 0.3), 0.6, true, 0.3],
}

static func particles(parent: Node3D, kind: String, pos: Vector3, amount := 40, dir = null, radius := -1.0) -> GPUParticles3D:
	var a: Array = P[kind]
	var g := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.direction = a[0] if dir == null else dir
	pm.spread = a[1]
	pm.initial_velocity_min = a[2]; pm.initial_velocity_max = a[3]
	pm.gravity = a[4]
	pm.scale_min = 0.7; pm.scale_max = 1.3
	var cv := Curve.new()
	cv.add_point(Vector2(0, a[5])); cv.add_point(Vector2(1, a[6]))
	var ct := CurveTexture.new(); ct.curve = cv
	pm.scale_curve = ct
	var gr := Gradient.new()
	gr.set_color(0, a[7]); gr.set_color(1, a[8])
	var gt := GradientTexture1D.new(); gt.gradient = gr
	pm.color_ramp = gt
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = a[11] if radius < 0.0 else radius
	g.process_material = pm
	g.amount = amount; g.lifetime = a[9]
	var q := QuadMesh.new(); q.size = Vector2(1, 1)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mt.billboard_keep_scale = true
	mt.vertex_color_use_as_albedo = true
	mt.albedo_texture = soft()
	if a[10]: mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = mt
	g.draw_pass_1 = q
	g.position = pos
	g.local_coords = false
	g.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8))
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(g)
	return g

# a glowing number that always faces the visitor
static func readout(parent: Node3D, pos: Vector3, font: Font, col := Color(0.5, 1.0, 0.72)) -> Label3D:
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 72; l.pixel_size = 0.0013; l.outline_size = 14
	l.modulate = col; l.outline_modulate = Color(0, 0, 0, 0.85)
	l.shaded = false
	l.no_depth_test = true      # never hidden behind a cage or the exhibit itself
	l.render_priority = 3
	if font: l.font = font
	l.position = pos
	parent.add_child(l)
	return l

const SCOPE := """shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float freq = 4.0;
uniform float amp = 0.35;
uniform float speed = 4.0;
uniform vec3 col : source_color = vec3(0.3, 1.0, 0.6);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float ph = UV.x * freq * 6.2832 - TIME * speed;
	float y = 0.5 + amp * sin(ph);
	float sl = amp * freq * 6.2832 * cos(ph) * 0.4;
	float d = abs(UV.y - y) / sqrt(1.0 + sl * sl);
	float line = smoothstep(0.03, 0.0, d);
	float grid = 0.1 * (step(0.96, fract(UV.x * 8.0)) + step(0.94, fract(UV.y * 4.0)));
	float edge = smoothstep(0.0, 0.05, UV.x) * smoothstep(1.0, 0.95, UV.x);
	ALBEDO = col * (line * 2.5 + grid + 0.03) * edge;
}
"""

# a small oscilloscope screen: the wave gets tighter as the frequency goes up
static func scope(parent: Node3D, pos: Vector3, size := Vector2(0.5, 0.2), col := Color(0.3, 1.0, 0.6)) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = size
	var sh := Shader.new(); sh.code = SCOPE
	var mt := ShaderMaterial.new(); mt.shader = sh
	mt.set_shader_parameter("col", col)
	var mi := MeshInstance3D.new()
	mi.mesh = q; mi.material_override = mt; mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func aim(mi: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var ln := maxf(d.length(), 0.001)
	mi.transform = Transform3D(facing(d) * Basis.from_scale(Vector3(1, ln, 1)), (a + b) * 0.5)

static func beam(parent: Node3D, a: Vector3, b: Vector3, col: Color, w := 0.006, energy := 8.0) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.top_radius = w; c.bottom_radius = w; c.height = 1.0; c.radial_segments = 6; c.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = c; mi.material_override = Mats.glow(col, energy)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	aim(mi, a, b)
	return mi

# ---------------- generated sounds ----------------
static func wav(kind: String) -> AudioStreamWAV:
	if _cache.has(kind): return _cache[kind]
	var rate := 22050
	var secs := 1.0
	var loop := true
	match kind:
		"tone": secs = 0.5        # 440 Hz, 220 whole waves
		"hum", "whirr": secs = 0.5
		"whoosh", "rumble", "geiger": secs = 2.0
		"click": secs = 0.06; loop = false
		"bang": secs = 0.7; loop = false
		"beep": secs = 0.18; loop = false
		"growl": secs = 1.6; loop = false
	var n := int(rate * secs)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	var lp := 0.0
	var env := 0.0
	for i in n:
		var t := float(i) / rate
		var v := 0.0
		match kind:
			"tone": v = 0.55 * sin(TAU * 440.0 * t) + 0.12 * sin(TAU * 880.0 * t)
			"hum": v = 0.4 * sin(TAU * 100.0 * t) + 0.22 * sin(TAU * 200.0 * t) + 0.1 * sin(TAU * 300.0 * t)
			"whirr": v = 0.3 * (fposmod(t * 180.0, 1.0) * 2.0 - 1.0) + 0.2 * sin(TAU * 360.0 * t)
			"buzz":
				v = (fposmod(t * 100.0, 1.0) * 2.0 - 1.0) * 0.35 * (0.55 + 0.45 * rng.randf())
				if rng.randf() < 0.004: env = 1.0
				env *= 0.992
				v += env * rng.randf_range(-0.6, 0.6)
			"crackle":
				if rng.randf() < 0.0018: env = 1.0
				env *= 0.985
				v = env * rng.randf_range(-0.8, 0.8)
			"geiger":
				if rng.randf() < 0.0004: env = 1.0
				env *= 0.9
				v = env * rng.randf_range(-0.9, 0.9)
			"whoosh":
				lp += (rng.randf_range(-1, 1) - lp) * 0.12
				v = lp * 1.6 * (0.7 + 0.3 * sin(TAU * t * 0.5))
			"rumble":
				lp += (rng.randf_range(-1, 1) - lp) * 0.02
				v = lp * 5.0 * (0.75 + 0.25 * sin(TAU * t * 1.5))
			"hiss": v = rng.randf_range(-0.35, 0.35)
			"click": v = rng.randf_range(-0.9, 0.9) * exp(-t * 90.0)
			"bang":
				lp += (rng.randf_range(-1, 1) - lp) * 0.3
				v = lp * 2.2 * exp(-t * 7.0)
			"beep": v = 0.5 * sin(TAU * 880.0 * t) * minf(1.0, (0.18 - t) * 30.0) * minf(1.0, t * 200.0)
			"growl":
				lp += (rng.randf_range(-1, 1) - lp) * 0.05
				v = ((fposmod(t * 55.0, 1.0) * 2.0 - 1.0) * 0.5 + lp * 2.0) * (0.6 + 0.4 * sin(TAU * 7.0 * t)) * sin(PI * t / 1.6)
		if loop and kind != "tone" and kind != "hum" and kind != "whirr":      # soften the seam of looping noise
			v *= minf(1.0, minf(t, secs - t) * 40.0)
		bytes.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate; w.stereo = false; w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = n
	_cache[kind] = w
	return w

static func sound(parent: Node3D, kind: String, db := -10.0, pitch := 1.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = wav(kind)
	p.volume_db = db; p.pitch_scale = pitch
	p.unit_size = 3.0; p.max_distance = 16.0
	parent.add_child(p)
	return p
