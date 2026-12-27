class_name Hud
extends Control
## Uçuş ekranı: dokunmatik kumandalar, göstergeler, mini harita, ikazlar
var oyun: Oyun; var dok := {}; var cub := Vector2.ZERO; var cub_m := Vector2(170, 540); var dumen := 0.0; var bakiyor := false; var D := {}; var bas := {}; var harita: Gosterge; var t := 0.0
var mes := ""; var mes_t := 0.0; var gorev_yazi := ""; var gorev_alt := ""; var hedef = null; var hedef_ad := ""; var _in := {}; var _in_t := 0.0; var _egim0 := Vector3.ZERO; var _tek := {}; var _gazd := false; var _kis := 0.0; var fren_kilit := false; var harita_b := false; var uyari := ""; var _uy := 0.0; var _pinc := 0.0; var sol := 0.0; var sag := 0.0
const R := 104.0; const ZEMIN := Color(0.03, 0.07, 0.11, 0.42); const KENAR := Color(0.94, 0.92, 0.87, 0.34)
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; harita = Gosterge.new(); harita.visible = false; add_child(harita); harita.harita = load("res://tex/harita.png")
func sifirla() -> void: cub = Vector2.ZERO; dumen = 0.0; dok.clear(); mes_t = 0.0; _in_t = 0.0; fren_kilit = false; hedef = null; gorev_yazi = ""; gorev_alt = ""; harita_b = false; bas.clear(); _egim0 = Input.get_accelerometer()
func mesaj(s: String, sure := 4.0) -> void: mes = s; mes_t = sure
func inis(d: Dictionary) -> void: _in = d; _in_t = 6.0
func _yer() -> void:
	var W := size.x; var H := size.y; var w := DisplayServer.window_get_size(); var g := DisplayServer.get_display_safe_area(); var k := W / maxf(w.x, 1.0); sol = 0.0; sag = 0.0
	if OS.has_feature("mobile") and g.size.x > 0: sol = clampf(g.position.x * k, 0, 90); sag = clampf((w.x - g.end.x) * k, 0, 90)
	D.clear(); var u := oyun.ucus; var jet: bool = u.p.jet; var x := W - sag; var by := 78.0
	D["gaz"] = Rect2(x - 104, H - 412, 88, 316); D["dumen"] = Rect2(W * 0.5 - 170, H - 78, 340, 60)
	D["fren"] = Rect2(x - 206, H - 96, 86, 80); D["flap-"] = Rect2(x - 206, H - 318, 86, by); D["flap+"] = Rect2(x - 206, H - 318 + by + 54, 86, by)
	if u.p.takim: D["takim"] = Rect2(x - 302, H - 96, 86, 80)
	if jet: D["spoyler"] = Rect2(x - 302, H - 186, 86, 80)
	D["durak"] = Rect2(x - 84, 14, 68, 64); D["kam"] = Rect2(x - 162, 14, 68, 64); D["op"] = Rect2(x - 254, 14, 82, 64); D["mini"] = Rect2(sol + 16, 14, 190, 190) if not harita_b else Rect2(sol + 16, 14, minf(W * 0.52, 760), H - 200)
	if oyun.pilot.op:
		var ox := W * 0.5 - 281.0; var oy := 114.0
		for i in 3: D["o%d-" % i] = Rect2(ox + i * 160, oy, 48, 62); D["o%d+" % i] = Rect2(ox + i * 160 + 102, oy, 48, 62)
		if oyun.pilot.ils.size() > 0: D["ils"] = Rect2(ox + 486, oy, 76, 62)
	if not Ayar.al("egim", false) and not dok.values().any(func(q): return q.tur == "cubuk"): cub_m = Vector2(sol + 176, H - 158)
	if Ayar.al("kolay", true) and u.yerde == false: D.erase("dumen")
func _input(e: InputEvent) -> void:
	if not visible or oyun.durum != Oyun.D.UCUS: return
	if e is InputEventScreenTouch:
		if e.pressed: _basildi(e.index, e.position)
		else: _birakildi(e.index)
	elif e is InputEventScreenDrag: _surukle(e.index, e.position, e.relative)
	elif e is InputEventKey and not e.echo: _tek[e.keycode] = e.pressed; if e.pressed: _tus(e.keycode)
func _basildi(i: int, p: Vector2) -> void:
	for k in D:
		if D[k].grow(5).has_point(p): dok[i] = {"tur": k, "p": p}; _dugme(k, p); return
	if p.x < size.x * 0.42 and p.y > 210 and not Ayar.al("egim", false) and not (harita_b and D["mini"].has_point(p)): cub_m = Vector2(clampf(p.x, sol + R + 14, size.x * 0.42), clampf(p.y, 210 + R, size.y - R - 12)); dok[i] = {"tur": "cubuk", "p": p}; cub = (p - cub_m) / R; cub = cub.limit_length(1.0); return
	dok[i] = {"tur": "bak", "p": p}; bakiyor = true
func _dugme(k: String, p: Vector2) -> void:
	var u := oyun.ucus; var pl := oyun.pilot
	match k:
		"gaz": _gazd = true; pl.op_gaz = false; _gaz(p)
		"dumen": _dum(p)
		"flap-": u.flap_h = maxf(u.flap_h - 1.0 / u.p.flapk, 0.0); Ses.tik()
		"flap+": u.flap_h = minf(u.flap_h + 1.0 / u.p.flapk, 1.0); Ses.tik()
		"takim":
			if not u.yerde: u.takim_h = 1.0 - roundf(u.takim_h); Ses.tik()
		"spoyler":
			Ses.tik()
			if u.yerde: u.ters = 1.0 - u.ters; u.spoyler = maxf(u.spoyler, u.ters)
			else: u.spoyler = 1.0 - roundf(u.spoyler)
		"fren": fren_kilit = false; bas["fren"] = true
		"durak": oyun.duraklat()
		"kam": oyun.kam_ayarla((oyun.kam_mod + 1) % 5); mesaj(Oyun.KAM[oyun.kam_mod], 1.4); Ses.tik()
		"op":
			if u.yerde: mesaj("Otopilot havada devreye girer", 2.0)
			else: pl.ac(); oyun.ses.cal("op" if not pl.op else "tik"); mesaj("Otopilot devrede" if pl.op else "Otopilot kapandı", 1.8)
		"ils": pl.op_mod = "BAŞ" if pl.op_mod == "ILS" else "ILS"; pl.op_hiz = u.p.vapp * 1.08 if pl.op_mod == "ILS" else pl.op_hiz; pl._hd = 0.0; Ses.tik(); mesaj("ILS yaklaşması kuruldu" if pl.op_mod == "ILS" else "Baş ve irtifa modu", 2.0)
		"mini": harita_b = not harita_b; Ses.tik()
		_: if k.length() == 3 and k[0] == "o": _kis = 0.0; _op(k, 1.0); Ses.tik()
func _op(k: String, c: float) -> void:
	var pl := oyun.pilot; var y := 1.0 if k[2] == "+" else -1.0
	match k[1]:
		"0": pl.op_bas = fposmod(pl.op_bas + y * (5.0 if c < 2 else 10.0), 360.0); pl.op_mod = "BAŞ"
		"1": pl.op_irt = clampf(pl.op_irt + y * 50.0 * c, 50.0, 9000.0)
		"2": pl.op_hiz = clampf(pl.op_hiz + y * 10.0 / 3.6, oyun.ucus.p.vs0 * 1.15, oyun.ucus.p.vne * 0.92); pl.op_gaz = true
func _gaz(p: Vector2) -> void: var r: Rect2 = D["gaz"]; oyun.ucus.gaz = clampf(1.0 - (p.y - r.position.y - 26) / (r.size.y - 52), 0, 1)
func _dum(p: Vector2) -> void: if D.has("dumen"): var r: Rect2 = D["dumen"]; dumen = clampf((p.x - r.get_center().x) / (r.size.x * 0.5 - 30), -1, 1)
func _surukle(i: int, p: Vector2, rel: Vector2) -> void:
	var d = dok.get(i); if d == null: return
	d.p = p
	match d.tur:
		"gaz": _gaz(p)
		"dumen": _dum(p)
		"cubuk": cub = ((p - cub_m) / R).limit_length(1.0)
		"bak":
			var o := []
			for q in dok.values():
				if q.tur == "bak": o.append(q.p)
			if o.size() >= 2:
				var m: float = o[0].distance_to(o[1])
				if _pinc > 1.0: oyun.kam_uz = clampf(oyun.kam_uz * _pinc / m, 0.55, 5.0)
				_pinc = m
			else:
				_pinc = 0.0; oyun.kam_yon += rel * 0.0052; oyun.kam_yon.y = clampf(oyun.kam_yon.y, -1.35, 1.35)
				if oyun.kam_mod == 0: oyun.kam_yon.x = clampf(oyun.kam_yon.x, -2.5, 2.5)
func _birakildi(i: int) -> void:
	var d = dok.get(i); if d == null: return
	dok.erase(i); _pinc = 0.0
	match d.tur:
		"cubuk": cub = Vector2.ZERO
		"dumen": dumen = 0.0
		"gaz": _gazd = false
		"fren": bas["fren"] = false
		"bak": bakiyor = dok.values().any(func(q): return q.tur == "bak"); if not bakiyor and oyun.kam_mod == 0 and oyun.kam_yon.length() < 0.25: oyun.kam_yon = Vector2.ZERO
func _tus(k: int) -> void:
	match k:
		KEY_F: _dugme("flap+", Vector2.ZERO)
		KEY_V: _dugme("flap-", Vector2.ZERO)
		KEY_G: _dugme("takim", Vector2.ZERO)
		KEY_C: _dugme("kam", Vector2.ZERO)
		KEY_Z: _dugme("op", Vector2.ZERO)
		KEY_B: _dugme("spoyler", Vector2.ZERO)
		KEY_ESCAPE, KEY_P: oyun.duraklat()
func girdi(dt: float) -> void:
	var u := oyun.ucus; var pl := oyun.pilot; var c := cub; var h: float = Ayar.al("hassas", 1.0)
	if Ayar.al("egim", false): var a := Input.get_accelerometer(); var n := _egim0 if _egim0.length() > 3 else Vector3(0, -6.9, -6.9); if a.length() > 3: c = Vector2(clampf((a.x - n.x * 0.0) / 4.6, -1, 1), clampf((atan2(-a.z, -a.y) - atan2(-n.z, -n.y)) / 0.42, -1, 1)); c = Vector2(signf(c.x) * maxf(absf(c.x) - 0.05, 0), signf(c.y) * maxf(absf(c.y) - 0.06, 0))
	if _tek.get(KEY_LEFT, false) or _tek.get(KEY_A, false): c.x = -1
	if _tek.get(KEY_RIGHT, false) or _tek.get(KEY_D, false): c.x = 1
	if _tek.get(KEY_DOWN, false) or _tek.get(KEY_S, false): c.y = 1
	if _tek.get(KEY_UP, false) or _tek.get(KEY_W, false): c.y = -1
	if _tek.get(KEY_PAGEUP, false): u.gaz = minf(u.gaz + dt * 0.6, 1); pl.op_gaz = false
	if _tek.get(KEY_PAGEDOWN, false): u.gaz = maxf(u.gaz - dt * 0.6, 0); pl.op_gaz = false
	var ek := 0.0; if _tek.get(KEY_Q, false): ek = -1
	if _tek.get(KEY_E, false): ek = 1
	if Input.get_connected_joypads().size() > 0:
		var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if j.length() > 0.10: c = j
		var tg := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT); if absf(tg) > 0.1: u.gaz = clampf(u.gaz + tg * dt * 0.7, 0, 1); pl.op_gaz = false
		var k2 := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if k2.length() > 0.15: oyun.kam_yon += k2 * dt * 1.8
	if not Ayar.al("ters", true): c.y = -c.y
	c = (c * h).clamp(Vector2(-1, -1), Vector2(1, 1)); var hz := 1.0 - exp(-dt * 11.0); pl.cubuk = pl.cubuk.lerp(c, hz); pl.dumen = lerpf(pl.dumen, clampf(dumen + ek, -1, 1), hz); u.fren = move_toward(u.fren, 1.0 if bas.get("fren", false) or _tek.get(KEY_SPACE, false) else 0.0, dt * 4.0)
	if pl.op and c.length() > 0.55: pl.op = false; oyun.ses.cal("op"); mesaj("Otopilot kapandı: kumanda sende", 2.0)
	if u.yerde and u.ters > 0.5 and u.teker_hiz < 12.0: u.ters = 0.0
	if not u.yerde and u.ters > 0.5: u.ters = 0.0
	for q in dok.values():
		if q.tur.length() != 3 or q.tur[0] != "o": continue
		_kis += dt
		if _kis > 0.45: _kis -= 0.11; _op(q.tur, 2.0)
	_ikaz(dt)
func _ikaz(dt: float) -> void:
	var u := oyun.ucus; var p := u.p; var y := ""; var ses_ := ""; var yer := u.hava_yuk; var ild := 0.0
	if not u.yerde and u.tas > p.vs0 * 0.7: var q := u.konum() + u.v * (6.0 if not p.jet else 7.0); ild = q.y - maxf(oyun.dunya.zemin_y(q.x, q.z), 0.0) - oyun.dunya.bina_y(q.x, q.z) * 0.9
	if u.perdovites: y = "PERDÖVİTES"; ses_ = "perdovites"
	elif u.ias > p.vne * 1.01: y = "HIZ FAZLA"; ses_ = "hiz_fazla"
	elif not u.yerde and ild < 4.0 and u.v.y < -3.0 and not (u.takim > 0.9 and _pist_yakin() and u.v.y > -7.5): y = "YER!  YÜKSEL"; ses_ = "yuksel"
	elif p.takim and u.takim_h < 0.5 and yer < 170.0 and u.v.y < -1.0 and u.ias < p.vapp * 1.45: y = "İNİŞ TAKIMI"; ses_ = "takim_ikaz"
	elif absf(u.yatis()) > (50.0 if p.jet and p.m > 20000 else 78.0) and yer < 1500 and oyun.ucak_ad != "poyraz": y = "YATIŞ AÇISI"; ses_ = "yatis"
	elif u.yakit < p.yakit * 0.04: y = "YAKIT AZ"
	uyari = y; _uy -= dt; if ses_ != "" and _uy <= 0.0: oyun.ses.konus(ses_); _uy = 2.6
func _pist_yakin() -> bool: var a := oyun.alan.yakin(oyun.ucus.konum()); return Vector2(a["x"] - oyun.ucus.x, a["z"] - oyun.ucus.z).length() < 6500.0
# ------------------------------------------------ çizim
func _process(dt: float) -> void: t += dt; mes_t = maxf(mes_t - dt, 0); _in_t = maxf(_in_t - dt, 0)
func _y(s: String, p: Vector2, b: int, c := Color.WHITE, h := 0, f: Font = null, golge := true) -> float:
	var ff := f if f else Ui.yari; var w := ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x; var o := Vector2(p.x - (0.0 if h == 0 else (w * 0.5 if h == 1 else w)), p.y + b * 0.35)
	if golge: draw_string(ff, o + Vector2(0, 1.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, b, Color(0, 0.02, 0.04, c.a * 0.75))
	draw_string(ff, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, b, c); return w
var _kb := {}
func _pan(r: Rect2, c := ZEMIN, rad := 10, kc := KENAR, kw := 1) -> void:
	var k := [c, rad, kc, kw].hash(); if not _kb.has(k): _kb[k] = Ui.kutu(c, rad, Vector4.ZERO, kc, kw)
	draw_style_box(_kb[k], r)
func _bas(k: String, ust: String, alt: String, acik := false, uy := false) -> void:
	if not D.has(k): return
	var r: Rect2 = D[k]; var b: bool = dok.values().any(func(q): return q.tur == k); _pan(r, Color(Ui.TURKUAZ, 0.62) if acik else (Color(Ui.LALE, 0.7) if uy else (Color(0.9, 0.9, 0.85, 0.30) if b else ZEMIN)), 10, Color(Ui.KAGIT, 0.75) if acik or b else KENAR); var c := r.get_center()
	if alt == "": _y(ust, c, 21, Color.WHITE, 1, Ui.dar)
	else: _y(ust, c - Vector2(0, 11), 19, Color.WHITE, 1, Ui.dar); _y(alt, c + Vector2(0, 14), 19, Color(1, 1, 1, 0.92) if acik else Ui.KEHRIBAR, 1, Ui.dar)
func _draw() -> void:
	if oyun == null or oyun.gorsel == null: return
	_yer(); var u := oyun.ucus; var pl := oyun.pilot; var W := size.x; var H := size.y; var p := u.p; var op: float = Ayar.al("saydam", 1.0)
	# çubuk
	if not Ayar.al("egim", false): draw_circle(cub_m, R, Color(0.03, 0.07, 0.11, 0.26 * op)); draw_arc(cub_m, R, 0, TAU, 56, Color(1, 1, 1, 0.42 * op), 2.0, true); draw_line(cub_m - Vector2(16, 0), cub_m + Vector2(16, 0), Color(1, 1, 1, 0.3 * op), 1.5); draw_line(cub_m - Vector2(0, 16), cub_m + Vector2(0, 16), Color(1, 1, 1, 0.3 * op), 1.5); var kp := cub_m + cub * R * 0.72; draw_circle(kp, 43, Color(0.94, 0.91, 0.83, 0.30 * op)); draw_arc(kp, 43, 0, TAU, 40, Color(1, 1, 1, 0.8 * op), 2.0, true)
	# gaz kolu
	var g: Rect2 = D["gaz"]; _pan(g, ZEMIN, 12); var gx := g.get_center().x; var y0 := g.end.y - 26; var y1 := g.position.y + 26; draw_line(Vector2(gx, y0), Vector2(gx, y1), Color(1, 1, 1, 0.35), 4.0)
	for i in 11: var yy := lerpf(y0, y1, i / 10.0); draw_line(Vector2(g.position.x + 9, yy), Vector2(g.position.x + (22 if i % 5 == 0 else 16), yy), Color(1, 1, 1, 0.55), 1.5)
	var gy := lerpf(y0, y1, u.gaz); draw_line(Vector2(gx, y0), Vector2(gx, lerpf(y0, y1, u.motor)), Color(Ui.TURKUAZ, 0.95), 4.0); _pan(Rect2(gx - 34, gy - 21, 68, 42), Color(Ui.KAGIT, 0.95), 7, Color(0, 0, 0, 0.3)); _y("%d" % int(roundf(u.gaz * 100)), Vector2(gx, gy), 24, Ui.MUREKKEP, 1, Ui.darkal, false); _y("GAZ", Vector2(gx, g.position.y - 14), 18, Color(1, 1, 1, 0.9), 1, Ui.dar)
	# düğmeler
	var fk: int = p.flapk; var fn := int(roundf(u.flap_h * fk)); _bas("flap-", "FLAP", "TOPLA"); _bas("flap+", "FLAP", "AÇ")
	var fr: Rect2 = D["flap-"]; var fy := fr.end.y + 27; for i in fk + 1: var xx := fr.get_center().x + (i - fk * 0.5) * 19.0; draw_circle(Vector2(xx, fy), 6.5, Color(Ui.TURKUAZ, 1) if i == fn and absf(u.flap - u.flap_h) < 0.02 else (Color(Ui.KEHRIBAR, 1) if i == fn else Color(1, 1, 1, 0.28)))
	_bas("fren", "FREN", "", bas.get("fren", false))
	if D.has("takim"): _bas("takim", "TAKIM", "AŞAĞI" if u.takim > 0.98 else ("YUKARI" if u.takim < 0.02 else "…"), u.takim > 0.98, uyari == "İNİŞ TAKIMI")
	if D.has("spoyler"): _bas("spoyler", "TERS İTKİ" if u.yerde else "SPOYLER", "AÇIK" if (u.ters > 0.5 if u.yerde else u.spoyler > 0.5) else "KAPALI", u.ters > 0.5 if u.yerde else u.spoyler > 0.5)
	if D.has("dumen"): var r: Rect2 = D["dumen"]; _pan(r, ZEMIN, 30); var c := r.get_center(); draw_line(c - Vector2(130, 0), c + Vector2(130, 0), Color(1, 1, 1, 0.32), 3); var dx := dumen * 130.0; _pan(Rect2(c.x + dx - 34, c.y - 20, 68, 40), Color(Ui.KAGIT, 0.92), 20); _y("DÜMEN", c + Vector2(dx, 0), 16, Ui.MUREKKEP, 1, Ui.darkal, false)
	_durak(D["durak"]); _kamikon(D["kam"]); _bas("op", "OTO", "PİLOT", pl.op)
	# mini harita
	harita.u = u; harita.pl = pl; harita.al = oyun.alan; harita.isaret = Oyun.ISARET; var m: Rect2 = D["mini"]
	if harita_b or oyun.kam_mod != 0: harita_cizdir(m)
	else: harita.visible = false; D["mini"] = Rect2(m.position, Vector2(68, 64)); _bas("mini", "HARİTA", "")
	_ustserit(W); if pl.op: _opserit()
	if pl.ils_var and oyun.kam_mod != 0 and not u.yerde and not harita_b: _ils(Vector2((W * 0.5 + 212.0 + D["op"].position.x) * 0.5, 73.0))
	_hedef()
	if gorev_yazi != "": var gw := maxf(Ui.yari.get_string_size(gorev_yazi, 0, -1, 22).x, Ui.orta.get_string_size(gorev_alt, 0, -1, 18).x) + 40; var gh := 40.0 if gorev_alt == "" else 66.0; var gyy := (112.0 if oyun.kam_mod != 0 else 72.0) if not pl.op else 190.0; _pan(Rect2(W * 0.5 - gw * 0.5, gyy, gw, gh), Color(0.03, 0.07, 0.11, 0.62), 8, Color(Ui.TURKUAZ, 0.8)); _y(gorev_yazi, Vector2(W * 0.5, gyy + 20), 22, Color.WHITE, 1, Ui.yari); if gorev_alt != "": _y(gorev_alt, Vector2(W * 0.5, gyy + 47), 18, Color(1, 1, 1, 0.85), 1, Ui.orta)
	if mes_t > 0: var a := clampf(mes_t * 2.5, 0, 1); var s := Ui.yari.get_string_size(mes, 0, -1, 26).x + 44; _pan(Rect2(W * 0.5 - s * 0.5, H * 0.36, s, 54), Color(0.03, 0.07, 0.11, 0.66 * a), 8, Color(1, 1, 1, 0.2 * a)); _y(mes, Vector2(W * 0.5, H * 0.36 + 27), 26, Color(1, 1, 1, a), 1, Ui.yari)
	if uyari != "" and fmod(t, 0.7) < 0.46: var s := Ui.darkal.get_string_size(uyari, 0, -1, 44).x + 48; _pan(Rect2(W * 0.5 - s * 0.5, H * 0.47, s, 66), Color(0.75, 0.10, 0.08, 0.78), 8, Color(1, 1, 1, 0.7), 2); _y(uyari, Vector2(W * 0.5, H * 0.47 + 33), 44, Color.WHITE, 1, Ui.darkal)
	if _in_t > 0 and not _in.is_empty(): _inis_kart()
	if Ayar.al("fps", false): _y("%d kare/sn · %d çağrı" % [int(oyun.fps_o), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))], Vector2(sol + 18, H - 14), 15, Color(1, 1, 1, 0.8), 0, Ui.orta)
func harita_cizdir(m: Rect2) -> void:
	_pan(m.grow(3), Color(0.03, 0.07, 0.11, 0.7), 8); var mz := 5200.0 if not harita_b else clampf(oyun.ucus.y * 9.0 + 14000.0, 16000.0, 34000.0); if oyun.ucus.p.jet and not harita_b: mz = 9000.0
	harita.visible = true; harita.size = m.size; harita.position = m.position; harita.clip_contents = true; harita.mini(mz, 1.0 if not harita_b else 1.25)
func _durak(r: Rect2) -> void: _pan(r); var c := r.get_center(); draw_rect(Rect2(c.x - 11, c.y - 13, 7, 26), Color.WHITE); draw_rect(Rect2(c.x + 4, c.y - 13, 7, 26), Color.WHITE)
func _kamikon(r: Rect2) -> void: _pan(r); var c := r.get_center() - Vector2(4, 0); draw_rect(Rect2(c.x - 17, c.y - 11, 27, 22), Color.WHITE, false, 2.5); draw_colored_polygon([c + Vector2(12, -3), c + Vector2(23, -10), c + Vector2(23, 10), c + Vector2(12, 3)], Color.WHITE); draw_circle(c + Vector2(-4, 0), 4.5, Color.WHITE)
func _ustserit(W: float) -> void:
	var u := oyun.ucus; var kok := oyun.kam_mod == 0; var w := 116.0; var n := 4; var x := W * 0.5 - w * n * 0.5 - 20.0; var h := 74.0 if not kok else 46.0; _pan(Rect2(x, 14, w * n, h)); var vs := u.v.y
	var L := [["HIZ", "%d" % int(u.ias * 3.6), "km/s", u.ias < u.p.vs0 * 1.12 and not u.yerde], ["İRTİFA", "%d" % int(maxf(u.y, 0)), "metre", false], ["BAŞ", "%03d°" % (int(roundf(u.bas())) % 360), "", false], ["DİKEY", "%+.1f" % vs if absf(vs) > 0.05 else "0.0", "m/s", vs < -8.0 and u.hava_yuk < 300]]
	for i in n:
		var c := Vector2(x + w * (i + 0.5), 0); if i > 0: draw_line(Vector2(x + w * i, 24), Vector2(x + w * i, 4 + h), Color(1, 1, 1, 0.18), 1)
		if kok: _y(L[i][1], Vector2(c.x, 37), 24, Ui.KEHRIBAR if L[i][3] else Color.WHITE, 1, Ui.sayi)
		else: _y(L[i][0] + ("  " + L[i][2] if L[i][2] != "" else ""), Vector2(c.x, 30), 16, Color(1, 1, 1, 0.72), 1, Ui.dar); _y(L[i][1], Vector2(c.x, 62), 30, Ui.KEHRIBAR if L[i][3] else Color.WHITE, 1, Ui.sayi)
	if not kok and u.hava_yuk < 600 and not u.yerde: _y("YERDEN  %d m" % int(maxf(u.hava_yuk, 0)), Vector2(x + w * 1.5, 99), 17, Color(1, 1, 1, 0.9), 1, Ui.dar)
func _opserit() -> void:
	var pl := oyun.pilot; var A := [["BAŞ", "%03d°" % (int(pl.op_bas) % 360)], ["İRTİFA", "%d" % int(pl.op_irt)], ["HIZ", "%d" % int(roundf(pl.op_hiz * 3.6))]]
	for i in 3:
		var a: Rect2 = D["o%d-" % i]; var b: Rect2 = D["o%d+" % i]; _pan(Rect2(a.position, Vector2(b.end.x - a.position.x, 62)), Color(0.03, 0.07, 0.11, 0.62), 8, Color(Ui.TURKUAZ, 0.7)); var c := (a.get_center() + b.get_center()) * 0.5; _y(A[i][0], c - Vector2(0, 16), 15, Color(1, 1, 1, 0.75), 1, Ui.dar); _y(A[i][1], c + Vector2(0, 9), 22, Color(0.45, 0.95, 0.94), 1, Ui.sayi)
		draw_line(a.get_center() - Vector2(9, 0), a.get_center() + Vector2(9, 0), Color.WHITE, 3); draw_line(b.get_center() - Vector2(9, 0), b.get_center() + Vector2(9, 0), Color.WHITE, 3); draw_line(b.get_center() - Vector2(0, 9), b.get_center() + Vector2(0, 9), Color.WHITE, 3)
	if D.has("ils"): _bas("ils", "ILS", "", pl.op_mod == "ILS")
func _ils(c: Vector2) -> void:
	var pl := oyun.pilot; var s := 58.0; _pan(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), Color(0.03, 0.07, 0.11, 0.5), 8); draw_circle(c, 3, Color.WHITE); for k in [-2, -1, 1, 2]: draw_circle(c + Vector2(k * 22, 0), 2, Color(1, 1, 1, 0.6)); draw_circle(c + Vector2(0, k * 22), 2, Color(1, 1, 1, 0.6))
	var lx := clampf(-pl.loc_sapma / 2.5, -1, 1) * 48; var gy := clampf(pl.gs_sapma / 0.7, -1, 1) * 48; var iy := absf(lx) < 12 and absf(gy) < 12; var cl := Color(0.35, 0.95, 0.5) if iy else Color(1.0, 0.5, 0.95); draw_line(c + Vector2(lx, -50), c + Vector2(lx, 50), cl, 3, true); draw_line(c + Vector2(-50, gy), c + Vector2(50, gy), cl, 3, true); _y("PİST %s  ·  %.1f km" % [pl.ils.get("ad", ""), pl.ils_uz / 1000.0], c + Vector2(0, s + 14), 17, Color.WHITE, 1, Ui.dar)
func _hedef() -> void:
	if hedef == null: return
	var w: Vector3 = hedef; var q := w - oyun.dunya.koken; var c := oyun.cam; var m := size * 0.5; var arka := c.is_position_behind(q); var s := c.unproject_position(q); var uz := (w - oyun.ucus.konum()).length(); var yz := "%.1f km" % (uz / 1000.0) if uz > 950 else "%d m" % (int(uz / 10.0) * 10)
	if not arka and Rect2(Vector2(60, 110), size - Vector2(120, 210)).has_point(s):
		draw_polyline([s + Vector2(0, -17), s + Vector2(17, 0), s + Vector2(0, 17), s + Vector2(-17, 0), s + Vector2(0, -17)], Ui.KEHRIBAR, 2.5, true); _y(yz, s + Vector2(0, 32), 19, Color.WHITE, 1, Ui.dar)
		if hedef_ad != "": _y(hedef_ad, s - Vector2(0, 33), 20, Color.WHITE, 1, Ui.yari)
	else:
		var d := (s - m) if not arka else (m - s); if arka and d.length() < 1: d = Vector2(0, 1)
		d = d.normalized(); var e := m + d * Vector2(size.x * 0.30, size.y * 0.30); var n := Vector2(-d.y, d.x); draw_colored_polygon([e + d * 26, e - d * 8 + n * 17, e - d * 1, e - d * 8 - n * 17], Ui.KEHRIBAR); _y((hedef_ad + "  " if hedef_ad != "" else "") + yz, e - d * 34, 19, Color.WHITE, 1, Ui.dar)
func _inis_kart() -> void:
	var a := clampf(_in_t * 2.0, 0, 1); var w := 420.0; var r := Rect2(size.x * 0.5 - w * 0.5, size.y * 0.50, w, 96); _pan(r, Color(0.03, 0.07, 0.11, 0.74 * a), 8, Color(Ui.TURKUAZ if _in.vs < 2.2 else Ui.KEHRIBAR, a)); var ad := "Tereyağı gibi" if _in.vs < 0.75 else ("Yumuşak iniş" if _in.vs < 1.5 else ("Normal iniş" if _in.vs < 2.6 else ("Sert iniş" if _in.vs < 3.8 else "Çok sert iniş")))
	_y(ad, r.position + Vector2(w * 0.5, 25), 26, Color(1, 1, 1, a), 1, Ui.kal); _y("%.1f m/s   ·   %d km/s   ·   %.1f G" % [_in.vs, int(_in.hiz), _in.g], r.position + Vector2(w * 0.5, 53), 20, Color(1, 1, 1, a), 1, Ui.orta); if _in.get("pistte", false): _y("Pist %s  ·  eksenden %.1f m  ·  eşikten %d m" % [_in.pist, _in.merkez, int(_in.mesafe)], r.position + Vector2(w * 0.5, 78), 17, Color(1, 1, 1, 0.8 * a), 1, Ui.orta)
