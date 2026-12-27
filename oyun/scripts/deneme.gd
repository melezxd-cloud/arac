extends Node3D
## Geliştirme: belirli noktalardan ekran görüntüsü alır (oyuna dahil değildir)
var d: Dunya; var g: Gokyuzu; var c: Camera3D; var y: Yapilar; var al: Alan
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var kare: Array = JSON.parse_string(FileAccess.get_file_as_string(a[0]))
	d = Dunya.new(); if a.size() > 1: d.veri = a[1]
	add_child(d); d.paketleri_ac(); g = Gokyuzu.new(); add_child(g); var we := WorldEnvironment.new(); add_child(we); var l := DirectionalLight3D.new(); add_child(l); g.kur(we, l)
	if ResourceLoader.exists("res://tex/agac.png"): d.tex_agac = load("res://tex/agac.png")
	var t0 := Time.get_ticks_msec(); d.hazirla(); print("hazırla ", Time.get_ticks_msec() - t0, " ms"); y = Yapilar.new(); add_child(y); y.kur(d); al = Alan.new(); add_child(al); al.kur(d); c = Camera3D.new(); c.near = 1.0; c.far = 260000.0; c.fov = 60; add_child(c); c.current = true
	for q in kare:
		d.kapat = q.get("kapat", []); g.saat = q.get("saat", 10.5); g.hava(q.get("hava", "Parçalı bulutlu")); var p := Vector3(q.p[0], q.p[1], q.p[2]); if q.get("yer", false): p.y += d.zemin_y(p.x, p.z)
		d.koken_kaydir(p); c.position = Vector3(0, p.y, 0); c.rotation = Vector3(deg_to_rad(q.r[1]), -deg_to_rad(q.r[0]), 0); c.fov = q.get("fov", 60.0); g.guncelle(5.0, p); d.gece = g.gece; t0 = Time.get_ticks_msec(); RenderingServer.render_loop_enabled = false
		for i in 700:
			d.guncelle(p, true); await get_tree().process_frame
			if i > 8 and d._bek.is_empty() and d._bitti.is_empty(): break
		for i in 25: d.guncelle(p, true)
		y.guncelle(p); al.guncelle()
		RenderingServer.render_loop_enabled = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var t1 := Time.get_ticks_msec(); await RenderingServer.frame_post_draw; var t2 := Time.get_ticks_msec()
		get_viewport().get_texture().get_image().save_jpg(q.o, 0.92); var ri := RenderingServer
		print(q.o, " yükleme ", t1 - t0, " ms, kare ", t2 - t1, " ms, karo ", d.etkin.size(), " çizim ", ri.get_rendering_info(ri.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " üçgen ", ri.get_rendering_info(ri.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " poz ", snappedf(g.poz, 0.01), " doku MB ", ri.get_rendering_info(ri.RENDERING_INFO_TEXTURE_MEM_USED) / 1000000, " tampon MB ", ri.get_rendering_info(ri.RENDERING_INFO_BUFFER_MEM_USED) / 1000000)
	get_tree().quit()
