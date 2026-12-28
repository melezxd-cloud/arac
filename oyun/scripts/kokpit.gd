class_name Kokpit
extends Node3D
## Kokpit içi: panel, canlı ekranlar (SubViewport), baş üstü gösterge, hareketli kumandalar
var vp: SubViewport; var gost: Gosterge; var p := {}; var mat: ShaderMaterial; var cam_m: ShaderMaterial; var ek: ShaderMaterial; var ad := ""; var kare := 0
const YER := {
	"marti": {"volan_sol": Vector3(-0.275, 0.035, -0.40), "volan_sag": Vector3(0.275, 0.035, -0.40), "gaz_kolu": Vector3(0.036, 0.045, -0.575), "karisim_kolu": Vector3(0.073, 0.045, -0.575), "flap_kolu": Vector3(0.128, 0.09, -0.590)},
	"bogazici": {"kumanda_sol": Vector3(-1.05, 0.287, -14.86), "kumanda_sag": Vector3(1.05, 0.287, -14.86), "gaz_sol": Vector3(-0.032, 0.12, -14.78), "gaz_sag": Vector3(0.032, 0.12, -14.78), "flap_kolu": Vector3(0.125, 0.115, -14.68), "spoyler_kolu": Vector3(-0.125, 0.115, -14.68), "takim_kolu": Vector3(0.180, 0.526, -15.326)},
	"poyraz": {"lovye": Vector3(0, 0.07, -2.13), "gaz_kolu": Vector3(-0.30, 0.214, -1.90), "takim_kolu": Vector3(-0.292, 0.47, -2.455)}}
func kur(ad_: String, al: Alan, isaret: Array) -> void:
	ad = ad_; vp = SubViewport.new(); vp.size = Vector2i(1280, 960); vp.disable_3d = true; vp.transparent_bg = false; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; gost = Gosterge.new(); gost.size = Vector2(1280, 960); gost.al = al; gost.isaret = isaret; gost.harita = load("res://tex/harita.png"); vp.add_child(gost); add_child(vp)
	var ag := Yapilar.oku("res://models/%s_ic.bin" % ad); mat = ShaderMaterial.new(); mat.shader = load("res://shaders/ucak.gdshader"); mat.set_shader_parameter("doku", load("res://models/%s_ic.png" % ad)); mat.set_shader_parameter("detay", Dunya.doku("res://tex/detay.bin", 512, 512, Image.FORMAT_ETC2_RGB8)); mat.set_shader_parameter("ic", 1.0); mat.set_shader_parameter("pen", {"marti": Vector4(0.50, 0.46, 0.90, -0.80), "bogazici": Vector4(1.00, 0.58, 1.18, -15.55), "poyraz": Vector4(0.46, 0.60, 99.0, -2.9)}[ad])
	ek = ShaderMaterial.new(); ek.shader = load("res://shaders/ekran.gdshader"); ek.set_shader_parameter("ekran", vp.get_texture()); var hd := ShaderMaterial.new(); hd.shader = load("res://shaders/hudcam.gdshader"); hd.set_shader_parameter("ekran", vp.get_texture()); hd.render_priority = 16
	cam_m = ShaderMaterial.new(); cam_m.shader = load("res://shaders/cam.gdshader"); cam_m.set_shader_parameter("doku", load("res://models/%s_ic.png" % ad)); cam_m.set_shader_parameter("ic", 1.0); cam_m.render_priority = 12
	for k in ag:
		var m := MeshInstance3D.new(); m.mesh = ag[k]; m.name = k; add_child(m); p[k] = m; m.layers = 1 << 15; m.material_override = ek if k == "ekranlar" else (hd if k == "hud_isik" else mat); m.extra_cull_margin = 3.0
		if k in ["ekranlar", "hud_isik"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if YER[ad].has(k): m.position = YER[ad][k]
		if k == "kabuk": var c := MeshInstance3D.new(); c.mesh = ag[k]; c.material_override = cam_m; c.layers = 1 << 15; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(c)
func guncelle(u: Ucus) -> void:
	kare += 1
	if kare % 2 == 0: gost.queue_redraw(); vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var Y: Dictionary = YER[ad]
	match ad:
		"marti":
			for k in ["volan_sol", "volan_sag"]: p[k].rotation.z = -u.yuz.x * deg_to_rad(62.0); p[k].position.z = Y[k].z + u.yuz.z * 0.055
			p["gaz_kolu"].position.z = Y["gaz_kolu"].z + (1.0 - u.gaz) * 0.06; p["flap_kolu"].position.y = Y["flap_kolu"].y - u.flap_h * 0.055
		"bogazici":
			for k in ["kumanda_sol", "kumanda_sag"]: p[k].rotation = Vector3(u.yuz.z * 0.30, 0, -u.yuz.x * 0.30)
			for k in ["gaz_sol", "gaz_sag"]: p[k].rotation.x = lerpf(0.52, -0.52, u.gaz)
			p["flap_kolu"].rotation.x = lerpf(-0.6, 0.6, u.flap_h); p["spoyler_kolu"].rotation.x = lerpf(-0.6, 0.6, maxf(u.spoyler, u.ters)); p["takim_kolu"].position.y = Y["takim_kolu"].y - 0.12 * u.takim_h
		"poyraz": p["lovye"].rotation = Vector3(u.yuz.z * 0.26, 0, -u.yuz.x * 0.24); p["gaz_kolu"].position.z = Y["gaz_kolu"].z + lerpf(0.09, -0.11, u.gaz); p["takim_kolu"].rotation.x = lerpf(-0.5, 0.5, u.takim_h)
