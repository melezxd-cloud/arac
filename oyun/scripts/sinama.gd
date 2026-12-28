extends Node
## Yalnız geliştirme: komut satırından senaryo çalıştırıp ekran görüntüsü alır
var o: Oyun; var L: Array; var fr := 0
func _ready() -> void:
	L = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])); o = Oyun.new(); add_child(o); _calis()
func _kare(n: int) -> void: for i in n: await get_tree().process_frame
func _calis() -> void:
	while o.durum == Oyun.D.YUKLE: await get_tree().process_frame
	print("yuklendi ", Time.get_ticks_msec())
	for e in L:
		if e.has("ayar"): for k in e.ayar: Ayar._d[k] = e.ayar[k]
		if e.has("kalite"): o.kalite(int(e.kalite))
		if e.has("ucus"): await o.basla(e.ucus, e.get("gorev", ""))
		if e.has("gorevbas"): await o.basla(o.gorev.hazirla(Gorev.bul(e.gorevbas)), e.gorevbas)
		if e.has("ekran"): o.menu.callv(e.ekran, [func(): pass] if e.ekran == "ayarlar" else e.get("arg", []))
		if e.has("kam"): o.kam_ayarla(int(e.kam))
		if e.has("bak"): o.kam_yon = Vector2(e.bak[0], e.bak[1]); o.bas_yon = o.kam_yon
		if e.has("set"): for k in e.set: o.ucus.set(k, e.set[k])
		if e.has("op"): o.pilot.ac(); if e.op is String: o.pilot.op_mod = e.op
		if e.has("sim"):
			var st: float = e.sim; var tt := 0.0
			while tt < st:
				o._physics_process(1.0 / 60.0); o.gorev.guncelle(1.0 / 60.0); tt += 1.0 / 60.0
				if e.get("fren", false) and o.ucus.yerde: o.ucus.fren = 1.0; o.ucus.gaz = 0.0
				if o.ucus.kaza != "" or o.durum == Oyun.D.SONUC or (o.gorev.bitti and e.get("fren", false)): break
			print("  ", o.gorev.g.get("id", "-"), " t ", int(tt), " durum ", o.durum, " konum ", o.ucus.konum().round(), " ias ", snappedf(o.ucus.ias * 3.6, 0.1), " alt ", snappedf(o.ucus.hava_yuk, 0.1), " bas ", snappedf(o.ucus.bas(), 0.1), " kaza ", o.ucus.kaza, " bitti ", o.gorev.bitti, " merkez ", (snappedf(-(o.ucus.x - o.pilot.ils.x) * o.pilot.ils.dz + (o.ucus.z - o.pilot.ils.z) * o.pilot.ils.dx, 0.1) if not o.pilot.ils.is_empty() else 0.0), " ", o._inis, "  hedefH ", snappedf(o.pilot.get("op_irt") if o.pilot.get("op_irt") != null else 0.0, 1), " ils_uz ", int(o.pilot.ils_uz), " vy ", snappedf(o.ucus.v.y, 0.1), " gaz ", snappedf(o.ucus.gaz, 0.01), " op ", o.pilot.op, " ", o.pilot.op_gaz, " hiz ", int(o.pilot.op_hiz * 3.6), " ir ", snappedf(o.pilot._ir, 0.01), " flap ", snappedf(o.ucus.flap, 0.01), " spo ", o.ucus.get("spoyler"), " yun ", snappedf(o.ucus.yunus(), 0.1), " fpm ", snappedf(o.pilot.gs_sapma, 0.01), " mot ", snappedf(o.ucus.motor, 0.01))
			o._kb = o.ucus.b; await o._bekle(o.ucus.konum(), 0.0); o.menu.gizle()
		if e.has("kamera"):
			o.gorsel.ic_gorunum(false); o.kokpit.visible = false; o.cam.near = 1.0; o.kam_mod = 9
			for w in int(e.get("n", 14)):
				var q: Array = e.kamera; var yb := Basis(Vector3.UP, -deg_to_rad(o.ucus.bas())); var gp := o.ucus.konum() - o.dunya.koken; var kp := gp + yb * Vector3(q[0], q[1], q[2]); o.cam.transform = Transform3D(Basis.looking_at(gp + yb * Vector3(q[3], q[4], q[5]) - kp, Vector3.UP), kp); o.cam.fov = q[6]; await get_tree().process_frame
		if e.has("hud"): o.hud.visible = e.hud
		if e.has("dondur"): o.durum = Oyun.D.SONUC; o.menu.gizle()
		if e.has("cag"): o.callv(e.cag, e.get("arg", []))
		var t0 := Time.get_ticks_msec(); var n: int = e.get("n", 14) if not e.has("kamera") else 1; if not e.has("kamera"): await _kare(n)
		var ms := (Time.get_ticks_msec() - t0) / float(n)
		if e.has("o"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(e.o, 0.9)
		if e.has("gost"): o.kokpit.vp.get_texture().get_image().save_jpg(e.gost, 0.92)
		if e.has("bul"): o.bulut.vp.get_texture().get_image().save_png(e.bul)
		print(e.get("o", "-"), "  ", int(ms), " ms/kare  çağrı ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "  üçgen ", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000), "k  vram ", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6), " MB")
	get_tree().quit()
