class_name Ucus
extends RefCounted
## 6 serbestlik dereceli uçuş dinamiği. Eksenler: +x sağ, +y yukarı, −z ileri.
const RHO0 := 1.225
const TIP := {
	"marti": {"ad": "Martı M-20", "tur": "Pervaneli eğitim uçağı", "m": 1020.0, "S": 16.2, "b": 11.3, "c": 1.47, "I": Vector3(1825, 2667, 1285), "CL0": 0.29, "CLa": 4.75, "as": 15.5, "dCLf": 0.62, "asf": -2.0, "CD0": 0.029, "k": 0.053, "CDf": 0.062, "CDg": 0.0,
		"Cm0": 0.035, "Cma": -1.05, "Cmq": -13.0, "Cmde": 1.15, "Cmf": -0.055, "CYb": -0.42, "Clb": -0.075, "Clp": -0.48, "Clr": 0.10, "Clda": 0.155, "Cnb": 0.075, "Cnr": -0.115, "Cnp": -0.03, "Cndr": 0.072, "Cnda": -0.012,
		"jet": false, "guc": 134000.0, "Ts": 2750.0, "vmp": 88.0, "rpm0": 700.0, "rpm1": 2650.0, "spool": 2.2, "yakit": 160.0, "tuketim": 0.0098,
		"teker": [[Vector3(0, -1.395, -1.59), 34000.0, 3600.0, true, false], [Vector3(1.30, -1.395, 0.48), 52000.0, 5200.0, false, true], [Vector3(-1.30, -1.395, 0.48), 52000.0, 5200.0, false, true]],
		"govde": [Vector3(0, -0.60, -1.9), Vector3(0, 0.0, 5.3), Vector3(5.6, 1.4, 0.2), Vector3(-5.6, 1.4, 0.2), Vector3(0, 1.1, 0), Vector3(0, -0.2, -2.4)], "fren": 0.52, "donus": 24.0, "vr": 28.0, "vs0": 23.5, "vapp": 34.0, "vne": 82.0, "vfe": 48.0, "sertvs": 4.2, "flapk": 3, "takim": false, "aci": 45.0, "yunus": 20.0, "hizm": 58.0},
	"bogazici": {"ad": "Boğaziçi B-200", "tur": "Çift motorlu yolcu jeti", "m": 61000.0, "S": 124.0, "b": 35.0, "c": 4.2, "I": Vector3(3.3e6, 4.6e6, 1.5e6), "CL0": 0.24, "CLa": 5.1, "as": 15.0, "dCLf": 1.05, "asf": 0.0, "CD0": 0.0205, "k": 0.044, "CDf": 0.075, "CDg": 0.019,
		"Cm0": 0.02, "Cma": -1.25, "Cmq": -24.0, "Cmde": 1.35, "Cmf": -0.10, "CYb": -0.75, "Clb": -0.12, "Clp": -0.46, "Clr": 0.14, "Clda": 0.085, "Cnb": 0.14, "Cnr": -0.24, "Cnp": -0.02, "Cndr": 0.095, "Cnda": 0.0,
		"jet": true, "guc": 0.0, "Ts": 236000.0, "vmp": 0.0, "rpm0": 22.0, "rpm1": 100.0, "spool": 0.42, "yakit": 9500.0, "tuketim": 1.45,
		"teker": [[Vector3(0, -3.55, -13.6), 1.1e6, 1.1e5, true, false], [Vector3(3.8, -3.55, 1.7), 2.5e6, 2.6e5, false, true], [Vector3(-3.8, -3.55, 1.7), 2.5e6, 2.6e5, false, true]],
		"govde": [Vector3(0, -1.9, -17), Vector3(0, -0.2, 16.5), Vector3(17.4, 1.0, 5.0), Vector3(-17.4, 1.0, 5.0), Vector3(5.8, -2.45, -4.2), Vector3(-5.8, -2.45, -4.2), Vector3(0, 2.2, 0)], "fren": 0.46, "donus": 62.0, "vr": 71.0, "vs0": 53.0, "vapp": 69.0, "vne": 180.0, "vfe": 103.0, "sertvs": 5.0, "flapk": 4, "takim": true, "aci": 33.0, "yunus": 18.0, "hizm": 128.0},
	"poyraz": {"ad": "Poyraz P-1", "tur": "Jet eğitim uçağı", "m": 5400.0, "S": 21.5, "b": 9.6, "c": 2.4, "I": Vector3(24000, 29000, 7600), "CL0": 0.12, "CLa": 4.3, "as": 19.0, "dCLf": 0.55, "asf": 0.0, "CD0": 0.0195, "k": 0.085, "CDf": 0.07, "CDg": 0.022,
		"Cm0": 0.01, "Cma": -0.55, "Cmq": -9.0, "Cmde": 1.0, "Cmf": -0.03, "CYb": -0.7, "Clb": -0.07, "Clp": -0.36, "Clr": 0.09, "Clda": 0.105, "Cnb": 0.13, "Cnr": -0.24, "Cnp": -0.02, "Cndr": 0.085, "Cnda": 0.0,
		"jet": true, "guc": 0.0, "Ts": 30500.0, "vmp": 0.0, "rpm0": 28.0, "rpm1": 100.0, "spool": 0.75, "yakit": 1700.0, "tuketim": 0.34,
		"teker": [[Vector3(0, -1.75, -3.9), 1.6e5, 1.4e4, true, false], [Vector3(1.35, -1.75, 0.75), 3.0e5, 2.6e4, false, true], [Vector3(-1.35, -1.75, 0.75), 3.0e5, 2.6e4, false, true]],
		"govde": [Vector3(0, -0.6, -6.0), Vector3(0, 0.0, 5.2), Vector3(4.8, -0.2, 1.4), Vector3(-4.8, -0.2, 1.4), Vector3(0, 1.2, 0)], "fren": 0.5, "donus": 40.0, "vr": 57.0, "vs0": 46.0, "vapp": 63.0, "vne": 270.0, "vfe": 110.0, "sertvs": 5.5, "flapk": 2, "takim": true, "aci": 66.0, "yunus": 45.0, "hizm": 165.0}}
var p: Dictionary; var tip := "marti"
var x := 0.0; var y := 0.0; var z := 0.0      # çift duyarlıklı dünya konumu
var v := Vector3.ZERO; var b := Basis(); var w := Vector3.ZERO
var gaz := 0.0; var motor := 0.0; var flap := 0.0; var flap_h := 0.0; var takim := 1.0; var takim_h := 1.0; var fren := 0.0; var park := false; var trim := 0.0; var spoyler := 0.0; var ters := 0.0
var kum := Vector3.ZERO           # x: aileron(+sağ) y: rudder(+sağ) z: elevator(+burun yukarı)
var yuz := Vector3.ZERO
var ruzgar := Vector3.ZERO; var turb := 0.0; var _g := Vector3.ZERO; var _gw := Vector3.ZERO
var alfa := 0.0; var beta := 0.0; var tas := 0.0; var ias := 0.0; var gy := 1.0; var yerde := false; var yuk := [0.0, 0.0, 0.0]; var yakit := 0.0; var perdovites := false; var yakit_sinir := true
var zemin: Callable; var engel: Callable; var pist: Callable
var kaza := ""; var olay := []     # olay: "teker", vs, ...
var teker_hiz := 0.0; var hava_yuk := 0.0; var _havada := 0.0; var _kosu := 0.0
var saglam := 1.0   # kolay modda takım daha dayanıklı
var _clm := [1.3, 1.9]   # en büyük taşıma katsayısı: flap kapalı, tam açık
func kur(t: String) -> void:
	tip = t; p = TIP[t]; yakit = p.yakit * 0.7
	for f in 2:
		var en := 0.5
		for i in 48:
			var ad := i * 0.5; var ar := deg_to_rad(ad); var sg := 1.0 / (1.0 + exp(-(ad - (p.as + p.asf * f)) * 1.1)); en = maxf(en, lerpf(p.CL0 + p.CLa * ar + p.dCLf * f, 1.05 * sin(2.0 * ar), sg))
		_clm[f] = en
## şu anki flapla tutunma kaybı hızı (gösterge hızı, m/s)
func vs() -> float: return sqrt(2.0 * float(p.m) * 9.80665 / (RHO0 * float(p.S) * lerpf(_clm[0], _clm[1], flap)))
func konum() -> Vector3: return Vector3(x, y, z)
func yerlestir(px: float, pz: float, bas: float, yuk_: float = -1.0, hiz := 0.0, yunus := 0.0) -> void:
	x = px; z = pz; w = Vector3.ZERO; kaza = ""; olay.clear(); perdovites = false; b = Basis(Vector3.UP, -deg_to_rad(bas)) * Basis(Vector3.RIGHT, deg_to_rad(yunus)); var g: float = zemin.call(px, pz)
	if yuk_ < 0: y = g - p.teker[1][0].y - 0.02; v = Vector3.ZERO; takim = 1.0; takim_h = 1.0; yerde = true; _havada = 0.0
	else: y = yuk_; v = -b.z * hiz; yerde = false; takim_h = 0.0 if p.takim else 1.0; takim = takim_h; _havada = 99.0
	hava_yuk = y - g + p.teker[1][0].y; tas = v.length(); ias = tas * sqrt(exp(-y / 8900.0)); teker_hiz = tas
func adim(dt: float) -> void:
	var n := 4; var h := dt / n
	_turbulans(dt); flap = move_toward(flap, flap_h, dt * (0.16 if p.jet else 0.28)); takim = move_toward(takim, takim_h, dt * 0.16)
	var hz := 5.0 if p.jet and p.m > 20000 else 9.0; yuz = yuz.lerp(kum, 1.0 - exp(-hz * dt)); motor = lerpf(motor, gaz if yakit > 0 else 0.0, 1.0 - exp(-p.spool * dt * (1.0 if not p.jet else 0.55 + motor)))
	if yakit_sinir: yakit = maxf(yakit - p.tuketim * (0.12 + 0.88 * motor) * dt, 0.0)
	for i in n: _alt(h)
	if yerde: _havada = 0.0
	else: _havada += dt
func _turbulans(dt: float) -> void:
	var s := turb * (1.0 + 1.6 * exp(-hava_yuk / 220.0)) * clampf(hava_yuk / 6.0, 0.0, 1.0); var a := exp(-dt / 0.9); _g = _g * a + Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * s * sqrt(1.0 - a * a); a = exp(-dt / 0.35); _gw = _gw * a + Vector3(randfn(0, 1), randfn(0, 0.6), randfn(0, 1.3)) * s * 0.020 * sqrt(1.0 - a * a)
func _alt(h: float) -> void:
	var rho := RHO0 * exp(-y / 8900.0); var g0: float = zemin.call(x, z); hava_yuk = y - g0 + p.teker[1][0].y; var rz := ruzgar * clampf(0.45 + 0.55 * hava_yuk / 120.0, 0.45, 1.35) + _g
	var va := b.transposed() * (v - rz); tas = va.length(); var F := Vector3.ZERO; var M := Vector3.ZERO; var U := -va.z; ias = maxf(U, 0.0) * sqrt(rho / RHO0)
	var q := 0.5 * rho * tas * tas; var S: float = p.S; var pr := -w.z + _gw.z; var qr := w.x + _gw.x; var rr := -w.y + _gw.y
	# itki
	var T: float
	if p.jet:
		T = p.Ts * pow(motor, 1.55) * pow(rho / RHO0, 0.72) * (1.0 - 0.25 * clampf(tas / 300.0, 0, 1))
		T = maxf(T, p.Ts * 0.035 * float(yakit > 0))
		if ters > 0.5 and yerde: T = -T * 0.42
	else:
		var gu: float = p.guc * (0.02 + 0.98 * pow(motor, 1.35)) * (rho / RHO0)
		T = minf(p.Ts * (0.10 + 0.90 * motor) * (1.0 - 0.42 * tas / p.vmp), gu * 0.80 / maxf(tas, 1.0)) - p.Ts * 0.10 * (1.0 - motor) * clampf(tas / 45.0, 0, 1.2)
		if yakit <= 0: T = -p.Ts * 0.06 * clampf(tas / 45.0, 0, 1)
	F += Vector3(0, 0, -T)
	if tas > 0.6:
		var vh := va / tas; alfa = atan2(-va.y, U); beta = asin(clampf(vh.x, -1, 1)); var ad := rad_to_deg(alfa)
		var ast: float = p.as + p.asf * flap; var sig := 1.0 / (1.0 + exp(-(absf(ad) - ast) * 1.1)); sig = clampf(sig, 0, 1); var CLl: float = p.CL0 + p.CLa * alfa + p.dCLf * flap; var CLs := 1.05 * sin(2.0 * alfa); var CL := lerpf(CLl, CLs, sig) * (1.0 - 0.75 * spoyler * float(p.jet)); perdovites = sig > 0.45 and tas > 8.0 and not yerde
		var ye := 1.0 - 0.62 * exp(-3.6 * maxf(hava_yuk, 0.0) / p.b); var CD: float = p.CD0 + p.k * CLl * CLl * ye * (1.0 - sig) + sig * (0.10 + 1.7 * sin(alfa) * sin(alfa)) + p.CDf * flap * flap + p.CDg * takim + 0.07 * spoyler + 0.6 * beta * beta
		if p.jet: CD += 0.09 * smoothstep(0.80, 0.93, tas / 320.0)
		F += Vector3.RIGHT.cross(vh).normalized() * q * S * CL - vh * q * S * CD + Vector3(q * S * p.CYb * beta, 0, 0)
		var bv: float = p.b / (2.0 * maxf(tas, 12.0)); var cv: float = p.c / (2.0 * maxf(tas, 12.0)); var et := 1.0 + (0.0 if p.jet else 1.9 * motor * clampf(1.0 - tas / 55.0, 0, 1)); var qk := q + (0.0 if p.jet else motor * motor * 95.0 * clampf(1.0 - tas / 40.0, 0, 1)); var sk := 1.0 - 0.72 * sig
		var Cl: float = p.Clb * beta + p.Clp * pr * bv * (1.0 - 1.25 * sig) + p.Clr * rr * bv + p.Clda * yuz.x * sk; var Cm: float = p.Cm0 + p.Cma * clampf(alfa, -0.6, 0.6) + p.Cmq * qr * cv * et + p.Cmf * flap - 0.35 * sig * signf(alfa); var Cn: float = p.Cnb * beta * et + p.Cnr * rr * bv * et + p.Cnp * pr * bv + p.Cnda * yuz.x
		if sig > 0.3 and not yerde: Cl += (0.022 * signf(beta + 0.03 * sin(x * 0.05))) * sig
		M += Vector3(q * S * p.c * Cm + qk * S * p.c * p.Cmde * clampf(yuz.z + trim, -1.2, 1.2) * 0.42 * (1.0 - 0.5 * sig), -(q * S * p.b * Cn + qk * S * p.b * p.Cndr * yuz.y), -(q * S * p.b * Cl))
		if not p.jet: M += Vector3(0, 0, motor * 210.0 * (1.0 - clampf(tas / 60.0, 0, 1)) * 0.6)
	else: alfa = 0.0; beta = 0.0
	# iniş takımı
	var Fw := Vector3(0, -9.80665 * p.m, 0) + b * F; var yd := false
	if hava_yuk < 9.0:
		var up := Vector3.UP; var top := 0.0; var kaygan := 0.8
		for i in 3:
			var t = p.teker[i]; var r: Vector3 = b * t[0]; var gx: float = zemin.call(x + r.x, z + r.z); var d := gx - (y + r.y)
			if d > 0.0 and takim > 0.9:
				yd = true; var vp := v + (b * w).cross(r); var fn := clampf(t[1] * d - t[2] * vp.y, 0.0, p.m * 45.0); if i == 0 and p.jet: fn = clampf(fn, 0.0, p.m * 14.0)
				var il := -b.z; if t[3]: il = il.rotated(up, -deg_to_rad(p.donus) * kum.y * clampf(1.0 - teker_hiz / (32.0 if not p.jet else 45.0), 0.10, 1.0))
				il = Vector3(il.x, 0, il.z).normalized(); var ya := il.cross(up); var vi := vp.dot(il); var vy := vp.dot(ya); var mu := kaygan * (1.0 if pist.call(x, z) else 0.62); var roll := 0.018 if pist.call(x, z) else 0.075
				var fb: float = p.fren * maxf(fren, 1.0 if park else 0.0) if t[4] else 0.0; var fi := -clampf(vi * 2.2, -1, 1) * fn * (roll + fb); if absf(vi) < 0.25 and (park or fren > 0.5): fi = -vi * p.m * 3.0
				var fy := -clampf(vy * (3.2 if absf(vi) > 3.0 else 1.8), -1, 1) * fn * mu; var ft := up * fn + il * fi + ya * fy; Fw += ft; M += b.transposed() * r.cross(ft); top += fn
			yuk[i] = maxf(d, 0.0)
		if yd and not yerde: olay.append({"tur": "teker", "vs": -v.y, "g": top / (p.m * 9.81), "hava": _havada, "hiz": Vector2(v.x, v.z).length()}); if -v.y > p.sertvs * saglam and _havada > 1.0: kaza = "Çok sert iniş: iniş takımı kırıldı"
		for r0 in p.govde:
			var r: Vector3 = b * r0; if zemin.call(x + r.x, z + r.z) > y + r.y + 0.05: 
				var sp := v.length(); if sp > 6.0 or r0.x != 0.0 and sp > 3.0: kaza = "Yere çarptın" if hava_yuk > 1.5 or -v.y > 3 else ("Kanat yere sürttü" if r0.x != 0.0 else "Gövde yere sürttü")
				else: v *= 0.9
	yerde = yd; teker_hiz = Vector2(v.x, v.z).length()
	# tümlev
	var ac: Vector3 = Fw / float(p.m); gy = lerpf(gy, (b.transposed() * (ac + Vector3(0, 9.80665, 0))).y / 9.80665, 0.12); v += ac * h; var I: Vector3 = p.I; var Lw := Vector3(I.x * w.x, I.y * w.y, I.z * w.z); var dw := M - w.cross(Lw); w += Vector3(dw.x / I.x, dw.y / I.y, dw.z / I.z) * h; w = w.limit_length(6.0)
	if yd and teker_hiz < 0.4 and motor < 0.25: w *= 0.96; if park or fren > 0.5: v = Vector3(v.x * 0.9, v.y, v.z * 0.9)
	x += v.x * h; y += v.y * h; z += v.z * h; var wl := w.length(); if wl > 1e-6: b = (b * Basis(w / wl, wl * h)).orthonormalized()
	if hava_yuk < 260.0 and hava_yuk > -2.0:
		var e: float = engel.call(x, z, y); if e > 0.5: kaza = "Yapıya çarptın"
	if y < 0.4 - p.teker[1][0].y * 0.6 and zemin.call(x, z) < 0.3 and not yd: kaza = "Denize düştün"
func yunus() -> float: return rad_to_deg(asin(clampf(-b.z.y, -1, 1)))
func yatis() -> float: return rad_to_deg(atan2(-b.x.y, b.y.y))
func bas() -> float: return fposmod(rad_to_deg(atan2(-b.z.x, b.z.z)), 360.0)
func iz() -> float: return fposmod(rad_to_deg(atan2(v.x, -v.z)), 360.0) if teker_hiz > 2 else bas()
