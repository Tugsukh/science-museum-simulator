extends MeshInstance3D
# A flickering electric arc between two points (local space), redrawn many times a second.
var a := Vector3.ZERO
var b := Vector3.UP
var jitter := 0.08        # how jagged the arc is
var width := 0.01
var wander := 0.0         # how far the far end jumps about
var on_ball := 0.0        # > 0: both ends stay on a ball of this radius around a (corona discharge)
var duty := 1.0           # share of the time the arc is lit
var light: OmniLight3D
var energy := 3.0
var _t := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	mesh = ImmediateMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rng.randomize()

func _rv() -> Vector3:
	return Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))

func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 0.045
	var im: ImmediateMesh = mesh
	im.clear_surfaces()
	var lit := visible and _rng.randf() < duty
	if light: light.light_energy = energy * _rng.randf_range(0.5, 1.3) if lit else 0.0
	if not lit: return
	var p0 := a
	var p1 := b + _rv() * wander
	if on_ball > 0.0:
		var d := _rv().normalized()
		if d.y < -0.3: d.y = -d.y
		p0 = a + d * on_ball
		p1 = a + (d + _rv() * 0.5).normalized() * (on_ball + _rng.randf_range(0.12, 0.3))
	var pts := PackedVector3Array()
	var n := 10
	for i in n + 1:
		var t := float(i) / n
		var p := p0.lerp(p1, t)
		if i > 0 and i < n: p += _rv() * jitter * sin(t * PI)
		pts.append(p)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var u := pts[i]
		var v := pts[i + 1]
		var dir := (v - u).normalized()
		var s1 := dir.cross(Vector3.UP)
		if s1.length() < 0.05: s1 = dir.cross(Vector3.RIGHT)
		s1 = s1.normalized() * width
		var s2 := dir.cross(s1).normalized() * width
		for s: Vector3 in [s1, s2]:
			for q: Vector3 in [u - s, u + s, v + s, u - s, v + s, v - s]:
				im.surface_set_normal(Vector3.UP)
				im.surface_add_vertex(q)
	im.surface_end()
