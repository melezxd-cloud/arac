class_name Oyun
extends Node3D
## Ana akış: yükleme → menü → uçuş → duraklatma/sonuç
enum D { YUKLE, MENU, UCUS, DURAK, SONUC, GECIS }
var durum := D.YUKLE; var dunya: Dunya; var gok: Gokyuzu; var yapi: Yapilar; var alan: Alan; var bulut: Bulut; var trafik: Trafik; var ucus := Ucus.new(); var pilot := Pilot.new(); var gorsel: UcakGorsel; var kokpit: Kokpit; var cam: Camera3D; var hud: Hud; var menu: Menu; var ses: Ses; var gorev: Gorev
var ucak_ad := ""; var kam_mod := 1; var kam_yon := Vector2.ZERO; var kam_uz := 1.0; var _kp := Vector3.ZERO; var _kb := Basis(); var _kulep := Vector3.ZERO; var _sars := 0.0; var bas_yon := Vector2.ZERO; var t := 0.0; var menu_a := 0.0; var secim := {}; var _hzl := 1.0; var _inis := {}; var _iz := []; var _kaza_t := 0.0; var fps_o := 60.0; var _olc := 1.0; var _kokpit_oldu := false; var _kok_say := 0
const KAM := ["KOKPİT", "TAKİP", "SERBEST", "KANAT", "KULE"]
const ISARET := [["Ayasofya", -1686.6, 3500.2], ["Galata Kulesi", -2168.6, 1595.1], ["Kız Kulesi", 344.0, 2093.0], ["15 Temmuz Şehitler", 2884.0, -622.0], ["FSM Köprüsü", 5174.0, -5701.0], ["Yavuz Sultan Selim", 9417.0, -18092.0], ["Çamlıca", 5513.0, 2622.0], ["Levent", 850.0, -4400.0], ["Büyükada", 10500.0, 19800.0], ["Ataşehir", 9313.0, 4219.0], ["Taksim", -1300.0, 335.0], ["Belgrad Ormanı", -2500.0, -16500.0], ["Terkos Gölü", -35000.0, -31500.0], ["Heybeliada", 7600.0, 18200.0], ["Rumeli Hisarı", 4706.0, -4975.0]]
func _ready() -> void:
	randomize(); Ayar.yukle(); KaraKutu.ac(); Engine.max_fps = int(Ayar.al("hizsinir", 60)); process_priority = -10
	var we := WorldEnvironment.new(); add_child(we);
	cam = Camera3D.new(); cam.near = 1.0; cam.far = 260000.0; cam.fov = 62; add_child(cam); cam.current = true
	hud = Hud.new(); hud.oyun = self; var cl := CanvasLayer.new(); cl.layer = 2; add_child(cl); cl.add_child(hud); menu = Menu.new(); menu.oyun = self; var c2 := CanvasLayer.new(); c2.layer = 3; add_child(c2); c2.add_child(menu); hud.visible = false; menu.yukleme(0.0, "Hazırlanıyor"); await get_tree().process_frame; await get_tree().process_frame
	dunya = Dunya.new(); add_child(dunya); menu.yukleme(0.08, "Harita paketleri açılıyor"); await get_tree().process_frame; dunya.paketleri_ac(Paketci.hazirlar())
	gok = Gokyuzu.new(); add_child(gok); gok.kur(we); menu.yukleme(0.2, "Arazi ve gökyüzü"); await get_tree().process_frame
	dunya.tex_agac = load("res://tex/agac.png"); dunya.hazirla(); menu.yukleme(0.42, "Camiler, köprüler, kuleler"); await get_tree().process_frame
	yapi = Yapilar.new(); add_child(yapi); yapi.kur(dunya); menu.yukleme(0.6, "Havalimanları"); await get_tree().process_frame
	alan = Alan.new(); add_child(alan); alan.kur(dunya); bulut = Bulut.new(); add_child(bulut); bulut.kur(self); trafik = Trafik.new(); add_child(trafik); trafik.kur(self); menu.yukleme(0.75, "Sesler"); await get_tree().process_frame
	ses = Ses.new(); add_child(ses); ses.kur(); gorev = Gorev.new(); gorev.oyun = self; add_child(gorev); ucus.zemin = dunya.zemin_y; ucus.engel = _engel; ucus.pist = _pist; pilot.u = ucus; kalite(Ayar.al("kalite", 1)); secim = {"ucak": "marti", "yer": 4, "saat": 10.0, "hava": "Parçalı bulutlu"}
	menu.yukleme(0.85, "İstanbul yükleniyor"); gok.saat = 19.7; gok.hava("Parçalı bulutlu"); await _bekle(_menu_kam(0.0), 0.85); durum = D.MENU
	if KaraKutu.rapor.is_empty(): menu.ana()
	else: menu.kapanma(menu.ana)
func _bekle(p: Vector3, bas_: float) -> void:
	dunya.koken_kaydir(p); cam.global_transform = Transform3D(ucus.b if durum != D.YUKLE else Basis.looking_at(Vector3(0.3, -0.15, -1)), p - dunya.koken + Vector3(0, 6, 0))
	for i in 400:
		gok.guncelle(0.016, p); dunya.gece = gok.gece; dunya.guncelle(p, i < 4 or i % 6 == 0); yapi.guncelle(p); alan.guncelle(); menu.yukleme(bas_ + (1.0 - bas_) * minf(i / 90.0, 1.0), "İstanbul yükleniyor"); await get_tree().process_frame
		if i > 12 and dunya._bek.size() < 6: break
func _pist(x: float, z: float) -> bool: return alan.pistte(Vector3(x, 0, z))
func _engel(_x: float, _z: float, _y: float) -> float: return 0.0
## uçağın beş noktası binalara ve simge yapılara değiyor mu?
func _carpis() -> void:
	if ucus.kaza != "" or ucus.y > 720.0 or (ucus.yerde and ucus.teker_hiz < 8.0): return
	var k := ucus.konum(); var h: float = ucus.p.b * 0.46; var L: float = absf(ucus.p.govde[0].z) * 0.9
	for q in [Vector3.ZERO, Vector3(h, 0.3, 0.5), Vector3(-h, 0.3, 0.5), Vector3(0, 0, -L), Vector3(0, 0.5, L * 0.8)]:
		var w: Vector3 = k + ucus.b * q; var b := dunya.bina_y(w.x, w.z)
		if b > 1.0 and w.y < dunya.zemin_y(w.x, w.z) + b - 0.5: ucus.kaza = "Binaya çarptın"; return
		var ad := yapi.carpis(w)
		if ad != "": ucus.kaza = "%s: çarptın" % ad; return
func kalite(k: int) -> void:
	var q: Array = [[1.15, 700.0, 2300.0, 11000.0, 600.0, 420.0, 900.0, 320, 0.66], [1.45, 1000.0, 3400.0, 15000.0, 1000.0, 650.0, 1500.0, 520, 0.80], [1.75, 1300.0, 4500.0, 19000.0, 1500.0, 850.0, 2000.0, 720, 1.0], [2.1, 1800.0, 6200.0, 24000.0, 2000.0, 1100.0, 2600.0, 1000, 1.0]][k]
	dunya.bolme = q[0]; dunya.r0 = q[1]; dunya.r1 = q[2]; dunya.r2 = q[3]; dunya.golge_r = q[4]; dunya.agac_r = q[5]; dunya.agac_uzak = q[6]; dunya.doku_siniri = q[7]; _olc = clampf([620.0, 860.0, 1080.0, 1440.0][k] / maxf(DisplayServer.window_get_size().y, 360.0), 0.4, 1.0); get_viewport().scaling_3d_scale = _olc; dunya.m_golge.set_shader_parameter("maxd", q[4] * 1.5); get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][k]; bulut.kalite(k); trafik.arac_uz = [1100.0, 1900.0, 2600.0, 3400.0][k]; trafik.far_uz = [4500.0, 6500.0, 9000.0, 12000.0][k]; Ayar.koy("kalite", k)
# ------------------------------------------------ uçuş başlatma
const YERLER := [["İstanbul Havalimanı", "LTFM", "35R"], ["Sabiha Gökçen", "LTFJ", "24L"], ["Atatürk Havalimanı", "LTBA", "05"], ["Hezarfen Havaalanı", "LTBW", "05"], ["Boğaz üzerinde", "", ""], ["Son yaklaşma: İstanbul", "LTFM", "17L"], ["Son yaklaşma: Sabiha G.", "LTFJ", "06R"], ["Adalar üzerinde", "", ""]]
func ucak_yukle(ad: String) -> void:
	if ucak_ad == ad and gorsel: return
	if gorsel: gorsel.queue_free()
	if kokpit: kokpit.queue_free()
	ucak_ad = ad; ucus.kur(ad); gorsel = UcakGorsel.new(); add_child(gorsel); gorsel.kur(ad); gorsel.golge_ekle(dunya.m_golge); kokpit = Kokpit.new(); gorsel.add_child(kokpit); kokpit.kur(ad, alan, ISARET); kokpit.gost.u = ucus; kokpit.gost.pl = pilot; ses.ucak(ad)
func basla(s: Dictionary, gv := "") -> void:
	secim = s; durum = D.GECIS; hud.visible = false; ses.dur(); ses.muzik(false); menu.yukleme(0.0, "Uçak hazırlanıyor"); KaraKutu.adim("ucak"); await get_tree().process_frame; ucak_yukle(s.ucak); pilot.sifirla(); pilot.kolay = Ayar.al("kolay", true); gok.saat = s.saat; gok.hava(s.hava); var y: Array = YERLER[s.yer]; var p := ucus.p; ucus.kur(s.ucak); pilot.ils = {}; ucus.flap_h = 0.0; ucus.flap = 0.0; ucus.gaz = 0.0; ucus.motor = 0.0; ucus.fren = 0.0; ucus.park = false; ucus.spoyler = 0.0; ucus.ters = 0.0; ucus.trim = 0.0; ruzgar_ayarla(s)
	if s.has("konum"): var k: Array = s.konum; ucus.yerlestir(k[0], k[1], k[2], k[3], k[4], 2.0); ucus.gaz = 0.6; ucus.motor = 0.6
	elif s.yer == 4: ucus.yerlestir(-150.0, 4900.0, 28.0, 420.0 if not p.jet else 620.0, p.hizm, 2.0); ucus.gaz = 0.62; ucus.motor = 0.62
	elif s.yer == 7: ucus.yerlestir(4200.0, 14500.0, 125.0, 420.0 if not p.jet else 600.0, p.hizm, 2.0); ucus.gaz = 0.62; ucus.motor = 0.62
	else:
		var r := alan.pist(y[1], y[2]); var bs := rad_to_deg(atan2(r["dx"], -r["dz"]))
		if s.yer in [5, 6]:
			var uz := 5200.0 if not p.jet else 12000.0; ucus.yerlestir(r["x"] - r["dx"] * uz, r["z"] - r["dz"] * uz, bs, r["y"] + (uz + 300.0) * tan(deg_to_rad(3.0)), p.vapp * 1.22, 1.0); ucus.gaz = 0.4; ucus.motor = 0.4; ucus.flap_h = 0.5; ucus.flap = 0.5; ucus.takim_h = 1.0; ucus.takim = 1.0
		else: ucus.yerlestir(r["x"] + r["dx"] * (30.0 if not p.jet else 70.0), r["z"] + r["dz"] * (30.0 if not p.jet else 70.0), bs); ucus.flap_h = 0.33 if p.jet else 0.0; ucus.flap = ucus.flap_h
		pilot.ils = r
	_kaza_t = 0.0; _inis = {}; _tl = {}; _tt = 0.0; _kb = ucus.b; kam_yon = Vector2(0, 0); bas_yon = Vector2.ZERO; kam_mod = Ayar.al("kam", 1); KaraKutu.adim("bekle"); await _bekle(ucus.konum(), 0.1); kam_ayarla(kam_mod); await _isit(); gorev.baslat(gv); hud.sifirla(); durum = D.UCUS; menu.gizle(); KaraKutu.adim("ucus")
## uçağın parçalarını yükleme perdesi arkasında tek tek ilk kez çizer; takılan parça kara kutuda kalır
func _isit() -> void:
	for q in KaraKutu.PARCA: cam.set_cull_mask_value(KaraKutu.PARCA[q], false)
	var gp := ucus.konum() - dunya.koken; gorsel.visible = true; gorsel.transform = Transform3D(ucus.b, gp); gorsel.durum({"flap": ucus.flap, "aileron": 0.0, "elevator": 0.0, "rudder": 0.0, "rpm": 900.0, "takim": ucus.takim, "teker": 0.0, "spoyler": 0.0, "motor": ucus.motor, "t": 0.0, "gece": 1.0, "uz": 10.0}, 0.016)
	for q in ["govde", "cam", "pervane", "isik", "golge", "kokpit"]:
		if KaraKutu.sade(q) and q != "govde": continue
		if q == "kokpit" and kam_mod != 0: cam.set_cull_mask_value(KaraKutu.PARCA[q], true); continue
		KaraKutu.adim(q); cam.set_cull_mask_value(KaraKutu.PARCA[q], true)
		for i in 3:
			_kamera(0.016, gp); if kam_mod == 0: kokpit.guncelle(ucus)
			await get_tree().process_frame
	if kam_mod == 0: _kokpit_oldu = true
	KaraKutu.adim("gosterge"); hud.visible = true; hud.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame
	if not KaraKutu.sade("ses"): KaraKutu.adim("ses"); ses.basla(); await get_tree().process_frame; await get_tree().process_frame
func ruzgar_ayarla(s: Dictionary) -> void: var a := deg_to_rad(s.get("ryon", 205.0 if s.hava == "Lodos" else 28.0)); var h: float = gok.hedef.get("ruzgar", 0.3) * 13.0; ucus.ruzgar = Vector3(-sin(a), 0, cos(a)) * h; ucus.turb = gok.hedef.get("ruzgar", 0.3) * 1.6
## kule konuşmaları
var _tl := {}; var _tt := 0.0
func _telsiz(dt: float) -> void:
	_tt += dt; if gorev.g.get("tur", "") == "okul": return
	var lodos: bool = ucus.ruzgar.length() > 9.0
	if ucus.yerde and _tt > 2.0 and _tt < 6.0 and ucus.teker_hiz < 5.0 and not _tl.has("k"): _tl["k"] = 1; ses.konus("kule_kalkis2" if lodos else "kule_kalkis")
	if not ucus.yerde and _tt > 2.5 and _tt < 6.0 and not _tl.has("g") and not _tl.has("k") and gorev.g.get("tur", "") != "inis": _tl["g"] = 1; ses.konus("kule_gorus")
	if gorev.g.get("motorsuz", false) and _tt > 2.0 and not _tl.has("a"): _tl["a"] = 1; _tl["i"] = 1; ses.konus("kule_acil")
	if pilot.ils_var and not ucus.yerde and pilot.ils_uz < 5200.0 and pilot.ils_uz > 1500.0 and ucus.v.y < 0.5 and not _tl.has("i") and ucus.hava_yuk < 480.0: _tl["i"] = 1; ses.konus("kule_inis2" if lodos else "kule_inis")
	if ucus.yerde and not _inis.is_empty() and _inis.get("pistte", false) and ucus.teker_hiz < 11.0 and not _tl.has("h"): _tl["h"] = 1; ses.konus("kule_hos")
## kare hızı düşükse görüntü kalitesini kendiliğinden azalt
var _ot := 0.0; var _on := 0; var _oy := 0; var _dusuk := false
func _oto(dt: float) -> void:
	if not Ayar.al("oto", true) or dt > 0.5: return
	_ot += dt; _on += 1; if _ot < 5.0: return
	var f := _on / _ot; _ot = 0.0; _on = 0; var k: int = Ayar.al("kalite", 1)
	if f < 25.0:
		_dusuk = true; _oy = 0
		if k > 0: kalite(k - 1); hud.mesaj("Akıcılık için görüntü ayarı düşürüldü", 2.5)
		else:
			var en := 460.0 / maxf(DisplayServer.window_get_size().y, 360.0)
			if _olc > en + 0.01: _olc = maxf(_olc - 0.10, en); get_viewport().scaling_3d_scale = _olc
	elif f > 56.0 and k < 2 and not _dusuk and durum == D.MENU:
		_oy += 1; if _oy >= 2: _oy = 0; kalite(k + 1)
## uçağı başka bir yere taşı (yükleme perdesiyle)
func isinla(hazirla: Callable) -> void:
	durum = D.GECIS; hud.visible = false; ses.sus(true, false); menu.yukleme(0.0, "Yaklaşma hazırlanıyor"); hazirla.call(); _kb = ucus.b; _kp = Vector3.ZERO; await _bekle(ucus.konum(), 0.1); durum = D.UCUS; menu.gizle(); hud.visible = true; ses.sus(false)
func menuye() -> void:
	KaraKutu.adim(""); durum = D.MENU; hud.visible = false; ses.dur(); gorev.bitir()
	if gorsel: gorsel.visible = false
	gok.saat = 19.7; gok.hava("Parçalı bulutlu"); RenderingServer.global_shader_parameter_set("g_view", Vector4(0.0012, 0, 0, 0)); cam.near = 1.0; menu.ana()
func duraklat() -> void:
	if durum == D.UCUS: durum = D.DURAK; ses.sus(true); menu.durak()
func surdur() -> void:
	if durum == D.DURAK: durum = D.UCUS; menu.gizle(); ses.sus(false)
func yeniden() -> void: basla(secim, gorev.ad)
# ------------------------------------------------ kare
func _physics_process(dt: float) -> void:
	if durum != D.UCUS or _kaza_t > 0.0: return
	hud.girdi(dt); pilot.guncelle(dt); ucus.adim(dt); _carpis(); _telsiz(dt)
	for o in ucus.olay: _teker(o)
	ucus.olay.clear()
	if ucus.kaza != "": _kaza_t = 0.001; ses.carp(); _sars = 1.0; Input.vibrate_handheld(500); if gorsel: bulut.duman(ucus.konum())
func _teker(o: Dictionary) -> void:
	if o.hava < 0.8: return
	ses.teker(o.vs); _sars = maxf(_sars, clampf(o.vs / 5.0, 0.05, 0.8))
	for q in [1, 2]: bulut.teker(ucus.konum() + ucus.b * ucus.p.teker[q][0], 1.0 if not ucus.p.jet else (2.4 if ucus.p.m > 20000.0 else 1.3))
	if o.hava < 6.0: return
	Input.vibrate_handheld(int(40 + o.vs * 50)); var p := ucus.konum(); var a := alan.yakin(p); var en := {}; var m := 1e9
	for r in a["pist"]:
		var dx: float = p.x - r["x"]; var dz: float = p.z - r["z"]; var s: float = dx * r["dx"] + dz * r["dz"]; var k: float = absf(-dx * r["dz"] + dz * r["dx"]); var db := absf(wrapf(ucus.bas() - r["bas"], -180, 180)); if s > -80 and s < r["boy"] and k < r["en"] * 0.5 + 6.0 and db < 40.0 and k < m: m = k; en = {"pist": r["ad"], "alan": a["ad"], "kod": a["kod"], "mesafe": s, "merkez": k}
	_inis = {"vs": o.vs, "g": o.g, "hiz": o.hiz * 3.6, "yatis": absf(ucus.yatis()), "pistte": not en.is_empty()}; _inis.merge(en); hud.inis(_inis); gorev.inis(_inis)
func _menu_kam(z_: float) -> Vector3: var a := z_ * 0.021 + 0.55; return Vector3(1150.0 + cos(a) * 2900.0, 470.0 + 90.0 * sin(z_ * 0.05), 1450.0 + sin(a) * 2900.0)
func _process(dt: float) -> void:
	t += dt; if durum == D.YUKLE or durum == D.GECIS: return
	fps_o = lerpf(fps_o, 1.0 / maxf(dt, 0.001), 0.02); _oto(dt); var p: Vector3
	if durum == D.MENU:
		menu_a += dt; p = _menu_kam(menu_a); gok.guncelle(dt, p); _koken(p); var h := Vector3(1500.0, 60.0, 900.0); cam.fov = 58; cam.global_transform = Transform3D(Basis.looking_at(h - p, Vector3.UP), p - dunya.koken)
	else:
		var akt := durum == D.UCUS; var ud := dt if akt else 0.0; if _kaza_t > 0.0: _kaza_t += dt; if _kaza_t > 2.6 and durum == D.UCUS: durum = D.SONUC; ses.dur(); menu.kaza(ucus.kaza)
		gok.guncelle(ud, _kp if _kp != Vector3.ZERO else ucus.konum()); _koken(ucus.konum()); var gp := ucus.konum() - dunya.koken; gorsel.visible = true; gorsel.transform = Transform3D(ucus.b, gp); var rpm := lerpf(ucus.p.rpm0, ucus.p.rpm1, ucus.motor)
		_hzl += ucus.teker_hiz * ud / 0.2 if ucus.yerde else 0.0; gorsel.durum({"flap": ucus.flap, "aileron": ucus.yuz.x, "elevator": ucus.yuz.z, "rudder": ucus.yuz.y, "rpm": rpm if _kaza_t <= 0 else 0.0, "takim": ucus.takim, "teker": fmod(_hzl, TAU), "spoyler": ucus.spoyler, "motor": ucus.motor, "t": t, "gece": gok.gece, "uz": (cam.position - gp).length()}, ud); _kamera(dt, gp); p = cam.position + dunya.koken; if kam_mod == 0: kokpit.guncelle(ucus)
		if akt: gorev.guncelle(dt); if not KaraKutu.sade("ses"): ses.guncelle(self, dt)
		if _kok_say > 0: _kok_say -= 1; if _kok_say == 0: KaraKutu.adim("ucus")
	_kp = p; dunya.gece = gok.gece; dunya.guncelle(p); yapi.guncelle(p); alan.guncelle(); trafik.guncelle(dt if durum != D.DURAK else 0.0, p); bulut.guncelle(dt if durum != D.DURAK else 0.0, p); var ic := kam_mod == 0 and durum != D.MENU
	RenderingServer.global_shader_parameter_set("g_view", Vector4(2.0 * tan(deg_to_rad(cam.fov * 0.5)) / maxf(get_viewport().get_visible_rect().size.y * _olc, 1.0), 1.0 if ic else 0.0, 0, 0))
	if hud.visible: hud.queue_redraw()
	var fg := 0.0
	if durum != D.MENU and gorsel and gorsel.mt.has("far") and (not ucus.p.takim or ucus.takim > 0.5): fg = gok.gece * gorsel.mt.far[1]; var fp: Vector3 = gorsel.transform * gorsel.mt.far[0]; RenderingServer.global_shader_parameter_set("g_far", Vector4(fp.x, fp.y, fp.z, fg)); RenderingServer.global_shader_parameter_set("g_fary", (ucus.b * Vector3(0, -0.10, -1)).normalized())
	if fg <= 0.0: RenderingServer.global_shader_parameter_set("g_far", Vector4.ZERO)
func _koken(p: Vector3) -> void: if absf(p.x - dunya.koken.x) > 1500.0 or absf(p.z - dunya.koken.z) > 1500.0: var e := dunya.koken; dunya.koken_kaydir(Vector3(roundf(p.x), 0, roundf(p.z))); var f := e - dunya.koken; cam.position += f; bulut.kaydir(f)
func kam_ayarla(m: int) -> void:
	if m == 0 and KaraKutu.sade("kokpit"): m = 1
	if m == 0 and durum != D.GECIS and not _kokpit_oldu: _kokpit_oldu = true; KaraKutu.adim("kokpit"); _kok_say = 6
	kam_mod = m; var ic := m == 0; gorsel.ic_gorunum(ic); kokpit.visible = ic; cam.near = 1.0; Ayar.koy("kam", m); kam_yon = Vector2.ZERO; bas_yon = Vector2.ZERO; ses.ic(ic)
	if m == 4: _kule()
func _kule() -> void: var y := ucus.v.normalized() if ucus.v.length() > 5 else -ucus.b.z; var n := Vector3(-y.z, 0, y.x).normalized(); var q: Vector3 = ucus.konum() + y * maxf(ucus.v.length() * 4.5, 60.0) + n * (26.0 + ucus.p.b * 1.6) * (1 if randf() > 0.5 else -1); q.y = maxf(q.y - 3.0 + randf() * 14.0, dunya.zemin_y(q.x, q.z) + 2.5 + dunya.bina_y(q.x, q.z)); _kulep = q
func _kamera(dt: float, gp: Vector3) -> void:
	var b := ucus.b; var L: float = {"marti": 9.6, "bogazici": 42.0, "poyraz": 13.5}[ucak_ad] * kam_uz; _sars = maxf(_sars - dt * 1.6, 0.0); var tit := (_sars * 0.5 + clampf(ucus.turb * 0.012, 0, 0.03) + (0.012 if ucus.yerde and ucus.teker_hiz > 8 else 0.0)); var s := Vector3(sin(t * 47.0), sin(t * 61.0 + 1.0), sin(t * 53.0 + 2.0)) * tit
	match kam_mod:
		0:
			var g: Vector3 = gorsel.mt.goz; bas_yon = bas_yon.lerp(kam_yon, 1.0 - exp(-dt * 10.0)); var gc := clampf((ucus.gy - 1.0) * 0.012, -0.03, 0.05); var bb := b * Basis(Vector3.UP, -bas_yon.x) * Basis(Vector3.RIGHT, -bas_yon.y - deg_to_rad(gorsel.mt.get("bakis", 5.0))); var yan := sin(bas_yon.x) * 0.10; cam.transform = Transform3D(bb, gp + b * (g + Vector3(yan, -gc, 0)) + s * 0.05); cam.fov = lerpf(cam.fov, Ayar.al("fov", 70.0), 0.2)
		1:
			var ib := Basis.looking_at(Vector3(-b.z.x, -b.z.y * 0.75, -b.z.z).normalized() if absf(b.z.y) < 0.97 else -b.z, Vector3.UP.lerp(b.y, 0.22).normalized()); _kb = _kb.slerp(ib, 1.0 - exp(-dt * (3.4 if L < 20 else 2.2))).orthonormalized(); var o := _kb * Basis(Vector3.UP, -kam_yon.x) * Basis(Vector3.RIGHT, -kam_yon.y); var hd := gp + Vector3(0, L * 0.085, 0); var kp := hd + o * Vector3(0, L * 0.20, L); kp = _yuk(kp); cam.transform = Transform3D(Basis.looking_at(hd + _kb * Vector3(0, L * 0.05, -L * 0.6) - kp, o.y), kp + s * 0.3); cam.fov = lerpf(cam.fov, 58.0 + clampf(ucus.tas * 0.035, 0, 12), 0.05)
			if kam_yon.length() > 0.02 and not hud.bakiyor: kam_yon = kam_yon.lerp(Vector2.ZERO, 1.0 - exp(-dt * 1.2))
		2: var o := Basis(Vector3.UP, -kam_yon.x + 0.5) * Basis(Vector3.RIGHT, -kam_yon.y - 0.18); var kp := _yuk(gp + o * Vector3(0, 0, L * 1.05)); cam.transform = Transform3D(Basis.looking_at(gp - kp, Vector3.UP), kp); cam.fov = lerpf(cam.fov, 55.0, 0.1)
		3: var w: Vector3 = gorsel.mt.get("kanatkam", Vector3(4.9, 1.75, 1.9)); var kp := gp + b * w; cam.transform = Transform3D(b * Basis(Vector3.UP, deg_to_rad(38.0) - kam_yon.x) * Basis(Vector3.RIGHT, -0.10 - kam_yon.y), kp + s * 0.1); cam.fov = lerpf(cam.fov, 72.0, 0.1)
		4:
			var kp := _kulep - dunya.koken; var u := gp - kp; if u.length() > maxf(420.0, ucus.v.length() * 6.5): _kule(); kp = _kulep - dunya.koken; u = gp - kp
			cam.transform = Transform3D(Basis.looking_at(u, Vector3.UP), kp); cam.fov = clampf(rad_to_deg(2.0 * atan(L * 1.1 / maxf(u.length(), 1.0))), 7.0, 58.0)
func _yuk(p: Vector3) -> Vector3: var w := p + dunya.koken; var g := dunya.zemin_y(w.x, w.z) + 1.6; p.y = maxf(p.y, g); return p
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_PAUSED: KaraKutu.ara(true)
	elif n == NOTIFICATION_APPLICATION_RESUMED and (durum == D.UCUS or durum == D.DURAK or durum == D.GECIS): KaraKutu.ara(false)
	match n:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if durum == D.UCUS: duraklat()
			elif durum == D.DURAK and menu.ekran == "durak": surdur()
			else: menu.geri_tusu()
		NOTIFICATION_APPLICATION_PAUSED: if durum == D.UCUS: duraklat()
		NOTIFICATION_APPLICATION_FOCUS_OUT: if durum == D.UCUS and OS.has_feature("mobile"): duraklat()
