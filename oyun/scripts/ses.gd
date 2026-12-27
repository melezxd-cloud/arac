class_name Ses
extends Node
## Ses: motor döngüleri, rüzgâr, efektler, telsiz ve kokpit sesleri
static var ben: Ses
var d := {}; var tek := []; var _ti := 0; var kon: AudioStreamPlayer; var telsiz: AudioStreamPlayer; var muz: AudioStreamPlayer; var _ic := false; var ucak_ad := "marti"; var jet := false; var acik := false; var _yuk0 := 9999.0; var _tak0 := 1.0; var _flap0 := 0.0; var _kuyruk := []; var _uz0 := 0.0; var _dop := 1.0; var _r := {}
const DONGU := ["piston_dis", "piston_ic", "piston_rol", "jet_dis", "jet_fan", "jet_ic", "ruzgar", "yuvarlan", "yagmur", "perdo_korna", "flap"]
static func _al(yol: String) -> AudioStream: return load(yol) if ResourceLoader.exists(yol) else null
func kur() -> void:
	ben = self; for ad in ["Efekt", "Motor", "Konusma", "Muzik"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
	var lp := AudioEffectLimiter.new(); lp.ceiling_db = -0.8; AudioServer.add_bus_effect(0, lp)
	for ad in DONGU:
		var s := _al("res://sfx/%s.wav" % ad); if s == null: continue
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(roundf(s.get_length() * s.mix_rate)); var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -80; p.bus = "Motor"; add_child(p); d[ad] = p
	for i in 6: var p := AudioStreamPlayer.new(); p.bus = "Efekt"; add_child(p); tek.append(p)
	kon = AudioStreamPlayer.new(); kon.bus = "Konusma"; add_child(kon); telsiz = AudioStreamPlayer.new(); telsiz.bus = "Efekt"; add_child(telsiz); telsiz.stream = _al("res://sfx/telsiz.wav"); telsiz.volume_db = -8
	muz = AudioStreamPlayer.new(); muz.bus = "Muzik"; add_child(muz); var m := _al("res://sfx/menu.ogg"); if m: m.loop = true; muz.stream = m
	duzey(); muzik(true)
func duzey() -> void:
	for k in [["Motor", "s_motor", 0.8], ["Efekt", "s_motor", 0.8], ["Konusma", "s_konus", 1.0], ["Muzik", "s_muzik", 0.7]]: var v: float = Ayar.al(k[1], k[2]); var b := AudioServer.get_bus_index(k[0]); AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v, 0.0001))); AudioServer.set_bus_mute(b, v < 0.01)
func muzik(v: bool) -> void:
	if muz.stream == null: return
	if v and not muz.playing: muz.play(); muz.volume_db = -30; create_tween().tween_property(muz, "volume_db", -5.0, 2.5)
	elif not v and muz.playing: var t := create_tween(); t.tween_property(muz, "volume_db", -50.0, 1.6); t.tween_callback(muz.stop)
func ucak(ad: String) -> void: ucak_ad = ad; jet = Ucus.TIP[ad].jet
func basla() -> void:
	acik = true; muzik(false); _yuk0 = 9999.0; _kuyruk.clear(); for k in d: d[k].volume_db = -80; d[k].stream_paused = false; if not d[k].playing: d[k].play(randf() * 1.5)
func dur() -> void:
	acik = false; for k in d: d[k].stop()
	kon.stop(); _kuyruk.clear()
func sus(v: bool, konusma := true) -> void:
	for k in d: d[k].stream_paused = v
	if konusma or not v: kon.stream_paused = v
func ic(v: bool) -> void: _ic = v; _uz0 = 0.0
static func tik() -> void: if ben: ben.cal("tik", -4.0)
func cal(ad: String, db := 0.0, hiz := 1.0) -> void:
	var s = _r.get(ad); if s == null: s = _al("res://sfx/%s.wav" % ad); _r[ad] = s
	if s == null: return
	var p: AudioStreamPlayer = tek[_ti]; _ti = (_ti + 1) % tek.size(); p.stream = s; p.volume_db = db; p.pitch_scale = hiz; p.play()
func teker(vs: float) -> void: cal("teker", lerpf(-16.0, 1.0, clampf(vs / 3.0, 0, 1)), randf_range(0.94, 1.06))
func carp() -> void: cal("carp", 2.0)
func konus(ad: String, sirali := false) -> void:
	if sirali: _kuyruk.append(ad); return
	if kon.playing: return
	_soyle(ad)
func _soyle(ad: String) -> void:
	var s := _al("res://sfx/ses_%s.ogg" % ad); if s == null: return
	kon.stream = s; kon.play(); if ad.begins_with("kule"): telsiz.play()
func _db(k: String, v: float, hiz := 1.0, dt := 0.016) -> void:
	if not d.has(k): return
	var p: AudioStreamPlayer = d[k]; var h := linear_to_db(maxf(v, 0.0001)); p.volume_db = lerpf(p.volume_db, h, 1.0 - exp(-dt * 9.0)) if h > -70 or p.volume_db > -70 else -80.0; p.pitch_scale = clampf(hiz, 0.05, 4.0)
func guncelle(o: Oyun, dt: float) -> void:
	if not acik: return
	if not kon.playing and _kuyruk.size() > 0: _soyle(_kuyruk.pop_front())
	var u := o.ucus; var p := u.p; var uz := maxf((o.cam.global_position + o.dunya.koken - u.konum()).length(), 1.0); var az := 1.0
	if _ic: _dop = 1.0
	else:
		var ref := 14.0 if not jet or ucak_ad == "poyraz" else 60.0; az = clampf(ref / uz, 0.0, 1.0)
		if _uz0 > 0 and dt > 0: _dop = lerpf(_dop, clampf(340.0 / (340.0 + (uz - _uz0) / dt), 0.6, 1.7) if o.kam_mod == 4 else 1.0, 1.0 - exp(-dt * 6.0))
		_uz0 = uz
	var m := u.motor; var q := clampf(u.ias / p.vne, 0, 1.2); var dis := 0.0 if _ic else 1.0
	if jet:
		var n := lerpf(p.rpm0, p.rpm1, m) / 100.0; _db("jet_dis", dis * az * (0.10 + 0.95 * pow(n, 1.6)), (0.62 + 0.5 * n) * _dop, dt); _db("jet_fan", az * (dis * 0.32 + (1 - dis) * 0.05) * (0.25 + 0.75 * n), (0.30 + 0.82 * n) * _dop, dt); _db("jet_ic", (1 - dis) * (0.18 + 0.62 * pow(n, 1.3)), 0.70 + 0.42 * n, dt)
		for k in ["piston_dis", "piston_ic", "piston_rol"]: _db(k, 0.0, 1.0, dt)
	else:
		var rpm := lerpf(p.rpm0, p.rpm1, m) * (1.0 + 0.0008 * u.tas); var cal_ := u.yakit > 0.0; var g := smoothstep(850.0, 1350.0, rpm); if not cal_: rpm = clampf(u.tas * 22.0, 0, 1300); g = 0.0
		var gc := (0.35 + 0.65 * m); _db("piston_dis", dis * az * g * gc * 0.95, rpm / 2400.0 * _dop, dt); _db("piston_ic", (1 - dis) * g * gc * 0.92, rpm / 2400.0, dt); _db("piston_rol", (1.0 - g) * (az if not _ic else 0.55) * 0.5 * float(cal_), rpm / 700.0 * _dop, dt)
		for k in ["jet_dis", "jet_fan", "jet_ic"]: _db(k, 0.0, 1.0, dt)
	_db("ruzgar", (0.06 + 0.9 * q * q) * (0.65 if _ic else 0.8 * maxf(az, 0.25)) + 0.10 * absf(u.beta) * 3.0 * q, 0.62 + 0.75 * q, dt); _db("yuvarlan", clampf(u.teker_hiz / (38.0 if not jet else 70.0), 0, 1) * 0.62 * float(u.yerde) * maxf(az, 0.2), 0.45 + 0.8 * clampf(u.teker_hiz / 60.0, 0, 1), dt)
	_db("yagmur", o.gok.yagmur * (0.42 if _ic else 0.24), 1.0, dt); _db("perdo_korna", 0.5 if not jet and not u.yerde and (rad_to_deg(u.alfa) > p.as + p.asf * u.flap - 3.0 or u.perdovites) and u.ias > 8 else 0.0, 1.0, dt); _db("flap", 0.22 if absf(u.flap - u.flap_h) > 0.004 else 0.0, 0.9, dt)
	if p.takim and _tak0 != u.takim_h: cal("takim", -5.0); _tak0 = u.takim_h
	if not u.yerde:
		var y := u.hava_yuk
		if u.v.y < -0.3 and u.v.y > -14.0 and _yuk0 < 9000.0 and o.hud.uyari == "":
			for e in ([500, 100, 50, 30, 20, 10] if jet else [100, 50, 20, 10]):
				if _yuk0 > e and y <= e: konus("i%d" % e); break
		_yuk0 = y
	else: _yuk0 = 9999.0
