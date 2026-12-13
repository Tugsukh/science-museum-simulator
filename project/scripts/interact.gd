extends Node
# Version 4: every exhibit can be operated. Look at an exhibit and press E (or click): it steps to its next
# state, and a panel says what you did and why it happens (Mongolian and English).
#
# A state is [label mn, label en, why mn, why en, levers]. State 0 is the exhibit as it was built.
# Levers: p power of lamps and glowing parts, s speed of turning parts, w speed of swinging parts,
# a size of the swing, f speed of effects, t seconds until it returns by itself, spot (a spotlight),
# uv (an ultraviolet lamp), turn (turntable), fn (name of a special function in this script).

const AnimS := preload("res://scripts/anim.gd")
const FxS := preload("res://scripts/fx.gd")
const Mats := preload("res://scripts/mats.gd")
const Bolt := preload("res://scripts/bolt.gd")
const Kit := preload("res://scripts/kit.gd")
const Recipes := preload("res://scripts/recipes.gd")

const ON := ["Хэвийн горим", "Back to normal", "", "", {}]
const OFF := ["Унтраах", "Switch off", "Гүйдэлгүй бол юу ч болохгүй.", "No current, nothing happens.", {"p": 0.0, "s": 0.0, "w": 0.0, "f": 0.0}]
const FREEZE := ["Зогсоох", "Freeze it", "Зогсоогоод ойроос ажиглаарай.", "Stop it and look closely.", {"s": 0.0, "w": 0.0, "f": 0.0}]
const SPOT := ["Гэрэлтүүлэх", "Light it up", "Гэрэл тусахад нарийн ширийн нь тодорно.", "Under the lamp the details stand out.", {"spot": true, "p": 1.5}]

var SPEC := {
	"tesla_coil": [ON, ["Хүчдэл нэмэх", "Turn the voltage up", "Хүчдэл өндөр байх тусам оч урт болно. Фарадейн тор таныг хамгаална.", "Higher voltage makes longer sparks. The Faraday cage keeps you safe.", {"p": 2.3, "s": 2.2, "w": 2.2, "f": 2.2}], OFF],
	"plasma_globe": [ON, ["Шилэнд гар хүрэх", "Touch the glass", "Таны гар газардуулга болж, плазмын утаснууд хуруу руу татагдана.", "Your hand is a path to ground, so the plasma threads pull toward your finger.", {"p": 1.9, "s": 2.6, "w": 2.6, "f": 2.0}], OFF],
	"van_de_graaff": [["Унтраах", "Switch off", "", "", {"fn": "vdg"}], ["Цэнэглэх", "Charge it up", "Тууз бөмбөлөгт цэнэг зөөж, хүчдэл хэдэн зуун мянган вольт хүрнэ. Агаарт жижиг оч үсэрнэ.", "The belt carries charge to the dome until it reaches hundreds of thousands of volts. Small sparks leak into the air.", {"fn": "vdg"}], ["Газардуулгын бөмбөгийг ойртуулах", "Bring the grounded ball close", "Агаар цахилгаан дамжуулж эхлэхэд цэнэг том очоор гарна. Энэ бол жижиг аянга.", "When the air breaks down, the charge jumps across as one big spark. It is a small lightning bolt.", {"fn": "vdg", "t": 7.0}]],
	"humanoid": [ON, ["Сэрээх", "Wake it up", "Робот мэдрэгчээрээ орчноо харж, моторуудаараа хөдөлнө.", "A robot senses its surroundings with sensors and moves with motors.", {"p": 2.6, "turn": true}], ["Унтраах", "Power down", "Тэжээлгүй бол робот зүгээр л металл.", "Without power a robot is only metal.", {"p": 0.0}]],
	"wave_machine": [ON, ["Хурдан долгион", "Faster wave", "Долгион энерги зөөдөг, харин саваанууд байрандаа үлдэнэ.", "A wave carries energy along, but the rods stay where they are.", {"w": 2.4, "s": 2.4}], ["Том долгион", "Bigger wave", "Далайц их байх тусам долгион их энерги зөөнө.", "The bigger the swing, the more energy the wave carries.", {"a": 1.8}], FREEZE],
	"atom": [ON, ["Атомыг өдөөх", "Excite the atom", "Электрон энерги авахдаа дээш үсэрч, буцаж унахдаа гэрэл гаргана.", "An electron that gains energy jumps up, then falls back and gives off light.", {"p": 2.6, "s": 3.0}], FREEZE],
	"dna": [ON, ["Хурдан эргүүлэх", "Spin it", "Хоёр мушгиа хос суурьтай: A нь T-тэй, G нь C-тэй холбогдоно.", "The two strands pair up: A with T and G with C.", {"s": 4.0, "p": 1.5}], FREEZE],
	"brain": [ON, ["Бодуулах", "Make it think", "Тархины 86 тэрбум мэдрэлийн эс цахилгаан дохиогоор ярилцдаг.", "The brain's 86 billion nerve cells talk with electrical signals.", {"p": 2.6, "s": 2.5, "w": 2.5, "turn": true}]],
	"prism": [ON, ["Гэрлийг хүчтэй болгох", "Brighter beam", "Цагаан гэрэл бол бүх өнгөний холимог. Призм өнгө бүрийг өөр өнцгөөр хугална.", "White light is a mix of all colours. The prism bends each colour by a different angle.", {"p": 2.4}], ["Гэрлийг унтраах", "Lamp off", "Гэрэлгүй бол солонго байхгүй.", "No light, no rainbow.", {"p": 0.0}]],
	"rocket": [ON, ["Хөдөлгүүр асаах", "Ignite the engines", "Хий доош шидэгдэхэд пуужин дээш түлхэгдэнэ. Ньютоны гуравдугаар хууль.", "Gas is thrown down, so the rocket is pushed up. That is Newton's third law.", {"p": 2.8, "s": 2.0, "w": 2.0, "f": 2.0, "spot": true, "t": 7.0}]],
	"magnet": [ON, ["Соронзон орныг харуулах", "Show the field", "Төмрийн үртэс соронзон шугамын дагуу жагсана.", "Iron filings line up along the magnetic field lines.", {"p": 2.4, "spot": true}]],
	"jacobs_ladder": [ON, ["Хүчдэл нэмэх", "More voltage", "Халуун агаар дээш хөөрч цахилгаан нумыг өргөнө.", "Hot air rises and carries the electric arc upward.", {"p": 1.9, "s": 1.9, "w": 1.9, "f": 1.9}], OFF],
	"cloud_chamber": [ON, ["Альфа үүсгүүр оруулах", "Insert an alpha source", "Альфа бөөмс богино, бүдүүн мөр үлдээнэ.", "Alpha particles leave short, thick trails.", {"f": 3.0, "p": 1.4, "fn": "cc"}], ["Бета үүсгүүр оруулах", "Insert a beta source", "Электронууд урт, нарийн мөр үлдээнэ.", "Electrons leave long, thin trails.", {"f": 5.0, "fn": "cc"}], ["Үүсгүүрийг авах", "Take the source out", "Одоо зөвхөн сансрын туяа, агаарын цацраг үлдлээ.", "Now only cosmic rays and natural background remain.", {"f": 0.5, "fn": "cc"}]],
	"quantum_levitation": [ON, ["Түлхэх", "Give it a push", "Хэт дамжуулагч соронзон замд түгжигдэж, үрэлтгүй гулсана.", "The superconductor is locked to the magnetic track and glides without friction.", {"f": 2.6}], ["Гараар зогсоох", "Stop it by hand", "Урсгалын түгжээ түүнийг агаарт яг орхисон байранд нь барина.", "Flux pinning holds it in mid-air exactly where you leave it.", {"f": 0.0}]],
	"tornado": [ON, ["Сэнсийг хурдлуулах", "Fan faster", "Агаар хурдан эргэх тусам эргүүлэг нарийсч өндөр болно.", "The faster the air turns, the tighter and taller the vortex.", {"s": 2.6, "w": 2.0, "f": 2.6, "p": 1.3}], ["Сэнсийг унтраах", "Fan off", "Эргэлтгүй бол манан зүгээр л дээш хөөрнө.", "Without spin the mist just drifts upward.", {"s": 0.12, "w": 0.3, "f": 0.2}]],
	"wind_tunnel": [ON, ["Салхийг хүчтэй болгох", "Stronger wind", "Хурд ихсэхэд далавчны дээрх даралт буурч өргөх хүч өснө.", "As the air speeds up, pressure above the wing drops and lift grows.", {"f": 2.6, "s": 2.6, "p": 1.2}], ["Салхийг зогсоох", "Stop the wind", "Агаарын урсгалгүй бол өргөх хүч байхгүй.", "No airflow, no lift.", {"f": 0.0, "s": 0.0}]],
	"terrella": [ON, ["Хүчдэл нэмэх", "Raise the voltage", "Электронууд соронзон шугамыг дагаж туйлд туяа үүсгэнэ.", "Electrons follow the field lines to the poles and make the aurora glow.", {"p": 2.3, "s": 1.6, "w": 1.6}], OFF],
	"ferrofluid": [ON, ["Соронзыг ойртуулах", "Bring the magnet closer", "Шингэн соронзон шугамын дагуу өргөс болон босно.", "The liquid rises into spikes along the field lines.", {"a": 1.8, "f": 1.8, "w": 1.6, "s": 1.6}], ["Соронзыг холдуулах", "Take the magnet away", "Оронгүй бол энэ нь жирийн хар шингэн.", "Without the field it is just a black liquid.", {"a": 0.15, "f": 0.25, "w": 0.3}]],
	"seismograph": [ON, ["Шалыг дэвсэх", "Stomp on the floor", "Таны дэвсэлт жижиг газар хөдлөлт болж бичигдэнэ.", "Your stomp is recorded as a tiny earthquake.", {"a": 6.0, "w": 3.0, "f": 3.0, "s": 2.0, "t": 4.0}]],
	"pendulum_wave": [ON, ["Удаашруулах", "Slow motion", "Урт дүүжин удаан, богино нь хурдан савлана. Хээ үүнээс үүснэ.", "Long pendulums swing slower than short ones. That makes the pattern.", {"w": 0.3}], ["Барьж зогсоох", "Hold them still", "Суллахад бүгд зэрэг эхэлж, аажмаар зөрнө.", "Let go and they start together, then drift apart.", {"w": 0.0, "a": 0.0}]],
	"chladni": [ON, ["Нам давтамж", "Low note", "Элс чичрэхгүй шугамууд дээр цугларна.", "The sand gathers on the lines that do not vibrate.", {"fn": "chladni"}], ["Өндөр давтамж", "Higher note", "Давтамж өндөр байх тусам хээ нарийн болно.", "The higher the note, the finer the pattern.", {"fn": "chladni"}], ["Маш өндөр давтамж", "Very high note", "Хээ бүр хавтангийн нэг хэлбэлзлийн хэлбэр юм.", "Each pattern is one way the plate can vibrate.", {"fn": "chladni"}]],
	"gravity_well": [ON, ["Хурдан өнхрүүлэх", "Roll it faster", "Төв рүү ойртох тусам хурд нэмэгдэнэ. Гарагууд ч мөн адил.", "The closer to the centre, the faster it goes. Planets do the same.", {"s": 2.6, "f": 2.6}], FREEZE],
	"newton_cradle": [ON, ["Өндрөөс суллах", "Release from higher", "Импульс ба энерги хадгалагдана: нэг бөмбөг цохиход нэг бөмбөг үсэрнэ.", "Momentum and energy are conserved: one ball in, one ball out.", {"a": 1.7}], ["Зогсоох", "Stop it", "Үрэлтгүй бол энэ хэзээ ч зогсохгүй байсан.", "Without friction it would never stop.", {"a": 0.0, "w": 0.0}]],
	"foucault": [ON, ["Цагийг 300 дахин хурдлуулах", "Speed time up 300 times", "Дүүжингийн хавтгай эргээгүй. Доор нь Дэлхий эргэж байна.", "The swing plane is not turning. The Earth is turning underneath it.", {"s": 300.0}]],
	"gears": [ON, ["Хурдлуулах", "Faster", "Жижиг араа том араанаас хурдан эргэнэ.", "A small gear turns faster than a big one.", {"s": 3.0}], FREEZE],
	"b:planet": [ON, ["Өдрийг хурдасгах", "Speed up the day", "Гараг тэнхлэгээ тойрон эргэснээр өдөр шөнө солигдоно.", "A planet's spin on its axis gives day and night.", {"s": 8.0}], FREEZE],
	"sun": [ON, ["Дэлбэрэлт үүсгэх", "Trigger a flare", "Нарны дэлбэрэлт хэдхэн минутад асар их энерги гаргана.", "A solar flare releases enormous energy in minutes.", {"p": 2.6, "s": 3.0, "w": 3.0, "f": 3.0, "t": 5.0}]],
	"pw_sun": [ON, ["Дэлбэрэлт үүсгэх", "Trigger a flare", "Нарны дэлбэрэлт хэдхэн минутад асар их энерги гаргана.", "A solar flare releases enormous energy in minutes.", {"p": 2.6, "s": 3.0, "w": 3.0, "f": 3.0, "t": 5.0}]],
	"black_hole": [ON, ["Од унагах", "Feed it a star", "Унаж буй бодис халж, хар нүхний эргэн тойронд гэрэлтэнэ.", "Infalling matter heats up and glows around the black hole.", {"p": 2.6, "s": 4.0, "f": 3.0, "t": 6.0}]],
	"solar_system": [ON, ["Цагийг хурдасгах", "Speed up time", "Наранд ойр гараг хурдан тойрно.", "Planets closer to the Sun orbit faster.", {"s": 6.0}], FREEZE],
	"planet_mobile": [ON, ["Цагийг хурдасгах", "Speed up time", "Наранд ойр гараг хурдан тойрно.", "Planets closer to the Sun orbit faster.", {"s": 6.0}], FREEZE],
	"armillary": [ON, ["Тэнгэрийг эргүүлэх", "Turn the sky", "Эртний одон орончид одны байрлалыг ингэж тооцдог байв.", "This is how early astronomers worked out where the stars would be.", {"s": 8.0, "turn": true}]],
	"volcano": [ON, ["Дэлбэрүүлэх", "Make it erupt", "Хайлсан чулуулаг дахь хий даралтаа алдахад дэлбэрнэ.", "It erupts when gas trapped in molten rock loses pressure.", {"p": 2.6, "s": 2.0, "w": 2.0, "f": 3.0, "t": 6.0}]],
	"weather_station": [ON, ["Салхи шуурга", "Send a gust of wind", "Аяган хэмжигч хурдан эргэх тусам салхи хүчтэй.", "The faster the cups spin, the stronger the wind.", {"s": 6.0, "w": 3.0, "t": 6.0}]],
	"aquarium": [ON, ["Загас хооллох", "Feed the fish", "Загас хоолоо үнэрээр болон усны хөдөлгөөнөөр олно.", "Fish find food by smell and by movement in the water.", {"s": 3.0, "w": 3.0, "f": 3.0, "t": 6.0}]],
	"b:uv": [ON, ["Хэт ягаан гэрэл асаах", "Switch on the UV lamp", "Зарим эрдэс хэт ягаан гэрэлд өөр өнгөөр гэрэлтэнэ.", "Some minerals glow in other colours under ultraviolet light.", {"uv": true, "p": 2.6}]],
	"b:machine": [ON, ["Хурдан горим", "Fast mode", "Мотор бүрийг компьютер секундэд мянга мянган удаа удирдана.", "A computer steers every motor thousands of times a second.", {"s": 2.6, "w": 2.6, "f": 2.6, "p": 1.4}], ["Яаралтай зогсоох", "Emergency stop", "Робот бүрт улаан зогсоох товч заавал байдаг.", "Every robot must have a red stop button.", {"s": 0.0, "w": 0.0, "f": 0.0, "p": 0.4}]],
	"b:holo": [ON, ["Хурдан эргүүлэх", "Spin it", "Голограмм бол гэрлээр зурсан гурван хэмжээст зураг.", "A hologram is a three-dimensional picture drawn with light.", {"s": 4.0, "p": 1.6}], FREEZE],
	"b:kinetic": [ON, ["Хурдлуулах", "Speed it up", "Хурдыг өөрчилж юу өөрчлөгдөхийг ажиглаарай.", "Change the speed and watch what changes.", {"s": 3.0, "w": 2.0, "f": 2.0}], FREEZE],
	"b:light": [ON, OFF],
	"b:night": [ON, ["Шөнө болгох", "Make it night", "Ургамал шөнө амьсгалж, өдөр хоолоо хийдэг.", "Plants breathe at night and make their food by day.", {"p": 0.15}]],
	"b:spot": [ON, SPOT],
	"b:model": [ON, ["Эргэдэг тавцан", "Turntable", "Бүх талаас нь харж болно.", "See it from every side.", {"turn": true, "spot": true}]],
}
const ALIAS := {
	"star_map": "b:stars", "mongol_sky": "b:stars", "totem": "b:stars", "star_projector": "b:stars",
	"planet_mobile": "solar_system", "info_screen": "b:light", "crystals_green": "b:crystals", "dino_skeleton": "m_triceratops",
	"space_station": "m_iss", "rover": "m_mer_rover",
}
# what you see through an eyepiece: [name mn, name en, picture or sample number, note mn, note en]
const SKY := [
	["Сар", "The Moon", "moon", "Тогоонууд нь солирын цохилтын ул мөр.", "Its craters are the scars of impacts."],
	["Бархасбадь", "Jupiter", "jupiter", "Их улаан толбо бол Дэлхийгээс том шуурга.", "The Great Red Spot is a storm bigger than the Earth."],
	["Санчир", "Saturn", "saturn", "Цагиргууд нь мөс, чулууны тоо томшгүй хэсгээс тогтоно.", "The rings are countless pieces of ice and rock."],
	["Ангараг", "Mars", "mars", "Улаан өнгө нь төмрийн исэл буюу зэв юм.", "The red colour is iron oxide, which is rust."],
]
const SLIDES := [
	["Сонгины эс", "Onion cells", 0, "Эс бүр хана, бөөмтэй.", "Every cell has a wall and a nucleus."],
	["Цусны эс", "Blood cells", 1, "Улаан эс хүчилтөрөгч зөөнө.", "Red cells carry oxygen."],
	["Давсны талст", "Salt crystals", 2, "Давс үргэлж шоо хэлбэрээр талсжина.", "Salt always grows as little cubes."],
]
const EYE_IDS := {"telescope": "sky", "obs_telescope": "sky", "microscopes": "slide"}

var main
var layer: CanvasLayer
var prompt: Label
var panel: Label
var panel_t := 0.0
var eye: Control
var eye_tex: TextureRect
var eye_cap: Label
var eye_vp: SubViewport
var eye_ball: MeshInstance3D
var eye_ring: MeshInstance3D
var eye_i := -1
var eye_kind := ""
var turning: Array = []
var timers: Array = []
var seated := false
var font_ref: Font
var sched: Array = []          # [exhibit, seconds left, actions, token]: things that happen a little later
var orbiters: Array = []       # balls rolling in the gravity well, a star falling into the black hole
var shake_t := 0.0
var shake_d := 1.0
var shake_a := 0.0
var _moving := {}       # exhibit id -> does it have moving parts (decides the generic action)
var _tick := 0.0

func setup(m, font: Font) -> void:
	main = m
	font_ref = font
	var rc: Dictionary = Recipes.all()
	for k in rc: SPEC[k] = rc[k]
	layer = CanvasLayer.new(); layer.layer = 2
	add_child(layer)
	prompt = _label(font, 20, Color(1, 1, 1, 0.92))
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_top = 96; prompt.offset_left = -500; prompt.offset_right = 500
	panel = _label(font, 22, Color(1, 0.96, 0.82, 1))
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.anchor_left = 0.2; panel.anchor_right = 0.8
	panel.offset_top = -176; panel.offset_bottom = -58
	panel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var sbx := StyleBoxFlat.new()
	sbx.bg_color = Color(0.02, 0.03, 0.06, 0.62)
	sbx.set_corner_radius_all(10)
	sbx.content_margin_left = 18; sbx.content_margin_right = 18
	panel.add_theme_stylebox_override("normal", sbx)
	panel.modulate.a = 0.0
	panel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_eye_build(font)

func _label(font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	if font: l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1); l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(l)
	return l

# ---------------- which states does an exhibit have ----------------
func _key(id: String) -> String:
	if ALIAS.has(id): return ALIAS[id]
	if SPEC.has(id): return id
	if id.ends_with("_stand") and SPEC.has(id.trim_suffix("_stand")): return id.trim_suffix("_stand")
	var e: Array = main.exhibits.entry(id)
	if e.is_empty(): return ""
	var b: String = e[4]
	if SPEC.has("b:" + b): return "b:" + b
	if e[1] == "light" or b == "neon": return "b:light"
	if b == "poster": return "b:spot"
	if e[1] == "decor": return ""
	return "b:kinetic" if _moving.get(id, true) else "b:static"

func states(id: String) -> Array:
	var k := _key(id)
	return SPEC[k] if k != "" else []

func _find(id: String) -> Node3D:
	for n in main.items:
		if n.get_meta("id") == id: return n
	return null

# what is under the crosshair: {"k": "item", "n": node} / {"k": "proj"} / {"k": "seat"} / {}
func target() -> Dictionary:
	var hit: Dictionary = main._ray(2, 6.0)
	if not hit.is_empty():
		var n = hit["collider"].get_parent()
		if main.items.has(n): return {"k": "item", "n": n}
	hit = main._ray(1, 4.0)
	if not hit.is_empty() and main.roofnode and main.roofnode.on and hit["collider"] == main.roofnode.body:
		var lp: Vector3 = hit["position"] - main.roofnode.global_position
		var r := Vector2(lp.x, lp.z).length()
		if r < 1.0 and lp.y > 0.1: return {"k": "proj"}
		if r > 2.0 and r < 5.8 and lp.y > 0.12 and lp.y < 1.3: return {"k": "seat"}
	return {}

func _prompt_text() -> String:
	if eye.visible: return ""
	var t := target()
	if t.is_empty(): return "E: босох  ·  stand up" if seated else ""
	match t["k"]:
		"proj": return "Одны проектор  ·  Star projector\nE: %s" % main.roofnode.show_next()
		"seat": return "E: суух  ·  sit down" if not seated else "E: босох  ·  stand up"
	var n: Node3D = t["n"]
	var id: String = n.get_meta("id")
	var e: Array = main.exhibits.entry(id)
	var name := "%s  ·  %s" % [e[3], e[2]]
	if id == "bench": return name + "\nE: " + ("босох  ·  stand up" if seated else "суух  ·  sit down")
	if EYE_IDS.has(id): return name + "\nE: дурангаар харах  ·  look through the eyepiece"
	var st: Array = states(id)
	if st.size() < 2: return name
	var nx: Array = st[(int(n.get_meta("st", 0)) + 1) % st.size()]
	return "%s\nE: %s  ·  %s" % [name, nx[0], nx[1]]

# ---------------- the use key ----------------
func use() -> void:
	if eye.visible:
		_eye_next()
		return
	var t := target()
	if t.is_empty():
		if seated: sit(false)
		return
	match t["k"]:
		"proj": say(main.roofnode.cycle_show())
		"seat": sit(not seated)
		"item": use_node(t["n"])

func use_node(n: Node3D) -> String:
	var id: String = n.get_meta("id")
	if id == "bench":
		sit(not seated)
		return "sit"
	if EYE_IDS.has(id):
		eye_kind = EYE_IDS[id]; eye_i = -1
		_eye_next()
		return "eye"
	if not _moving.has(id):
		var gd := _gather(n)
		_moving[id] = gd["anim"].size() + gd["fx"].size() > 0
	var st: Array = states(id)
	if st.size() < 2: return ""
	var i: int = (int(n.get_meta("st", 0)) + 1) % st.size()
	_set_state(n, i)
	var s: Array = st[i]
	say("%s  ·  %s\n%s\n%s" % [s[0], s[1], s[2], s[3]])
	return s[1]

func _set_state(n: Node3D, i: int) -> void:
	var st: Array = states(n.get_meta("id"))
	n.set_meta("st", i)
	n.set_meta("tok", int(n.get_meta("tok", 0)) + 1)
	_off(n)
	var lv: Dictionary = st[i][4]
	_ramp(n, lv)
	_lamp(n, "use_spot", lv.get("spot", false))
	_lamp(n, "use_uv", lv.get("uv", false))
	for k in range(timers.size() - 1, -1, -1):
		if timers[k][0] == n: timers.remove_at(k)
	if lv.has("t"): timers.append([n, float(lv["t"])])
	if lv.has("fn"): call("_fn_" + lv["fn"], n, i)
	elif i == 0 and n.has_meta("fn0"): call("_fn_" + n.get_meta("fn0"), n, 0)
	for s: Array in st:
		if s[4].has("fn"): n.set_meta("fn0", s[4]["fn"])
	if lv.has("do"): _do(n, lv["do"])

func say(text: String) -> void:
	panel.text = text.strip_edges()
	panel.modulate.a = 1.0
	panel_t = 8.0

# ---------------- levers ----------------
func _gather(n: Node3D) -> Dictionary:
	if n.has_meta("lv"): return n.get_meta("lv")
	var d := {"anim": [], "fx": [], "light": [], "mat": []}
	for c in n.find_children("*", "", true, false):
		var sc = c.get_script()
		if sc == AnimS: d["anim"].append([c, c.speed, c.amp])
		elif sc == FxS: d["fx"].append([c, c.speed])
		if c is Light3D:
			d["light"].append([c, c.light_energy])
		elif c is GeometryInstance3D and not (c is Label3D):
			var m: Material = c.material_override
			if m is StandardMaterial3D and m.emission_enabled:
				var dup: StandardMaterial3D = m.duplicate()
				c.material_override = dup
				d["mat"].append([c, dup, dup.emission_energy_multiplier, false, c.visible])
			elif m is ShaderMaterial and m.get_shader_parameter("gain") != null:
				var dup2: ShaderMaterial = m.duplicate()
				c.material_override = dup2
				d["mat"].append([c, dup2, float(dup2.get_shader_parameter("gain")), true, c.visible])
	n.set_meta("lv", d)
	return d

func _apply(n: Node3D, lv: Dictionary) -> void:
	var d := _gather(n)
	var p: float = lv.get("p", 1.0)
	var s: float = lv.get("s", 1.0)
	var w: float = lv.get("w", 1.0)
	var a: float = lv.get("a", 1.0)
	var f: float = lv.get("f", 1.0)
	for r: Array in d["anim"]:
		if not is_instance_valid(r[0]): continue
		r[0].speed = r[1] * (s if r[0].mode == "spin" else w)
		r[0].amp = r[2] * a
	for r: Array in d["fx"]:
		if is_instance_valid(r[0]): r[0].speed = r[1] * f
	for r: Array in d["light"]:
		if is_instance_valid(r[0]) and r[0].name != &"use_spot" and r[0].name != &"use_uv": r[0].light_energy = r[1] * p
	for r: Array in d["mat"]:
		if n.has_meta("own_glow"): break
		if not is_instance_valid(r[0]): continue
		if r[3]: r[1].set_shader_parameter("gain", r[2] * p)
		else: r[1].emission_energy_multiplier = r[2] * p
		r[0].visible = r[4] and p > 0.01

func _lamp(n: Node3D, nm: String, on: bool) -> void:
	var l: Light3D = n.get_node_or_null(nm)
	if l == null:
		if not on: return
		var e: Array = main.exhibits.entry(n.get_meta("id"))
		var h: float = e[8]
		if nm == "use_spot":
			var sl := SpotLight3D.new()
			sl.spot_range = 6.0; sl.spot_angle = 30.0; sl.light_energy = 9.0; sl.light_color = Color(1.0, 0.94, 0.84)
			var from := Vector3(0, 0.7, 1.4) if e[6] == "wall" else (Vector3(0, -0.4, 1.3) if e[6] == "ceil" else Vector3(0, h + 1.1, 1.0))
			var to := Vector3.ZERO if e[6] == "wall" else (Vector3(0, -h * 0.5, 0) if e[6] == "ceil" else Vector3(0, h * 0.5, 0))
			sl.transform = Transform3D(Basis.looking_at(to - from, Vector3.UP), from)
			l = sl
		else:
			var ol := OmniLight3D.new()
			ol.light_color = Color(0.5, 0.2, 1.0); ol.light_energy = 4.0; ol.omni_range = 2.6
			ol.position = Vector3(0, h + 0.45, 0.25)
			l = ol
		l.name = nm
		l.light_indirect_energy = 0.0; l.light_volumetric_fog_energy = 0.0
		n.add_child(l)
	l.visible = on

# ---------------- special experiments ----------------
func _fn_cc(n: Node3D, i: int) -> void:
	# alpha trails are short, beta trails long
	var k: float = [1.0, 0.6, 1.5, 1.0][i]
	for r: Array in _gather(n)["fx"]:
		if is_instance_valid(r[0]) and r[0].mode == "tracks":
			for c in r[0].get_children(): c.scale = Vector3.ONE * k

# Van de Graaff generator: 0 off, 1 charged (small sparks leak from the dome), 2 the big spark to a grounded ball
func _fn_vdg(n: Node3D, i: int) -> void:
	if not n.has_meta("vdg"):
		if i == 0: return
		var ex = main.exhibits
		var wand: Node3D = Node3D.new()
		wand.position = Vector3(0.78, 0, 0.1)
		n.add_child(wand)
		ex.cyl(wand, 0.12, 0.05, Vector3(0, 0.025, 0), ex.black())
		ex.cyl(wand, 0.015, 1.45, Vector3(0, 0.75, 0), ex.chrome())
		ex.sph(wand, 0.1, Vector3(0, 1.52, 0), ex.chrome(), 32)
		var gm: StandardMaterial3D = Mats.glow(Color(0.75, 0.85, 1.0), 14.0)
		var lt := OmniLight3D.new()
		lt.light_color = Color(0.7, 0.8, 1.0); lt.omni_range = 5.0; lt.light_energy = 0.0
		lt.position = Vector3(0.4, 1.7, 0.3)
		n.add_child(lt)
		var bolts: Array = []
		for k in 4:
			var b := MeshInstance3D.new()
			b.set_script(Bolt)
			b.material_override = gm
			b.set("a", Vector3(0, 1.6, 0))
			if k == 0:
				b.set("a", Vector3(0.29, 1.62, 0.04)); b.set("b", Vector3(0.69, 1.54, 0.1))
				b.set("jitter", 0.07); b.set("width", 0.02); b.set("light", lt); b.set("energy", 9.0); b.set("duty", 0.85)
			else:
				b.set("on_ball", 0.3); b.set("jitter", 0.04); b.set("width", 0.008); b.set("duty", 0.5)
				if k == 1: b.set("light", lt); b.set("energy", 1.6)
			n.add_child(b)
			bolts.append(b)
		n.set_meta("vdg", [wand, lt, bolts])
	var parts: Array = n.get_meta("vdg")
	var bl: Array = parts[2]
	bl[0].visible = i == 2
	bl[0].set("light", parts[1] if i == 2 else null)
	bl[1].set("light", parts[1] if i == 1 else null)
	for k in range(1, 4): bl[k].visible = i >= 1
	if i == 0: parts[1].light_energy = 0.0

func _fn_chladni(_n: Node3D, i: int) -> void:
	var mn: Array = [[3.0, 5.0], [1.0, 2.0], [2.0, 5.0], [4.0, 7.0]][i]
	if not Mats.cache.has("chladni"): return
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new(); rng.seed = 2
	for yy in 256:
		for xx in 256:
			var u := xx / 255.0 * PI
			var v := yy / 255.0 * PI
			var fv := absf(cos(mn[0] * u) * cos(mn[1] * v) - cos(mn[1] * u) * cos(mn[0] * v))
			if fv < 0.16 and rng.randf() < (1.0 - fv / 0.16):
				var c := 0.8 + rng.randf() * 0.2
				img.set_pixel(xx, yy, Color(0.95 * c, 0.9 * c, 0.74 * c, 1.0))
	Mats.cache["chladni"].albedo_texture = ImageTexture.create_from_image(img)

# ---------------- sitting ----------------
func sit(v: bool) -> void:
	seated = v
	say("Суулаа. Дээш хараарай.  ·  Seated. Look up." if v else "Бослоо  ·  Standing")

# ---------------- eyepiece ----------------
const EYE_SHADER := """shader_type canvas_item;
uniform float blur = 0.0;
uniform int mode = -1;      // -1: picture from the telescope, 0 onion cells, 1 blood cells, 2 salt crystals
vec2 h2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
void fragment() {
	vec2 q = UV - 0.5;
	float r = length(q) * 2.0;
	vec3 c = texture(TEXTURE, UV).rgb;
	if (blur > 0.0005) {
		c = vec3(0.0);
		for (int i = 0; i < 8; i++) { float an = float(i) * 0.7854; c += texture(TEXTURE, UV + vec2(cos(an), sin(an)) * blur).rgb; }
		c /= 8.0;
	}
	if (mode >= 0) {
		vec2 p = ((UV - 0.5) * (1.0 + blur * 25.0) + 0.5) * (mode == 0 ? vec2(5.0, 9.0) : (mode == 1 ? vec2(9.0) : vec2(7.0)));
		vec2 ip = floor(p); vec2 fp = fract(p);
		float d1 = 9.0; float d2 = 9.0; vec2 id = vec2(0.0);
		for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = h2(ip + g) * (mode == 2 ? 0.5 : 0.9);
			vec2 dd = g + o - fp;
			float d = mode == 2 ? max(abs(dd.x), abs(dd.y)) : length(dd);
			if (d < d1) { d2 = d1; d1 = d; id = ip + g; } else if (d < d2) { d2 = d; }
		}
		if (mode == 0) {
			float wall = smoothstep(0.0, 0.07, d2 - d1);
			c = mix(vec3(0.35, 0.28, 0.4), vec3(0.93, 0.9, 0.96), wall);
			c = mix(vec3(0.45, 0.2, 0.5), c, smoothstep(0.08, 0.12, d1));
		} else if (mode == 1) {
			float disc = smoothstep(0.42, 0.36, d1);
			float dent = smoothstep(0.0, 0.25, d1);
			c = mix(vec3(0.97, 0.93, 0.9), mix(vec3(0.95, 0.55, 0.5), vec3(0.8, 0.15, 0.15), dent), disc);
		} else {
			float cube = smoothstep(0.3, 0.27, d1) * step(0.35, h2(id).x);
			float edge = smoothstep(0.2, 0.27, d1);
			c = mix(vec3(0.04, 0.05, 0.08), mix(vec3(0.75, 0.82, 0.9), vec3(1.0), edge), cube);
		}
	}
	if (mode == -2) { COLOR = vec4(c, 1.0); }
	else {
		c *= 1.0 - 0.5 * smoothstep(0.6, 1.0, r);
		COLOR = vec4(c, 1.0 - smoothstep(0.96, 1.0, r));
	}
}
"""

func _eye_build(font: Font) -> void:
	eye = ColorRect.new()
	eye.color = Color(0, 0, 0, 0.94)
	eye.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	eye.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eye.visible = false
	layer.add_child(eye)
	eye_vp = SubViewport.new()
	eye_vp.size = Vector2i(640, 640)
	eye_vp.own_world_3d = true
	eye_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(eye_vp)
	var we := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR; en.background_color = Color(0, 0, 0)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color(0.03, 0.03, 0.04)
	we.environment = en
	eye_vp.add_child(we)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.25, 3.4); cam.fov = 40.0
	eye_vp.add_child(cam)
	cam.look_at(Vector3.ZERO)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-12, 55, 0); sun.light_energy = 2.2
	eye_vp.add_child(sun)
	eye_ball = MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 96; sm.rings = 48
	eye_ball.mesh = sm
	eye_ball.rotation_degrees = Vector3(0, 0, 12)
	eye_vp.add_child(eye_ball)
	eye_ring = MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(4.6, 4.6)
	eye_ring.mesh = pm
	eye_ball.add_child(eye_ring)
	eye_tex = TextureRect.new()
	eye_tex.texture = eye_vp.get_texture()
	eye_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	eye_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	eye_tex.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	eye_tex.offset_left = -330; eye_tex.offset_right = 330; eye_tex.offset_top = -380; eye_tex.offset_bottom = 280
	var sh := Shader.new(); sh.code = EYE_SHADER
	var mt := ShaderMaterial.new(); mt.shader = sh
	eye_tex.material = mt
	eye.add_child(eye_tex)
	eye_cap = Label.new()
	if font: eye_cap.add_theme_font_override("font", font)
	eye_cap.add_theme_font_size_override("font_size", 24)
	eye_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eye_cap.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	eye_cap.offset_left = -600; eye_cap.offset_right = 600; eye_cap.offset_top = 300; eye_cap.offset_bottom = 420
	eye.add_child(eye_cap)

func eye_close() -> void:
	eye.visible = false
	eye_tex.texture = eye_vp.get_texture()
	eye_tex.offset_left = -330; eye_tex.offset_right = 330; eye_tex.offset_top = -380; eye_tex.offset_bottom = 280
	eye_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _eye_next() -> void:
	if eye_kind == "pic":
		eye_close()
		return
	var list: Array = SKY if eye_kind == "sky" else SLIDES
	eye_i += 1
	if eye_i >= list.size():
		eye_close()
		return
	var r: Array = list[eye_i]
	var mt: ShaderMaterial = eye_tex.material
	if eye_kind == "sky":
		mt.set_shader_parameter("mode", -1)
		var m := StandardMaterial3D.new()
		m.albedo_texture = Mats.load_tex("res://assets/planets/%s.jpg" % r[2], true)
		m.roughness = 1.0
		eye_ball.material_override = m
		eye_ball.scale = Vector3.ONE * (0.62 if r[2] == "saturn" else 1.0)
		eye_ring.visible = r[2] == "saturn"
		if eye_ring.visible and eye_ring.material_override == null:
			var rm := StandardMaterial3D.new()
			rm.albedo_texture = _ring_tex()
			rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			rm.cull_mode = BaseMaterial3D.CULL_DISABLED
			rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			eye_ring.material_override = rm
		eye_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		mt.set_shader_parameter("mode", int(r[2]))
		eye_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	create_tween().tween_method(_sp.bind(mt, "blur"), 0.03, 0.0, 1.1)
	eye_cap.text = "%s  ·  %s\n%s\n%s\n\nE: дараагийнх  ·  next        Esc: хаах  ·  close" % [r[0], r[1], r[3], r[4]]
	eye.visible = true

# rings as seen from above: bands of ice with the dark Cassini gap
func _ring_tex() -> Texture2D:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var r := Vector2(x - n * 0.5 + 0.5, y - n * 0.5 + 0.5).length() / (n * 0.5)
			var al := 0.0
			if r > 0.52 and r < 0.98:
				al = 0.55 + 0.35 * sin(r * 90.0) * sin(r * 37.0)
				if r > 0.8 and r < 0.83: al = 0.05
			img.set_pixel(x, y, Color(0.86, 0.79, 0.66, clampf(al, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

# ---------------- every frame ----------------
func _process(dt: float) -> void:
	if main == null or main.player == null: return
	if panel_t > 0.0:
		panel_t -= dt
		panel.modulate.a = clampf(panel_t, 0.0, 1.0)
	for i in range(turning.size() - 1, -1, -1):
		if is_instance_valid(turning[i]): turning[i].rotate_y(dt * 0.45)
		else: turning.remove_at(i)
	for i in range(timers.size() - 1, -1, -1):
		var tm: Array = timers[i]
		tm[1] -= dt
		if not is_instance_valid(tm[0]): timers.remove_at(i)
		elif tm[1] <= 0.0:
			timers.remove_at(i)
			_set_state(tm[0], 0)
	if eye.visible and eye_kind == "sky": eye_ball.rotate_object_local(Vector3.UP, dt * 0.12)
	var cam: Camera3D = main.player.cam
	for i in range(sched.size() - 1, -1, -1):
		var sc: Array = sched[i]
		sc[1] -= dt
		if not is_instance_valid(sc[0]): sched.remove_at(i)
		elif sc[1] <= 0.0:
			sched.remove_at(i)
			if sc[0].get_meta("tok", 0) == sc[3]: _do(sc[0], sc[2])
	if shake_t > 0.0:
		shake_t -= dt
		var sk := shake_a * clampf(shake_t / shake_d, 0.0, 1.0)
		cam.h_offset = randf_range(-sk, sk); cam.v_offset = randf_range(-sk, sk)
	elif cam.h_offset != 0.0 or cam.v_offset != 0.0:
		cam.h_offset = 0.0; cam.v_offset = 0.0
		shake_a = 0.0
	for i in range(orbiters.size() - 1, -1, -1):
		var o: Dictionary = orbiters[i]
		if not is_instance_valid(o["n"]) or not is_instance_valid(o["host"]):
			orbiters.remove_at(i)
			continue
		var r: float = o["r"]
		var done := false
		if o["k"] == "well":
			o["a"] += dt * 1.1 * pow(0.55 / r, 1.5)
			r -= dt * 0.016 / r
			o["n"].position = o["c"] + Vector3(cos(o["a"]) * r, 0.93 - 0.048 / r + 0.02, sin(o["a"]) * r)
			if r < 0.085:
				done = true
				_do(o["host"], [["burst", "stars", Vector3(0, 0.4, -0.1), 20], ["snd", "c", "click", -8.0, 2.0]])
		else:
			o["a"] += dt * 0.9 * pow(0.78 / r, 1.5)
			r -= dt * 0.032 / r
			o["n"].position = o["c"] + o["b"] * (Vector3(cos(o["a"]), 0, sin(o["a"])) * r)
			o["n"].scale = Vector3.ONE * clampf(r / 0.5, 0.35, 1.0)
			if r < 0.27:
				done = true
				_do(o["host"], [["burst", "stars", Vector3(0, 1.45, 0), 60], ["snd", "bg", "bang", -6.0, 0.5], ["shake", 0.015, 0.6], ["lamp", "fl", Vector3(0, 1.45, 0.4), Color(1.0, 0.8, 0.5), 6.0, 3.0, 0.05], ["at", 0.6, [["stop", "fl"]]]])
		o["r"] = r
		if done:
			o["n"].queue_free()
			orbiters.remove_at(i)
	if seated and main.player.velocity.length() > 0.5: seated = false
	cam.position.y = lerpf(cam.position.y, 1.02 if seated else 1.6, minf(1.0, dt * 6.0))
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.12
		prompt.text = "" if (main.menu_open or main.ghost) else _prompt_text()

# ================= round 2: the experiment engine =================
const ONES := {"p": 1.0, "s": 1.0, "w": 1.0, "a": 1.0, "f": 1.0}

func _obj(n: Node3D) -> Node3D:
	if not n.has_meta("obj"): return null
	var o = n.get_meta("obj")
	if not is_instance_valid(o): return null
	return o

func _rig(n: Node3D) -> Dictionary:
	if not n.has_meta("rig"):
		var r := {"_tw": [], "_tmp": []}
		var ob := _obj(n)
		if ob: r["_rest"] = ob.transform
		n.set_meta("rig", r)
	return n.get_meta("rig")

func _tw(n: Node3D) -> Tween:
	var t := n.create_tween()
	_rig(n)["_tw"].append(t)
	return t

# a position given as Vector3 (metres) or [x, share of the height, z]; for a scanned model it is measured from the object itself
func _pos(n: Node3D, v) -> Vector3:
	if v is Vector3: return v
	var e: Array = main.exhibits.entry(n.get_meta("id"))
	if _obj(n):
		var rest: Transform3D = _rig(n)["_rest"]
		var hh: float = float(e[5]["h"]) * rest.basis.get_scale().y
		return rest.origin + Vector3(v[0], float(v[1]) * hh, v[2])
	var H: float = e[8]
	if e[6] == "ceil": return Vector3(v[0], -float(v[1]) * H, v[2])
	return Vector3(v[0], float(v[1]) * H, v[2])

func _stop_item(o) -> void:
	if o == null or not is_instance_valid(o): return
	if o is AudioStreamPlayer3D: o.stop()
	elif o is GPUParticles3D: o.emitting = false
	elif o is Timer: o.stop()
	elif o is Light3D:
		o.light_energy = 0.0; o.visible = false
	else: o.visible = false

# end whatever the last step started: sounds, particles, lamps, readouts, moves; the object goes back to its place
func _off(n: Node3D) -> void:
	var rig := _rig(n)
	for t in rig["_tw"]:
		if t and t.is_valid(): t.kill()
	rig["_tw"] = []
	for t in rig["_tmp"]:
		if is_instance_valid(t): t.queue_free()
	rig["_tmp"] = []
	for k: String in rig:
		if not k.begins_with("_"): _stop_item(rig[k])
	for i in range(sched.size() - 1, -1, -1):
		if sched[i][0] == n: sched.remove_at(i)
	if rig.has("_sc"):
		for r: Array in rig["_sc"]:
			if is_instance_valid(r[0]): r[0].scale = r[1]
	if rig.get("_tinted", false): _tint(n, null, 0.0, 0.6)
	if n.has_meta("lv"): _apply(n, rig.get("_cur", ONES))
	for f: Array in rig.get("_follow", []):
		if is_instance_valid(f[0]): f[0].position = f[1]
	var ob := _obj(n)
	if ob and rig.has("_rest") and not ob.transform.is_equal_approx(rig["_rest"]):
		_tw(n).tween_property(ob, "transform", rig["_rest"], 0.8).set_trans(Tween.TRANS_SINE)

# levers change smoothly instead of jumping
func _ramp(n: Node3D, lv: Dictionary, dur := 1.2) -> void:
	var rig := _rig(n)
	var from: Dictionary = rig.get("_cur", ONES)
	var to := {}
	var same := true
	for k: String in ONES:
		to[k] = float(lv.get(k, 1.0))
		if not is_equal_approx(to[k], from[k]): same = false
	if same: return
	var cur := from.duplicate()
	rig["_cur"] = cur
	_tw(n).tween_method(_ramp_step.bind(n, cur, from.duplicate(), to), 0.0, 1.0, dur)

func _ramp_step(k: float, n: Node3D, cur: Dictionary, from: Dictionary, to: Dictionary) -> void:
	for q: String in cur: cur[q] = lerpf(from[q], to[q], k)
	_apply(n, cur)

func _dir(n: Node3D, v) -> Variant:
	return v      # particle directions are already measured in the exhibit's own frame

func _do(n: Node3D, acts: Array) -> void:
	var rig := _rig(n)
	for a: Array in acts:
		match a[0]:
			"at": sched.append([n, float(a[1]), a[2], n.get_meta("tok", 0)])
			"lv": _ramp(n, a[1], a[2] if a.size() > 2 else 1.2)
			"fn": call("_x_" + a[1], n, a)
			"obj": _obj_do(n, a)
			"stop": _stop_item(rig.get(a[1]))
			"follow":    # keys of effects that travel with the object (the flame under a rocket)
				var fl: Array = rig.get("_follow", [])
				var ob := _obj(n)
				for i in range(1, a.size()):
					var f = rig.get(a[i])
					if f == null or fl.any(func(x): return x[0] == f): continue
					fl.append([f, f.position])
					if ob: f.position += ob.position - rig["_rest"].origin
				rig["_follow"] = fl
			"scope":     # key, position, waves across the little screen, height of the wave
				var sc: MeshInstance3D = rig.get(a[1])
				if sc == null:
					sc = Kit.scope(n, _pos(n, a[2]), Vector2(0.5, 0.18))
					rig[a[1]] = sc
				sc.visible = true
				var smt: ShaderMaterial = sc.material_override
				var f0 = smt.get_shader_parameter("freq")
				var a0 = smt.get_shader_parameter("amp")
				var st := _tw(n)
				st.set_parallel(true)
				st.tween_method(_sp.bind(smt, "freq"), 4.0 if f0 == null else float(f0), float(a[3]), 1.2)
				st.tween_method(_sp.bind(smt, "amp"), 0.35 if a0 == null else float(a0), float(a[4]), 1.2)
			"glow": _tint(n, a[1], 0.0, a[2])
			"read":      # key, position, format, from, to, seconds  (or key, position, text)
				var l: Label3D = rig.get(a[1])
				if l == null:
					var rp := _pos(n, a[2])
					if main.exhibits.entry(n.get_meta("id"))[6] == "floor": rp.y = minf(rp.y, 2.35)      # keep it where a visitor can read it
					l = Kit.readout(n, rp, font_ref)
					rig[a[1]] = l
				l.visible = true
				var ot = rig.get("_t_" + a[1])
				if ot and ot.is_valid(): ot.kill()
				if a.size() > 5:
					var rt := _tw(n)
					rig["_t_" + a[1]] = rt
					rt.tween_method(_read_step.bind(l, a[3]), float(a[4]), float(a[5]), float(a[6]) if a.size() > 6 else 1.5)
				else: l.text = a[3]
			"snd":       # key, kind, volume in dB, pitch
				var p: AudioStreamPlayer3D = rig.get(a[1])
				if p == null:
					p = Kit.sound(n, a[2], a[3] if a.size() > 3 else -10.0)
					p.position = Vector3(0, 1.0, 0)
					rig[a[1]] = p
				p.pitch_scale = a[4] if a.size() > 4 else 1.0
				p.play()
			"pitch":     # key, to, seconds
				var p2 = rig.get(a[1])
				if p2: _tw(n).tween_property(p2, "pitch_scale", float(a[2]), float(a[3]))
			"part":      # key, kind, position, amount, direction
				var g: GPUParticles3D = rig.get(a[1])
				if g == null:
					g = Kit.particles(n, a[2], _pos(n, a[3]), a[4] if a.size() > 4 else 40, _dir(n, a[5] if a.size() > 5 else null))
					rig[a[1]] = g
				g.emitting = true
			"burst":     # kind, position, amount, direction: one puff
				var b := Kit.particles(n, a[1], _pos(n, a[2]), a[3] if a.size() > 3 else 30, _dir(n, a[4] if a.size() > 4 else null))
				b.one_shot = true; b.explosiveness = 0.9; b.emitting = true
				get_tree().create_timer(b.lifetime + 0.6).timeout.connect(b.queue_free)
			"rings":     # key, position, direction, colour, radius, period
				var rg: Node3D = rig.get(a[1])
				if rg == null:
					rg = Kit.rings(n, _pos(n, a[2]), a[3], a[4], a[5], a[6])
					rig[a[1]] = rg
				rg.visible = true
			"lamp":      # key, position, colour, energy, range, seconds to fade in
				var lm: OmniLight3D = rig.get(a[1])
				if lm == null:
					lm = OmniLight3D.new()
					lm.omni_range = a[5]; lm.light_color = a[3]; lm.position = _pos(n, a[2]); lm.light_energy = 0.0
					lm.omni_attenuation = 1.2
					n.add_child(lm)
					rig[a[1]] = lm
				lm.visible = true
				_tw(n).tween_property(lm, "light_energy", float(a[4]), float(a[6]) if a.size() > 6 else 0.5)
			"bolt":      # key, from, to, jitter, width, wander, share of time lit
				var bo: MeshInstance3D = rig.get(a[1])
				if bo == null:
					bo = MeshInstance3D.new()
					bo.set_script(Bolt)
					bo.material_override = Mats.glow(Color(0.75, 0.85, 1.0), 12.0)
					n.add_child(bo)
					rig[a[1]] = bo
				bo.set("a", _pos(n, a[2])); bo.set("b", _pos(n, a[3]))
				bo.set("jitter", a[4]); bo.set("width", a[5]); bo.set("wander", a[6]); bo.set("duty", a[7])
				bo.visible = true
			"beam":      # key, from, to, colour, width
				var bm: MeshInstance3D = rig.get(a[1])
				if bm == null:
					bm = Kit.beam(n, _pos(n, a[2]), _pos(n, a[3]), a[4], a[5])
					rig[a[1]] = bm
				bm.visible = true
			"shake":     # strength, seconds: the floor shakes if the visitor stands near
				var dist: float = main.player.global_position.distance_to(n.global_position)
				var amp: float = float(a[1]) * clampf(1.6 - dist / 7.0, 0.0, 1.0)
				if amp > shake_a * clampf(shake_t / shake_d, 0.0, 1.0):
					shake_a = amp; shake_t = float(a[2]); shake_d = float(a[2])

func _read_step(v: float, l: Label3D, fmt: String) -> void:
	if is_instance_valid(l): l.text = fmt % v

# moves of the object itself (a scanned model on its stand): the stand and plinth never move
func _obj_do(n: Node3D, a: Array) -> void:
	var ob := _obj(n)
	if ob == null: return
	var rest: Transform3D = _rig(n)["_rest"]
	var t := _tw(n)
	for f: Array in _rig(n).get("_follow", []):
		if not is_instance_valid(f[0]): continue
		match a[1]:
			"rise": _tw(n).tween_property(f[0], "position:y", f[1].y + float(a[2]), float(a[3])).set_trans(Tween.TRANS_SINE)
			"move": _tw(n).tween_property(f[0], "position", f[1] + rest.basis.orthonormalized() * (a[2] as Vector3), float(a[3])).set_trans(Tween.TRANS_SINE)
			"home": _tw(n).tween_property(f[0], "position", f[1], float(a[2])).set_trans(Tween.TRANS_SINE)
	match a[1]:
		"rise": t.tween_property(ob, "position:y", rest.origin.y + float(a[2]), float(a[3])).set_trans(Tween.TRANS_SINE)
		"move": t.tween_property(ob, "position", rest.origin + rest.basis.orthonormalized() * (a[2] as Vector3), float(a[3])).set_trans(Tween.TRANS_SINE)
		"tilt":
			var q := rest.basis.orthonormalized() * Basis.from_euler((a[2] as Vector3) * PI / 180.0)
			t.tween_property(ob, "quaternion", q.get_rotation_quaternion(), float(a[3])).set_trans(Tween.TRANS_SINE)
		"spin": t.tween_property(ob, "rotation:y", ob.rotation.y + TAU * float(a[2]), float(a[3])).set_trans(Tween.TRANS_SINE)
		"scale": t.tween_property(ob, "scale", rest.basis.get_scale() * float(a[2]), float(a[3])).set_trans(Tween.TRANS_SINE)
		"bob":
			t.set_loops()
			t.tween_property(ob, "position:y", ob.position.y + float(a[2]), float(a[3]) * 0.5).set_trans(Tween.TRANS_SINE)
			t.tween_property(ob, "position:y", ob.position.y - float(a[2]), float(a[3]) * 0.5).set_trans(Tween.TRANS_SINE)
		"jolt":
			t.set_loops(maxi(1, int(float(a[3]) / 0.08)))
			t.tween_property(ob, "position:x", rest.origin.x + float(a[2]), 0.04)
			t.tween_property(ob, "position:x", rest.origin.x - float(a[2]), 0.04)
		"home": t.tween_property(ob, "transform", rest, float(a[2])).set_trans(Tween.TRANS_SINE)

# colours of the glowing parts and lamps: one colour for all (col), or every colour turned round the colour wheel (shift)
func _tint(n: Node3D, col, shift: float, dur: float) -> void:
	var rig := _rig(n)
	var d := _gather(n)
	if not rig.has("_col"):
		var c0: Array = []
		for r: Array in d["mat"]:
			if not r[3] and is_instance_valid(r[0]): c0.append([r[1], "emission", r[1].emission])
		for r: Array in d["light"]:
			if is_instance_valid(r[0]): c0.append([r[0], "light_color", r[0].light_color])
		rig["_col"] = c0
	rig["_tinted"] = col != null or shift != 0.0
	if rig["_col"].is_empty(): return
	var t := _tw(n)
	t.set_parallel(true)
	for c: Array in rig["_col"]:
		var target: Color = c[2]
		if col != null:
			if c[1] == "emission": target = col
		elif shift != 0.0: target = Color.from_hsv(fposmod(target.h + shift, 1.0), maxf(target.s, 0.65), maxf(target.v, 0.6))
		t.tween_property(c[0], c[1], target, dur)

# ---------------- special experiments ----------------
func _x_hue(n: Node3D, a: Array) -> void:
	_tint(n, null, float(a[2]), 0.8)

func _x_tune(n: Node3D, a: Array) -> void:
	var notes := [262, 330, 392, 523, 392, 330, 294, 392, 494, 392, 330, 262]
	var tok: int = n.get_meta("tok", 0)
	for i in notes.size():
		var f: float = notes[i]
		sched.append([n, 0.3 + i * 0.62, [["snd", "note", "tone", -9.0, f / 440.0], ["read", "r", a[2], "%d Гц" % int(f)], ["lv", {"p": 2.4 if i % 2 == 0 else 1.3, "s": 1.6}, 0.15]], tok])
	sched.append([n, 0.3 + notes.size() * 0.62, [["stop", "note"]], tok])

# a row of short texts shown one after another, each with a higher note
func _x_spell(n: Node3D, a: Array) -> void:      # ["fn", "spell", position, [texts], seconds each, first pitch]
	var tok: int = n.get_meta("tok", 0)
	var texts: Array = a[3]
	for i in texts.size():
		sched.append([n, 0.2 + i * float(a[4]), [["read", "r", a[2], texts[i]], ["snd", "note", "tone", -13.0, float(a[5]) * pow(1.122, i)]], tok])
	sched.append([n, 0.2 + texts.size() * float(a[4]), [["stop", "note"]], tok])

func _x_source(n: Node3D, a: Array) -> void:
	var rig := _rig(n)
	var s: Node3D = rig.get("_src")
	if s == null:
		s = Node3D.new()
		n.add_child(s)
		var ex = main.exhibits
		ex.cyl(s, 0.006, 0.6, Vector3(0.3, 0, 0), ex.chrome(), Vector3(0, 0, 90))
		ex.cyl(s, 0.022, 0.05, Vector3.ZERO, Mats.glow(Color(1.0, 0.8, 0.2), 1.5), Vector3(0, 0, 90))
		s.position = Vector3(0.95, 0.9, -0.1)
		rig["_src"] = s
	_tw(n).tween_property(s, "position:x", 0.28 if a[2] else 0.95, 1.2).set_trans(Tween.TRANS_SINE)

const SAND := """shader_type spatial;
render_mode cull_disabled;
uniform float m = 3.0;
uniform float n = 5.0;
uniform float shake = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 g = floor(UV * 256.0);
	float u = UV.x * 3.14159;
	float v = UV.y * 3.14159;
	float f = abs(cos(m * u) * cos(n * v) - cos(n * u) * cos(m * v));
	float w = 0.16 + shake * 0.6;
	float r = h(g + floor(TIME * 24.0) * 7.0 * step(0.001, shake));
	if (f > w || r > 1.0 - f / w) discard;
	ALBEDO = vec3(0.95, 0.9, 0.74) * (0.8 + 0.2 * h(g + 3.0));
	ROUGHNESS = 1.0;
}
"""

func _sp(v: float, m: ShaderMaterial, key: String) -> void:
	m.set_shader_parameter(key, v)

# the plate is driven at a new frequency: the sand is thrown about, then settles on the new pattern,
# while the tone glides to the new pitch and the wave on the little screen gets tighter
func _x_chladni(n: Node3D, a: Array) -> void:
	var rig := _rig(n)
	var sm: ShaderMaterial = rig.get("_sand")
	if sm == null:
		for c in n.find_children("*", "MeshInstance3D", true, false):
			if c.material_override == Mats.cache.get("chladni"):
				var sh := Shader.new(); sh.code = SAND
				sm = ShaderMaterial.new(); sm.shader = sh
				c.material_override = sm
		if sm == null: return
		rig["_sand"] = sm
		rig["_mn"] = [3.0, 5.0, 1284.0]
		rig["scope"] = Kit.scope(n, Vector3(0, 1.5, -0.1), Vector2(0.62, 0.22))
		rig["scope"].visible = false
	var old: Array = rig["_mn"]
	var hz: float = a[4]
	rig["_mn"] = [float(a[2]), float(a[3]), hz]
	if is_equal_approx(old[2], hz) and not a[5]: return
	var t := _tw(n)
	t.set_parallel(true)
	t.tween_method(_sp.bind(sm, "m"), float(old[0]), float(a[2]), 1.8)
	t.tween_method(_sp.bind(sm, "n"), float(old[1]), float(a[3]), 1.8)
	t.tween_method(_sp.bind(sm, "shake"), 1.0, 0.0, 2.4)
	var sc: MeshInstance3D = rig["scope"]
	sc.visible = true
	t.tween_method(_sp.bind(sc.material_override, "freq"), float(old[2]) / 130.0, hz / 130.0, 1.8)
	_do(n, [["read", "r", Vector3(0, 1.72, -0.1), "%.0f Гц", old[2], hz, 1.8], ["snd", "tone", "tone", -12.0, float(old[2]) / 440.0], ["pitch", "tone", hz / 440.0, 1.8]])
	if not a[5]: _do(n, [["at", 2.6, [["stop", "tone"], ["stop", "r"], ["stop", "scope"]]]])

func _x_sync(n: Node3D, _a: Array) -> void:
	for r: Array in _gather(n)["anim"]:
		if is_instance_valid(r[0]): r[0].set("_t", 0.0)

func _cradle_tick(tm: Timer, cp: AudioStreamPlayer3D) -> void:
	cp.play()
	tm.wait_time = PI / 3.2

func _x_cradle(n: Node3D, a: Array) -> void:
	var rig := _rig(n)
	var pv: Array = rig.get("_piv", [])
	if pv.is_empty():
		var an: Array = _gather(n)["anim"]
		if an.is_empty(): return
		var c: Node = an[0][0].get_parent()
		for ch in c.get_children():
			if ch is MeshInstance3D or ch.get_child_count() == 0: continue
			if ch.get_script() != AnimS:
				var bt: Transform3D = ch.transform
				ch.set_script(AnimS)
				ch.set("mode", "swing_half"); ch.set("axis", Vector3(0, 0, 1)); ch.set("speed", 3.2); ch.set("amp", 0.0)
				ch.set("_base", bt)
				ch.set_process(true)
			pv.append(ch)
		pv.sort_custom(func(x, y): return x.get("_base").origin.x < y.get("_base").origin.x)
		rig["_piv"] = pv
	if pv.size() != 5: return
	var k: int = a[2]
	var t0: float = pv[0].get("_t")
	for i in 5:
		var left: bool = i < k
		var right: bool = i > 4 - k
		var p: Node3D = pv[i]
		p.set("_t", t0)
		p.set("phase", PI if (right and not left) else 0.0)
		p.set("mode", "swing" if (left and right) else "swing_half")
		p.set("amp", -0.6 if left else (0.6 if right else 0.0))
	var tm: Timer = rig.get("tick")
	if tm == null:
		tm = Timer.new()
		n.add_child(tm)
		var cp := Kit.sound(n, "click", -9.0, 1.3)
		cp.position = Vector3(0, 1.3, 0)
		tm.timeout.connect(_cradle_tick.bind(tm, cp))
		rig["tick"] = tm
	tm.start(maxf(0.02, (PI - fposmod(t0 * 3.2, PI)) / 3.2))

func _x_wellball(n: Node3D, _a: Array) -> void:
	var ex = main.exhibits
	var b: MeshInstance3D = ex.sph(n, 0.026, Vector3(0.66, 0.9, -0.1), Mats.glow(Color(1.0, 0.72, 0.25), 5.0), 16)
	var tr := Kit.particles(b, "stars", Vector3.ZERO, 14)
	tr.emitting = true
	orbiters.append({"n": b, "r": 0.66, "a": randf() * TAU, "c": Vector3(0, 0, -0.1), "k": "well", "host": n})

func _x_bhstar(n: Node3D, _a: Array) -> void:
	var ex = main.exhibits
	var b: MeshInstance3D = ex.sph(n, 0.05, Vector3(0.78, 1.45, 0), Mats.glow(Color(1.0, 0.85, 0.5), 8.0), 16)
	var tr := Kit.particles(b, "embers", Vector3.ZERO, 40)
	tr.emitting = true
	_rig(n)["_tmp"].append(b)
	orbiters.append({"n": b, "r": 0.78, "a": randf() * TAU, "c": Vector3(0, 1.45, 0), "k": "bh", "host": n,
		"b": Basis.from_euler(Vector3(deg_to_rad(18.0), 0, deg_to_rad(8.0)))})

func _x_wing(n: Node3D, a: Array) -> void:
	var w: Node3D = n.find_child("wing", true, false)
	if w: _tw(n).tween_property(w, "rotation_degrees:z", -float(a[2]), 1.4).set_trans(Tween.TRANS_SINE)

func _x_impact(n: Node3D, a: Array) -> void:
	var e: Array = main.exhibits.entry(n.get_meta("id"))
	var c := _pos(n, a[2])
	var d := Vector3(1.0, 0.7, 0.8).normalized()
	var ex = main.exhibits
	var rock: MeshInstance3D = ex.sph(n, 0.03, c + d * 1.9, Mats.glow(Color(1.0, 0.6, 0.2), 8.0), 12)
	var tr := Kit.particles(rock, "embers", Vector3.ZERO, 30)
	tr.emitting = true
	_rig(n)["_tmp"].append(rock)
	var hit := c + d * float(e[7]) * 0.92
	var t := _tw(n)
	t.tween_property(rock, "position", hit, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(_impact_hit.bind(n, rock, hit, d))

func _impact_hit(n: Node3D, rock: Node3D, hit: Vector3, d: Vector3) -> void:
	if is_instance_valid(rock): rock.queue_free()
	_do(n, [["burst", "sparks", hit, 50, d], ["burst", "dust", hit, 40, d], ["snd", "bg", "bang", -5.0, 0.8], ["shake", 0.02, 0.6],
		["rings", "rg", hit, d, Color(1.0, 0.6, 0.25), 0.45, 0.9], ["lamp", "fl", hit + d * 0.2, Color(1.0, 0.7, 0.3), 5.0, 2.5, 0.05], ["at", 0.5, [["stop", "fl"]]], ["at", 2.4, [["stop", "rg"]]]])

func _x_twinkle(n: Node3D, _a: Array) -> void:
	var mats: Array = _gather(n)["mat"]
	if mats.is_empty(): return
	var t := _tw(n)
	t.set_parallel(true)
	var k := 0
	for r: Array in mats:
		if r[3] or not is_instance_valid(r[0]): continue
		r[1].emission_energy_multiplier = r[2] * 0.04
		t.tween_property(r[1], "emission_energy_multiplier", r[2] * 2.5, 0.3).set_delay(0.3 + k * 5.0 / mats.size())
		k += 1
	if k == 0: t.kill()

func _x_photon(n: Node3D, _a: Array) -> void:
	var sun := _find("pw_sun")
	var e: Array = main.exhibits.entry(n.get_meta("id"))
	var times := {"mercury": "3 мин 13 с", "venus": "6 мин", "earth": "8 мин 20 с", "mars": "12 мин 40 с", "jupiter": "43 мин", "saturn": "1 ц 20 мин", "uranus": "2 ц 40 мин", "neptune": "4 ц 10 мин"}
	var to := n.global_position + Vector3(0, 1.4, 0)
	var from := (sun.global_position + Vector3(0, 1.4, 0)) if sun else to + Vector3(0, 3, 0)
	var ex = main.exhibits
	var ball: MeshInstance3D = ex.sph(main, 0.06, Vector3.ZERO, Mats.glow(Color(1.0, 0.95, 0.7), 10.0), 12)
	ball.global_position = from
	var tr := Kit.particles(ball, "stars", Vector3.ZERO, 40)
	tr.emitting = true
	_rig(n)["_tmp"].append(ball)
	var t := _tw(n)
	t.tween_property(ball, "global_position", to, clampf(from.distance_to(to) / 7.0, 1.5, 6.5))
	t.tween_callback(_photon_end.bind(n, ball, str(times.get(str(e[5][0]), ""))))
	_do(n, [["snd", "bp", "beep", -12.0, 0.8]])

func _photon_end(n: Node3D, ball: Node3D, text: String) -> void:
	if is_instance_valid(ball): ball.queue_free()
	_do(n, [["read", "r", Vector3(0, 1.78, 0), text], ["rings", "rg", Vector3(0, 1.4, 0), Vector3(0, 0, 1), Color(1.0, 0.9, 0.6), 0.5, 0.8], ["snd", "bp", "beep", -10.0, 1.6]])

func _x_grow(n: Node3D, _a: Array) -> void:
	var rig := _rig(n)
	if not rig.has("_sc"):
		var sc: Array = []
		for r: Array in _gather(n)["mat"]:
			if is_instance_valid(r[0]): sc.append([r[0], r[0].scale])
		rig["_sc"] = sc
	if rig["_sc"].is_empty(): return
	var t := _tw(n)
	t.set_parallel(true)
	var k := 0
	for r: Array in rig["_sc"]:
		r[0].scale = r[1] * 0.12
		t.tween_property(r[0], "scale", r[1], 3.0).set_delay(k * 2.0 / rig["_sc"].size()).set_trans(Tween.TRANS_SINE)
		k += 1

func _x_pulse(n: Node3D, a: Array) -> void:
	var lm = _rig(n).get(a[2])
	if lm == null: return
	var t := _tw(n)
	t.set_loops()
	t.tween_property(lm, "light_energy", float(a[3]), float(a[4]) * 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(lm, "light_energy", float(a[3]) * 0.2, float(a[4]) * 0.5).set_trans(Tween.TRANS_SINE)

func _x_scan(n: Node3D, a: Array) -> void:
	var rig := _rig(n)
	var e: Array = main.exhibits.entry(n.get_meta("id"))
	var s: MeshInstance3D = rig.get("scan")
	if s == null:
		var tm := TorusMesh.new()
		var rr: float = clampf(float(e[7]) * 0.75, 0.25, 1.2)
		tm.outer_radius = rr; tm.inner_radius = rr - 0.012; tm.rings = 48; tm.ring_segments = 6
		s = MeshInstance3D.new()
		s.mesh = tm
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(s)
		rig["scan"] = s
	s.material_override = Mats.glow(a[4], 5.0)
	s.visible = true
	var p0 := _pos(n, [0, a[2], 0])
	var p1 := _pos(n, [0, a[3], 0])
	s.position = p0
	var t := _tw(n)
	t.set_loops()
	t.tween_property(s, "position", p1, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, "position", p0, 1.6).set_trans(Tween.TRANS_SINE)

func _orbit_step(ang: float, lm: OmniLight3D, c: Vector3, r: float) -> void:
	if is_instance_valid(lm): lm.position = c + Vector3(cos(ang) * r, 0.25 * r, sin(ang) * r)

# one orbit: the Sun goes round the station, so it passes through day and night
func _x_orbit(n: Node3D, _a: Array) -> void:
	_do(n, [["lamp", "sunl", [0, 0.5, 2.0], Color(1.0, 0.95, 0.85), 7.0, 6.0, 0.5]])
	var lm: OmniLight3D = _rig(n)["sunl"]
	_tw(n).tween_method(_orbit_step.bind(lm, _pos(n, [0, 0.5, 0]), 2.2), 0.0, TAU * 2.0, 11.0)

const PT_GROUPS := [1, 2, 4, 8]
func _x_ptable(n: Node3D, a: Array) -> void:
	n.set_meta("own_glow", true)
	var cells: Array = []
	for r: Array in _gather(n)["mat"]:
		if r[0] is MultiMeshInstance3D: cells.append(r)
	if cells.is_empty(): return
	var t := _tw(n)
	t.set_parallel(true)
	for i in cells.size():
		var on: bool = int(a[2]) < 0 or i == int(a[2])
		t.tween_property(cells[i][1], "emission_energy_multiplier", (0.5 if int(a[2]) < 0 else 3.2) if on else 0.06, 0.7)

func _show(path: String, mn: String, en: String, n1: String, n2: String) -> void:
	var tx: Texture2D = Mats.load_tex(path, true)
	if tx == null: return
	eye_kind = "pic"
	eye_tex.texture = tx
	eye_tex.offset_left = -640; eye_tex.offset_right = 640; eye_tex.offset_top = -420; eye_tex.offset_bottom = 300
	var mt: ShaderMaterial = eye_tex.material
	mt.set_shader_parameter("mode", -2)
	create_tween().tween_method(_sp.bind(mt, "blur"), 0.03, 0.0, 1.0)
	eye_cap.text = ("%s  ·  %s\n%s\n%s" % [mn, en, n1, n2]).strip_edges() + "\n\nE / Esc: хаах  ·  close"
	eye.visible = true

func _x_show(_n: Node3D, a: Array) -> void:
	_show("res://assets/pictures/%s.jpg" % a[2], a[3], a[4], a[5], a[6])

func _x_picture(n: Node3D, _a: Array) -> void:
	var e: Array = main.exhibits.entry(n.get_meta("id"))
	_show("res://assets/pictures/%s.jpg" % e[5]["file"], e[3], e[2], "", "")
