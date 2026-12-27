extends Node3D
## yalnız geliştirme: gökyüzü + bulut
func _ready() -> void:
	var L: Array = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])); var o := Oyun.new(); var we := WorldEnvironment.new(); add_child(we); var l := DirectionalLight3D.new(); add_child(l); o.gok = Gokyuzu.new(); add_child(o.gok); o.gok.kur(we, l); o.dunya = Dunya.new(); o.cam = Camera3D.new(); o.cam.far = 260000; o.cam.near = 1; add_child(o.cam); o.cam.current = true; var b := Bulut.new(); add_child(b); b.kur(o); o.bulut = b
	for e in L:
		o.gok.saat = e.saat; o.gok.hava(e.hava); o.cam.fov = e.get("fov", 62); o.cam.rotation = Vector3(deg_to_rad(e.r[1]), -deg_to_rad(e.r[0]), 0); var p := Vector3(e.p[0], e.p[1], e.p[2]); b.kalite(e.get("k", 2)); o.gok.guncelle(0.0, p); o.gok.sky_m.set_shader_parameter("cirrus", o.gok.sirus)
		for i in 3: o.gok.guncelle(0.0, p); b.guncelle(0.0, p); await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(e.o, 0.92)
	get_tree().quit()
