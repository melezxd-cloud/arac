extends Node3D
## yalnız geliştirme: uçak modeli önizleme. argümanlar: uçak, kameralar(json), durum(json)
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var ad: String = a[0]; var g := Gokyuzu.new(); var we := WorldEnvironment.new(); var l := DirectionalLight3D.new(); l.shadow_enabled = true; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.6; add_child(we); add_child(l); add_child(g); g.kur(we, l); var d: Dictionary = {"rpm": 0.0, "takim": 1.0, "flap": 0.0, "aileron": 0.0, "elevator": 0.0, "rudder": 0.0, "spoyler": 0.0, "t": 0.5, "gece": 0.0}
	if a.size() > 2: d.merge(JSON.parse_string(a[2]), true)
	l.directional_shadow_max_distance = d.get("gm", 40.0); g.saat = d.get("saat", 10.5); g.hava("Açık"); g.guncelle(0.0, Vector3(0, 500, 0)); d.gece = g.gece; var u := UcakGorsel.new(); add_child(u); u.kur(ad); u.rotation_degrees.y = d.get("don", 0.0); var c := Camera3D.new(); c.near = 0.3; c.far = 1000; add_child(c); c.current = true; var k: Array = JSON.parse_string(a[1]); RenderingServer.global_shader_parameter_set("g_view", Vector4(0.001, 0, 0, 0)); u.durum(d, 0.0)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	for i in k.size():
		var q: Array = k[i]; c.fov = q[6] if q.size() > 6 else 40.0; c.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), Vector3.UP); for w in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("/tmp/u%d.jpg" % i, 0.92)
	get_tree().quit()
