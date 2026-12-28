class_name Pilot
extends RefCounted
## Girdi → kumanda: kolay mod (açı tutmalı), gerçekçi mod ve otomatik pilot
var u: Ucus; var kolay := true; var cubuk := Vector2.ZERO; var dumen := 0.0     # x: sağ, y: burun yukarı
var op := false; var op_bas := 0.0; var op_irt := 600.0; var op_hiz := 0.0; var op_gaz := false; var op_mod := "BAŞ"; var ils: Dictionary = {}; var _iy := 0.0; var _ir := 0.0; var _ih := 0.0; var _hd := 0.0; var _yat := 0.0; var _yun := 0.0; var gs_sapma := 0.0; var loc_sapma := 0.0; var ils_uz := 0.0; var ils_var := false; var _fp := 0.0; var _af := 0.0; var _bos := false; var _yer := true; var _yt := 0.0
func sifirla() -> void: _iy = 0; _ir = 0; _ih = 0; op = false; cubuk = Vector2.ZERO; dumen = 0; _yat = 0; _yun = 0; ils_var = false; ils_uz = 0.0; _bos = false; _yer = true
func ac() -> void:
	op = not op
	if op: op_bas = roundf(u.iz()); op_irt = roundf(u.y / 50.0) * 50.0; op_hiz = maxf(u.ias, u.p.vapp * 1.1); op_gaz = true; op_mod = "BAŞ"; _iy = u.trim; _ih = 0; _ir = clampf(u.gaz, 0.0, 0.9)
func ils_guncelle() -> void:
	ils_var = false; if ils.is_empty(): return
	var dx: float = u.x - ils.x; var dz: float = u.z - ils.z; var s: float = -(dx * ils.dx + dz * ils.dz); var t: float = -dx * ils.dz + dz * ils.dx; ils_uz = s; if s < (-3200.0 if u.hava_yuk < 70.0 else -200.0) or s > 32000.0: return
	ils_var = absf(t) < maxf(s, 500.0) * 0.6; loc_sapma = rad_to_deg(atan2(t, s + 3000.0)); gs_sapma = rad_to_deg(atan2(u.y - 2.0 - ils.y, maxf(s + 300.0, 30.0))) - 3.0
func guncelle(dt: float) -> void:
	ils_guncelle(); var p := u.p; u.saglam = 1.45 if kolay else 1.0; var ya := u.yatis(); var yu := u.yunus(); var qf := clampf(pow(p.vapp / maxf(u.ias, 12.0), 2.0), 0.10, 2.2)
	if op and not u.yerde: _otopilot(dt, ya, yu, qf); return
	if op and op_gaz: u.gaz = 0.0
	_yt = _yt + dt if u.yerde else 0.0; if op and _yt > 1.5: op = false
	var c := cubuk
	if kolay and not u.yerde:
		var hy: float = signf(c.x) * pow(absf(c.x), 1.25) * p.aci; var tut := clampf(1.0 - absf(c.x) * 9.0, 0, 1); if tut > 0 and absf(ya) < 7.0: hy = 0.0
		elif tut > 0: hy = lerpf(0.0, _yat, exp(-dt * 0.8))
		_yat = move_toward(_yat, hy, dt * p.aci * 2.6); var hp: float = signf(c.y) * pow(absf(c.y), 1.2) * p.yunus
		if _yer: _fp = 5.5 if not p.jet else 7.0; _bos = true; _yun = yu; _yer = false
		_af = lerpf(_af, clampf(rad_to_deg(u.alfa), -6.0, 13.0), 1.0 - exp(-dt * 1.2))
		if absf(c.y) < 0.04:
			if not _bos: var f0 := _fpa(); _fp = 0.0 if absf(f0) < 1.3 else clampf(f0, -14.0, 13.0); _bos = true
			_yun = move_toward(_yun, clampf(_fp + _af * cos(deg_to_rad(ya)), -16.0, 18.0), dt * 6.0)
		else: _bos = false; _yun = move_toward(_yun, _af + hp, dt * p.yunus * 2.2)
		var hd := _yun; var vs := u.vs()
		if u.ias < vs * 1.12: hd = minf(hd, lerpf(-6.0, hd, clampf((u.ias / vs - 0.94) / 0.18, 0, 1)))
		if u.ias > p.vne * 0.95: hd = maxf(hd, 3.0)
		_aci(dt, clampf(_yat, -p.aci, p.aci), hd, ya, yu, qf)
	else:
		_yer = u.yerde
		var e := signf(c.y) * pow(absf(c.y), 1.35); var a := signf(c.x) * pow(absf(c.x), 1.3); u.kum = Vector3(a, dumen, e); _yat = ya; _yun = yu
		if kolay: # yerde: yardımla düz koşu
			u.kum.y = clampf(dumen + c.x * 0.55 + _pist_tut(), -1, 1)
			if p.m > 20000.0 and u.teker_hiz > 20.0: u.spoyler = 1.0 if u.gaz < 0.10 else (0.0 if u.gaz > 0.35 else u.spoyler)
			u.kum.x = clampf(-ya * 0.03, -0.4, 0.4); _iy = 0.0
			if u.gaz < 0.45 and absf(c.y) < 0.06 and u.teker_hiz > 12.0: u.kum.z = clampf((0.4 - yu) * 0.09 - 0.12, -0.55, 0.05)
			if u.ias > p.vr * 0.97 and c.y > -0.1 and u.gaz > 0.6: u.kum.z = maxf(u.kum.z, clampf((9.0 - yu) * 0.10 - u.w.x * 0.9, 0, 0.85))
## kolay modda, pilot dokunmuyorsa pist ortasını tutar
func _pist_tut() -> float:
	if ils.is_empty() or absf(cubuk.x) > 0.06 or absf(dumen) > 0.06 or u.teker_hiz < 2.0: return 0.0
	var dx: float = u.x - ils.x; var dz: float = u.z - ils.z; var t: float = -dx * ils.dz + dz * ils.dx; var s: float = dx * ils.dx + dz * ils.dz; if absf(t) > 60.0 or s < -150.0 or s > float(ils.get("boy", 4000.0)) + 100.0: return 0.0
	var e := wrapf(rad_to_deg(atan2(ils.dx, -ils.dz)) - clampf(t * 0.55, -7.0, 7.0) - u.bas(), -180, 180); if absf(e) > 45.0: return 0.0
	return clampf(e * (0.075 if not u.p.jet else 0.11) - rad_to_deg(-u.w.y) * 0.06, -0.8, 0.8)
func _fpa() -> float: return rad_to_deg(asin(clampf(u.v.y / maxf(u.v.length(), 5.0), -1, 1)))
func _aci(dt: float, hr: float, hp: float, ya: float, yu: float, qf: float) -> void:
	var p := u.p; var buyuk: bool = p.m > 20000.0; var hrz := clampf((hr - ya) * (1.7 if not buyuk else 0.9), -70, 70); var pr := rad_to_deg(-u.w.z); u.kum.x = clampf((hrz - pr) * (0.020 if not buyuk else 0.050) * minf(qf, 1.4), -1, 1)
	var hq := clampf((hp - yu) * (1.6 if not buyuk else 0.75), -14, 14) * cos(deg_to_rad(ya)) + rad_to_deg(9.81 / maxf(u.tas, 15.0)) * tan(deg_to_rad(clampf(absf(ya), 0, 68))) * sin(deg_to_rad(absf(ya))); var qr := rad_to_deg(u.w.x); var er := hq - qr; _iy = clampf(_iy + er * dt * (0.055 if not buyuk else 0.075) * qf, -0.9, 0.9); u.kum.z = clampf(er * (0.055 if not buyuk else 0.13) * qf + _iy, -1, 1)
	var rk := rad_to_deg(-u.w.y) - rad_to_deg(9.81 / maxf(u.tas, 15.0) * sin(deg_to_rad(clampf(ya, -75, 75)))); u.kum.y = clampf(dumen + rad_to_deg(u.beta) * 0.040 * clampf(qf, 0.12, 1.0) - rk * 0.014 * clampf(qf, 0.2, 1.0), -1, 1)
	if u.perdovites: u.kum.z = minf(u.kum.z, -0.15)
func _otopilot(dt: float, ya: float, yu: float, qf: float) -> void:
	var p := u.p; var hb := op_bas; var hvs := clampf((op_irt - u.y) * (0.16 if not p.jet else 0.11), -(4.0 if not p.jet else 9.0), 3.6 if not p.jet else 11.0)
	if op_mod == "ILS" and (ils_var or (u.hava_yuk < 40.0 and not ils.is_empty())):
		var b0 := rad_to_deg(atan2(ils.dx, -ils.dz)); var t := tan(deg_to_rad(loc_sapma)) * (ils_uz + 3000.0); _hd = clampf(_hd + t * dt * 0.0012, -6, 6); hb = b0 - clampf(t * clampf(1400.0 / maxf(ils_uz, 900.0), 0.045, 0.10) + _hd, -38, 38); var yk: float = (ils_uz + 300.0) * tan(deg_to_rad(3.0)) + ils.y + 2.0
		if u.y > yk - 60.0 or ils_uz < 9000.0: hvs = -u.teker_hiz * tan(deg_to_rad(3.0)) + clampf((yk - u.y) * 0.13, -3.5, 3.0)
		_ils_hazirla()
		if u.hava_yuk < _palye() and ils_uz < 900.0: hvs = -clampf((0.125 if p.jet else 0.20) * u.hava_yuk + 0.45, 0.45, 3.4 if p.jet else 1.8); op_hiz = p.vapp * (0.90 if u.hava_yuk < 5.0 else 0.97)
		if u.yerde: op = false; return
	var son: bool = op_mod == "ILS" and u.hava_yuk < _palye() and ils_uz < 900.0; if not son: op_hiz = maxf(op_hiz, u.vs() * 1.17)
	var dh := wrapf(hb - u.iz(), -180, 180); var hr: float = clampf(dh * (1.3 if not p.jet else 1.5), -minf(p.aci, 28.0), minf(p.aci, 28.0)); _yat = move_toward(_yat, hr, dt * 9.0); var ev := hvs - u.v.y; _ih = clampf(_ih + ev * dt * 0.35, -8, 14); var hp := clampf(_ih + ev * (1.1 if not p.jet else (1.15 if son else 0.62)), -9.0, 13.0); var al := rad_to_deg(u.alfa); if al > p.as * 0.66 and not son: hp = minf(hp, yu - (al - p.as * 0.66) * 1.5)
	_yun = move_toward(_yun, hp, dt * (6.0 if not son else 9.0)); _aci(dt, _yat, _yun, ya, yu, qf)
	if op_gaz: var eh := op_hiz - u.ias; _ir = clampf(_ir + eh * dt * 0.012, 0.0, 1.0); u.gaz = clampf(_ir + eh * 0.055, 0.0, 1.0); if al > p.as * 0.72 and not son: u.gaz = 1.0

func _palye() -> float: return 7.0 if not u.p.jet else (24.0 if u.p.m > 20000.0 else 15.0)
## ILS'e bağlıyken yaklaşma hızı; kolay modda flap ve iniş takımı da kendiliğinden açılır
func _ils_hazirla() -> void:
	var p := u.p; var j: bool = p.jet; var a := clampf((ils_uz - (3500.0 if j else 900.0)) / (12500.0 if j else 5000.0), 0.0, 1.0)
	if u.hava_yuk > 15.0 or ils_uz > 900.0: op_hiz = minf(op_hiz, maxf(p.vapp * lerpf(1.02, 1.55, a), u.vs() * 1.20))
	if not kolay: return
	var es: Array = [13500.0, 9000.0, 6200.0] if p.m > 20000.0 else ([11000.0, 8000.0, 4500.0] if j else [5000.0, 2600.0, 1500.0])
	if u.ias < p.vfe * 0.97:
		for i in 3: if ils_uz < es[i]: u.flap_h = maxf(u.flap_h, [0.5, 0.75, 1.0][i] if j else [0.33, 0.66, 1.0][i])
	if p.takim and ils_uz < es[1]: u.takim_h = 1.0
