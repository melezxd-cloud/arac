class_name Alan
extends Node3D
## Havalimanları: kaplama, ışıklar, pist verisi
var liste: Array = []; var d: Dunya; var _dug := {}
func kur(dunya: Dunya) -> void:
	d = dunya; liste = JSON.parse_string(FileAccess.get_file_as_string("res://data/alan.json")); var ag := Yapilar.oku("res://data/alan.bin"); var m := ShaderMaterial.new(); m.shader = load("res://shaders/pist.gdshader"); m.set_shader_parameter("detay", d.tex_detay); m.render_priority = -30
	var mi_ := ShaderMaterial.new(); mi_.shader = load("res://shaders/pistisik.gdshader"); var f := FileAccess.open("res://data/alan_isik.bin", FileAccess.READ); var n := f.get_32()
	for i in n:
		var k := f.get_buffer(4).get_string_from_ascii(); var c := f.get_32(); var a := f.get_buffer(c * 40).to_float32_array(); var g := MeshInstance3D.new(); g.mesh = ag[k]; g.material_override = m; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visibility_range_end = 26000.0; add_child(g)
		var v := PackedVector3Array(); var co := PackedColorArray(); var u := PackedVector2Array(); var cu := PackedFloat32Array(); var ix := PackedInt32Array(); var q := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for j in c:
			var o := j * 10; var p := Vector3(a[o], a[o + 1], a[o + 2]); var cl := Color(a[o + 3] / 255.0, a[o + 4] / 255.0, a[o + 5] / 255.0)
			for w in 4: v.append(p); co.append(cl); u.append(q[w]); cu.append_array([a[o + 8], a[o + 9], a[o + 7], a[o + 6]])
			var b := j * 4; ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_COLOR] = co; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_CUSTOM0] = cu; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var l := MeshInstance3D.new(); l.mesh = me; l.material_override = mi_; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.extra_cull_margin = 40.0; l.visibility_range_end = 30000.0; add_child(l)
func guncelle() -> void: position = -d.koken
func bul(kod: String) -> Dictionary:
	for a in liste: if a["kod"] == kod: return a
	return {}
func pist(kod: String, ad: String) -> Dictionary:
	for p in bul(kod).get("pist", []): if p["ad"] == ad: return p
	return {}
func yakin(p: Vector3) -> Dictionary:
	var e := {}; var m := 1e12
	for a in liste: var q := Vector2(a["x"] - p.x, a["z"] - p.z).length(); if q < m: m = q; e = a
	return e
## Pist yüzeyinde mi? (iniş ve sürtünme için)
func pistte(p: Vector3) -> bool:
	for a in liste:
		if absf(a["x"] - p.x) > 6000.0 or absf(a["z"] - p.z) > 6000.0: continue
		for r in a["pist"]:
			var dx: float = p.x - r["x"]; var dz: float = p.z - r["z"]; var s: float = dx * r["dx"] + dz * r["dz"]; var t: float = absf(-dx * r["dz"] + dz * r["dx"])
			if s > -70.0 and s < r["boy"] + 70.0 and t < r["en"] * 0.5 + 4.0: return true
	return false
