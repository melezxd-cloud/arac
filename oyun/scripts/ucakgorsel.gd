class_name UcakGorsel
extends Node3D
## Uçağın görsel modeli: parçalar, menteşeler, iniş takımı, pervane/fan, seyir ışıkları
var ad := "marti"; var p := {}; var mat: ShaderMaterial; var cam_m: ShaderMaterial; var perv_m: ShaderMaterial; var yerden := 1.39; var ic_gizle := []; var mt := {}; var _pa := 0.0; var golgeler := []; var isiklar := []; static var _hale: ImageTexture
const MENTESE := {
	"marti": {"yerden": 1.395, "goz": Vector3(-0.27, 0.60, 0.16), "bakis": 7.0, "kanatkam": Vector3(4.9, 2.1, 2.6), "kapak": {"flap_sag": [Vector3(1.69, 1.10, 0.80), Vector3(1, 0.03, 0), 38.0], "flap_sol": [Vector3(-1.69, 1.10, 0.80), Vector3(1, -0.03, 0), 38.0]},
		"ail": {"aileron_sag": [Vector3(3.9, 1.18, 0.78), Vector3(1, 0.03, 0.02), 20.0], "aileron_sol": [Vector3(-3.9, 1.18, 0.78), Vector3(1, -0.03, -0.02), -20.0]}, "elev": {"elevator_sag": [Vector3(0.9, 0.27, 4.93), Vector3(1, 0, 0), 24.0], "elevator_sol": [Vector3(-0.9, 0.27, 4.93), Vector3(1, 0, 0), 24.0]},
		"rud": {"rudder": [Vector3(0, 0.3, 4.62), Vector3(0, 1, 0.33), 25.0]}, "teker": {"teker_sag": Vector3(1.30, -1.18, 0.48), "teker_sol": Vector3(-1.30, -1.18, 0.48), "teker_on": Vector3(0, -1.205, -1.59)}, "gizle": ["govde"], "perv": {"pervane": Vector3.ZERO}, "phiz": 1.0, "disk": ["pervane_disk"], "cam": ["govde"],
		"isik": [[Vector3(-5.62, 1.45, 0.32), Color(1, 0.12, 0.1), 0, 0.35], [Vector3(5.62, 1.45, 0.32), Color(0.1, 1, 0.35), 0, 0.35], [Vector3(0, 0.24, 5.56), Color(1, 1, 1), 0, 0.3], [Vector3(0, 1.84, 4.98), Color(1, 0.1, 0.05), 2, 0.6], [Vector3(-5.66, 1.5, 0.4), Color(1, 1, 1), 1, 0.9], [Vector3(5.66, 1.5, 0.4), Color(1, 1, 1), 1, 0.9]], "far": [Vector3(-0.2, -0.05, -2.1), 1.0]},
	"bogazici": {"yerden": 3.55, "goz": Vector3(-0.54, 0.99, -14.60), "bakis": 10.0, "kanatkam": Vector3(2.35, 0.75, 1.2), "kapak": {"flap1_sag": [Vector3(1.98, -1.391, 0.251), Vector3(0.9948, 0.0872, 0.0525), 34.0, Vector3(0, -0.22, 0.75)], "flap1_sol": [Vector3(-1.98, -1.391, 0.251), Vector3(0.9948, -0.0872, -0.0525), 34.0, Vector3(0, -0.22, 0.75)], "flap2_sag": [Vector3(6.23, -1.018, 0.484), Vector3(0.9452, 0.0944, 0.3124), 34.0, Vector3(0, -0.14, 0.45)], "flap2_sol": [Vector3(-6.23, -1.018, 0.484), Vector3(0.9452, -0.0944, -0.3124), 34.0, Vector3(0, -0.14, 0.45)]},
		"ail": {"aileron_sag": [Vector3(12.38, -0.404, 2.517), Vector3(0.9449, 0.0933, 0.3138), 20.0], "aileron_sol": [Vector3(-12.38, -0.404, 2.517), Vector3(0.9449, -0.0933, -0.3138), -20.0]}, "elev": {"elevator_sag": [Vector3(0.35, 1.093, 16.425), Vector3(0.9579, 0.0805, 0.2756), 22.0], "elevator_sol": [Vector3(-0.35, 1.093, 16.425), Vector3(0.9579, -0.0805, -0.2756), 22.0]},
		"spo": {"spoyler_sag": [Vector3(6.6, -0.944, -0.237), Vector3(0.9298, 0.09, 0.3569), 46.0], "spoyler_sol": [Vector3(-6.6, -0.944, -0.237), Vector3(0.9298, -0.09, -0.3569), 46.0]}, "rud": {"rudder": [Vector3(0, 1.55, 15.731), Vector3(0, 0.937, 0.3494), 24.0]},
		"takim": {"takim_on": [Vector3(0, -1.38, -13.6), Vector3(1, 0, 0), 97.0], "takim_sag": [Vector3(3.8, -1.27, 1.7), Vector3(0, 0, 1), -86.0], "takim_sol": [Vector3(-3.8, -1.27, 1.7), Vector3(0, 0, 1), 86.0]}, "bag": {"teker_on": "takim_on", "teker_sag": "takim_sag", "teker_sol": "takim_sol"}, "teker": {"teker_sag": Vector3(0, -1.72, 0), "teker_sol": Vector3(0, -1.72, 0), "teker_on": Vector3(0, -1.78, 0)},
		"gizle": ["govde"], "perv": {"fan_sag": Vector3(5.75, -2.02, -5.75), "fan_sol": Vector3(-5.75, -2.02, -5.75)}, "phiz": 9.0, "disk": [], "cam": ["govde"],
		"isik": [[Vector3(-16.75, 0.04, 2.9), Color(1, 0.12, 0.1), 0, 1.0], [Vector3(16.75, 0.04, 2.9), Color(0.1, 1, 0.35), 0, 1.0], [Vector3(0, 1.28, 19.75), Color(1, 1, 1), 0, 0.8], [Vector3(0, 2.32, -1.0), Color(1, 0.1, 0.05), 2, 1.8], [Vector3(0, -2.3, 2.0), Color(1, 0.1, 0.05), 2, 1.8], [Vector3(-16.9, 0.1, 3.2), Color(1, 1, 1), 1, 2.4], [Vector3(16.9, 0.1, 3.2), Color(1, 1, 1), 1, 2.4], [Vector3(2.45, -1.36, -5.3), Color(1, 0.96, 0.86), 3, 2.6], [Vector3(-2.45, -1.36, -5.3), Color(1, 0.96, 0.86), 3, 2.6]], "far": [Vector3(0, -1.4, -5.5), 5.0]},
	"poyraz": {"yerden": 1.75, "goz": Vector3(0, 0.93, -1.72), "bakis": 5.0, "kanatkam": Vector3(1.35, 0.9, 2.6), "kapak": {"flap_sag": [Vector3(0.64, -0.312, 1.026), Vector3(0.9361, -0.0166, 0.3512), 36.0], "flap_sol": [Vector3(-0.64, -0.312, 1.026), Vector3(0.9361, 0.0166, -0.3512), 36.0]},
		"ail": {"aileron_sag": [Vector3(2.77, -0.35, 1.825), Vector3(0.9401, -0.0278, 0.3398), 20.0], "aileron_sol": [Vector3(-2.77, -0.35, 1.825), Vector3(0.9401, 0.0278, -0.3398), -20.0]}, "elev": {"elevator_sag": [Vector3(0.3, 0.02, 4.35), Vector3(1, 0, 0), 14.0], "elevator_sol": [Vector3(-0.3, 0.02, 4.35), Vector3(1, 0, 0), 14.0]}, "rud": {"rudder": [Vector3(0, 0.35, 4.01), Vector3(0, 0.92, 0.39), 24.0]},
		"takim": {"takim_on": [Vector3(0, -0.72, -3.9), Vector3(1, 0, 0), 100.0], "takim_sag": [Vector3(1.23, -0.58, 0.75), Vector3(0, 0, 1), -88.0], "takim_sol": [Vector3(-1.23, -0.58, 0.75), Vector3(0, 0, 1), 88.0]}, "bag": {"teker_on": "takim_on", "teker_sag": "takim_sag", "teker_sol": "takim_sol"}, "teker": {"teker_sag": Vector3(0.12, -0.86, 0), "teker_sol": Vector3(-0.12, -0.86, 0), "teker_on": Vector3(0, -0.80, 0)},
		"gizle": ["kanopi", "icerik", "govde_orta"], "perv": {}, "phiz": 1.0, "disk": [], "cam": ["kanopi"],
		"isik": [[Vector3(-4.84, -0.42, 2.1), Color(1, 0.12, 0.1), 0, 0.35], [Vector3(4.84, -0.42, 2.1), Color(0.1, 1, 0.35), 0, 0.35], [Vector3(0, 2.58, 4.5), Color(1, 1, 1), 0, 0.3], [Vector3(0, -0.84, -0.2), Color(1, 0.1, 0.05), 2, 0.8], [Vector3(-4.84, -0.40, 2.3), Color(1, 1, 1), 1, 1.0], [Vector3(4.84, -0.40, 2.3), Color(1, 1, 1), 1, 1.0], [Vector3(0, -1.15, -4.05), Color(1, 0.96, 0.86), 3, 1.2]], "far": [Vector3(0, -1.1, -4.1), 2.0]}}
func kur(ad_: String) -> void:
	ad = ad_; mt = MENTESE[ad]; yerden = mt.yerden; var ag := Yapilar.oku("res://models/%s.bin" % ad); var dt := load("res://models/%s.png" % ad); var de := Dunya.doku("res://tex/detay.bin", 512, 512, Image.FORMAT_ETC2_RGB8)
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/ucaksade.gdshader" if KaraKutu.sade("govde") else "res://shaders/ucakdis.gdshader"); mat.set_shader_parameter("doku", dt); mat.set_shader_parameter("detay", de); cam_m = ShaderMaterial.new(); cam_m.shader = load("res://shaders/cam.gdshader"); cam_m.set_shader_parameter("doku", dt); cam_m.render_priority = 12; perv_m = ShaderMaterial.new(); perv_m.shader = load("res://shaders/pervane.gdshader"); perv_m.render_priority = 14
	for k in ag:
		var m := MeshInstance3D.new(); m.mesh = ag[k]; m.name = k; p[k] = m; m.material_override = mat
		m.layers = 1 << 10
		if k.begins_with("pervane_disk"): m.material_override = perv_m; m.layers = 1 << 12; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bag: Dictionary = mt.get("bag", {})
	for k in p:
		if bag.has(k): p[bag[k]].add_child(p[k])
		else: add_child(p[k])
	for k in mt.cam: var c := MeshInstance3D.new(); c.mesh = ag[k]; c.material_override = cam_m; c.layers = 1 << 11; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p[k].add_child(c)
	for k in mt.teker: p[k].position = mt.teker[k]
	for k in mt.perv: p[k].position = mt.perv[k]
	for k in mt.gizle: ic_gizle.append(p[k])
	_isik_kur()
static func hale() -> ImageTexture:
	if _hale == null:
		var im := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		for j in 64: for i in 64: var r := Vector2(i - 31.5, j - 31.5).length() / 31.5; var a := clampf(exp(-r * r * 14.0) + 0.30 * exp(-r * 4.2) - 0.012, 0, 1) * (1.0 - smoothstep(0.85, 1.0, r)); im.set_pixel(i, j, Color(a, a, a, 1))
		_hale = ImageTexture.create_from_image(im)
	return _hale
func _isik_kur() -> void:
	hale()
	for q in mt.isik:
		var m := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1, 1); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = _hale; s.albedo_color = q[1]; s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.billboard_keep_scale = true; s.disable_receive_shadows = true; s.render_priority = 10; s.no_depth_test = false; qm.material = s; m.mesh = qm; m.position = q[0]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; m.layers = 1 << 13; add_child(m); isiklar.append([m, q[2], q[3]])
static func _don(m: Node3D, q: Array, aci: float, kay := 0.0) -> void: var b := Basis(q[1].normalized(), deg_to_rad(aci)); m.transform = Transform3D(b, q[0] - b * q[0] + (q[3] * kay if q.size() > 3 else Vector3.ZERO))
func durum(d: Dictionary, dt: float) -> void:
	for k in mt.kapak: _don(p[k], mt.kapak[k], mt.kapak[k][2] * pow(d.flap, 1.25 if mt.kapak[k].size() > 3 else 1.0), minf(d.flap * 1.6, 1.0))
	for k in mt.ail: _don(p[k], mt.ail[k], -mt.ail[k][2] * d.aileron)
	for k in mt.elev: _don(p[k], mt.elev[k], -mt.elev[k][2] * d.elevator)
	for k in mt.rud: _don(p[k], mt.rud[k], -mt.rud[k][2] * d.rudder)
	for k in mt.get("spo", {}): var q: Array = mt.spo[k]; var ek: float = clampf(d.aileron * (1.0 if k.ends_with("sag") else -1.0) - 0.25, 0, 1) * 0.35; _don(p[k], q, -q[2] * maxf(d.get("spoyler", 0.0), ek))
	if mt.has("takim"):
		var tk: float = d.get("takim", 1.0)
		for k in mt.takim: var q: Array = mt.takim[k]; p[k].transform = Transform3D(Basis(q[1], deg_to_rad(q[2] * smoothstep(0.0, 1.0, 1.0 - tk))), q[0]); p[k].visible = tk > 0.03
	_pa = fmod(_pa + minf(d.rpm * mt.phiz, 2700.0) / 60.0 * TAU * dt, TAU)
	for k in mt.perv:
		p[k].rotation.z = -_pa; var v: bool = mt.disk.is_empty() or d.rpm < 700.0
		if p[k].visible != v: p[k].visible = v
	for k in mt.disk: p[k].visible = d.rpm > 180.0
	if not mt.disk.is_empty(): perv_m.set_shader_parameter("hiz", clampf((d.rpm - 250.0) / 900.0, 0, 1)); perv_m.set_shader_parameter("faz", _pa / TAU * 3.0 if d.rpm < 900 else fmod(d.rpm * 0.00037 * Time.get_ticks_msec() * 0.01, 1.0))
	if d.has("teker"):
		for k in mt.teker: p[k].rotation.x = -d.teker
	var t: float = d.get("t", 0.0); var g: float = d.get("gece", 0.0); var gr := 0.35 + 0.65 * g
	for q in isiklar:
		var a := 0.0
		match q[1]:
			0: a = g
			1: var f := fmod(t, 1.15); a = gr if f < 0.05 or (f > 0.14 and f < 0.19) else 0.0
			2: a = gr * maxf(0.0, 1.0 - fmod(t + 0.4, 1.05) * 6.0)
			3: a = g * float(d.get("takim", 1.0) > 0.5)
		q[0].visible = a > 0.02
		if a > 0.02: q[0].scale = Vector3.ONE * q[2] * (0.6 + 0.6 * a) * clampf(0.35 + d.get("uz", 10.0) / 55.0, 0.4, 30.0) * (1.0 + 0.6 * g)
func ic_gorunum(v: bool) -> void:
	for m in ic_gizle: m.visible = not v
func golge_ekle(m_golge: ShaderMaterial) -> void: ## yere düşen güneş gölgesi (binalarla aynı yöntem)
	for k in p:
		if k.begins_with("pervane") or k in ["kanopi", "icerik", "cerceve"] or k.begins_with("fan") or k.begins_with("teker"): continue
		var g := MeshInstance3D.new(); g.mesh = p[k].mesh; g.material_override = m_golge; g.layers = 1 << 14; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.extra_cull_margin = 16000.0; p[k].add_child(g); golgeler.append(g)
