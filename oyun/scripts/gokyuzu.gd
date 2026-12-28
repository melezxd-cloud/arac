class_name Gokyuzu
extends Node
## Güneş/ay konumu, atmosfer tablosu, hava durumu ve pozlama
var saat := 10.5; var gun := 150
var kapalilik := 0.35; var pus := 0.15; var ruzgar := 0.35; var yagmur := 0.0; var taban := 1300.0; var kalinlik := 900.0; var sirus := 0.35; var sis := 0.0; var mie := 1.0
var hedef := {}
var gunes := Vector3.UP; var ay := Vector3.UP; var isik_yonu := Vector3.UP; var gece := 0.0; var poz := 1.0; var gunes_yuk := 0.0
var gunes_renk := Color.WHITE; var ortam_renk := Color.WHITE
var env: Environment; var sky_m: ShaderMaterial; var lamba: DirectionalLight3D; var zaman := 0.0; var bulut_kay := 0.0
var _t: Dictionary; var _es: Array; var _tut := []; var _son_sky := -99.0
const HAVA := {
	"Açık": {"kapalilik": 0.10, "pus": 0.05, "ruzgar": 0.25, "yagmur": 0.0, "taban": 1600.0, "kalinlik": 700.0, "sirus": 0.22, "sis": 0.0, "mie": 1.0},
	"Parçalı bulutlu": {"kapalilik": 0.42, "pus": 0.14, "ruzgar": 0.40, "yagmur": 0.0, "taban": 1350.0, "kalinlik": 1100.0, "sirus": 0.16, "sis": 0.0, "mie": 1.0},
	"Çok bulutlu": {"kapalilik": 0.74, "pus": 0.30, "ruzgar": 0.50, "yagmur": 0.0, "taban": 1150.0, "kalinlik": 1300.0, "sirus": 0.25, "sis": 0.0, "mie": 1.0},
	"Sisli": {"kapalilik": 0.16, "pus": 0.55, "ruzgar": 0.10, "yagmur": 0.0, "taban": 1500.0, "kalinlik": 600.0, "sirus": 0.20, "sis": 0.0115, "mie": 1.0},
	"Yağmurlu": {"kapalilik": 0.93, "pus": 0.62, "ruzgar": 0.65, "yagmur": 0.8, "taban": 850.0, "kalinlik": 1700.0, "sirus": 0.2, "sis": 0.0, "mie": 7.0},
	"Lodos": {"kapalilik": 0.52, "pus": 0.35, "ruzgar": 1.0, "yagmur": 0.0, "taban": 1200.0, "kalinlik": 1100.0, "sirus": 0.30, "sis": 0.0, "mie": 1.0}}
static func _hacim(yol: String) -> ImageTexture3D:
	var b := FileAccess.get_file_as_bytes(yol); var im: Array[Image] = []; var p := 96 * 64 * 8
	for i in 32: im.append(Image.create_from_data(96, 64, false, Image.FORMAT_RGBAH, b.slice(i * p, (i + 1) * p)))
	var t := ImageTexture3D.new(); t.create(Image.FORMAT_RGBAH, 96, 64, 32, false, im); return t
func kur(we: WorldEnvironment, l: DirectionalLight3D) -> void:
	_t = JSON.parse_string(FileAccess.get_file_as_string("res://data/sky.json")); _es = _t["es"]
	var a := _hacim("res://data/sky_acik.bin"); var b := _hacim("res://data/sky_puslu.bin"); var cm := load("res://tex/bulut.png"); _tut = [a, b, cm]
	RenderingServer.global_shader_parameter_set("g_sky_a", a); RenderingServer.global_shader_parameter_set("g_sky_b", b); RenderingServer.global_shader_parameter_set("g_cmap", cm)
	env = Environment.new(); env.background_mode = Environment.BG_SKY; var s := Sky.new(); sky_m = ShaderMaterial.new(); sky_m.shader = load("res://shaders/gok.gdshader"); sky_m.set_shader_parameter("yildiz", load("res://tex/yildiz.png"))
	s.sky_material = sky_m; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 6.0; we.environment = env; lamba = l
	_vp = SubViewport.new(); _vp.size = Vector2i(64, 64); _vp.disable_3d = true; _vp.render_target_update_mode = SubViewport.UPDATE_ONCE; var cr := ColorRect.new(); cr.size = Vector2(64, 64); var m := ShaderMaterial.new(); m.shader = load("res://shaders/sis.gdshader"); cr.material = m; _vp.add_child(cr); add_child(_vp)
	RenderingServer.global_shader_parameter_set("g_sis", _vp.get_texture()); guncelle(0.0, Vector3.ZERO)
var _vp: SubViewport; var _sis_son := Vector4(-9, 0, 0, 0)
func hava(ad: String, aninda := true) -> void:
	hedef = HAVA[ad]
	if aninda: for k in hedef: set(k, hedef[k])
static func yon(saat_: float, gun_: int) -> Vector3:
	var g := TAU / 365.0 * (gun_ - 1 + (saat_ - 12.0) / 24.0); var dec := 0.006918 - 0.399912 * cos(g) + 0.070257 * sin(g) - 0.006758 * cos(2 * g) + 0.000907 * sin(2 * g)
	var eq := 229.18 * (0.000075 + 0.001868 * cos(g) - 0.032077 * sin(g) - 0.014615 * cos(2 * g) - 0.040849 * sin(2 * g)); var ts := saat_ * 60.0 + eq + 4.0 * 29.0 - 180.0; var ha := deg_to_rad(ts / 4.0 - 180.0); var la := deg_to_rad(41.04)
	var y := sin(la) * sin(dec) + cos(la) * cos(dec) * cos(ha); var dog := -cos(dec) * sin(ha); var kuz := cos(la) * sin(dec) - sin(la) * cos(dec) * cos(ha); return Vector3(dog, y, -kuz).normalized()
func _tablo(ad: String, es: float, alt: float) -> Vector3:
	var i := 0; while i < 30 and _es[i + 1] < es: i += 1
	var f := clampf((es - _es[i]) / maxf(_es[i + 1] - _es[i], 1e-4), 0, 1); var r := Vector3.ZERO
	for h in [["acik", 1.0 - pus], ["puslu", pus]]:
		var q = _t[h[0]][ad]; var v0; var v1
		if ad == "sun": var a := clampf(sqrt(maxf(alt, 0) / 12000.0) * 3.0, 0, 2.999); var k := int(a); var u := a - k; v0 = _v(q[i][k]).lerp(_v(q[i][k + 1]), u); v1 = _v(q[i + 1][k]).lerp(_v(q[i + 1][k + 1]), u)
		else: v0 = _v(q[i]); v1 = _v(q[i + 1])
		r += v0.lerp(v1, f) * h[1]
	return r
static func _v(a) -> Vector3: return Vector3(a[0], a[1], a[2])
func guncelle(dt: float, kam: Vector3) -> void:
	zaman += dt; bulut_kay = fmod(bulut_kay + dt * (4.0 + 16.0 * ruzgar), 124800.0)
	if hedef: for k in hedef: set(k, move_toward(get(k), hedef[k], dt * absf(hedef[k] - get(k)) * 0.05 + dt * 0.002))
	gunes = yon(saat, gun); ay = Vector3(-gunes.x * 0.8 + 0.25, maxf(0.45, -gunes.y), -gunes.z * 0.7 + 0.35).normalized(); gunes_yuk = rad_to_deg(asin(gunes.y)); var es := gunes_yuk
	gece = smoothstep(2.0, -6.0, es); var T := _tablo("sun", es, 0.0); var Tk := _tablo("sun", es, kam.y); var A := _tablo("amb", es, 0.0)
	var ort := kapalilik * kapalilik; var gs := T * (1.0 - 0.80 * smoothstep(0.55, 0.98, kapalilik)); var gri := A.dot(Vector3.ONE) / 3.0 + T.dot(Vector3.ONE) / 3.0 * maxf(gunes.y, 0) * 0.16
	if sis > 0.0: var g0 := gs; gs *= exp(-sis * 90.0 * exp(-maxf(kam.y, 0.0) / 90.0) / maxf(gunes.y, 0.15)); A += (g0 - gs) * maxf(gunes.y, 0.0) * 0.45
	var am := A.lerp(Vector3(gri, gri * 1.02, gri * 1.06), ort * 0.85); var ayk := smoothstep(-3.0, -7.0, es); gs = gs.lerp(Vector3(0.0045, 0.0055, 0.0085), ayk); isik_yonu = gunes if es > -4.0 else ay
	var lo := am.dot(Vector3(0.3, 0.6, 0.1)); am = am.lerp(Vector3(lo * 1.02, lo, lo * 0.98), 0.38)
	var L := 0.15 * (gs.dot(Vector3(0.3, 0.6, 0.1)) * maxf(isik_yonu.y, 0.04) + am.dot(Vector3(0.3, 0.6, 0.1))) + 0.020; poz = clampf(0.185 / L * (0.86 if sis > 0.0 else 1.0), 1.12, 4.2); var w := gece * 1.5 / poz
	gunes_renk = Color(gs.x, gs.y, gs.z); ortam_renk = Color(am.x, am.y, am.z)
	var S := RenderingServer; var sx := 0.3 * (1.0 - sqrt(clampf(-es / 20.0, 0, 1))) if es < 0 else 0.3 + 0.7 * sqrt(clampf(es / 90.0, 0, 1))
	S.global_shader_parameter_set("g_sun", isik_yonu); S.global_shader_parameter_set("g_suncol", gs); S.global_shader_parameter_set("g_amb", am); var mk := Tk if es > -1.5 else Tk * 0.0; S.global_shader_parameter_set("g_miecol", mk)
	S.global_shader_parameter_set("g_sky", Vector4(sx, pus, maxf(kam.y, 1.0), w)); S.global_shader_parameter_set("g_air", Vector4(lerpf(2.2, 11.0, pus) * (1.0 + 2.5 * pus * pus) * mie, lerpf(1200.0, 700.0, pus), 1.0 / poz, fmod(zaman, 3600.0))); S.global_shader_parameter_set("g_cloud", Vector4(kapalilik, taban, kalinlik, bulut_kay)); S.global_shader_parameter_set("g_wet", Vector4(yagmur, ruzgar, yagmur, sis))
	var imza := Vector4(es, sqrt(maxf(kam.y, 1.0)) * 0.12, pus * 40.0, poz)
	if (imza - _sis_son).length() > 0.05: _sis_son = imza; _vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	env.tonemap_exposure = poz; lamba.light_color = Color(gs.x, gs.y, gs.z) / maxf(maxf(gs.x, gs.y), maxf(gs.z, 1e-4)); lamba.light_energy = maxf(gs.x, maxf(gs.y, gs.z)) * 0.80; lamba.look_at_from_position(isik_yonu * 100.0, Vector3.ZERO, Vector3.UP if absf(isik_yonu.y) < 0.99 else Vector3.RIGHT)
	sky_m.set_shader_parameter("g_moon", ay); sky_m.set_shader_parameter("sun_real", gunes); sky_m.set_shader_parameter("sun_t", Tk)
	if absf(es - _son_sky) > 0.6: _son_sky = es; sky_m.set_shader_parameter("cirrus", sirus + randf() * 0.0005)
