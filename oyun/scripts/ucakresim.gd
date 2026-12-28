extends Node3D
## yalnız geliştirme: saydam zeminli uçak görselleri (siyah/beyaz iki geçiş)
func _ready() -> void:
	var g := Gokyuzu.new(); var we := WorldEnvironment.new(); var l := DirectionalLight3D.new(); l.shadow_enabled = true; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.6; add_child(we); add_child(l); add_child(g); g.kur(we, l); g.saat = 16.2; g.hava("Açık"); g.guncelle(0.0, Vector3(0, 500, 0)); get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.global_shader_parameter_set("g_view", Vector4(0.001, 0, 0, 0)); var c := Camera3D.new(); c.near = 0.5; c.far = 500; add_child(c); c.current = true
	for q in [["marti", Vector3(-9.2, 2.6, -9.6), Vector3(0, 0.15, 0.6), 38.0, 16.0], ["bogazici", Vector3(-34, 6.5, -33), Vector3(0, -0.4, 0.8), 38.0, 60.0], ["poyraz", Vector3(-9.6, 2.9, -9.2), Vector3(0, 0.1, -0.4), 36.0, 18.0]]:
		var u := UcakGorsel.new(); add_child(u); u.kur(q[0]); u.durum({"rpm": 0.0, "takim": 1.0, "flap": 0.0, "aileron": 0.0, "elevator": 0.0, "rudder": 0.0, "spoyler": 0.0, "t": 0.5, "gece": 0.0}, 0.0); l.directional_shadow_max_distance = q[4]; c.fov = q[3]; c.look_at_from_position(q[1], q[2], Vector3.UP)
		for i in 2:
			we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color.BLACK if i == 0 else Color.WHITE
			for w in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/ur_%s_%d.png" % [q[0], i])
		u.queue_free()
	get_tree().quit()
