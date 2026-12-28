class_name Gorev
extends Node3D
## Görevler: halka turları, inişler, eğitim, gezi
var oyun: Oyun; var ad := ""; var g := {}; var i := 0; var sure := 0.0; var halkalar := []; var bitti := false; var kacan := 0; var _on := Vector3.ZERO; var adim := 0; var _dur := 0.0; var toplam := 0; var mal: StandardMaterial3D; var mal2: StandardMaterial3D; var _bek := 0.0; var _kon := {}; var _tut := 0.0
const BOGAZ := [[-260, 2937], [97, 1339], [1455, 318], [2884, -622], [3717, -1750], [4222, -3088], [4836, -4340], [5174, -5701], [5475, -7468], [6675, -8885], [6049, -10515], [5347, -12194], [5697, -13983], [6855, -15424], [8187, -16712], [9417, -18092], [10044, -19029], [10250, -20117]]
const LISTE := [
	{"id": "okul", "ad": "Uçuş okulu", "oz": "Hocanla ilk uçuşun: kalkış, düz uçuş, dönüş ve iniş.", "ucak": "marti", "yer": 2, "saat": 9.5, "hava": "Açık", "tur": "okul", "kart": "okul"},
	{"id": "bogaz", "ad": "Boğaz turu", "oz": "Kız Kulesi'nden Karadeniz'e, üç köprünün üstünden 18 halka.", "ucak": "marti", "yer": 4, "saat": 17.6, "hava": "Parçalı bulutlu", "tur": "halka", "konum": [-900.0, 5200.0, 16.0, 300.0, 56.0], "sure": 740.0, "yuk": 190.0, "r": 85.0, "kart": "bogaz"},
	{"id": "gezi", "ad": "Yarımada gezisi", "oz": "Sekiz simge yapıyı havadan ziyaret et.", "ucak": "marti", "yer": 4, "saat": 10.2, "hava": "Açık", "tur": "gezi", "konum": [-3200.0, 7200.0, 15.0, 380.0, 54.0], "sure": 600.0, "kart": "gezi"},
	{"id": "saw", "ad": "İlk iniş", "oz": "Martı ile Sabiha Gökçen'de geniş piste süzül.", "ucak": "marti", "yer": 6, "saat": 11.0, "hava": "Açık", "tur": "inis", "kart": "saw"},
	{"id": "hezarfen", "ad": "Kısa pist", "oz": "Hezarfen'in 600 metrelik pistine sığ.", "ucak": "marti", "yer": 3, "saat": 16.0, "hava": "Parçalı bulutlu", "tur": "inis", "pist": ["LTBW", "05"], "uz": 5200.0, "kart": "hezarfen"},
	{"id": "motor", "ad": "Motor sustu", "oz": "Marmara üzerinde motorun durdu. Atatürk'e süzül.", "ucak": "marti", "yer": 4, "saat": 14.0, "hava": "Açık", "tur": "inis", "pist": ["LTBA", "05"], "konum": [-20600.0, 14100.0, 40.0, 1000.0, 42.0], "motorsuz": true, "kart": "motor"},
	{"id": "ist", "ad": "İstanbul Havalimanı", "oz": "Yolcu jetiyle ILS yaklaşması, pist 17L.", "ucak": "bogazici", "yer": 5, "saat": 9.0, "hava": "Parçalı bulutlu", "tur": "inis", "kart": "ist"},
	{"id": "gece", "ad": "Gece yaklaşması", "oz": "Şehir ışıkları altında Sabiha Gökçen'e in.", "ucak": "bogazici", "yer": 6, "saat": 22.0, "hava": "Açık", "tur": "inis", "kart": "gece"},
	{"id": "sis", "ad": "Siste iniş", "oz": "Pisti son anda göreceksin: ILS'e güven.", "ucak": "bogazici", "yer": 5, "saat": 7.6, "hava": "Sisli", "tur": "inis", "kart": "sis"},
	{"id": "lodos", "ad": "Lodos", "oz": "Şiddetli yan rüzgârda Atatürk'e in.", "ucak": "bogazici", "yer": 2, "saat": 15.5, "hava": "Lodos", "tur": "inis", "pist": ["LTBA", "23"], "uz": 10500.0, "ryon": 190.0, "kart": "lodos"},
	{"id": "kopru", "ad": "Köprü altı", "oz": "Poyraz ile üç köprünün altından zamana karşı.", "ucak": "poyraz", "yer": 4, "saat": 8.2, "hava": "Açık", "tur": "halka", "konum": [-1300.0, 6000.0, 19.0, 160.0, 125.0], "sure": 330.0, "yuk": 72.0, "r": 50.0, "alt": [3, 7, 15], "kart": "kopru"},
	{"id": "alcak", "ad": "Alçaktan kuzeye", "oz": "Belgrad Ormanı ve Terkos üzerinde ağaç boyu yarış.", "ucak": "poyraz", "yer": 4, "saat": 18.7, "hava": "Parçalı bulutlu", "tur": "halka", "konum": [-900.0, -6500.0, 330.0, 330.0, 160.0], "sure": 400.0, "yuk": 75.0, "r": 70.0, "yol": [[-2600, -9800], [-4300, -12400], [-4100, -15300], [-6300, -17400], [-9100, -18600], [-10800, -21300], [-9600, -24200], [-12600, -26900], [-16800, -29900], [-21800, -32300], [-27200, -32100], [-31300, -30300], [-35300, -31600]], "kart": "alcak"}]
const GEZI := [["Kız Kulesi", 344.0, 2096.7, 40.0, "Salacak açığındaki küçük adada. Bugünkü kule 1763'te yeniden yapıldı."], ["Ayasofya", -1691.5, 3496.8, 70.0, "537'de tamamlandı; kubbesi yerden yaklaşık 55 metre yüksekte."], ["Sultanahmet Camii", -1944.0, 3860.0, 70.0, "1609-1616 arasında yapıldı. Altı minareli."], ["Süleymaniye Camii", -3025.0, 2657.0, 80.0, "Mimar Sinan'ın eseri, 1557'de bitti."], ["Galata Kulesi", -2168.6, 1595.0, 80.0, "1348'de Cenevizliler yaptı. Hezarfen Ahmed Çelebi'nin buradan uçtuğu anlatılır."], ["Ortaköy Camii", 2255.0, -810.0, 40.0, "Büyük Mecidiye Camii, 1850'lerde Boğaz kıyısına yapıldı."], ["Rumeli Hisarı", 4706.0, -4975.0, 60.0, "1452'de, Boğaz'ın en dar yerinde, yaklaşık dört ayda yapıldı."], ["Çamlıca Kulesi", 5513.0, 2622.0, 380.0, "369 metrelik gövdesiyle şehrin en yüksek yapısı. 2021'de açıldı."]]
static func bul(k: String) -> Dictionary:
	for q in LISTE: if q.id == k: return q
	return {}
static func yildiz(k: String) -> int: return int(Ayar.al("y_" + k, 0))
func _malz() -> void:
	if mal: return
	mal = StandardMaterial3D.new(); mal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mal.albedo_color = Color(1.0, 0.72, 0.20); mal.disable_receive_shadows = true; mal2 = mal.duplicate(); mal2.albedo_color = Color(0.25, 0.85, 0.85, 0.55); mal2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
func hazirla(s: Dictionary) -> Dictionary: ## görev tanımından uçuş ayarı
	var r := {"ucak": s.ucak, "yer": s.yer, "saat": s.saat, "hava": s.hava, "ryon": s.get("ryon", 28.0)}; if s.has("konum"): r["konum"] = s.konum
	if s.has("pist") and s.has("uz"):
		var p := oyun.alan.pist(s.pist[0], s.pist[1]); var u: float = s.uz; r["konum"] = [p["x"] - p["dx"] * u, p["z"] - p["dz"] * u, rad_to_deg(atan2(p["dx"], -p["dz"])), p["y"] + (u + 300.0) * tan(deg_to_rad(3.0)), Ucus.TIP[s.ucak].vapp * 1.22]
	return r
func baslat(k: String) -> void:
	bitir(); ad = k; g = bul(k); i = 0; sure = 0.0; bitti = false; kacan = 0; adim = 0; _dur = 0.0; _bek = 0.0; _kon = {}; _tut = 0.0; var u := oyun.ucus; _on = u.konum()
	if g.is_empty(): return
	if g.has("pist"): oyun.pilot.ils = oyun.alan.pist(g.pist[0], g.pist[1])
	if g.has("uz"): u.flap_h = 0.5; u.flap = 0.5; u.takim_h = 1.0; u.takim = 1.0
	if g.get("motorsuz", false): u.yakit = 0.0; u.motor = 0.0; u.gaz = 0.0
	if g.tur == "halka":
		_malz(); var y: Array = g.get("yol", BOGAZ); toplam = y.size()
		for n in y.size():
			var p := Vector3(y[n][0], 0, y[n][1]); p.y = maxf(oyun.dunya.zemin_y(p.x, p.z), 0.0) + g.yuk; var hr: float = g.r
			if n in g.get("alt", []): p.y = 34.0; hr = 29.0
			var a := Vector3(y[maxi(n - 1, 0)][0], 0, y[maxi(n - 1, 0)][1]); var b := Vector3(y[mini(n + 1, y.size() - 1)][0], 0, y[mini(n + 1, y.size() - 1)][1]); var t := TorusMesh.new(); t.inner_radius = hr - 4.5; t.outer_radius = hr + 1.0; t.rings = 48; t.ring_segments = 8; var m := MeshInstance3D.new(); m.mesh = t; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.material_override = mal2; add_child(m); var yon := (b - a).normalized(); halkalar.append({"m": m, "p": p, "y": yon, "r": hr}); m.basis = Basis.looking_at(yon, Vector3.UP) * Basis(Vector3.RIGHT, PI * 0.5)
		halkalar[0].m.material_override = mal
	elif g.tur == "gezi": toplam = GEZI.size()
	oyun.hud.mesaj(g.ad, 3.0); _yazi()
func bitir() -> void:
	for h in halkalar: h.m.queue_free()
	halkalar.clear(); ad = ""; g = {}; oyun.hud.hedef = null; oyun.hud.gorev_yazi = ""; oyun.hud.gorev_alt = ""
func _yazi() -> void:
	var h := oyun.hud
	match g.get("tur", ""):
		"halka": h.gorev_yazi = "Halka %d / %d" % [mini(i + 1, toplam), toplam]; h.gorev_alt = "Kalan süre  %s" % _sn(maxf(g.sure - sure, 0)); h.hedef = halkalar[i].p if i < toplam else null; h.hedef_ad = ""
		"gezi": h.gorev_yazi = "%s  ·  %d / %d" % [GEZI[i][0], i + 1, toplam] if i < toplam else ""; h.gorev_alt = "Yapının 450 metre yakınından geç"; h.hedef = Vector3(GEZI[i][1], oyun.dunya.zemin_y(GEZI[i][1], GEZI[i][2]) + GEZI[i][3], GEZI[i][2]) if i < toplam else null; h.hedef_ad = GEZI[i][0] if i < toplam else ""
		"inis": 
			var p: Dictionary = oyun.pilot.ils; h.gorev_yazi = "%s pistine in" % p.get("ad", "") if oyun.ucus.yerde == false else "Frenle ve dur"; h.gorev_alt = "" if not g.get("motorsuz", false) else "Motor çalışmıyor: hızı 120-135 km/s'te tut"
			h.hedef = Vector3(p["x"] + p["dx"] * 300.0, p["y"], p["z"] + p["dz"] * 300.0) if not p.is_empty() and not oyun.ucus.yerde else null; h.hedef_ad = ""
static func _sn(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]
func guncelle(dt: float) -> void:
	if g.is_empty() or bitti: return
	sure += dt; var u := oyun.ucus; var p := u.konum()
	match g.tur:
		"halka":
			for n in halkalar.size(): halkalar[n].m.position = halkalar[n].p - oyun.dunya.koken; halkalar[n].m.visible = n >= i and n < i + 4
			if i < toplam:
				var h = halkalar[i]; var a: float = (_on - h.p).dot(h.y); var b: float = (p - h.p).dot(h.y)
				if a < 0.0 and b >= 0.0:
					var k: Vector3 = _on.lerp(p, -a / maxf(b - a, 1e-4)); var d: float = (k - h.p).length()
					if d < 900.0:
						if d < h.r + 3.0: oyun.ses.cal("halka")
						else: kacan += 1; oyun.hud.mesaj("Halkayı kaçırdın  (+8 sn)", 1.6); oyun.ses.cal("olumsuz"); sure += 8.0
						i += 1; if i < toplam: halkalar[i].m.material_override = mal
				if i >= toplam: _bit(true)
				elif sure > g.sure: _bit(false, "Süre doldu")
		"gezi":
			if _bek > 0: _bek -= dt
			if i < toplam:
				var q: Array = GEZI[i]; if Vector2(p.x - q[1], p.z - q[2]).length() < 450.0 and u.y < 900.0:
					oyun.ses.cal("halka"); oyun.hud.mesaj(q[4], 6.5); i += 1; if i >= toplam: _bit(true)
		"inis":
			if u.yerde and u.teker_hiz < 3.0 and not _kon.is_empty():
				_dur += dt
				if _dur > 0.7: _bit(true)
			elif u.yerde and u.teker_hiz < 1.0 and _kon.is_empty(): _bit(false, "Pist dışına indin")
			elif g.get("motorsuz", false) and u.yerde and u.teker_hiz < 3.0: _bit(not _kon.is_empty(), "Pist dışına indin")
		"okul": _okul(dt)
	_on = p; if not bitti: _yazi()
func inis(d: Dictionary) -> void:
	if g.is_empty() or bitti: return
	if d.get("pistte", false) and (not g.has("pist") or d.kod == g.pist[0]): _kon = d
static func inis_puani(d: Dictionary, jet: bool) -> int:
	if not d.get("pistte", false): return 0
	var s := 100.0; s -= clampf((d.vs - (1.5 if jet else 0.9)) * 17.0, 0, 48); s -= clampf((d.merkez - 1.5) * 2.4, 0, 26); s -= clampf(absf(d.mesafe - (420.0 if jet else 230.0)) - (170.0 if jet else 130.0), 0, 900) * 0.035; s -= clampf((d.yatis - 2.0) * 3.0, 0, 15); return int(clampf(s, 1, 100))
func _bit(ok: bool, neden := "") -> void:
	bitti = true; oyun.hud.hedef = null; oyun.hud.gorev_yazi = ""; var y := 0; var pu := 0; var sat := []
	if ok:
		match g.tur:
			"halka": var kal: float = (g.sure - sure) / g.sure; pu = int(clampf(70.0 + kal * 110.0 - kacan * 7.0, 5, 100)); sat = [["Süre", _sn(sure)], ["Kaçan halka", str(kacan)]]
			"gezi": pu = int(clampf(115.0 - sure / g.sure * 45.0, 40, 100)); sat = [["Ziyaret edilen yapı", str(toplam)], ["Süre", _sn(sure)]]
			"inis": pu = inis_puani(_kon, oyun.ucus.p.jet); sat = [["Dikey hız", "%.1f m/s" % _kon.vs], ["Eksenden sapma", "%.1f m" % _kon.merkez], ["Eşikten sonra", "%d m" % int(_kon.mesafe)], ["Teker hızı", "%d km/s" % int(_kon.hiz)]]
			"okul": pu = maxi(inis_puani(_kon, false), 60); sat = [["Dikey hız", "%.1f m/s" % _kon.get("vs", 0.0)], ["Uçuş süresi", _sn(sure)]]
		y = 3 if pu >= 85 else (2 if pu >= 65 else 1); if y > yildiz(ad): Ayar.koy("y_" + ad, y)
		if pu > int(Ayar.al("p_" + ad, 0)): Ayar.koy("p_" + ad, pu)
	oyun.ses.cal("basari" if ok else "olumsuz"); var kn := ad
	if g.tur == "okul": oyun.ses.konus("hoca_iyi" if ok and _kon.get("vs", 9.0) < 2.4 else "hoca_eh", true)
	await get_tree().create_timer(1.6 if ok else 0.8).timeout
	if ad == kn and oyun.durum == Oyun.D.UCUS: oyun.durum = Oyun.D.SONUC; oyun.ses.sus(true, false); oyun.menu.sonuc(g.ad, ok, neden, pu, y, sat)
# ------------------------------------------------ uçuş okulu
const DERS := [
	["Hoş geldin! Ben uçuş öğretmenin Murat.", "Sol daire kumanda. Sağdaki kol gaz.", "hoca1"],
	["Gaz kolunu sonuna kadar it.", "Uçak pist üzerinde hızlanacak.", "hoca2"],
	["Hız 100'ü geçince çubuğu hafifçe geri çek.", "Burun kalkınca uçak kendiliğinden havalanır.", "hoca3"],
	["Tırmanmaya devam: 250 metreye çık.", "Burnu ufkun biraz üstünde tut.", "hoca4"],
	["Çubuğu bırak: uçak düz uçar.", "Gazı yaklaşık yüzde 65'e çek.", "hoca5"],
	["Sola yat ve başı 330 derece yap.", "Çubuğu sola yatır, istediğin yöne gelince bırak.", "hoca6"],
	["Harika! Şimdi otopilotu dene.", "Sağ üstteki OTO PİLOT düğmesine bas.", "hoca7"],
	["Son adım: iniş. Seni yaklaşmaya alıyorum.", "Pist tam önünde. Gazı yüzde 30'a al, flap aç.", "hoca8"],
	["Beyaz pist çizgilerine doğru süzül.", "Hız 125-140 km/s. Artı işaretini ortada tut.", "hoca9"],
	["Tekerler değmek üzere: gazı kes, burnu hafif kaldır.", "Yere değince FREN düğmesine basılı tut.", "hoca10"]]
func _okul(dt: float) -> void:
	var u := oyun.ucus; var h := oyun.hud; _dur += dt; if _dur <= dt * 1.5: oyun.ses.konus(DERS[adim][2], true)
	h.gorev_yazi = DERS[adim][0]; h.gorev_alt = DERS[adim][1]; var gec := false
	match adim:
		0: gec = _dur > 6.0
		1: gec = u.gaz > 0.92
		2: gec = not u.yerde and u.hava_yuk > 12.0
		3: gec = u.hava_yuk > 230.0
		4: _tut = _tut + dt if absf(u.yatis()) < 5.0 and u.gaz < 0.80 else 0.0; gec = _tut > 4.0
		5: gec = absf(wrapf(u.bas() - 330.0, -180, 180)) < 14.0
		6: _tut = _tut + dt if oyun.pilot.op else 0.0; gec = _tut > 5.0
		7: gec = _dur > 5.5
		8: gec = u.hava_yuk < 16.0
		9:
			if u.yerde and u.teker_hiz < 4.0: _bit(not _kon.is_empty(), "Pist dışına indin"); return
	if adim >= 8 and u.yerde and u.teker_hiz < 1.0 and _kon.is_empty(): _bit(false, "Pist dışına indin"); return
	if gec and adim < DERS.size() - 1:
		adim += 1; _dur = 0.0; _tut = 0.0; oyun.ses.cal("halka")
		if adim == 8:
			oyun.isinla(func():
				var p := oyun.alan.pist("LTBA", "05"); var uz := 3400.0; oyun.pilot.sifirla(); oyun.pilot.ils = p
				u.yerlestir(p["x"] - p["dx"] * uz, p["z"] - p["dz"] * uz, rad_to_deg(atan2(p["dx"], -p["dz"])), p["y"] + (uz + 300.0) * tan(deg_to_rad(3.0)), u.p.vapp * 1.15, 0.0); u.gaz = 0.32; u.motor = 0.32; u.flap_h = 0.66; u.flap = 0.66)
