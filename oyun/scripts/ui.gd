class_name Ui
extends RefCounted
## Arayüz dili: gece Boğaz'ı mürekkebi, harita kâğıdı, çini turkuazı, lale kırmızısı
const MUREKKEP := Color(0.043, 0.086, 0.133); const KAGIT := Color(0.937, 0.902, 0.824); const TURKUAZ := Color(0.20, 0.74, 0.73); const LALE := Color(0.86, 0.29, 0.17); const KEHRIBAR := Color(0.96, 0.71, 0.21); const SOLUK := Color(0.937, 0.902, 0.824, 0.62)
static var kal: Font = load("res://font/Barlow-Bold.ttf"); static var yari: Font = load("res://font/Barlow-SemiBold.ttf"); static var orta: Font = load("res://font/Barlow-Medium.ttf"); static var ince: Font = load("res://font/Barlow-Light.ttf"); static var dar: Font = load("res://font/BarlowCondensed-SemiBold.ttf"); static var darkal: Font = load("res://font/BarlowCondensed-Bold.ttf"); static var sayi: Font = load("res://font/B612Mono-Bold.ttf")
static func kutu(c: Color, r := 6.0, pad := Vector4(16, 10, 16, 10), kc := Color(0, 0, 0, 0), kw := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(r)); s.content_margin_left = pad.x; s.content_margin_top = pad.y; s.content_margin_right = pad.z; s.content_margin_bottom = pad.w; s.border_color = kc; s.set_border_width_all(kw); s.anti_aliasing = true; return s
static func etiket(t: String, boy := 20, renk := KAGIT, f: Font = null, sar := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f if f else orta); l.add_theme_font_size_override("font_size", boy); l.add_theme_color_override("font_color", renk); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if sar: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
static func dugme(t: String, cb: Callable, tur := "ikincil", boy := 24, enaz := Vector2(0, 68)) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = enaz; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_override("font", yari); b.add_theme_font_size_override("font_size", boy); var n: StyleBoxFlat; var p: StyleBoxFlat; var fc := KAGIT
	match tur:
		"ana": n = kutu(KEHRIBAR, 6, Vector4(30, 10, 30, 10)); p = kutu(KEHRIBAR.darkened(0.18), 6, Vector4(30, 10, 30, 10)); fc = MUREKKEP; b.add_theme_font_override("font", kal)
		"tehlike": n = kutu(Color(LALE, 0.92), 6); p = kutu(LALE.darkened(0.2), 6)
		"duz": n = kutu(Color(0, 0, 0, 0), 6, Vector4(4, 6, 4, 6)); p = kutu(Color(KAGIT, 0.10), 6, Vector4(4, 6, 4, 6))
		_: n = kutu(Color(MUREKKEP, 0.72), 6, Vector4(20, 10, 20, 10), Color(KAGIT, 0.28), 1); p = kutu(Color(TURKUAZ, 0.35), 6, Vector4(20, 10, 20, 10), TURKUAZ, 1)
	b.add_theme_stylebox_override("normal", n); b.add_theme_stylebox_override("hover", n); b.add_theme_stylebox_override("pressed", p); b.add_theme_stylebox_override("hover_pressed", p); var ds := n.duplicate(); ds.bg_color.a *= 0.4; b.add_theme_stylebox_override("disabled", ds); b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_disabled_color", Color(fc, 0.45)); b.pressed.connect(func(): Ses.tik())
	b.pressed.connect(cb); return b
## seçim düğmesi (radyo gibi)
static func secenek(t: String, grup: ButtonGroup, secili: bool, cb: Callable, boy := 21, enaz := Vector2(0, 62)) -> Button:
	var b := dugme(t, cb, "ikincil", boy, enaz); b.toggle_mode = true; b.button_group = grup; b.button_pressed = secili; var p := kutu(KAGIT, 6, Vector4(20, 10, 20, 10)); b.add_theme_stylebox_override("pressed", p); b.add_theme_stylebox_override("hover_pressed", p); b.add_theme_color_override("font_pressed_color", MUREKKEP); b.add_theme_color_override("font_hover_pressed_color", MUREKKEP); return b
static func bosluk(h := 12.0, w := 0.0) -> Control: var c := Control.new(); c.custom_minimum_size = Vector2(w, h); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
static func cizgi(renk := Color(0.937, 0.902, 0.824, 0.22), h := 1.0) -> ColorRect: var c := ColorRect.new(); c.color = renk; c.custom_minimum_size = Vector2(0, h); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
static func panel(c: Color, r := 8.0, pad := Vector4(22, 18, 22, 18), kc := Color(0, 0, 0, 0), kw := 0) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", kutu(c, r, pad, kc, kw)); return p
static func kutuk(dikey := true, ara := 10) -> BoxContainer: var b: BoxContainer = VBoxContainer.new() if dikey else HBoxContainer.new(); b.add_theme_constant_override("separation", ara); return b
static func kaydirici(mn: float, mx: float, v: float, adim: float, cb: Callable) -> HSlider:
	var s := HSlider.new(); s.min_value = mn; s.max_value = mx; s.step = adim; s.value = v; s.custom_minimum_size = Vector2(200, 56); s.focus_mode = Control.FOCUS_NONE; var y := kutu(Color(KAGIT, 0.22), 4, Vector4(0, 4, 0, 4)); var d := kutu(TURKUAZ, 4, Vector4(0, 4, 0, 4)); s.add_theme_stylebox_override("slider", y); s.add_theme_stylebox_override("grabber_area", d); s.add_theme_stylebox_override("grabber_area_highlight", d)
	var im := Image.create_empty(44, 44, false, Image.FORMAT_RGBA8)
	for j in 44: for i in 44: var q := Vector2(i - 21.5, j - 21.5).length(); im.set_pixel(i, j, Color(KAGIT, clampf(20.5 - q, 0, 1)))
	var t := ImageTexture.create_from_image(im); s.add_theme_icon_override("grabber", t); s.add_theme_icon_override("grabber_highlight", t); s.add_theme_icon_override("grabber_disabled", t); s.value_changed.connect(cb); return s
static func saat_yaz(s: float) -> String: var d := int(roundf(s * 60.0)) % 1440; return "%02d:%02d" % [d / 60, d % 60]
