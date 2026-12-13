extends Node3D
# Small effect driver for exhibits. mode: "tracks" (cloud chamber trails fading in and out), "path" (glide along a
# closed loop), "uv" (scroll a material), "spikes" (ferrofluid breathing).
var mode := ""
var pts := PackedVector3Array()
var speed := 1.0
var phase := 0.0
var area := Vector2(0.7, 0.7)
var mat: StandardMaterial3D
var _t := 0.0
var _len := PackedFloat32Array()
var _total := 0.0
var _life: Array = []
var _rng := RandomNumberGenerator.new()
var _y0 := 0.0

func _ready() -> void:
	_rng.seed = 11
	_y0 = position.y
	if mode == "path" and pts.size() > 1:
		for i in pts.size():
			var d := pts[i].distance_to(pts[(i + 1) % pts.size()])
			_len.append(d); _total += d
	if mode == "tracks":
		for c in get_children():
			_life.append([_rng.randf() * 4.0, _rng.randf_range(1.5, 4.0)])
			_place(c)

func _place(c: Node3D) -> void:
	c.position = Vector3(_rng.randf_range(-area.x, area.x) * 0.5, 0, _rng.randf_range(-area.y, area.y) * 0.5)
	c.rotation.y = _rng.randf() * TAU

func _process(dt: float) -> void:
	_t += dt
	match mode:
		"path":
			if _total <= 0.0: return
			var s := fposmod(_t * speed + phase * _total, _total)
			var i := 0
			while i < _len.size() - 1 and s > _len[i]:
				s -= _len[i]; i += 1
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			position = a.lerp(b, clampf(s / maxf(_len[i], 0.0001), 0.0, 1.0))
			var dir := (b - a).normalized()
			rotation.y = atan2(dir.x, dir.z)
		"uv":
			if mat: mat.uv1_offset += Vector3(speed * dt, phase * dt, 0)
		"tracks":
			var k := 0
			for c in get_children():
				var l: Array = _life[k]
				l[0] += dt
				if l[0] > l[1]:
					l[0] = 0.0; l[1] = _rng.randf_range(1.5, 4.0); _place(c)
				var f: float = l[0] / l[1]
				var al: float = clampf(f * 8.0, 0.0, 1.0) * (1.0 - f) * (1.0 - f)
				(c as GeometryInstance3D).transparency = 1.0 - al
				k += 1
		"climb":      # an arc that rises between two spreading rods, breaks at the top and starts again
			var k := fposmod(_t * speed + phase, 1.0)
			position.y = _y0 + k * area.x
			scale = Vector3(1.0 + k * area.y, 1.0, 1.0)
		"spikes":
			var sc := 1.0 + 0.4 * sin(_t * speed) * sin(_t * speed * 0.37 + 1.0)
			scale = Vector3(1.0, maxf(0.35, sc), 1.0)
