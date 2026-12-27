class_name Trafik
extends Node3D
## Gemiler, vapurlar, otoyol trafiği, park hâlindeki ve inip kalkan yolcu jetleri
var oyun: Oyun; var ag := {}; var rot := []; var gemi := []; var mm := {}; var izm: MultiMesh; var yollar := []; var t := 0.0; var _yk := 0; var jet := []; var _kare := 0; var kok: Node3D; var ytex: ImageTexture; var arac_uz := 2400.0; var far_uz := 7000.0; var parkmm := []; var acik := true; var _dud := 8.0
const GB := {"konteyner": 215.0, "tanker": 228.0, "kuru": 112.0, "vapur": 68.0, "deniz": 40.0, "tekne": 12.5}
const RENK := [Color(0.93, 0.93, 0.92), Color(0.86, 0.87, 0.88), Color(0.12, 0.13, 0.14), Color(0.45, 0.47, 0.50), Color(0.62, 0.64, 0.66), Color(0.55, 0.09, 0.08), Color(0.10, 0.20, 0.42), Color(0.95, 0.94, 0.90), Color(0.95, 0.72, 0.08), Color(0.30, 0.31, 0.33)]
func kur(o: Oyun) -> void:
	oyun = o; kok = Node3D.new(); add_child(kok); ag = Yapilar.oku("res://data/trafik_ag.bin"); var rg := RandomNumberGenerator.new(); rg.seed = 77
	var f := FileAccess.open("res://data/trafik.bin", FileAccess.READ); f.get_32(); var ns := f.get_32(); var w := f.get_32(); ytex = ImageTexture.create_from_image(Image.create_from_data(w, ns, false, Image.FORMAT_RGBAF, f.get_buffer(ns * w * 16)))
	var fm := _far_ag()
	for r in ns:
		var b := f.get_buffer(24).to_float32_array(); var L := b[0]; var k := int(b[1]); var n := int(L / 1000.0 * [15.0, 11.0, 7.0][k]) + 2; var hz: float = [27.0, 21.0, 13.5][k] * rg.randf_range(0.92, 1.08); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = ag["araba"]; m.instance_count = n; var m2 := MultiMesh.new(); m2.transform_format = MultiMesh.TRANSFORM_3D; m2.use_custom_data = true; m2.mesh = fm; m2.instance_count = n
		for i in n:
			var se := rg.randi_range(0, 2 if k == 0 else 1); var cd := Color((i + rg.randf() * 0.7) / n, 1.8 + se * 3.5, 1.0 + (0.16 if se == 0 else (0.0 if se == 1 else -0.14)) * 0.0, 0.0); m.set_instance_transform(i, Transform3D()); m.set_instance_custom_data(i, cd); m.set_instance_color(i, RENK[rg.randi() % RENK.size()]); m2.set_instance_transform(i, Transform3D()); m2.set_instance_custom_data(i, cd)
		var A := []
		for q in [[m, "araba"], [m2, "far"]]:
			var s := ShaderMaterial.new(); s.shader = load("res://shaders/%s.gdshader" % q[1]); s.set_shader_parameter("yol", ytex); s.set_shader_parameter("htex", o.dunya.tex_yuk); s.set_shader_parameter("satir", float(r)); s.set_shader_parameter("boy", L); s.set_shader_parameter("hiz", hz); s.render_priority = 2 if q[1] == "far" else 0; var mi := MultiMeshInstance3D.new(); mi.multimesh = q[0]; mi.material_override = s; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(b[2] - 20, -50, b[4] - 20), Vector3(b[3] - b[2] + 40, 520, b[5] - b[4] + 40)); mi.visible = false; kok.add_child(mi); A.append(mi); A.append(s)
		yollar.append([Rect2(b[2], b[4], b[3] - b[2], b[5] - b[4]), A])
	var nr := f.get_32()
	for i in nr:
		var tur := f.get_32(); var n := f.get_32(); var p := f.get_buffer(n * 8).to_vector2_array(); rot.append(p); var L := n * 30.0; var ad: int = maxi(1, int(L / [3900.0, 5200.0, 9000.0][tur]))
		for q in ad: var tp: String = ["konteyner", "tanker", "kuru", "kuru", "konteyner"][rg.randi() % 5] if tur == 0 else ("vapur" if tur == 1 else "deniz"); gemi.append({"tp": tp, "r": i, "s": (q + rg.randf() * 0.5) / ad * L, "v": rg.randf_range(4.6, 6.6) if tur == 0 else (rg.randf_range(6.5, 8.5) if tur == 1 else 15.0), "o": 1.0})
	for q in 2:
		var n := f.get_32(); var p := f.get_buffer(n * 8).to_vector2_array()
		for i in n: gemi.append({"tp": ["konteyner", "tanker", "kuru", "tanker"][rg.randi() % 4] if q == 0 else "tekne", "p": p[i], "b": (rg.randf_range(-0.25, 0.25) + 0.45) if q == 0 else rg.randf() * TAU, "o": rg.randf_range(0.8, 1.05) if q == 0 else rg.randf_range(0.8, 1.7), "v": 0.0 if q == 0 or rg.randf() < 0.5 else rg.randf_range(2.0, 6.0)})
	var say := {}
	for g in gemi: g.i = say.get(g.tp, 0); say[g.tp] = g.i + 1
	for k in say:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = ag[k]; m.instance_count = say[k]; mm[k] = m; var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = o.yapi.mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-5e4, -50, -5e4), Vector3(1e5, 200, 1e5)); kok.add_child(mi)
	izm = MultiMesh.new(); izm.transform_format = MultiMesh.TRANSFORM_3D; izm.mesh = ag["iz"]; izm.instance_count = gemi.size(); var ii := MultiMeshInstance3D.new(); ii.multimesh = izm; var im := ShaderMaterial.new(); im.shader = load("res://shaders/iz.gdshader"); im.set_shader_parameter("detay", o.dunya.tex_detay); im.render_priority = -25; ii.material_override = im; ii.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ii.custom_aabb = AABB(Vector3(-5e4, -50, -5e4), Vector3(1e5, 200, 1e5)); kok.add_child(ii)
	for g in gemi: _gemi(g, 0.0)
	_jetler()
func _far_ag() -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for z in [-2.2, 2.2]: var b := v.size(); for c in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: v.append(Vector3(0, 0, z)); u.append(c); if c == Vector2(0, 1): ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _gemi(g: Dictionary, dt: float) -> void:
	var p: Vector2; var y: float; var v: float = g.v
	if g.has("r"):
		var q: PackedVector2Array = rot[g.r]; var n := q.size(); g.s = fposmod(g.s + v * dt, n * 30.0); var f: float = g.s / 30.0; var i := int(f); var a := q[i % n]; var b := q[(i + 1) % n]; p = a.lerp(b, f - i); var d := q[(i + 3) % n] - q[(i - 1 + n) % n]; var yh := atan2(-d.x, -d.y); g.y = lerp_angle(g.get("y", yh), yh, 1.0 - exp(-dt * 0.6)) if dt > 0 else yh; y = g.y
	else:
		y = g.b; p = g.p
		if v > 0.0: var c: float = t * v / 160.0 + g.b * 7.0; p += Vector2(cos(c), sin(c)) * 160.0; y = -c + PI; if oyun.dunya.zemin_y(p.x, p.y) > 0.3: v = 0.0; g.v = 0.0
	var L: float = GB[g.tp] * g.o; var s := sin(t * 0.7 + g.i * 1.7); var kc := 0.004 if L > 60 else 0.035; var h := 0.0 if L > 60 else 0.12 * s; var bs := Basis(Vector3.UP, y) * Basis(Vector3.RIGHT, s * kc) * Basis(Vector3.BACK, cos(t * 0.9 + g.i) * kc); mm[g.tp].set_instance_transform(g.i, Transform3D(bs.scaled_local(Vector3.ONE * g.o), Vector3(p.x, h, p.y)))
	var k: int = g.get("n", -1)
	if k < 0: k = gemi.find(g); g.n = k
	var ge: float = {"konteyner": 26.0, "tanker": 28.0, "kuru": 15.0, "vapur": 11.0, "deniz": 9.0, "tekne": 3.0}[g.tp]; izm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, y).scaled_local(Vector3(ge, 1, L * (1.2 + v * 0.28)) if v > 0.5 else Vector3.ONE * 0.001), Vector3(p.x, 0.0, p.y) + Basis(Vector3.UP, y) * Vector3(0, 0, L * 0.12)))
func _jetler() -> void:
	var ja := Yapilar.oku("res://models/jetlod.bin"); var ms := []
	for i in 3: var s := ShaderMaterial.new(); s.shader = load("res://shaders/jetuzak.gdshader"); s.set_shader_parameter("doku", load("res://models/jetlod%d.png" % i)); ms.append(s)
	for a in oyun.alan.liste:
		var P: Array = a["park"]; if P.is_empty(): continue
		for i in 3:
			var L := []; for q in P.size(): if (q * 7 + q / 3) % 3 == i and (q * 13) % 7 != 0: L.append(P[q])
			if L.is_empty(): continue
			for k in ["jet", "teker"]:
				var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = ja[k]; m.instance_count = L.size(); for q in L.size(): m.set_instance_transform(q, Transform3D(Basis(Vector3.UP, -deg_to_rad(L[q][2])), Vector3(L[q][0], oyun.dunya.zemin_y(L[q][0], L[q][1]) + 3.72, L[q][1])))
				var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = ms[i]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kok.add_child(mi); parkmm.append([mi, Vector2(a["x"], a["z"]), k])
	for q in [["LTFM", "34L", 0, 0.0], ["LTFM", "34L", 0, 0.5], ["LTFM", "16L", 1, 0.3], ["LTFJ", "06L", 0, 0.25], ["LTFJ", "06L", 0, 0.75], ["LTFM", "36", 1, 0.8]]:
		var n := Node3D.new(); kok.add_child(n); var gv := MeshInstance3D.new(); gv.mesh = ja["jet"]; gv.material_override = ms[jet.size() % 3]; var tk := MeshInstance3D.new(); tk.mesh = ja["teker"]; tk.material_override = ms[0]; for m in [gv, tk]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m)
		var is_ := []
		for e in [[Vector3(-16.8, 0, 3), Color(1, 0.12, 0.1), 3.0, 0], [Vector3(16.8, 0, 3), Color(0.1, 1, 0.35), 3.0, 0], [Vector3(0, -1.4, -6), Color(1, 0.96, 0.86), 9.0, 0], [Vector3(0, 2.4, 0), Color(1, 1, 1), 6.0, 1]]:
			var m := MeshInstance3D.new(); var qm := QuadMesh.new(); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = UcakGorsel.hale(); s.albedo_color = e[1]; s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.billboard_keep_scale = true; qm.material = s; m.mesh = qm; m.position = e[0]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); is_.append([m, e[2], e[3]])
		jet.append({"n": n, "tk": tk, "p": oyun.alan.pist(q[0], q[1]), "tur": q[2], "f": q[3], "is": is_})
func _jet(j: Dictionary, dt: float) -> void:
	var p: Dictionary = j.p; var T := 330.0; j.f = fmod(j.f + dt / T, 1.0); var tt: float = j.f * T; var s: float; var y: float; var yu := 0.0; var gor := true; var tak := true
	if j.tur == 0:
		var va := 70.0; s = -19000.0 + va * tt; if s > 350.0: var ts := (s - 350.0) / va; var fr := minf(ts, 27.0); s = 350.0 + va * fr - 1.05 * fr * fr; gor = ts < 34.0
		var h := maxf((-s + 300.0) * tan(deg_to_rad(3.0)), 0.0); y = 3.55 + (h if h > 14.0 else 14.0 * pow(h / 14.0, 1.4)); yu = 2.5 if h > 14.0 else lerpf(0.0, 5.0, h / 14.0); tak = s > -12000.0
	else:
		s = 60.0 + 1.0 * tt * tt if tt < 38.0 else 60.0 + 1444.0 + 78.0 * (tt - 38.0); var h := 0.0 if tt < 38.0 else (tt - 38.0) * 10.5 * smoothstep(0.0, 6.0, tt - 38.0); y = 3.55 + h; yu = smoothstep(36.0, 42.0, tt) * 11.0; tak = tt < 46.0; gor = tt < 230.0
	var w := Vector3(p["x"] + p["dx"] * s, 0, p["z"] + p["dz"] * s); y += p["y"] if y > 3.6 else maxf(oyun.dunya.zemin_y(w.x, w.z), 0.0); j.n.visible = gor; j.n.position = Vector3(w.x, y, w.z); j.n.basis = Basis(Vector3.UP, atan2(-p["dx"], -p["dz"])) * Basis(Vector3.RIGHT, deg_to_rad(yu)); j.tk.visible = tak
	var g := oyun.gok.gece; var uz: float = (j.n.position - oyun.dunya.koken - oyun.cam.position).length(); for e in j.is: var a: float = 1.0 if e[2] == 0 else float(fmod(t + j.f * 7.0, 1.2) < 0.07); e[0].visible = a > 0.0 and (g > 0.05 or e[1] > 5.0) and uz < 32000.0; e[0].scale = Vector3.ONE * e[1] * (0.35 + 0.65 * g) * (1.0 + uz / 2600.0)
func guncelle(dt: float, p: Vector3) -> void:
	kok.position = -oyun.dunya.koken; if not acik: return
	t += dt; _kare += 1; var g := oyun.gok.gece; var p2 := Vector2(p.x, p.z)
	if _kare % 12 == 1:
		for y in yollar:
			var r: Rect2 = y[0]; var d := Vector2(maxf(maxf(r.position.x - p2.x, p2.x - r.end.x), 0), maxf(maxf(r.position.y - p2.y, p2.y - r.end.y), 0)).length(); y[1][0].visible = d < arac_uz and p.y < arac_uz * 0.8; y[1][2].visible = g > 0.04 and d < far_uz
		for q in parkmm: q[0].visible = q[1].distance_to(p2) < (9000.0 if q[2] == "jet" else 1800.0)
	for y in yollar:
		if y[1][0].visible: y[1][1].set_shader_parameter("zaman", t); y[1][1].set_shader_parameter("uz", arac_uz)
		if y[1][2].visible: y[1][3].set_shader_parameter("zaman", t); y[1][3].set_shader_parameter("uz", far_uz)
	var n := gemi.size()
	for i in n:
		var e: Dictionary = gemi[i]; if (i + _kare) % 4 != 0 and e.tp != "vapur": continue
		var ad := 4.0 if e.tp != "vapur" else 1.0; _gemi(e, dt * ad)
	for j in jet: _jet(j, dt)
	_dud -= dt
	if _dud < 0.0 and p.y < 260.0:
		for e in gemi:
			if e.tp == "vapur" and e.has("r"):
				var yl: PackedVector2Array = rot[e.r]; var q: Vector2 = yl[int(e.s / 30.0) % yl.size()]
				if q.distance_to(p2) < 420.0: _dud = 45.0; oyun.ses.cal("vapur", -7.0); break
