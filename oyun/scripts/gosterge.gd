class_name Gosterge
extends Control
## Cam kokpit: ana uçuş ekranı, hareketli harita/motor ekranı ve yedek kadranlar (1280x960)
var u: Ucus; var pl: Pilot; var al: Alan; var harita: Texture2D; var menzil := 9000.0; var rota: Array = []; var isaret: Array = []
var fs: Font = preload("res://font/B612Mono-Bold.ttf"); var fb: Font = preload("res://font/Barlow-SemiBold.ttf"); var fc: Font = preload("res://font/BarlowCondensed-SemiBold.ttf")
const CY := Color(0.25, 0.92, 0.95); const MG := Color(0.95, 0.35, 0.95); const GR := Color(0.25, 0.95, 0.35); const AM := Color(1.0, 0.72, 0.15); const RD := Color(1.0, 0.2, 0.18); const WH := Color(0.96, 0.97, 0.98)
var _mini := -1.0; var _my := 1.0; var _ms := 0
func mini(mz: float, yz: float) -> void: _mini = mz; _my = yz; _ms += 1; if _ms % 3 == 1: queue_redraw()
func _draw() -> void:
	if u == null: return
	if _mini > 0.0: harita_ciz(Rect2(Vector2.ZERO, size), Vector2(u.x, u.z), _mini, false, _my); return
	draw_rect(Rect2(0, 0, 1280, 960), Color(0.01, 0.012, 0.016)); pfd(Rect2(0, 0, 640, 480)); mfd(Rect2(640, 0, 640, 480))
	if u.tip == "poyraz": hud_ciz(Rect2(0, 480, 640, 480))
	else: _kadran_hiz(Vector2(160, 640)); _kadran_ufuk(Vector2(480, 640)); _kadran_irt(Vector2(800, 640))
	if u.p.jet: _motor_jet(Rect2(960, 480, 320, 320))
func _y(t: String, p: Vector2, s: int, c := WH, a := 0, f: Font = null) -> void:
	var ff := fs if f == null else f; var w := ff.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; var x := p.x - (0.0 if a == 0 else (w * 0.5 if a == 1 else w)); draw_string(ff, Vector2(x, p.y + s * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
static func _kirp(pts: PackedVector2Array, r: Rect2) -> Array: return Geometry2D.intersect_polygons(pts, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]))
func ufuk(r: Rect2, o: Vector2, pxd: float) -> void:
	var ro := -deg_to_rad(u.yatis()); var yu := u.yunus(); var ax := Vector2(cos(ro), sin(ro)); var ay := Vector2(-sin(ro), cos(ro)); var h := o + ay * yu * pxd; var B := 2200.0
	draw_rect(r, Color(0.09, 0.38, 0.78)); for q in _kirp(PackedVector2Array([h - ax * B, h + ax * B, h + ax * B - ay * 90, h - ax * B - ay * 90]), r): draw_colored_polygon(q, Color(0.30, 0.58, 0.90, 0.45))
	for q in _kirp(PackedVector2Array([h - ax * B, h + ax * B, h + ax * B + ay * B, h - ax * B + ay * B]), r): draw_colored_polygon(q, Color(0.43, 0.27, 0.12))
	for q in _kirp(PackedVector2Array([h - ax * B, h + ax * B, h + ax * B + ay * 60, h - ax * B + ay * 60]), r): draw_colored_polygon(q, Color(0.56, 0.38, 0.19, 0.6))
	draw_line(h - ax * 420, h + ax * 420, WH, 2.0, true)
	for k in range(-6, 7):
		if k == 0: continue
		var dg := k * 5.0; var c := h - ay * dg * pxd; if (c - o).length() > r.size.y * 0.36: continue
		var w := 46.0 if k % 2 == 0 else 22.0; draw_line(c - ax * w, c + ax * w, WH, 2.0, true); if k % 2 == 0: draw_set_transform(c, ro); _y(str(absi(int(dg))), Vector2(-w - 8, 0), 15, WH, 2); _y(str(absi(int(dg))), Vector2(w + 8, 0), 15); draw_set_transform(Vector2.ZERO, 0)
func pfd(r: Rect2) -> void:
	var o := r.position + Vector2(r.size.x * 0.5, 188); ufuk(Rect2(r.position, Vector2(r.size.x, 366)), o, 7.2); var ro := -deg_to_rad(u.yatis())
	# yatış yayı
	var R := 142.0; draw_arc(o, R, deg_to_rad(-150), deg_to_rad(-30), 48, WH, 2.0, true)
	for a in [-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60]: var d := Vector2(sin(deg_to_rad(a)), -cos(deg_to_rad(a))); draw_line(o + d * R, o + d * (R + (15 if absi(a) % 30 == 0 else 8)), WH, 2.0, true)
	draw_colored_polygon([o + Vector2(0, -R), o + Vector2(-9, -R - 15), o + Vector2(9, -R - 15)], WH); var dr := Vector2(sin(ro), -cos(ro)); var nr := Vector2(-dr.y, dr.x); draw_colored_polygon([o + dr * (R - 1), o + dr * (R - 16) + nr * 9, o + dr * (R - 16) - nr * 9], AM); var kay := clampf(-rad_to_deg(u.beta) * 2.4, -26, 26); draw_line(o + dr * (R - 22) + nr * (kay - 10), o + dr * (R - 22) + nr * (kay + 10), WH, 5.0, true)
	# uçak sembolü ve uçuş yolu
	for s in [-1, 1]: draw_colored_polygon([o + Vector2(s * 12, 8), o + Vector2(s * 74, 0), o + Vector2(s * 74, 9), o + Vector2(s * 40, 13)], AM)
	draw_rect(Rect2(o - Vector2(4, 4), Vector2(8, 8)), AM); if u.tas > 20 and not u.yerde: var f := o + Vector2(clampf(rad_to_deg(u.beta) * 7.2, -120, 120), clampf(rad_to_deg(u.alfa) * 7.2, -130, 130)).rotated(0); draw_arc(f, 7, 0, TAU, 20, GR, 2.0, true); draw_line(f + Vector2(7, 0), f + Vector2(19, 0), GR, 2.0); draw_line(f - Vector2(7, 0), f - Vector2(19, 0), GR, 2.0); draw_line(f - Vector2(0, 7), f - Vector2(0, 15), GR, 2.0)
	_serit_hiz(Rect2(r.position + Vector2(14, 58), Vector2(82, 262))); _serit_irt(Rect2(r.position + Vector2(r.size.x - 132, 58), Vector2(88, 262))); _vario(Rect2(r.position + Vector2(r.size.x - 40, 74), Vector2(30, 230)))
	# üst bilgi şeridi
	draw_rect(Rect2(r.position, Vector2(r.size.x, 34)), Color(0.03, 0.035, 0.045)); var m: String = ("OP  " + pl.op_mod + ("  İRT " + str(int(pl.op_irt)) if pl.op_mod != "ILS" else "")) if pl.op else ("KOLAY" if pl.kolay else "ELLE"); _y(m, r.position + Vector2(r.size.x * 0.5, 17), 21, GR if pl.op else CY, 1, fb)
	_y("RÜZGÂR %03d° %d" % [int(fposmod(rad_to_deg(atan2(-u.ruzgar.x, u.ruzgar.z)), 360)), int(u.ruzgar.length() * 3.6)], r.position + Vector2(12, 17), 17, WH, 0, fb); _y("YAS %d" % int(maxf(u.hava_yuk, 0)), r.position + Vector2(r.size.x - 12, 17), 17, WH, 2, fb)
	if u.perdovites: _y("PERDÖVİTES", o + Vector2(0, 74), 32, RD, 1, fb)
	if pl.ils_var: # ILS
		var gx := r.position.x + r.size.x - 148; draw_rect(Rect2(gx - 9, o.y - 82, 18, 164), Color(0, 0, 0, 0.5)); for k in [-2, -1, 1, 2]: draw_arc(Vector2(gx, o.y + k * 34), 4, 0, TAU, 12, WH, 1.5)
		var gy := o.y + clampf(pl.gs_sapma / 0.7 * 68, -78, 78); draw_colored_polygon([Vector2(gx, gy - 9), Vector2(gx + 7, gy), Vector2(gx, gy + 9), Vector2(gx - 7, gy)], MG); var ly := r.position.y + 336; draw_rect(Rect2(o.x - 84, ly - 9, 168, 18), Color(0, 0, 0, 0.5)); for k in [-2, -1, 1, 2]: draw_arc(Vector2(o.x + k * 34, ly), 4, 0, TAU, 12, WH, 1.5)
		draw_line(Vector2(o.x, ly - 9), Vector2(o.x, ly + 9), WH, 2); var lx := o.x + clampf(-pl.loc_sapma / 2.5 * 68, -78, 78); draw_colored_polygon([Vector2(lx - 9, ly), Vector2(lx, ly - 7), Vector2(lx + 9, ly), Vector2(lx, ly + 7)], MG); _y("ILS  %.1f km" % (pl.ils_uz / 1000.0), Vector2(o.x, ly - 21), 16, MG, 1, fb)
	# baş (HSI)
	var hr := Rect2(r.position + Vector2(0, 366), Vector2(r.size.x, 114)); draw_rect(hr, Color(0.025, 0.03, 0.038)); var hc := Vector2(o.x, r.position.y + 512); var HR := 132.0; draw_circle(hc, HR, Color(0.07, 0.08, 0.10)); var bs := u.bas()
	for k in 72:
		var a := deg_to_rad(k * 5.0 - bs); if cos(a) < 0.12: continue
		var d := Vector2(sin(a), -cos(a)); draw_line(hc + d * HR, hc + d * (HR - (13 if k % 2 == 0 else 7)), WH, 2.0, true); if k % 6 == 0: var t: String = {0: "K", 18: "D", 36: "G", 54: "B"}.get(k, str(k / 2)); draw_set_transform(hc + d * (HR - 27), a); _y(t, Vector2.ZERO, 19, WH if k % 18 else AM, 1); draw_set_transform(Vector2.ZERO, 0)
	var iz := deg_to_rad(u.iz() - bs); if absf(wrapf(iz, -PI, PI)) < 1.2: var d2 := Vector2(sin(iz), -cos(iz)); draw_line(hc + d2 * 40, hc + d2 * HR, MG, 2.0, true)
	if pl.op: var ob := deg_to_rad(pl.op_bas - bs); if absf(wrapf(ob, -PI, PI)) < 1.3: var d3 := Vector2(sin(ob), -cos(ob)); draw_circle(hc + d3 * (HR + 4), 6, CY)
	draw_colored_polygon([hc + Vector2(0, -HR + 2), hc + Vector2(-9, -HR - 13), hc + Vector2(9, -HR - 13)], AM); draw_rect(Rect2(hc.x - 34, hr.position.y + 72, 68, 30), Color(0, 0, 0)); draw_rect(Rect2(hc.x - 34, hr.position.y + 72, 68, 30), WH, false, 1.5); _y("%03d°" % int(roundf(bs)) if roundf(bs) < 360 else "000°", Vector2(hc.x, hr.position.y + 87), 23, WH, 1)
	_y("YHI  %d km/s" % int(u.teker_hiz * 3.6), hr.position + Vector2(16, 30), 19, GR, 0, fb); _y("GHI  %d km/s" % int(u.tas * 3.6), hr.position + Vector2(16, 56), 19, WH, 0, fb); _y("G  %.1f" % u.gy, hr.position + Vector2(16, 82), 19, WH if u.gy < 3 else AM, 0, fb)
	_y("FLAP %d" % int(roundf(u.flap * 100)), hr.end + Vector2(-16, -84), 19, WH if u.flap < 0.01 else CY, 2, fb); if u.p.takim: _y("TAKIM " + ("AÇIK" if u.takim > 0.98 else ("KAPALI" if u.takim < 0.02 else "HAREKETTE")), hr.end + Vector2(-16, -58), 19, GR if u.takim > 0.98 else (WH if u.takim < 0.02 else AM), 2, fb)
	_y("GAZ %d" % int(u.gaz * 100), hr.end + Vector2(-16, -32), 19, WH, 2, fb)
func _serit_hiz(r: Rect2) -> void:
	var h := u.ias * 3.6; var p := u.p; var k := r.size.y / 110.0; var cy := r.position.y + r.size.y * 0.5; draw_rect(r, Color(0, 0, 0, 0.46)); var Y := func(v): return clampf(cy - (v - h) * k, r.position.y, r.end.y)
	var x := r.end.x - 6; draw_rect(Rect2(x, Y.call(p.vne * 3.6), 6, Y.call(p.vs0 * 1.12 * 3.6) - Y.call(p.vne * 3.6)), GR); draw_rect(Rect2(x, Y.call(p.vfe * 3.6), 3, Y.call(p.vs0 * 3.6) - Y.call(p.vfe * 3.6)), WH); draw_rect(Rect2(x, r.position.y, 6, Y.call(p.vne * 3.6) - r.position.y), RD); draw_rect(Rect2(x, Y.call(p.vs0 * 3.6), 6, r.end.y - Y.call(p.vs0 * 3.6)), RD)
	var v0 := int(h / 10.0) * 10
	for i in range(-6, 7):
		var v := v0 + i * 10; var y: float = cy - (v - h) * k
		if v < 0 or y < r.position.y + 6 or y > r.end.y - 6: continue
		draw_line(Vector2(x - 10, y), Vector2(x, y), WH, 2)
		if v % 20 == 0: _y(str(v), Vector2(x - 15, y), 19, WH, 2)
	if pl.op and pl.op_gaz: var oy: float = Y.call(pl.op_hiz * 3.6); draw_colored_polygon([Vector2(r.end.x + 1, oy), Vector2(r.end.x + 11, oy - 8), Vector2(r.end.x + 11, oy + 8)], CY)
	if u.ias < p.vr * 1.05 and u.yerde: var ry: float = Y.call(p.vr * 3.6); _y("R", Vector2(r.end.x + 5, ry), 17, CY, 0, fb)
	draw_rect(Rect2(r.position.x - 6, cy - 21, r.size.x - 8, 42), Color(0, 0, 0)); draw_rect(Rect2(r.position.x - 6, cy - 21, r.size.x - 8, 42), RD if h > p.vne * 3.6 or (u.perdovites) else WH, false, 2); _y(str(int(h)), Vector2(r.end.x - 20, cy), 29, WH, 2); _y("km/s", Vector2(r.position.x + r.size.x * 0.5, r.position.y - 11), 15, Color(0.75, 0.8, 0.85), 1, fb)
func _serit_irt(r: Rect2) -> void:
	var h := u.y; var k := r.size.y / 340.0; var cy := r.position.y + r.size.y * 0.5; draw_rect(r, Color(0, 0, 0, 0.46)); var v0 := int(floor(h / 20.0)) * 20
	var gy := cy - (h - u.hava_yuk - h) * k; if gy < r.end.y: draw_rect(Rect2(r.position.x, gy, r.size.x, r.end.y - gy), Color(0.5, 0.28, 0.1, 0.7))
	for i in range(-9, 10):
		var v := v0 + i * 20; var y := cy - (v - h) * k
		if y < r.position.y + 6 or y > r.end.y - 6: continue
		draw_line(Vector2(r.position.x, y), Vector2(r.position.x + (12 if v % 100 == 0 else 7), y), WH, 2)
		if v % 100 == 0: _y(str(v), Vector2(r.position.x + 17, y), 19)
	if pl.op: var oy := clampf(cy - (pl.op_irt - h) * k, r.position.y, r.end.y); draw_colored_polygon([Vector2(r.position.x - 1, oy), Vector2(r.position.x - 11, oy - 8), Vector2(r.position.x - 11, oy + 8)], CY)
	draw_rect(Rect2(r.position.x + 12, cy - 21, r.size.x - 6, 42), Color(0, 0, 0)); draw_rect(Rect2(r.position.x + 12, cy - 21, r.size.x - 6, 42), WH, false, 2); _y(str(int(h)), Vector2(r.end.x, cy), 27, WH, 2); _y("metre", Vector2(r.position.x + r.size.x * 0.5, r.position.y - 11), 15, Color(0.75, 0.8, 0.85), 1, fb)
func _vario(r: Rect2) -> void:
	var cy := r.position.y + r.size.y * 0.5; var tam := 6.0 if not u.p.jet else 16.0; draw_rect(r, Color(0, 0, 0, 0.36)); for k in [-1.0, -0.5, 0.0, 0.5, 1.0]: draw_line(Vector2(r.position.x, cy - k * r.size.y * 0.46), Vector2(r.position.x + 8, cy - k * r.size.y * 0.46), WH, 2)
	var y := cy - clampf(u.v.y / tam, -1.05, 1.05) * r.size.y * 0.46; draw_line(Vector2(r.end.x, cy), Vector2(r.position.x + 6, y), GR, 3.0, true); if absf(u.v.y) > 0.4: _y("%+.1f" % u.v.y, Vector2(r.end.x + 2, (r.position.y - 12) if u.v.y > 0 else r.end.y + 12), 15, WH, 2)
# ---------------------------------------------- harita
func mfd(r: Rect2) -> void:
	var sol := 128.0 if not u.p.jet else 0.0; harita_ciz(Rect2(r.position + Vector2(sol, 0), r.size - Vector2(sol, 0)), Vector2(u.x, u.z), menzil, true); if sol > 0: _motor(Rect2(r.position, Vector2(sol, r.size.y)))
func harita_ciz(r: Rect2, m: Vector2, mz: float, ucakta: bool, yazi := 1.0) -> void:
	draw_rect(r, Color(0.10, 0.24, 0.36)); var o := r.position + r.size * 0.5; var k := r.size.y * 0.5 / mz; var t := harita.get_size().x / 81920.0; var src := Rect2((m.x + 40960.0 - r.size.x * 0.5 / k) * t, (m.y + 40960.0 - r.size.y * 0.5 / k) * t, r.size.x / k * t, r.size.y / k * t); var tam := Rect2(Vector2.ZERO, harita.get_size()); var kes := src.intersection(tam)
	if kes.size.x > 1 and kes.size.y > 1: var s := r.size / src.size; draw_texture_rect_region(harita, Rect2(r.position + (kes.position - src.position) * s, kes.size * s), kes, Color(0.80, 0.84, 0.88))
	var P := func(x: float, z: float) -> Vector2: return o + Vector2(x - m.x, z - m.y) * k
	for a in al.liste:
		for i in range(0, a["pist"].size(), 2):
			var p = a["pist"][i]; var q0: Vector2 = P.call(p["x"], p["z"]); var q1: Vector2 = P.call(p["x"] + p["dx"] * p["boy"], p["z"] + p["dz"] * p["boy"]); if r.grow(-4).has_point(q0) and r.grow(-4).has_point(q1): draw_line(q0, q1, WH, maxf(3.0, p["en"] * k), true)
		var c: Vector2 = P.call(a["x"], a["z"]); if r.grow(-20).has_point(c): draw_arc(c, 10, 0, TAU, 20, CY, 2.0, true); _y({"LTFM": "İST", "LTFJ": "SAW", "LTBA": "ISL", "LTBW": "HEZ", "LTBX": "SAM", "LTBP": "YAL"}.get(a["kod"], ""), c + Vector2(0, -20), int(18 * yazi), CY, 1, fb)
	for s in isaret:
		var c: Vector2 = P.call(s[1], s[2])
		if not r.grow(-24).has_point(c): continue
		draw_circle(c, 3.5 * yazi, AM)
		if mz < (26000.0 if ucakta else 5500.0) or (yazi > 1.1 and mz < 30000.0): _y(s[0], c + Vector2(0, 14 * yazi), int(15 * yazi), WH, 1, fc)
	for i in rota.size():
		var c: Vector2 = P.call(rota[i].x, rota[i].z)
		if not r.grow(-6).has_point(c): continue
		draw_arc(c, 8, 0, TAU, 16, MG, 2.5, true)
		if i > 0:
			var c0: Vector2 = P.call(rota[i - 1].x, rota[i - 1].z)
			if r.has_point(c0): draw_line(c0, c, MG, 2.0, true)
	var uc: Vector2 = P.call(u.x, u.z)
	if ucakta:
		for q in [0.5, 1.0]: draw_arc(uc, r.size.y * 0.5 * q * 0.92, 0, TAU, 64, Color(1, 1, 1, 0.28), 1.5, true)
	if r.has_point(uc):
		var a := deg_to_rad(u.bas()); var s := 13.0 * yazi
		var T := func(v: Vector2) -> Vector2: return uc + (v * s).rotated(a)
		draw_line(uc, uc + Vector2(0, -r.size.y * 0.30).rotated(deg_to_rad(u.iz())), Color(1, 1, 1, 0.6), 1.5, true); draw_colored_polygon([T.call(Vector2(0, -1.3)), T.call(Vector2(0.95, 1.0)), T.call(Vector2(0, 0.45)), T.call(Vector2(-0.95, 1.0))], Color(1, 0.85, 0.1)); draw_polyline([T.call(Vector2(0, -1.3)), T.call(Vector2(0.95, 1.0)), T.call(Vector2(0, 0.45)), T.call(Vector2(-0.95, 1.0)), T.call(Vector2(0, -1.3))], Color(0, 0, 0), 1.5, true)
	_y("K", r.position + Vector2(r.size.x - 22, 22), 20, WH, 1, fb); draw_colored_polygon([r.position + Vector2(r.size.x - 22, 34), r.position + Vector2(r.size.x - 29, 52), r.position + Vector2(r.size.x - 15, 52)], WH); _y("%d km" % int(mz / 1000.0), r.position + Vector2(12, r.size.y - 18), 18, WH, 0, fb)
func _cubuk(p: Vector2, w: float, ad: String, v: float, t: String, y0: float, y1: float) -> void:
	_y(ad, p + Vector2(0, 0), 15, Color(0.75, 0.8, 0.85), 0, fb); _y(t, p + Vector2(w, 0), 18, WH, 2); draw_rect(Rect2(p + Vector2(0, 13), Vector2(w, 5)), Color(0.2, 0.22, 0.25)); draw_rect(Rect2(p + Vector2(w * y0, 13), Vector2(w * (y1 - y0), 5)), GR); var x := p.x + w * clampf(v, 0, 1); draw_colored_polygon([Vector2(x, p.y + 12), Vector2(x - 6, p.y + 23), Vector2(x + 6, p.y + 23)], WH if v >= y0 and v <= y1 else AM)
func _motor(r: Rect2) -> void:
	draw_rect(r, Color(0.02, 0.025, 0.032)); draw_line(Vector2(r.end.x, r.position.y), r.end, Color(0.3, 0.33, 0.38), 2); var c := r.position + Vector2(64, 70); var rpm := lerpf(u.p.rpm0, u.p.rpm1, u.motor) * (1.0 + 0.0008 * u.tas); var f := clampf(rpm / 2900.0, 0, 1); draw_arc(c, 46, deg_to_rad(150), deg_to_rad(390), 40, Color(0.25, 0.27, 0.3), 7, true); draw_arc(c, 46, deg_to_rad(150 + 240 * 0.72), deg_to_rad(150 + 240 * 0.93), 20, GR, 7, true); draw_arc(c, 46, deg_to_rad(150 + 240 * 0.95), deg_to_rad(390), 10, RD, 7, true); var a := deg_to_rad(150 + 240 * f); draw_line(c, c + Vector2(cos(a), sin(a)) * 44, WH, 4, true); _y(str(int(rpm / 10) * 10), c + Vector2(0, 26), 22, WH, 1); _y("d/dk", c + Vector2(0, 44), 14, Color(0.75, 0.8, 0.85), 1, fb)
	var w := r.size.x - 24; var x := r.position.x + 12; var y := r.position.y + 150; _cubuk(Vector2(x, y), w, "YAKIT AKIŞ", u.motor * 0.8 + 0.1, "%d" % int(8 + 30 * u.motor), 0.05, 0.92); _cubuk(Vector2(x, y + 46), w, "YAĞ BAS.", 0.55 + 0.2 * u.motor, "%d" % int(52 + 16 * u.motor), 0.4, 0.85); _cubuk(Vector2(x, y + 92), w, "YAĞ ISI", 0.45 + 0.25 * u.motor, "%d" % int(76 + 18 * u.motor), 0.3, 0.86); _cubuk(Vector2(x, y + 138), w, "SİLİNDİR", 0.40 + 0.35 * u.motor, "%d" % int(150 + 62 * u.motor), 0.2, 0.85); _cubuk(Vector2(x, y + 200), w, "YAKIT kg", u.yakit / u.p.yakit, "%d" % int(u.yakit), 0.18, 1.0); _cubuk(Vector2(x, y + 246), w, "VOLT", 0.7, "28.1", 0.55, 0.85)
	_y("TRİM", Vector2(x, y + 292), 15, Color(0.75, 0.8, 0.85), 0, fb); draw_rect(Rect2(x, y + 304, w, 5), Color(0.2, 0.22, 0.25)); draw_colored_polygon([Vector2(x + w * (0.5 + u.kum.z * 0.45), y + 302), Vector2(x + w * (0.5 + u.kum.z * 0.45) - 6, y + 314), Vector2(x + w * (0.5 + u.kum.z * 0.45) + 6, y + 314)], CY)
func _motor_jet(r: Rect2) -> void:
	draw_rect(r, Color(0.02, 0.025, 0.032)); var ad: Array = ["1", "2"] if u.tip == "bogazici" else [""]
	for i in ad.size():
		var c := r.position + Vector2(82 + i * 156 if ad.size() > 1 else 160, 74); var n := lerpf(u.p.rpm0, u.p.rpm1, u.motor) + (0.3 if i == 0 else -0.2); draw_arc(c, 54, deg_to_rad(150), deg_to_rad(390), 40, Color(0.25, 0.27, 0.3), 6, true); draw_arc(c, 54, deg_to_rad(150), deg_to_rad(150 + 240 * clampf(n / 104.0, 0, 1)), 40, GR if n < 98 else AM, 6, true); _y("%.1f" % n, c + Vector2(0, 4), 25, WH, 1); _y("N1 " + ad[i], c + Vector2(0, 30), 15, Color(0.75, 0.8, 0.85), 1, fb)
	var x := r.position.x + 18; var w := r.size.x - 36; var y := r.position.y + 152; _cubuk(Vector2(x, y), w, "EGZOZ ISI °C", 0.35 + 0.5 * u.motor, str(int(360 + 420 * u.motor)), 0.1, 0.9); _cubuk(Vector2(x, y + 46), w, "YAKIT AKIŞ kg/s", 0.1 + 0.85 * u.motor, "%.2f" % (u.p.tuketim * (0.12 + 0.88 * u.motor)), 0.05, 0.98); _cubuk(Vector2(x, y + 92), w, "YAKIT kg", u.yakit / u.p.yakit, str(int(u.yakit)), 0.15, 1.0); _y("SPOYLER " + ("AÇIK" if u.spoyler > 0.5 else "KAPALI"), Vector2(x, y + 140), 17, AM if u.spoyler > 0.5 else WH, 0, fb); _y("TERS İTKİ" if u.ters > 0.5 else "", Vector2(x + w, y + 140), 17, AM, 2, fb)
# ---------------------------------------------- yedek kadranlar
func _taban(c: Vector2, R := 150.0) -> void: draw_circle(c, R, Color(0.02, 0.022, 0.026))
func _kadran_hiz(c: Vector2) -> void:
	_taban(c); var mx: float = u.p.vne * 3.6 * 1.12
	var A := func(v): return deg_to_rad(-60 + 320 * v / mx)
	draw_arc(c, 138, A.call(u.p.vs0 * 1.15 * 3.6) - PI * 0.5, A.call(u.p.vne * 0.8 * 3.6) - PI * 0.5, 40, GR, 8, true); draw_arc(c, 138, A.call(u.p.vne * 0.8 * 3.6) - PI * 0.5, A.call(u.p.vne * 3.6) - PI * 0.5, 20, AM, 8, true); draw_arc(c, 127, A.call(u.p.vs0 * 3.6) - PI * 0.5, A.call(u.p.vfe * 3.6) - PI * 0.5, 30, WH, 5, true)
	var st := 20 if mx < 400 else (50 if mx < 800 else 100); var v := 0
	while v < mx:
		var a: float = A.call(v); var d := Vector2(sin(a), -cos(a)); draw_line(c + d * 144, c + d * 122, WH, 3, true)
		if (v / st) % 2 == 0: _y(str(v), c + d * 98, 22, WH, 1)
		v += st
	_y("km/s", c + Vector2(0, 46), 20, WH, 1, fb); _ibre(c, A.call(minf(u.ias * 3.6, mx)), 118, 7)
func _ibre(c: Vector2, a: float, l: float, w: float) -> void: var d := Vector2(sin(a), -cos(a)); var n := Vector2(-d.y, d.x); draw_colored_polygon([c + d * l, c + d * l * 0.6 + n * w, c - d * 26 + n * w * 0.7, c - d * 26 - n * w * 0.7, c + d * l * 0.6 - n * w], WH); draw_circle(c, 13, Color(0.2, 0.21, 0.23))
func _kadran_ufuk(c: Vector2) -> void:
	_taban(c); var ro := -deg_to_rad(u.yatis()); var R := 132.0; var yu := clampf(u.yunus(), -24, 24) * 4.4; var n := 40; var a0 := asin(clampf(yu / R, -0.98, 0.98)); var g := PackedVector2Array(); var s := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(a0, PI - a0, float(i) / n); g.append(c + (Vector2(cos(a), sin(a)) * R).rotated(ro)); a = lerpf(PI - a0, TAU + a0, float(i) / n); s.append(c + (Vector2(cos(a), sin(a)) * R).rotated(ro))
	draw_colored_polygon(s, Color(0.16, 0.45, 0.82)); draw_colored_polygon(g, Color(0.42, 0.26, 0.12)); draw_line(g[0], g[-1], WH, 3, true)
	for k in [-20, -10, 10, 20]:
		var y: float = yu - k * 4.4
		if absf(y) < R * 0.8: draw_line(c + Vector2(-26, y).rotated(ro), c + Vector2(26, y).rotated(ro), WH, 2, true)
	for q in [-60, -30, -20, -10, 0, 10, 20, 30, 60]: var d := Vector2(sin(deg_to_rad(q)), -cos(deg_to_rad(q))); draw_line(c + d * 134, c + d * 148, WH, 3 if q % 30 == 0 else 2, true)
	draw_line(c + Vector2(-70, 0), c + Vector2(-24, 0), AM, 6, true); draw_line(c + Vector2(24, 0), c + Vector2(70, 0), AM, 6, true); draw_circle(c, 5, AM); var t := Vector2(0, -R).rotated(ro); draw_colored_polygon([c + t, c + t * 0.88 + Vector2(-8, 0).rotated(ro), c + t * 0.88 + Vector2(8, 0).rotated(ro)], AM)
func _kadran_irt(c: Vector2) -> void:
	_taban(c)
	for k in 50:
		var a := TAU * k / 50.0; var d := Vector2(sin(a), -cos(a)); draw_line(c + d * 146, c + d * (122 if k % 5 == 0 else 134), WH, 3 if k % 5 == 0 else 2, true)
		if k % 5 == 0: _y(str(k / 5), c + d * 100, 27, WH, 1)
	_y("%05d" % int(maxf(u.y, 0)), c + Vector2(0, 48), 24, WH, 1); _y("m", c + Vector2(0, -44), 18, WH, 1, fb); _ibre(c, TAU * fmod(u.y, 10000.0) / 10000.0, 70, 9); _ibre(c, TAU * fmod(u.y, 1000.0) / 1000.0, 118, 6)
# ---------------------------------------------- baş üstü gösterge (P-1): simgeler gerçek dünyayla hizalı
const YS := Color(0.25, 1.0, 0.42)
func hud_ciz(r: Rect2) -> void:
	draw_rect(r, Color.BLACK); var o := r.get_center(); var pxd := 37.3; var ro := -deg_to_rad(u.yatis()); var yu := u.yunus(); var ax := Vector2(cos(ro), sin(ro)); var ay := Vector2(-sin(ro), cos(ro)); var ic := r.grow(-34)
	var cz := func(a: Vector2, b: Vector2, w: float) -> void:
		for t in 12:
			var p0 := a.lerp(b, t / 12.0); var p1 := a.lerp(b, (t + 1) / 12.0)
			if ic.has_point(p0) and ic.has_point(p1): draw_line(p0, p1, YS, w, true)
	for k in range(-18, 19):
		var c := o + ay * (yu - k * 5.0) * pxd
		if (c - o).length() > 190.0: continue
		if k == 0: cz.call(c - ax * 250, c - ax * 48, 2.5); cz.call(c + ax * 48, c + ax * 250, 2.5)
		else:
			var uc := ay * (10.0 if k > 0 else -10.0); cz.call(c - ax * 116, c - ax * 50, 2.0); cz.call(c + ax * 50, c + ax * 116, 2.0); draw_line(c - ax * 116, c - ax * 116 + uc, YS, 2, true); draw_line(c + ax * 116, c + ax * 116 + uc, YS, 2, true); draw_set_transform(c, ro); _y(str(absi(k * 5)), Vector2(-124, 4), 17, YS, 2); draw_set_transform(Vector2.ZERO, 0)
	draw_line(o - Vector2(15, 0), o - Vector2(5, 0), YS, 2.5); draw_line(o + Vector2(5, 0), o + Vector2(15, 0), YS, 2.5); draw_line(o - Vector2(0, 11), o - Vector2(0, 4), YS, 2.5)
	if u.tas > 25.0: var f := o + Vector2(clampf(rad_to_deg(u.beta) * pxd, -190, 190), clampf(rad_to_deg(u.alfa) * pxd, -190, 190)); draw_arc(f, 9, 0, TAU, 22, YS, 2.5, true); draw_line(f + Vector2(9, 0), f + Vector2(25, 0), YS, 2.5); draw_line(f - Vector2(9, 0), f - Vector2(25, 0), YS, 2.5); draw_line(f - Vector2(0, 9), f - Vector2(0, 19), YS, 2.5)
	draw_rect(Rect2(r.position.x + 40, o.y - 20, 82, 38), YS, false, 2); _y(str(int(u.ias * 3.6)), Vector2(r.position.x + 116, o.y), 26, YS, 2); draw_rect(Rect2(r.end.x - 126, o.y - 20, 88, 38), YS, false, 2); _y(str(int(maxf(u.y, 0))), Vector2(r.end.x - 44, o.y), 26, YS, 2); _y("%.1f G" % u.gy, Vector2(r.position.x + 44, o.y + 42), 20, YS, 0, fb); _y("%+.0f m/s" % u.v.y, Vector2(r.end.x - 44, o.y + 42), 20, YS, 2, fb); _y("GAZ %d" % int(u.gaz * 100), Vector2(r.position.x + 44, o.y + 68), 20, YS, 0, fb); if u.hava_yuk < 800.0: _y("YER %d" % int(maxf(u.hava_yuk, 0)), Vector2(r.end.x - 44, o.y + 68), 20, YS, 2, fb)
	var bs := u.bas(); var ty := r.position.y + 62.0
	for k in range(-5, 6):
		var h := (roundf(bs / 5.0) + k) * 5.0; var x := o.x + (h - bs) * 11.0
		if absf(x - o.x) > 170: continue
		draw_line(Vector2(x, ty), Vector2(x, ty - (12 if int(h) % 10 == 0 else 7)), YS, 2)
		if int(h) % 10 == 0: _y("%02d" % (int(fposmod(h, 360.0)) / 10), Vector2(x, ty - 23), 18, YS, 1)
	draw_colored_polygon([Vector2(o.x, ty + 2), Vector2(o.x - 6, ty + 12), Vector2(o.x + 6, ty + 12)], YS)
	if u.takim > 0.98: _y("TAKIM", Vector2(o.x, r.end.y - 48), 20, YS, 1, fb)
	if u.perdovites: _y("PERDÖVİTES", o + Vector2(0, 96), 30, YS, 1, fb)
	if pl.ils_var and not u.yerde: var gy := o.y + clampf(pl.gs_sapma / 0.7 * 60, -70, 70); var lx := o.x + clampf(-pl.loc_sapma / 2.5 * 60, -70, 70); draw_line(Vector2(o.x - 60, gy), Vector2(o.x + 60, gy), YS, 2); draw_line(Vector2(lx, o.y - 60), Vector2(lx, o.y + 60), YS, 2)
