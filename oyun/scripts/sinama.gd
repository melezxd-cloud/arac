extends Node
## Yalnız geliştirme: komut satırından senaryo çalıştırıp ekran görüntüsü alır
var o: Oyun; var L: Array; var fr := 0
func _ready() -> void:
	L = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])); o = Oyun.new(); add_child(o); _calis()
func _kare(n: int) -> void: for i in n: await get_tree().process_frame
func _calis() -> void:
	while o.durum == Oyun.D.YUKLE: await get_tree().process_frame
	print("yuklendi ", Time.get_ticks_msec())
	for e in L:
		if e.has("ayar"): for k in e.ayar: Ayar._d[k] = e.ayar[k]
		if e.has("kalite"): o.kalite(int(e.kalite))
		if e.has("ucus"): await o.basla(e.ucus, e.get("gorev", ""))
		if e.has("gorevbas"): await o.basla(o.gorev.hazirla(Gorev.bul(e.gorevbas)), e.gorevbas)
		if e.has("ekran"): o.menu.callv(e.ekran, [func(): pass] if e.ekran == "ayarlar" else e.get("arg", []))
		if e.has("kam"): o.kam_ayarla(int(e.kam))
		if e.has("bak"): o.kam_yon = Vector2(e.bak[0], e.bak[1]); o.bas_yon = o.kam_yon
		if e.has("set"): for k in e.set: o.ucus.set(k, e.set[k])
		if e.has("op"): o.pilot.ac(); if e.op is String: o.pilot.op_mod = e.op
		if e.has("sim"):
			var st: float = e.sim; var tt := 0.0
			while tt < st:
				if o.durum == Oyun.D.GECIS: await get_tree().process_frame; continue
				if e.has("ucur"): _ucur(e.ucur)
				o._physics_process(1.0 / 60.0); o.gorev.guncelle(1.0 / 60.0); tt += 1.0 / 60.0
				if e.get("fren", false) and o.ucus.yerde: o.ucus.fren = 1.0; o.ucus.gaz = 0.0
				if o.ucus.kaza != "" or o.durum == Oyun.D.SONUC or (o.gorev.bitti and (e.get("fren", false) or e.has("ucur"))): break
			print("  ", o.gorev.g.get("id", "-"), " t ", int(tt), " durum ", o.durum, " halka ", o.gorev.i, " kaçan ", o.gorev.kacan, " süre ", int(o.gorev.sure), " /", o.gorev.toplam, " hedef_yaz ", o.hud.hedef, " cub ", o.hud.cub, " konum ", o.ucus.konum().round(), " ias ", snappedf(o.ucus.ias * 3.6, 0.1), " alt ", snappedf(o.ucus.hava_yuk, 0.1), " bas ", snappedf(o.ucus.bas(), 0.1), " kaza ", o.ucus.kaza, " bitti ", o.gorev.bitti, " merkez ", (snappedf(-(o.ucus.x - o.pilot.ils.x) * o.pilot.ils.dz + (o.ucus.z - o.pilot.ils.z) * o.pilot.ils.dx, 0.1) if not o.pilot.ils.is_empty() else 0.0), " ", o._inis, "  hedefH ", snappedf(o.pilot.get("op_irt") if o.pilot.get("op_irt") != null else 0.0, 1), " ils_uz ", int(o.pilot.ils_uz), " vy ", snappedf(o.ucus.v.y, 0.1), " gaz ", snappedf(o.ucus.gaz, 0.01), " op ", o.pilot.op, " ", o.pilot.op_gaz, " hiz ", int(o.pilot.op_hiz * 3.6), " ir ", snappedf(o.pilot._ir, 0.01), " flap ", snappedf(o.ucus.flap, 0.01), " spo ", o.ucus.get("spoyler"), " yun ", snappedf(o.ucus.yunus(), 0.1), " fpm ", snappedf(o.pilot.gs_sapma, 0.01), " mot ", snappedf(o.ucus.motor, 0.01))
			o._kb = o.ucus.b; await o._bekle(o.ucus.konum(), 0.0); o.menu.gizle()
		if e.has("kamera"):
			o.gorsel.ic_gorunum(false); o.kokpit.visible = false; o.cam.near = 1.0; o.kam_mod = 9
			for w in int(e.get("n", 14)):
				var q: Array = e.kamera; var yb := Basis(Vector3.UP, -deg_to_rad(o.ucus.bas())); var gp := o.ucus.konum() - o.dunya.koken; var kp := gp + yb * Vector3(q[0], q[1], q[2]); o.cam.transform = Transform3D(Basis.looking_at(gp + yb * Vector3(q[3], q[4], q[5]) - kp, Vector3.UP), kp); o.cam.fov = q[6]; await get_tree().process_frame
		if e.has("yolkontrol"): _yolkontrol(e.yolkontrol)
		if e.has("hud"): o.hud.visible = e.hud
		if e.has("dondur"): o.durum = Oyun.D.SONUC; o.menu.gizle()
		if e.has("cag"): o.callv(e.cag, e.get("arg", []))
		var t0 := Time.get_ticks_msec(); var n: int = e.get("n", 14) if not e.has("kamera") else 1; if not e.has("kamera"): await _kare(n)
		var ms := (Time.get_ticks_msec() - t0) / float(n)
		if e.has("o"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(e.o, 0.9)
		if e.has("gost"): o.kokpit.vp.get_texture().get_image().save_jpg(e.gost, 0.92)
		if e.has("bul"): o.bulut.vp.get_texture().get_image().save_png(e.bul)
		print(e.get("o", "-"), "  ", int(ms), " ms/kare  çağrı ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "  üçgen ", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000), "k  vram ", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6), " MB")
	get_tree().quit()

## deneme pilotu: dokunmatik çubuğu bir oyuncu gibi kullanarak hedefe uçar
func _cub(yat: float, yol: float) -> void:
	var p := o.ucus.p; o.hud.cub = Vector2(signf(yat) * pow(clampf(absf(yat) / p.aci, 0, 1), 0.8), signf(yol) * pow(clampf(absf(yol) / p.yunus, 0, 1), 0.833))
func _ucur(m: String) -> void:
	var u := o.ucus; var h = o.hud.hedef; var pz := u.konum(); var vh := 34.0
	if m == "okul":
		var a := o.gorev.adim; if a < 8: h = null
		match a:
			0: _cub(0, 0)
			1: u.gaz = 1.0
			2, 3: _cub(0, 7.0 if u.ias > 27.0 else 0.0)
			4: _cub(0, 0); u.gaz = 0.62
			5: _cub(-24.0, 0)
			6: _cub(0, 0); if not o.pilot.op: o.pilot.ac()
			7: _cub(0, 0)
			_: m = "in"
	if m == "in":
		var r: Dictionary = o.pilot.ils; var s: float = (pz.x - r.x) * r.dx + (pz.z - r.z) * r.dz; var t: float = -(pz.x - r.x) * r.dz + (pz.z - r.z) * r.dx; var b0 := rad_to_deg(atan2(r.dx, -r.dz)); var e := wrapf(b0 - clampf(t * 0.12, -30, 30) - u.iz(), -180, 180); var hy: float = r.y + 2.0 + maxf(-s + 250.0, 0.0) * tan(deg_to_rad(3.0)); var g := clampf(-3.0 + (hy - pz.y) * 0.25, -7, 1.5)
		if u.hava_yuk < 7.0: g = -1.6 if u.hava_yuk > 3.0 else -0.7; u.gaz = 0.0
		else: u.gaz = clampf(0.30 + (vh - u.ias) * 0.05, 0, 1)
		if u.yerde: _cub(0, 0); o.hud.bas["fren"] = true
		else: _cub(clampf(e * 1.5, -25, 25), g)
		return
	if m == "suzul":
		var r: Dictionary = o.pilot.ils; var hd := Vector3(r.x - r.dx * 900.0, 0, r.z - r.dz * 900.0) if (pz.x - r.x) * r.dx + (pz.z - r.z) * r.dz < -1300.0 else Vector3(r.x + r.dx * 300.0, 0, r.z + r.dz * 300.0); var d := hd - pz; var e := wrapf(rad_to_deg(atan2(d.x, -d.z)) - u.iz(), -180, 180); var g := clampf(-5.8 - (36.0 - u.ias) * 1.2, -12, -2)
		var us: float = -((pz.x - r.x) * r.dx + (pz.z - r.z) * r.dz); var fz: float = (pz.y - r.y) / maxf(us + 250.0, 50.0); u.flap_h = 1.0 if us < 2600.0 and fz > 0.12 else (0.66 if us < 2600.0 and fz > 0.09 else u.flap_h)
		if u.hava_yuk < 7.0: g = -1.6 if u.hava_yuk > 3.0 else -0.7
		if u.yerde: _cub(0, 0); o.hud.bas["fren"] = true
		else: _cub(clampf(e * 1.4, -30, 30), g)
		return
	if h != null:
		var d: Vector3 = h - pz
		if o.gorev.halkalar.size() > 0 and o.gorev.i < o.gorev.halkalar.size():
			var yo: Vector3 = o.gorev.halkalar[o.gorev.i].y
			d += yo * clampf(d.length() * 0.10, 20.0, 160.0) * (-1.0 if d.length() > 500.0 else 1.0)
		if o.gorev.g.tur == "gezi": d.y += 220.0
		var e := wrapf(rad_to_deg(atan2(d.x, -d.z)) - u.iz(), -180, 180); var g := rad_to_deg(atan2(d.y, maxf(Vector2(d.x, d.z).length(), 30.0))) * 1.3; var j: bool = u.p.jet
		for w in 5: var q := pz + u.v * (1.2 + w * 1.3); var ge := maxf(o.dunya.zemin_y(q.x, q.z), 0.0) + (14.0 if o.gorev.g.id == "kopru" else 38.0) - pz.y; g = maxf(g, rad_to_deg(atan2(ge, u.v.length() * (1.2 + w * 1.3))) * 1.25)
		_cub(clampf(e * (1.6 if not j else 3.2), -u.p.aci * 0.92, u.p.aci * 0.92), clampf(g, -11, 16)); var vh2 := 56.0 if not j else (112.0 if o.gorev.g.id == "kopru" else 135.0); u.gaz = clampf(0.55 + (vh2 - u.ias) * 0.03, 0.0, 1.0)

## halka rotası boyunca kıyı ve bina açıklığı
func _yolkontrol(y: Array) -> void:
	for i in y.size():
		var a := Vector2(y[i][0], y[i][1]); var b := Vector2(y[mini(i + 1, y.size() - 1)][0], y[mini(i + 1, y.size() - 1)][1]); var yo := (b - a).normalized() if a != b else Vector2(0, -1); var dik := Vector2(-yo.y, yo.x); var sol := 999.0; var sag := 999.0
		for k in 100:
			var q1: Vector2 = a - dik * k * 10.0; var q2: Vector2 = a + dik * k * 10.0
			if _dolu(q1): sol = minf(sol, k * 10.0)
			if _dolu(q2): sag = minf(sag, k * 10.0)
		var enk := 999.0; var n := int(a.distance_to(b) / 25.0)
		for k in n:
			var q: Vector2 = a.lerp(b, k / float(n))
			for r: float in [0.0, 30.0, 60.0, 90.0, 120.0, 160.0]:
				for ac in 8:
					if _dolu(q + Vector2.from_angle(ac * PI / 4) * r): enk = minf(enk, r)
		print(" konum halka ", i, " ", y[i], " sol ", sol, " sag ", sag, " aradaki açıklık ", enk, " uzunluk ", int(a.distance_to(b)))
func _dolu(q: Vector2) -> bool: return o.dunya.zemin_y(q.x, q.y) > 1.5 or o.dunya.bina_y(q.x, q.y) > 1.0
