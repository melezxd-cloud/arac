class_name Menu
extends Control
## Menüler: açılış, uçuş kartı, görevler, ayarlar, harita paketi, künye, sonuç
var oyun: Oyun; var kok: Control; var ekran := ""; var _yuk: Control; var _yb: ColorRect; var _ym: Label; var _yo: Label; var s := {"ucak": "marti", "yer": 4, "saat": 10.0, "hava": "Parçalı bulutlu"}; var paketci: Paketci; var _pk := {}
const UCAKLAR := ["marti", "bogazici", "poyraz"]
const IPUCU := ["Kolay modda çubuğu bırakınca uçak kendini düzler.", "Pistin yanındaki dört ışık: iki beyaz iki kırmızı görüyorsan süzülüşün doğru.", "Otopilotta ILS'e bas: uçak pisti kendisi yakalar.", "Boğaz'ı kuzeye izlersen önce 15 Temmuz, sonra Fatih, en son Yavuz Sultan Selim Köprüsü gelir.", "Haritaya dokunursan büyür.", "Ekranın boş yerini sürükleyerek etrafına bakabilirsin.", "Lodosta burnunu rüzgâra çevir, teker değmeden hemen önce düzelt."]
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; kok = Control.new(); kok.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kok.mouse_filter = MOUSE_FILTER_IGNORE; add_child(kok); paketci = Paketci.new(); add_child(paketci); paketci.bitti_paket.connect(func(y): if oyun.dunya: oyun.dunya.hd_ekle(y))
	for k in ["ucak", "yer", "saat", "hava"]: s[k] = Ayar.al("son_" + k, s[k])
	s.yer = int(s.yer)
func geri_tusu() -> void:
	if ekran == "ana": get_tree().quit()
	elif ekran in ["hazirlik", "gorevler", "ayarlar", "paket", "kunye"]: _geri()
	elif ekran == "sonuc": oyun.menuye()
var _don: Callable
func _geri() -> void: if _don.is_valid(): _don.call() 
func _temiz(ad: String) -> Control:
	for c in kok.get_children(): c.queue_free()
	ekran = ad; _pk = {}; visible = true; var k := Control.new(); k.set_anchors_and_offsets_preset(PRESET_FULL_RECT); k.mouse_filter = MOUSE_FILTER_STOP; kok.add_child(k); return k
func gizle() -> void: _temiz(""); visible = false
func _guvenli() -> Vector2:
	if not OS.has_feature("mobile"): return Vector2(0, 0)
	var w := DisplayServer.window_get_size(); var g := DisplayServer.get_display_safe_area(); var k := size.x / maxf(w.x, 1.0); return Vector2(clampf(g.position.x * k, 0, 90), clampf((w.x - g.end.x) * k, 0, 90))
func _kenarli(k: Control, l := 56.0, u := 34.0, r := 56.0, a := 30.0) -> MarginContainer:
	var m := MarginContainer.new(); m.set_anchors_and_offsets_preset(PRESET_FULL_RECT); var g := _guvenli(); m.add_theme_constant_override("margin_left", int(maxf(l, g.x + 24))); m.add_theme_constant_override("margin_top", int(u)); m.add_theme_constant_override("margin_right", int(maxf(r, g.y + 24))); m.add_theme_constant_override("margin_bottom", int(a)); k.add_child(m); return m
func _perde(k: Control, a := 0.80, yatay := false) -> void:
	if not yatay: var c := ColorRect.new(); c.color = Color(Ui.MUREKKEP, a); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; k.add_child(c); return
	var g := Gradient.new(); g.colors = PackedColorArray([Color(Ui.MUREKKEP, a), Color(Ui.MUREKKEP, a * 0.72), Color(Ui.MUREKKEP, 0)]); g.offsets = PackedFloat32Array([0, 0.30, 0.66]); var t := GradientTexture2D.new(); t.gradient = g; var r := TextureRect.new(); r.texture = t; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.set_anchors_and_offsets_preset(PRESET_FULL_RECT); r.mouse_filter = MOUSE_FILTER_IGNORE; k.add_child(r)
static func _res(y: String) -> Texture2D: return load(y) if ResourceLoader.exists(y) else null
func _resim(y: String, enaz: Vector2, ort := true) -> TextureRect:
	var r := TextureRect.new(); r.texture = _res(y); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if ort else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = enaz; r.mouse_filter = MOUSE_FILTER_IGNORE; r.clip_contents = true; return r
func _baslik(v: Container, t: String, geri: Callable) -> void:
	_don = geri; var h := Ui.kutuk(false, 18); var b := Ui.dugme("Geri", geri, "ikincil", 21, Vector2(116, 58)); h.add_child(b); var l := Ui.etiket(t, 40, Ui.KAGIT, Ui.darkal); l.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(l); v.add_child(h)
# ------------------------------------------------ açılış
func yukleme(o: float, m: String) -> void:
	if ekran != "yukleme":
		var k := _temiz("yukleme"); var im := _resim("res://ui/kapak.jpg", Vector2.ZERO); im.set_anchors_and_offsets_preset(PRESET_FULL_RECT); k.add_child(im); if im.texture == null: _perde(k, 1.0)
		var g := Gradient.new(); g.colors = PackedColorArray([Color(Ui.MUREKKEP, 0), Color(Ui.MUREKKEP, 0.92)]); g.offsets = PackedFloat32Array([0.45, 1.0]); var t := GradientTexture2D.new(); t.gradient = g; t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1); var r := TextureRect.new(); r.texture = t; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.set_anchors_and_offsets_preset(PRESET_FULL_RECT); k.add_child(r)
		var mk := _kenarli(k, 64, 40, 64, 44); var v := Ui.kutuk(true, 10); v.alignment = BoxContainer.ALIGNMENT_END; mk.add_child(v); if oyun.durum == Oyun.D.YUKLE: v.add_child(Isim.new()); v.add_child(Ui.bosluk(26))
		v.add_child(Ui.etiket(IPUCU[randi() % IPUCU.size()], 22, Ui.KAGIT, Ui.orta)); v.add_child(Ui.bosluk(4)); var z := ColorRect.new(); z.color = Color(Ui.KAGIT, 0.22); z.custom_minimum_size = Vector2(0, 6); v.add_child(z); _yb = ColorRect.new(); _yb.color = Ui.KEHRIBAR; _yb.size = Vector2(0, 6); z.add_child(_yb); var h := Ui.kutuk(false); _ym = Ui.etiket("", 19, Ui.SOLUK); _ym.size_flags_horizontal = SIZE_EXPAND_FILL; _yo = Ui.etiket("", 19, Ui.SOLUK); h.add_child(_ym); h.add_child(_yo); v.add_child(h); _yuk = z
	_yb.size = Vector2(_yuk.size.x * clampf(o, 0, 1), 6); _ym.text = m; _yo.text = "%%%d" % int(o * 100)
## Yazı amblemi: iki satır ad ve uçuş izi
class Isim extends Control:
	var olc := 1.0
	func _init(o := 1.0) -> void: olc = o; custom_minimum_size = Vector2(560, 186) * o; mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var f := Ui.darkal; var b := int(104 * olc); draw_string(f, Vector2(-3, 80) * olc, "İSTANBUL", HORIZONTAL_ALIGNMENT_LEFT, -1, b, Ui.KAGIT); var w := f.get_string_size("İSTANBUL", 0, -1, b).x; draw_string(f, Vector2(-3, 172) * olc, "SEMALARI", HORIZONTAL_ALIGNMENT_LEFT, -1, b, Ui.KAGIT); var w2 := f.get_string_size("SEMALARI", 0, -1, b).x
		var a := Vector2(w2 + 16 * olc, 168 * olc); var c := Vector2(w2 + 120 * olc, 160 * olc); var e := Vector2(maxf(w, w2) + 128 * olc, 22 * olc); var p := PackedVector2Array()
		for i in 33: var t := i / 32.0; p.append(a.lerp(c, t).lerp(c.lerp(e, t), t))
		draw_polyline(p, Ui.TURKUAZ, 3.5 * olc, true); var d := (e - c).normalized(); var n := Vector2(-d.y, d.x); var u := 19.0 * olc
		draw_colored_polygon([e + d * u * 1.5, e + d * u * 0.6 + n * u * 0.16, e + d * u * 0.15 + n * u * 1.25, e - d * u * 0.25 + n * u * 1.25, e - d * u * 0.05 + n * u * 0.16, e - d * u * 0.95 + n * u * 0.10, e - d * u * 1.25 + n * u * 0.48, e - d * u * 1.45 + n * u * 0.48, e - d * u * 1.35, e - d * u * 1.45 - n * u * 0.48, e - d * u * 1.25 - n * u * 0.48, e - d * u * 0.95 - n * u * 0.10, e - d * u * 0.05 - n * u * 0.16, e - d * u * 0.25 - n * u * 1.25, e + d * u * 0.15 - n * u * 1.25, e + d * u * 0.6 - n * u * 0.16], Ui.KAGIT)
func harita_sor() -> void:
	oyun.ses.muzik(true); var k := _temiz("harita_sor"); _perde(k, 0.55); var v := _orta(k, 640); v.add_child(Ui.etiket("Tam haritayı indirelim mi?", 38, Ui.KAGIT, Ui.darkal)); v.add_child(Ui.etiket("Şehir merkezi uygulamanın içinde hazır. Bütün İstanbul'un ayrıntılı hâli için %s daha inecek. Harita, sen uçarken arkada tamamlanır; yarıda kalırsa kaldığı yerden sürer." % _gb(Paketci.toplam_boy() - Paketci.inmis()), 22, Ui.KAGIT, Ui.orta, true)); v.add_child(Ui.etiket("Wi-Fi ile indirmeni öneririm.", 20, Ui.SOLUK, Ui.orta)); v.add_child(Ui.bosluk(6))
	var h := Ui.kutuk(false, 10); v.add_child(h); var b := Ui.dugme("Şimdi indir", func(): Ayar.koy("harita_soruldu", true); paketci.basla(); ana(), "ana", 25, Vector2(0, 78)); b.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(b); var c := Ui.dugme("Sonra", func(): Ayar.koy("harita_soruldu", true); ana(), "ikincil", 23, Vector2(170, 78)); h.add_child(c)
func _harita_yazi() -> String:
	if Paketci.hepsi_tamam(): return "Harita tamam"
	var o := int((float(paketci.inen) / maxf(Paketci.toplam_boy(), 1.0) if paketci.durum == "iniyor" else Paketci.oran()) * 100.0)
	if paketci.durum == "iniyor": return "Harita iniyor  %%%d" % o
	return "Tam haritayı indir" if o == 0 else "Harita %%%d  ·  sürdür" % o
var _hb: Button
func ana() -> void:
	if not Ayar.al("harita_soruldu", false) and Paketci.liste().size() > 0 and not Paketci.hepsi_tamam(): harita_sor(); return
	oyun.ses.muzik(true); var k := _temiz("ana"); _perde(k, 0.80, true); var m := _kenarli(k, 64, 44, 48, 40); var h := Ui.kutuk(false, 0); m.add_child(h); var v := Ui.kutuk(true, 10); v.custom_minimum_size = Vector2(430, 0); h.add_child(v); v.add_child(Isim.new(0.92)); v.add_child(Ui.etiket("Gerçek harita üzerinde uçuş simülatörü", 22, Ui.SOLUK)); var b0 := Ui.bosluk(10); b0.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(b0)
	var ilk: bool = Gorev.yildiz("okul") == 0 and not Ayar.al("uctu", false)
	var a := Ui.dugme("Uçuşa başla", hazirlik, "ana", 30, Vector2(330, 84)); a.size_flags_horizontal = SIZE_SHRINK_BEGIN
	if ilk: var o := Ui.dugme("Uçuş okulu ile başla", func(): _gorev_baslat("okul"), "ana", 30, Vector2(330, 84)); o.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(o); a = Ui.dugme("Serbest uçuş", hazirlik, "ikincil", 25, Vector2(330, 68)); a.size_flags_horizontal = SIZE_SHRINK_BEGIN
	v.add_child(a); var g := Ui.kutuk(false, 10); v.add_child(g)
	g.add_child(Ui.dugme("Görevler", gorevler, "ikincil", 23, Vector2(160, 66))); g.add_child(Ui.dugme("Ayarlar", func(): ayarlar(ana), "ikincil", 23, Vector2(160, 66)))
	var g2 := Ui.kutuk(false, 10); v.add_child(g2)
	if Paketci.liste().size() > 0: _hb = Ui.dugme(_harita_yazi(), paket, "ikincil", 21, Vector2(230, 66)); g2.add_child(_hb)
	g2.add_child(Ui.dugme("Künye", kunye, "ikincil", 21, Vector2(90, 66)))
# ------------------------------------------------ uçuş kartı
var _hy: HaritaSec; var _uy: Label; var _sy: Label; var _ub: Label
func hazirlik() -> void:
	var k := _temiz("hazirlik"); _perde(k, 0.88); var m := _kenarli(k, 40, 24, 40, 22); var v := Ui.kutuk(true, 14); m.add_child(v); _baslik(v, "Uçuş kartı", ana); var h := Ui.kutuk(false, 20); h.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(h)
	var c1 := Ui.kutuk(true, 10); c1.size_flags_horizontal = SIZE_EXPAND_FILL; c1.size_flags_stretch_ratio = 0.92; h.add_child(c1); c1.add_child(Ui.etiket("Uçak", 20, Ui.SOLUK, Ui.yari)); var bg := ButtonGroup.new()
	for u in UCAKLAR:
		var t: Dictionary = Ucus.TIP[u]; var b := Ui.secenek("", bg, s.ucak == u, func(): s.ucak = u; _kart_yaz(), 20, Vector2(0, 100)); b.size_flags_vertical = SIZE_EXPAND_FILL; c1.add_child(b); var im := _resim("res://ui/ucak_%s.webp" % u, Vector2.ZERO, false); im.set_anchors_and_offsets_preset(PRESET_FULL_RECT); im.offset_left = 172; im.offset_right = -8; im.offset_top = 22; im.offset_bottom = -4; b.add_child(im); var y := Ui.etiket(t.ad, 25, Ui.KAGIT, Ui.kal); y.position = Vector2(18, 12); b.add_child(y); var y2 := Ui.etiket(t.tur, 17, Ui.SOLUK, Ui.orta); y2.position = Vector2(18, 43); b.add_child(y2); var y3 := Ui.etiket("%d km/s  ·  %s" % [int(roundf(t.hizm * 3.6 / 10.0) * 10), "kolay" if u == "marti" else ("orta" if u == "bogazici" else "usta işi")], 16, Ui.SOLUK, Ui.orta); y3.anchor_top = 1.0; y3.anchor_bottom = 1.0; y3.offset_left = 18; y3.offset_top = -34; y3.offset_bottom = -10; b.add_child(y3)
		var rn := func(v_): y.add_theme_color_override("font_color", Ui.MUREKKEP if v_ else Ui.KAGIT); y2.add_theme_color_override("font_color", Color(Ui.MUREKKEP, 0.75) if v_ else Ui.SOLUK); y3.add_theme_color_override("font_color", Color(Ui.MUREKKEP, 0.75) if v_ else Ui.SOLUK)
		b.toggled.connect(rn); rn.call(s.ucak == u)
	var c2 := Ui.kutuk(true, 10); c2.size_flags_horizontal = SIZE_EXPAND_FILL; c2.size_flags_stretch_ratio = 1.12; h.add_child(c2); c2.add_child(Ui.etiket("Başlangıç", 20, Ui.SOLUK, Ui.yari)); _hy = HaritaSec.new(); _hy.menu = self; _hy.size_flags_vertical = SIZE_EXPAND_FILL; c2.add_child(_hy); _uy = Ui.etiket("", 23, Ui.KAGIT, Ui.yari); c2.add_child(_uy)
	var c3 := Ui.kutuk(true, 8); c3.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(c3); var sh := Ui.kutuk(false); var se := Ui.etiket("Saat", 20, Ui.SOLUK, Ui.yari); se.size_flags_horizontal = SIZE_EXPAND_FILL; sh.add_child(se); _sy = Ui.etiket("", 24, Ui.KEHRIBAR, Ui.sayi); sh.add_child(_sy); c3.add_child(sh); c3.add_child(Ui.kaydirici(0, 23.75, s.saat, 0.25, func(v_): s.saat = v_; _kart_yaz()))
	c3.add_child(Ui.etiket("Hava", 20, Ui.SOLUK, Ui.yari)); var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 8); c3.add_child(gr); var hg := ButtonGroup.new()
	for q in Gokyuzu.HAVA: var b := Ui.secenek(q, hg, s.hava == q, func(): s.hava = q; _kart_yaz(), 19, Vector2(0, 54)); b.size_flags_horizontal = SIZE_EXPAND_FILL; gr.add_child(b)
	c3.add_child(Ui.etiket("Kumanda", 20, Ui.SOLUK, Ui.yari)); var kh := Ui.kutuk(false, 8); c3.add_child(kh); var kg := ButtonGroup.new()
	for q in [["Kolay", true], ["Gerçekçi", false]]: var b := Ui.secenek(q[0], kg, bool(Ayar.al("kolay", true)) == q[1], func(): Ayar.koy("kolay", q[1]), 19, Vector2(0, 54)); b.size_flags_horizontal = SIZE_EXPAND_FILL; kh.add_child(b)
	var sp := Ui.bosluk(2); sp.size_flags_vertical = SIZE_EXPAND_FILL; c3.add_child(sp); c3.add_child(Ui.dugme("Uç", func(): _uc(), "ana", 32, Vector2(0, 84))); _kart_yaz()
func _kart_yaz() -> void:
	if ekran != "hazirlik": return
	_sy.text = Ui.saat_yaz(s.saat); _uy.text = Oyun.YERLER[s.yer][0]; _hy.queue_redraw(); for q in ["ucak", "yer", "saat", "hava"]: Ayar.koy("son_" + q, s[q])
func _uc() -> void: Ayar.koy("uctu", true); oyun.basla(s.duplicate(), "")
## Dokunulabilir başlangıç haritası
class HaritaSec extends Control:
	var menu: Menu; var t: Texture2D = load("res://tex/harita.png"); const NK := {0: Vector2(-22200, -26200), 1: Vector2(26600, 16000), 2: Vector2(-14800, 7500), 3: Vector2(-38000, -7100), 4: Vector2(-150, 4900), 5: Vector2(-22900, -37000), 6: Vector2(12500, 23800), 7: Vector2(4200, 14500)}
	func _ready() -> void: custom_minimum_size = Vector2(300, 300); clip_contents = true
	func _p(w: Vector2) -> Vector2: var k := _k(); return size * 0.5 + (w - Vector2(-5500, -7500)) * k
	func _k() -> float: return maxf(size.x / 78000.0, size.y / 66000.0)
	func _draw() -> void:
		var k := _k(); var q := t.get_size().x / 81920.0; var src := Rect2((Vector2(-5500, -7500) + Vector2(40960, 40960) - size * 0.5 / k) * q, size / k * q); var ic := src.intersection(Rect2(Vector2.ZERO, t.get_size())); var o := size / src.size; draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.24, 0.36)); draw_texture_rect_region(t, Rect2((ic.position - src.position) * o, ic.size * o), ic, Color(0.92, 0.94, 0.96)); draw_rect(Rect2(Vector2.ZERO, size), Color(Ui.KAGIT, 0.35), false, 2)
		for i in NK:
			var c := _p(NK[i]); var se: bool = menu.s.yer == i; var ad: String = {0: "İstanbul Hvl.", 1: "Sabiha G.", 2: "Atatürk", 3: "Hezarfen", 4: "Boğaz", 5: "Yaklaşma", 6: "Yaklaşma", 7: "Adalar"}[i]; var hv: bool = i in [4, 5, 6, 7]; var rk := Ui.KEHRIBAR if se else Ui.KAGIT; draw_circle(c, 17 if se else 12, Color(Ui.MUREKKEP, 0.85)); draw_arc(c, 17 if se else 12, 0, TAU, 32, rk, 2.5, true)
			if hv: draw_colored_polygon([c + Vector2(0, -7), c + Vector2(6, 6), c + Vector2(0, 2.5), c + Vector2(-6, 6)], rk)
			else: draw_line(c + Vector2(-5, 6), c + Vector2(5, -6), rk, 4, true)
			var f := Ui.yari; var w := f.get_string_size(ad, 0, -1, 17).x; var tp := c + Vector2(-w * 0.5, 35); tp.x = clampf(tp.x, 4, size.x - w - 4); if tp.y > size.y - 4: tp.y = c.y - 22
			draw_string_outline(f, tp, ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, Color(Ui.MUREKKEP, 0.85)); draw_string(f, tp, ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, rk)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var en := -1; var m := 70.0
			for i in NK: var u: float = _p(NK[i]).distance_to(e.position); if u < m: m = u; en = i
			if en >= 0: menu.s.yer = en; Ses.tik(); menu._kart_yaz()
# ------------------------------------------------ görevler
class Yildizlar extends Control:
	var n := 0; var b := 13.0
	func _init(n_: int, b_ := 13.0) -> void: n = n_; b = b_; custom_minimum_size = Vector2(b * 7.6, b * 2.2); mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		for i in 3:
			var c := Vector2(b + i * b * 2.6, b * 1.1); var p := PackedVector2Array(); for j in 10: var a := -PI / 2 + j * PI / 5; p.append(c + Vector2(cos(a), sin(a)) * (b if j % 2 == 0 else b * 0.43))
			draw_colored_polygon(p, Ui.KEHRIBAR if i < n else Color(Ui.KAGIT, 0.20))
func _gorev_baslat(id: String) -> void: Ayar.koy("uctu", true); oyun.basla(oyun.gorev.hazirla(Gorev.bul(id)), id)
func gorevler() -> void:
	var k := _temiz("gorevler"); _perde(k, 0.88); var m := _kenarli(k, 40, 24, 0, 22); var v := Ui.kutuk(true, 16); m.add_child(v); _baslik(v, "Görevler", ana); var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; sc.scroll_deadzone = 12; v.add_child(sc); var h := Ui.kutuk(false, 16); h.size_flags_vertical = SIZE_EXPAND_FILL; sc.add_child(h)
	for g in Gorev.LISTE:
		var b := Ui.dugme("", func(): _gorev_baslat(g.id), "ikincil", 20, Vector2(296, 0)); b.size_flags_vertical = SIZE_EXPAND_FILL; b.mouse_filter = MOUSE_FILTER_PASS; b.clip_contents = true; h.add_child(b); var im := _resim("res://ui/g_%s.jpg" % g.kart, Vector2.ZERO); im.set_anchors_and_offsets_preset(PRESET_TOP_WIDE); im.offset_left = 1; im.offset_right = -1; im.offset_top = 1; im.offset_bottom = 288; b.add_child(im); var w := Ui.kutuk(true, 6); w.set_anchors_and_offsets_preset(PRESET_FULL_RECT); w.offset_left = 18; w.offset_right = -18; w.offset_top = 300; w.offset_bottom = -16; w.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(w); w.add_child(Ui.etiket(g.ad, 27, Ui.KAGIT, Ui.kal)); var oz := Ui.etiket(g.oz, 19, Color(Ui.KAGIT, 0.86), Ui.orta, true); w.add_child(oz); var e := Ui.bosluk(0); e.size_flags_vertical = SIZE_EXPAND_FILL; w.add_child(e); w.add_child(Ui.etiket(Ucus.TIP[g.ucak].ad, 18, Ui.TURKUAZ, Ui.yari)); var al := Ui.kutuk(false, 8); w.add_child(al); al.add_child(Yildizlar.new(Gorev.yildiz(g.id))); var pu: int = Ayar.al("p_" + g.id, 0); if pu > 0: al.add_child(Ui.etiket("%d puan" % pu, 18, Ui.SOLUK))
	h.add_child(Ui.bosluk(0, 30))
# ------------------------------------------------ ayarlar
func ayarlar(geri: Callable) -> void:
	var k := _temiz("ayarlar"); _perde(k, 0.90); var m := _kenarli(k, 40, 24, 40, 14); var v := Ui.kutuk(true, 12); m.add_child(v); _baslik(v, "Ayarlar", geri); var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 12; v.add_child(sc); var l := Ui.kutuk(true, 12); l.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(l)
	var satir := func(ad: String, ac: String) -> BoxContainer:
		var h := Ui.kutuk(false, 16); l.add_child(h); var y := Ui.kutuk(true, 0); y.size_flags_horizontal = SIZE_EXPAND_FILL; y.size_flags_stretch_ratio = 0.8; y.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(y); y.add_child(Ui.etiket(ad, 23, Ui.KAGIT, Ui.yari))
		if ac != "": y.add_child(Ui.etiket(ac, 17, Ui.SOLUK, Ui.orta, true))
		var r := Ui.kutuk(false, 8); r.size_flags_horizontal = SIZE_EXPAND_FILL; r.size_flags_stretch_ratio = 1.2; h.add_child(r); l.add_child(Ui.cizgi()); return r
	var sec := func(r: BoxContainer, L: Array, simdi, cb: Callable) -> void:
		var g := ButtonGroup.new()
		for q in L: var b := Ui.secenek(q[0], g, simdi == q[1], cb.bind(q[1]), 19, Vector2(0, 58)); b.size_flags_horizontal = SIZE_EXPAND_FILL; r.add_child(b)
	sec.call(satir.call("Görüntü", "Telefon ısınıyor veya takılıyorsa düşür"), [["Düşük", 0], ["Orta", 1], ["Yüksek", 2], ["Ultra", 3]], int(Ayar.al("kalite", 1)), func(q): Ayar.koy("oto", false); oyun.kalite(q))
	sec.call(satir.call("Kare hızı", "30 seçersen telefon daha az ısınır, pil uzun gider"), [["30", 30], ["60", 60]], int(Ayar.al("hizsinir", 60)), func(q): Ayar.koy("hizsinir", q); Engine.max_fps = q)
	sec.call(satir.call("Kumanda türü", "Eğerek uçuşta telefonu direksiyon gibi tut"), [["Ekran çubuğu", false], ["Telefonu eğ", true]], bool(Ayar.al("egim", false)), func(q): Ayar.koy("egim", q))
	sec.call(satir.call("Uçuş yardımı", "Gerçekçi modda denge tamamen sende"), [["Kolay", true], ["Gerçekçi", false]], bool(Ayar.al("kolay", true)), func(q): Ayar.koy("kolay", q); oyun.pilot.kolay = q)
	sec.call(satir.call("Çubuk yönü", "Havacılıkta geri çekince burun kalkar"), [["Geri çek: yüksel", true], ["İleri it: yüksel", false]], bool(Ayar.al("ters", true)), func(q): Ayar.koy("ters", q))
	var kd := func(ad: String, ac: String, a: String, mn: float, mx: float, v0: float, cb: Callable) -> void: var r: BoxContainer = satir.call(ad, ac); var c := Ui.kaydirici(mn, mx, Ayar.al(a, v0), 0.05 if mx < 10 else 1.0, func(q): Ayar.koy(a, q); cb.call()); c.size_flags_horizontal = SIZE_EXPAND_FILL; r.add_child(c)
	kd.call("Kumanda hassasiyeti", "", "hassas", 0.5, 1.5, 1.0, func(): pass); kd.call("Kokpit görüş açısı", "", "fov", 55.0, 90.0, 70.0, func(): pass); kd.call("Motor ve efekt sesi", "", "s_motor", 0.0, 1.0, 0.8, func(): oyun.ses.duzey()); kd.call("Hoca, kule ve ikaz sesi", "", "s_konus", 0.0, 1.0, 1.0, func(): oyun.ses.duzey()); kd.call("Müzik", "", "s_muzik", 0.0, 1.0, 0.7, func(): oyun.ses.duzey())
	sec.call(satir.call("Kare sayacı", ""), [["Kapalı", false], ["Açık", true]], bool(Ayar.al("fps", false)), func(q): Ayar.koy("fps", q))
	var kk: BoxContainer = satir.call("Kapanma kaydı", "Oyun kendiliğinden kapandıysa nedeni"); var kb := Ui.dugme("Göster", func(): kapanma(ayarlar.bind(geri)), "ikincil", 19, Vector2(0, 58)); kb.size_flags_horizontal = SIZE_EXPAND_FILL; kk.add_child(kb)
# ------------------------------------------------ harita paketi
func _gb(b: float) -> String: return ("%.2f GB" % (b / 1e9)).replace(".", ",") if b > 1e9 else "%d MB" % int(b / 1e6)
func paket() -> void:
	var k := _temiz("paket"); _perde(k, 0.90); var m := _kenarli(k, 40, 24, 40, 30); var v := Ui.kutuk(true, 16); m.add_child(v); _baslik(v, "Tam İstanbul haritası", ana); var h := Ui.kutuk(false, 34); h.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(h); var im := _resim("res://ui/hd.jpg", Vector2(460, 0)); im.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(im)
	var c := Ui.kutuk(true, 14); c.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(c); c.add_child(Ui.etiket("Uygulamanın içinde şehir merkezi hazır geliyor. Diğer ilçeler, havalimanı çevreleri ve yakın plan ayrıntılar buradan iniyor. Her parça iner inmez oyuna ekleniyor; beklerken uçabilirsin.", 22, Ui.KAGIT, Ui.orta, true)); c.add_child(Ui.etiket("Boyut: %s. Wi-Fi öneririm. Yarıda kalırsa kaldığı yerden sürer." % _gb(Paketci.toplam_boy()), 20, Ui.SOLUK, Ui.orta, true)); var e := Ui.bosluk(0); e.size_flags_vertical = SIZE_EXPAND_FILL; c.add_child(e)
	var y := Ui.etiket("", 22, Ui.KAGIT, Ui.yari, true); c.add_child(y); var z := ColorRect.new(); z.color = Color(Ui.KAGIT, 0.2); z.custom_minimum_size = Vector2(0, 10); c.add_child(z); var d := ColorRect.new(); d.color = Ui.TURKUAZ; z.add_child(d); var b := Ui.dugme("İndir", func(): _paket_dugme(), "ana", 26, Vector2(0, 78)); c.add_child(b); var sl := Ui.dugme("İndirilen haritayı sil", func(): paketci.sil(); paket(), "ikincil", 20, Vector2(0, 58)); c.add_child(sl); _pk = {"y": y, "z": z, "d": d, "b": b, "sl": sl}; _paket_yaz()
func _paket_dugme() -> void:
	if paketci.durum == "iniyor": paketci.durdur()
	else: paketci.basla()
func _paket_yaz() -> void:
	if _pk.is_empty(): return
	var tp := Paketci.toplam_boy(); var inn: int = paketci.inen if paketci.durum == "iniyor" else Paketci.inmis(); var o := float(inn) / maxf(tp, 1); _pk.d.size = Vector2(_pk.z.size.x * clampf(o, 0, 1), 10); _pk.sl.visible = inn > 0 and paketci.durum != "iniyor"
	if Paketci.hepsi_tamam(): _pk.y.text = "Harita tamam. Bütün İstanbul ayrıntılı."; _pk.b.visible = false; return
	_pk.b.visible = true
	if paketci.durum == "iniyor":
		var kal := (tp - inn) / maxf(paketci.hiz, 1.0); _pk.y.text = "%s / %s   ·   %.1f MB/s   ·   yaklaşık %d dk" % [_gb(inn), _gb(tp), paketci.hiz / 1e6, int(ceil(kal / 60.0))] if paketci.hiz > 1000 else "Bağlanıyor…"; _pk.b.text = "Duraklat"
	else: _pk.b.text = "İndir" if inn == 0 else "Devam et"; _pk.y.text = ("Olmadı: %s. Yeniden deneyebilirsin." % paketci.hata if paketci.durum == "hata" and paketci.hata != "" else ("%s indi" % _gb(inn) if inn > 0 else ""))
var _pt := 0.0
func _process(dt: float) -> void:
	_pt += dt
	if _pt < 0.5: return
	_pt = 0.0
	if ekran == "paket": _paket_yaz()
	elif ekran == "ana" and _hb != null and is_instance_valid(_hb): _hb.text = _harita_yazi()
# ------------------------------------------------ künye
func kunye() -> void:
	var k := _temiz("kunye"); _perde(k, 0.92); var m := _kenarli(k, 40, 24, 40, 14); var v := Ui.kutuk(true, 14); m.add_child(v); _baslik(v, "Künye", ana); var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 12; v.add_child(sc); var l := Ui.kutuk(true, 16); l.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(l)
	for q in KUNYE: var c := Ui.kutuk(true, 2); l.add_child(c); c.add_child(Ui.etiket(q[0], 21, Ui.TURKUAZ, Ui.yari)); c.add_child(Ui.etiket(q[1], 19, Ui.KAGIT, Ui.orta, true))
const KUNYE := [["İstanbul Semaları", "Bağımsız ve özgün bir uçuş simülatörüdür. Başka bir oyunun veya şirketin ürünü değildir. Uçaklar, boyamaları ve kokpitleri bu oyun için tasarlandı. Gerçek uçuş eğitimi veya seyrüsefer için kullanılamaz."],
	["Uydu görüntüsü", "Copernicus Sentinel-2 verileri (2025) işlenerek üretilmiştir. Contains modified Copernicus Sentinel data."],
	["Arazi yüksekliği", "Copernicus DEM GLO-30. © DLR e.V. 2010-2014 ve © Airbus Defence and Space GmbH 2014-2018, Avrupa Birliği ve ESA tarafından COPERNICUS kapsamında sağlanmıştır; tüm hakları saklıdır."],
	["Binalar, yollar, su, arazi kullanımı", "© OpenStreetMap katkıcıları ve Overture Maps Foundation, Open Database License (ODbL). Bir bölümü Microsoft ML Buildings verisidir. openstreetmap.org/copyright"],
	["Arazi örtüsü", "© ESA WorldCover projesi 2021, Copernicus Sentinel verileri içerir (CC BY 4.0)."], ["Bina yükseklikleri", "World Settlement Footprint 3D, © DLR (CC BY 4.0)."], ["Pistler", "OurAirports (kamu malı)."], ["Yüzey dokuları", "ambientCG (CC0)."], ["Yazı tipleri", "Barlow ve B612 Mono (SIL Open Font License 1.1)."], ["Sesler", "Motor, rüzgâr, efekt ve müzik bu oyun için kodla üretildi. Hoca, kule ve ikaz sesleri yapay zekâ ile oluşturuldu (Chatterbox, MIT lisansı)."], ["Oyun motoru", "Godot Engine 4.7 (MIT lisansı). © Juan Linietsky, Ariel Manzur ve Godot katkıcıları. godotengine.org/license"]]
# ------------------------------------------------ duraklatma ve sonuç
func _orta(k: Control, w: float) -> VBoxContainer:
	var c := CenterContainer.new(); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); k.add_child(c); var p := Ui.panel(Color(Ui.MUREKKEP, 0.93), 10, Vector4(34, 28, 34, 30), Color(Ui.KAGIT, 0.25), 1); p.custom_minimum_size = Vector2(w, 0); c.add_child(p); var v := Ui.kutuk(true, 12); p.add_child(v); return v
func kapanma(geri: Callable) -> void:
	var k := _temiz("kapanma"); _perde(k, 0.88); var v := _orta(k, 860); var r := KaraKutu.rapor; var a: String = r.get("adim", ""); v.add_child(Ui.etiket("Oyun beklenmedik kapandı" if not r.is_empty() else "Kapanma kaydı", 34, Ui.KAGIT, Ui.darkal))
	var s := "Oyun geçen sefer kendiliğinden kapanmış. Aşağıdaki yazıyı kopyalayıp gönderirsen nedenini bulabiliriz."
	if a in ["govde", "cam", "pervane", "isik", "golge", "kokpit", "ses"]: s = "Takılan parçayı bu sefer sade çalıştıracağım, uçuşu yeniden dene. Yine kapanırsa aşağıdaki yazıyı kopyalayıp gönder."
	if r.is_empty(): s = "Oyun kendiliğinden kapanırsa nedeni burada görünür."
	v.add_child(Ui.etiket(s, 21, Ui.KAGIT, Ui.orta, true)); v.add_child(Ui.cizgi()); v.add_child(Ui.etiket(KaraKutu.metin(), 18, Ui.SOLUK, Ui.orta, true)); v.add_child(Ui.bosluk(6)); var h := Ui.kutuk(false, 10); v.add_child(h)
	var kb := Ui.dugme("Yazıyı kopyala", func(): DisplayServer.clipboard_set(KaraKutu.metin()), "ikincil", 21, Vector2(0, 70)); kb.pressed.connect(func(): kb.text = "Kopyalandı"); kb.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(kb)
	var db := Ui.dugme("Devam et", geri, "ana", 23, Vector2(0, 70)); db.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(db)
func durak() -> void:
	var k := _temiz("durak"); _perde(k, 0.45); var v := _orta(k, 470); v.add_child(Ui.etiket("Ara verdin", 38, Ui.KAGIT, Ui.darkal)); v.add_child(Ui.bosluk(4)); v.add_child(Ui.dugme("Devam et", func(): oyun.surdur(), "ana", 27, Vector2(0, 78))); var h := Ui.kutuk(false, 10); v.add_child(h); for q in [["Baştan başlat", func(): oyun.yeniden()], ["Ayarlar", func(): ayarlar(durak)]]: var b := Ui.dugme(q[0], q[1], "ikincil", 21, Vector2(0, 66)); b.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(b)
	v.add_child(Ui.dugme("Ana menü", func(): oyun.menuye(), "ikincil", 21, Vector2(0, 66)))
func kaza(neden: String) -> void:
	var k := _temiz("sonuc"); _perde(k, 0.55); var v := _orta(k, 560); v.add_child(Ui.etiket("Uçuş bitti", 40, Ui.LALE.lightened(0.18), Ui.darkal)); v.add_child(Ui.etiket(neden + ".", 23, Ui.KAGIT, Ui.orta, true)); v.add_child(Ui.bosluk(8)); v.add_child(Ui.dugme("Yeniden dene", func(): oyun.yeniden(), "ana", 27, Vector2(0, 78))); v.add_child(Ui.dugme("Ana menü", func(): oyun.menuye(), "ikincil", 21, Vector2(0, 66)))
func sonuc(ad: String, ok: bool, neden: String, puan: int, y: int, sat: Array) -> void:
	var k := _temiz("sonuc"); _perde(k, 0.55); var v := _orta(k, 620); v.add_child(Ui.etiket(ad, 23, Ui.SOLUK, Ui.yari)); v.add_child(Ui.etiket("Görev tamam" if ok else "Bu sefer olmadı", 42, Ui.KAGIT, Ui.darkal))
	if ok:
		var h := Ui.kutuk(false, 20); v.add_child(h); h.add_child(Yildizlar.new(y, 24)); h.add_child(Ui.etiket("%d puan" % puan, 34, Ui.KEHRIBAR, Ui.kal)); v.add_child(Ui.bosluk(2))
		for q in sat: var r := Ui.kutuk(false); var a := Ui.etiket(q[0], 21, Ui.SOLUK); a.size_flags_horizontal = SIZE_EXPAND_FILL; r.add_child(a); r.add_child(Ui.etiket(q[1], 21, Ui.KAGIT, Ui.yari)); v.add_child(r)
	else: v.add_child(Ui.etiket(neden + ".", 23, Ui.KAGIT, Ui.orta, true))
	v.add_child(Ui.bosluk(6)); var bh := Ui.kutuk(false, 10); v.add_child(bh); var sn := {}; var L := Gorev.LISTE
	for i in L.size() - 1: if L[i].id == oyun.gorev.ad: sn = L[i + 1]
	var b1 := Ui.dugme("Sonraki: " + sn.ad, func(): _gorev_baslat(sn.id), "ana", 23, Vector2(0, 74)) if ok and not sn.is_empty() else Ui.dugme("Yeniden dene", func(): oyun.yeniden(), "ana", 25, Vector2(0, 74)); b1.size_flags_horizontal = SIZE_EXPAND_FILL; bh.add_child(b1); if ok and not sn.is_empty(): var b2 := Ui.dugme("Yeniden", func(): oyun.yeniden(), "ikincil", 21, Vector2(130, 74)); bh.add_child(b2)
	var b3 := Ui.kutuk(false, 10); v.add_child(b3); for q in [["Görevler", func(): oyun.menuye(); gorevler()], ["Ana menü", func(): oyun.menuye()]]: var b := Ui.dugme(q[0], q[1], "ikincil", 21, Vector2(0, 62)); b.size_flags_horizontal = SIZE_EXPAND_FILL; b3.add_child(b)
