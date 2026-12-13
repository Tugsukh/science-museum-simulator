extends Node3D
# Rooftop planetarium: a drum wall with a dome on top, a night sky that slowly turns on the inside of the dome,
# rings of reclining seats and a star projector in the middle. Can be switched off (open sky deck).
const Plan = preload("res://scripts/plan.gd")
const Mats = preload("res://scripts/mats.gd")
const LAYER := 1 << 15          # render layer of everything inside the dome: its lights only touch this layer
const DRUM := 2.5               # height of the round wall under the dome
const PANELS := 56
const DOOR_K := 32              # the doorway replaces the two wall panels next to this panel boundary

var body: StaticBody3D
var shell: Array = []           # outer dome and ribs (hidden in the map view)
var sky_mat: ShaderMaterial
var star_rot: Node3D            # turns the bright stars, lines and names with the sky
var star_labels: Array = []
var lst := 1.25                 # local sidereal time in radians (the sky starts on a winter evening)
const LAT := 47.92              # Ulaanbaatar

const SKY_SHADER := """shader_type spatial;
render_mode unshaded, cull_front;
// The real sky as seen from Ulaanbaatar: every direction of the dome is turned into equatorial and then
// galactic coordinates, and the Milky Way map (which is drawn in galactic coordinates) is read there.
uniform sampler2D tex : source_color, filter_linear, repeat_enable;
uniform float lst = 0.0;
uniform float lat = 0.8364;
uniform float gain = 6.5;
varying vec3 dir;
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir);
	vec3 P = vec3(0.0, sin(lat), -cos(lat));
	vec3 S = vec3(0.0, cos(lat), sin(lat));
	float sd = dot(d, P);
	float a = lst - atan(-d.x, dot(d, S));
	float cd = sqrt(max(0.0, 1.0 - sd * sd));
	vec3 e = vec3(cd * cos(a), cd * sin(a), sd);
	vec3 g = vec3(dot(e, vec3(-0.0548755604, -0.8734370902, -0.4838350155)),
		dot(e, vec3(0.4941094279, -0.4448296300, 0.7469822445)),
		dot(e, vec3(-0.8676661490, -0.1980763734, 0.4559837762)));
	vec2 uv = vec2(0.5 - atan(g.y, g.x) / 6.2831853, 0.5 + asin(clamp(g.z, -1.0, 1.0)) / 3.14159265);
	vec3 c = textureLod(tex, uv, 0.0).rgb;
	c = c * gain + pow(c * 3.0, vec3(2.0)) * 2.0;
	c += vec3(0.012, 0.022, 0.06) * pow(1.0 - clamp(d.y, 0.0, 1.0), 7.0);
	ALBEDO = c;
}
"""
const DOT_SHADER := """shader_type spatial;
render_mode unshaded;
uniform vec4 col : source_color = vec4(1.0);
uniform float gain = 4.0;
uniform float limit = 0.0;
varying float wy;
void vertex() { wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	if (wy < limit) discard;
	ALBEDO = col.rgb * gain;
}
"""
# right ascension (hours), declination (degrees), magnitude, warm colour
const STARS := [
	[11.062, 61.75, 1.8, 0], [11.031, 56.38, 2.4, 0], [11.897, 53.69, 2.4, 0], [12.257, 57.03, 3.3, 0], [12.900, 55.96, 1.8, 0], [13.399, 54.93, 2.2, 0], [13.792, 49.31, 1.9, 0],
	[2.530, 89.26, 2.0, 0], [17.537, 86.59, 4.4, 0], [16.766, 82.04, 4.2, 0], [15.734, 77.79, 4.3, 0], [14.845, 74.16, 2.1, 1], [15.345, 71.83, 3.0, 0], [16.292, 75.76, 5.0, 0],
	[0.153, 59.15, 2.3, 0], [0.675, 56.54, 2.2, 1], [0.945, 60.72, 2.2, 0], [1.430, 60.24, 2.7, 0], [1.907, 63.67, 3.4, 0],
	[5.919, 7.41, 0.5, 1], [5.242, -8.20, 0.1, 0], [5.419, 6.35, 1.6, 0], [5.796, -9.67, 2.1, 0], [5.679, -1.94, 1.8, 0], [5.604, -1.20, 1.7, 0], [5.533, -0.30, 2.2, 0],
	[18.616, 38.78, 0.0, 0], [20.690, 45.28, 1.3, 0], [19.846, 8.87, 0.8, 0], [20.370, 40.26, 2.2, 0], [20.770, 33.97, 2.5, 0], [19.750, 45.13, 2.9, 0], [19.512, 27.96, 3.1, 1],
	[14.261, 19.18, -0.05, 1], [5.278, 46.00, 0.1, 0], [4.599, 16.51, 0.9, 1], [6.752, -16.72, -1.5, 0], [7.655, 5.22, 0.4, 0], [7.577, 31.89, 1.6, 0], [7.755, 28.03, 1.1, 1],
	[10.140, 11.97, 1.4, 0], [13.420, -11.16, 1.0, 0], [16.490, -26.43, 1.0, 1],
	[3.791, 24.11, 2.9, 0], [3.819, 24.05, 3.6, 0], [3.748, 24.11, 3.7, 0], [3.763, 24.37, 3.9, 0], [3.772, 23.95, 4.2, 0], [3.753, 24.47, 4.3, 0],
]
const STAR_LINES := [[0, 1], [1, 2], [2, 3], [3, 0], [3, 4], [4, 5], [5, 6], [7, 8], [8, 9], [9, 10], [10, 11], [11, 12], [12, 13], [13, 10],
	[14, 15], [15, 16], [16, 17], [17, 18], [19, 21], [19, 23], [21, 25], [23, 22], [25, 20], [23, 24], [24, 25], [27, 29], [29, 32], [31, 29], [29, 30]]
const STAR_NAMES := [["Алтан гадас\nPolaris", 2.5, 84.0], ["Долоон бурхан\nBig Dipper", 12.3, 49.0], ["Гурван марал\nOrion's Belt", 5.6, -7.0], ["Мичид\nPleiades", 3.78, 28.5],
	["Тэнгэрийн заадас\nMilky Way", 22.5, 57.0], ["Зуны гурвалжин\nSummer Triangle", 19.6, 24.0], ["Кассиопея\nCassiopeia", 1.0, 66.5]]
var ball: Node3D
var R := 7.0
var font: Font
var on := true
var show_i := 0
var show_speed := 0.02
var guides := true
var star_lines: Array = []
# what the projector can do when a visitor uses it
const SHOWS := [
	["Хэвийн тэнгэр", "Normal sky", "Тэнгэр Алтан гадасыг тойрон эргэнэ, учир нь Дэлхий эргэдэг.", "The sky turns around Polaris because the Earth spins."],
	["Цагийг хурдасгах", "Time lapse", "Бүтэн шөнө хэдхэн секундэд өнгөрнө.", "A whole night passes in seconds."],
	["Тэнгэрийг зогсоох", "Freeze the sky", "Одны ордуудыг тайван ажиглаарай.", "Take your time to find the constellations."],
	["Нэр, шугамыг нуух", "Hide names and lines", "Одоо ордуудыг өөрөө олоорой.", "Now find the constellations yourself."],
]

func show_next() -> String:
	var s: Array = SHOWS[(show_i + 1) % SHOWS.size()]
	return "%s  ·  %s" % [s[0], s[1]]

func cycle_show() -> String:
	show_i = (show_i + 1) % SHOWS.size()
	show_speed = [0.02, 0.35, 0.0, 0.02][show_i]
	guides = show_i != 3
	for l in star_lines: l.visible = guides
	var s: Array = SHOWS[show_i]
	return "%s  ·  %s\n%s\n%s" % [s[0], s[1], s[2], s[3]]

func door_angle() -> float:
	return TAU * DOOR_K / PANELS

func inside(world: Vector3) -> bool:
	return on and Vector2(world.x - position.x, world.z - position.z).length() < R

func _mi(mesh: Mesh, mat: Material, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh; m.material_override = mat; m.position = pos; m.layers = 1 | LAYER
	(parent if parent else self).add_child(m)
	return m

func _box(size: Vector3, pos: Vector3, mat: Material, yaw := 0.0, collide := false) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size
	var m := _mi(b, mat, pos)
	m.rotation.y = yaw
	if collide:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new(); bs.size = size
		cs.shape = bs; cs.position = pos; cs.rotation.y = yaw
		body.add_child(cs)
	return m

# Half sphere that is open underneath. (The engine's own half sphere has a flat lid on its underside,
# which would hide the projected sky from everybody sitting below it.)
func _dome_mesh(rad: float, segs := 72, rings := 24) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rings + 1:
		var el := PI * 0.5 * j / rings
		for i in segs + 1:
			var az := TAU * i / segs
			var n := Vector3(cos(el) * cos(az), sin(el), cos(el) * sin(az))
			st.set_normal(n)
			st.set_uv(Vector2(float(i) / segs, 1.0 - float(j) / rings))
			st.add_vertex(n * rad)
	for j in rings:
		for i in segs:
			var a := j * (segs + 1) + i
			var b := a + 1
			var c := a + segs + 1
			var d := c + 1
			st.add_index(a); st.add_index(b); st.add_index(c)
			st.add_index(b); st.add_index(d); st.add_index(c)
	return st.commit()

func build() -> void:
	R = Plan.DOME[2]
	position = Plan.v3(Plan.DOME[0], Plan.DOME[1], Plan.ROOF_H)
	body = StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0
	add_child(body)
	var white := Mats.get_mat("dome_white")
	var dark := Mats.solid(Color(0.03, 0.035, 0.06), 0.9)
	var seg := TAU * R / PANELS
	var da := door_angle()
	# round wall of flat panels with a doorway
	for i in PANELS:
		var a := TAU * (i + 0.5) / PANELS
		var pos := Vector3(cos(a) * R, DRUM * 0.5, sin(a) * R)
		var yaw := -a - PI * 0.5
		if absf(wrapf(a - da, -PI, PI)) < TAU / PANELS:
			_box(Vector3(seg + 0.03, DRUM - 2.2, 0.24), Vector3(pos.x, 2.2 + (DRUM - 2.2) * 0.5, pos.z), white, yaw)
			continue
		_box(Vector3(seg + 0.03, DRUM, 0.24), pos, white, yaw, true)
		_box(Vector3(seg + 0.03, 0.5, 0.26), Vector3(pos.x, 0.25, pos.z), dark, yaw)
	# entrance porch with a lit sign
	var out := Vector3(cos(da), 0, sin(da))
	var side := Vector3(-sin(da), 0, cos(da))
	var pyaw := -da - PI * 0.5
	for s: float in [-1.0, 1.0]:
		_box(Vector3(0.2, 2.5, 1.5), out * (R + 0.75) + side * s * 0.95 + Vector3(0, 1.25, 0), white, pyaw, true)
	_box(Vector3(2.1, 0.22, 1.6), out * (R + 0.8) + Vector3(0, 2.6, 0), white, pyaw)
	_box(Vector3(1.9, 0.03, 1.5), out * (R + 0.8) + Vector3(0, 2.48, 0), Mats.glow(Color(1.0, 0.85, 0.6), 2.0), pyaw)
	for k in 2:
		var l := Label3D.new()
		l.text = ["ПЛАНЕТАРИ", "PLANETARIUM"][k]
		l.font_size = [150, 72][k]; l.pixel_size = 0.002
		l.modulate = Color(2.2, 2.6, 3.0) if k == 0 else Color(1.4, 1.7, 2.0)
		if font: l.font = font
		l.position = out * (R + 1.63) + Vector3(0, [3.1, 2.82][k], 0)
		l.rotation.y = -da + PI * 0.5
		add_child(l)
	_box(Vector3(2.7, 0.8, 0.06), out * (R + 1.585) + Vector3(0, 3.0, 0), Mats.solid(Color(0.012, 0.016, 0.035), 0.6), pyaw).layers = 1
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.85, 0.6); lamp.light_energy = 1.2; lamp.omni_range = 5.0
	lamp.position = out * (R + 1.0) + Vector3(0, 2.2, 0)
	add_child(lamp)
	# dome: white shell outside, turning night sky inside
	var sm := _dome_mesh(R + 0.13)
	var sh := _mi(sm, white, Vector3(0, DRUM, 0)); sh.layers = 1
	shell.append(sh)
	for el: float in [18.0, 42.0, 66.0]:
		var t := TorusMesh.new()
		var rr := (R + 0.13) * cos(deg_to_rad(el))
		t.inner_radius = rr - 0.04; t.outer_radius = rr + 0.07; t.rings = 72; t.ring_segments = 8
		var tm := _mi(t, Mats.get_mat("duct"), Vector3(0, DRUM + (R + 0.13) * sin(deg_to_rad(el)), 0)); tm.layers = 1
		shell.append(tm)
	var cap := CylinderMesh.new(); cap.top_radius = 0.5; cap.bottom_radius = 0.7; cap.height = 0.35
	var cm := _mi(cap, Mats.get_mat("duct"), Vector3(0, DRUM + R + 0.2, 0)); cm.layers = 1
	shell.append(cm)
	var ring := TorusMesh.new(); ring.inner_radius = R + 0.02; ring.outer_radius = R + 0.3; ring.rings = 72; ring.ring_segments = 8
	shell.append(_mi(ring, Mats.get_mat("duct"), Vector3(0, DRUM, 0)))
	var ssh := Shader.new(); ssh.code = SKY_SHADER
	sky_mat = ShaderMaterial.new(); sky_mat.shader = ssh
	sky_mat.set_shader_parameter("tex", Mats.load_tex("res://assets/planets/stars_milky_way.jpg", true))
	sky_mat.set_shader_parameter("lat", deg_to_rad(LAT))
	sky_mat.set_shader_parameter("lst", lst)
	var im := _dome_mesh(R - 0.1)
	var inner := _mi(im, sky_mat, Vector3(0, DRUM, 0)); inner.layers = LAYER
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# carpet, aisle lights
	var fl := CylinderMesh.new(); fl.top_radius = R - 0.12; fl.bottom_radius = R - 0.12; fl.height = 0.03; fl.radial_segments = 72
	_mi(fl, Mats.get_mat("carpet_dark"), Vector3(0, 0.015, 0))
	var strip := Mats.glow(Color(0.25, 0.55, 1.0), 2.2)
	var aisles: Array = [da, da + PI * 0.5, da + PI, da + PI * 1.5]
	for a: float in aisles:
		for s: float in [-1.0, 1.0]:
			var mid := Vector3(cos(a), 0, sin(a)) * 3.75 + Vector3(-sin(a), 0, cos(a)) * s * 0.5
			_box(Vector3(0.03, 0.012, 4.3), mid + Vector3(0, 0.037, 0), strip, -a + PI * 0.5)
	var glowring := TorusMesh.new(); glowring.inner_radius = R - 0.75; glowring.outer_radius = R - 0.72; glowring.rings = 96; glowring.ring_segments = 4
	_mi(glowring, strip, Vector3(0, 0.035, 0))
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var o := OmniLight3D.new()
		o.light_color = Color(0.38, 0.48, 1.0); o.light_energy = 1.1; o.omni_range = 7.0; o.omni_attenuation = 1.2
		o.light_cull_mask = LAYER; o.light_indirect_energy = 0.0; o.light_volumetric_fog_energy = 0.0
		o.position = Vector3(cos(a) * (R - 1.0), DRUM - 0.3, sin(a) * (R - 1.0))
		add_child(o)
	var skylight := OmniLight3D.new()       # the glow of the projected sky on the room
	skylight.light_color = Color(0.45, 0.55, 1.0); skylight.light_energy = 0.7; skylight.omni_range = 11.0; skylight.omni_attenuation = 0.8
	skylight.light_cull_mask = LAYER; skylight.light_indirect_energy = 0.0; skylight.light_volumetric_fog_energy = 0.0
	skylight.position = Vector3(0, DRUM + 3.0, 0)
	add_child(skylight)
	_seats(aisles)
	_projector()
	_bright_stars()

func _seats(aisles: Array) -> void:
	var base := BoxMesh.new(); base.size = Vector3(0.54, 0.3, 0.5)
	var pad := BoxMesh.new(); pad.size = Vector3(0.5, 0.1, 0.5)
	var back := BoxMesh.new(); back.size = Vector3(0.5, 0.8, 0.1)
	var head := BoxMesh.new(); head.size = Vector3(0.3, 0.16, 0.09)
	var xb: Array = []; var xp: Array = []; var xk: Array = []; var xh: Array = []
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-34.0))
	for r: float in [2.6, 3.85, 5.1]:
		var n := int(TAU * r / 0.66)
		for i in n:
			var a := TAU * i / n
			var skip := false
			for ai: float in aisles:
				if absf(wrapf(a - ai, -PI, PI)) < 0.62 / r: skip = true
			if skip: continue
			var t := Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3(cos(a) * r, 0, sin(a) * r))
			xb.append(t * Transform3D(Basis(), Vector3(0, 0.15, 0)))
			xp.append(t * Transform3D(Basis(), Vector3(0, 0.35, 0.02)))
			xk.append(t * Transform3D(lean, Vector3(0, 0.67, -0.45)))
			xh.append(t * Transform3D(lean, Vector3(0, 1.02, -0.66)))
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new(); bs.size = Vector3(0.54, 0.85, 1.0)
			cs.shape = bs; cs.transform = t * Transform3D(Basis(), Vector3(0, 0.42, -0.22))
			body.add_child(cs)
	var frame := Mats.solid(Color(0.03, 0.03, 0.035), 0.5, 0.4)
	var cloth := Mats.get_mat("velvet_navy")
	for pr in [[base, frame, xb], [pad, cloth, xp], [back, cloth, xk], [head, cloth, xh]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = pr[0]; mm.instance_count = pr[2].size()
		for i in pr[2].size(): mm.set_instance_transform(i, pr[2][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = pr[1]; mi.layers = 1 | LAYER
		add_child(mi)
	set_meta("seats", xb.size())

func _projector() -> void:
	var blk := Mats.solid(Color(0.02, 0.02, 0.025), 0.3, 0.8)
	var ped := CylinderMesh.new(); ped.top_radius = 0.22; ped.bottom_radius = 0.42; ped.height = 0.9
	_mi(ped, blk, Vector3(0, 0.45, 0))
	var csp := CollisionShape3D.new()
	var cy := CylinderShape3D.new(); cy.radius = 0.55; cy.height = 2.2
	csp.shape = cy; csp.position = Vector3(0, 1.1, 0)
	body.add_child(csp)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(0.06, 0.75, 0.16), Vector3(s * 0.33, 1.2, 0), blk)
	ball = Node3D.new()
	ball.position = Vector3(0, 1.5, 0); ball.rotation_degrees = Vector3(0, 0, 0)
	add_child(ball)
	var tilt := Node3D.new(); tilt.rotation_degrees = Vector3(42, 0, 0); ball.add_child(tilt)
	var sp := SphereMesh.new(); sp.radius = 0.25; sp.height = 0.5
	var neck := CylinderMesh.new(); neck.top_radius = 0.11; neck.bottom_radius = 0.11; neck.height = 0.6
	_mi(neck, blk, Vector3.ZERO, tilt)
	var lens := SphereMesh.new(); lens.radius = 0.009; lens.height = 0.018; lens.radial_segments = 8; lens.rings = 4
	var glow := Mats.glow(Color(0.8, 0.9, 1.0), 2.5)
	for s: float in [-1.0, 1.0]:
		_mi(sp, blk, Vector3(0, s * 0.48, 0), tilt)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = lens; mm.instance_count = 40
		for i in 40:
			var y := 1.0 - (i + 0.5) / 40.0 * 1.5          # golden spiral of little star lenses
			var rr := sqrt(maxf(0.0, 1.0 - y * y))
			var th := i * 2.39996
			mm.set_instance_transform(i, Transform3D(Basis(), Vector3(cos(th) * rr * 0.25, s * (0.48 + y * 0.25), sin(th) * rr * 0.25)))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = glow; mi.layers = 1 | LAYER
		tilt.add_child(mi)
	var cage := TorusMesh.new(); cage.inner_radius = 0.2; cage.outer_radius = 0.23
	_mi(cage, blk, Vector3.ZERO, tilt)

func _process(dt: float) -> void:
	if not on: return
	lst = fmod(lst + dt * show_speed, TAU)       # one turn of the sky in about five minutes
	if sky_mat: sky_mat.set_shader_parameter("lst", lst)
	if star_rot:
		star_rot.basis = Basis(Vector3(0, 0, 1), -lst)
		var c: Vector3 = global_position + Vector3(0, DRUM, 0)
		for l: Label3D in star_labels:
			var gp: Vector3 = l.global_position - c
			l.visible = guides and gp.y > 0.9
			var z := (-gp).normalized()
			var x := Vector3.UP.cross(z)
			if x.length() > 0.05:
				x = x.normalized()
				l.global_basis = Basis(x, z.cross(x), z)
	if ball: ball.rotate_y(dt * 0.12)

func set_on(v: bool) -> void:
	on = v
	visible = v
	body.collision_layer = 1 if v else 0

# map view: take the dome off so the seats can be seen from above
func show_shell(v: bool) -> void:
	for s in shell: s.visible = v

# The brightest real stars, the lines of a few constellations and their Mongolian names, all turning
# about the celestial pole (48 degrees up in the north) exactly as the sky does over Ulaanbaatar.
func _bright_stars() -> void:
	var lat := deg_to_rad(LAT)
	var eq := Node3D.new()
	eq.position = Vector3(0, DRUM, 0)
	eq.basis = Basis(Vector3(0, cos(lat), sin(lat)), Vector3(1, 0, 0), Vector3(0, sin(lat), -cos(lat)))
	add_child(eq)
	star_rot = Node3D.new()
	eq.add_child(star_rot)
	var dsh := Shader.new(); dsh.code = DOT_SHADER
	var limit: float = Plan.ROOF_H + DRUM + 0.1
	var mats: Array = []
	for cg: Array in [[Color(0.9, 0.95, 1.0), 7.0], [Color(1.0, 0.7, 0.4), 7.0], [Color(0.3, 0.55, 1.0), 1.6]]:
		var m := ShaderMaterial.new(); m.shader = dsh
		m.set_shader_parameter("col", cg[0]); m.set_shader_parameter("gain", cg[1]); m.set_shader_parameter("limit", limit)
		mats.append(m)
	var rr := R - 0.3
	var pos: Array = []
	var xf: Array = [[], []]
	for s: Array in STARS:
		var a: float = float(s[0]) / 24.0 * TAU
		var d: float = deg_to_rad(float(s[1]))
		var p := Vector3(cos(d) * cos(a), cos(d) * sin(a), sin(d)) * rr
		pos.append(p)
		var sz: float = clampf(0.05 - 0.008 * float(s[2]), 0.016, 0.062)
		xf[int(s[3])].append(Transform3D(Basis().scaled(Vector3.ONE * sz), p))
	var dot := SphereMesh.new(); dot.radius = 1.0; dot.height = 2.0; dot.radial_segments = 10; dot.rings = 5
	for k in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = dot; mm.instance_count = xf[k].size()
		for i in xf[k].size(): mm.set_instance_transform(i, xf[k][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = mats[k]; mi.layers = LAYER
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-R, -R, -R), Vector3(R, R, R) * 2.0)
		star_rot.add_child(mi)
	for ln: Array in STAR_LINES:
		var a: Vector3 = pos[ln[0]]
		var b: Vector3 = pos[ln[1]]
		var c := CylinderMesh.new(); c.top_radius = 0.006; c.bottom_radius = 0.006; c.height = a.distance_to(b); c.radial_segments = 5; c.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = c; mi.material_override = mats[2]; mi.layers = LAYER
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = (a + b) * 0.5
		mi.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
		star_rot.add_child(mi)
		star_lines.append(mi)
	for nm: Array in STAR_NAMES:
		var a: float = float(nm[1]) / 24.0 * TAU
		var d: float = deg_to_rad(float(nm[2]))
		var l := Label3D.new()
		l.text = nm[0]; l.font_size = 44; l.pixel_size = 0.0052; l.outline_size = 0
		l.modulate = Color(0.75, 1.1, 1.6)
		if font: l.font = font
		l.layers = LAYER
		l.position = Vector3(cos(d) * cos(a), cos(d) * sin(a), sin(d)) * (R - 0.5)
		star_rot.add_child(l)
		star_labels.append(l)
