class_name Yapilar
extends Node3D
## Simge yapılar ve camiler
var aglar := {}; var yer: Array = []; var camiler: Array = []; var mat: ShaderMaterial; var d: Dunya; var _mm := {}; var _son := Vector3(1e9, 0, 0); var _vok := {}; var _ck := {}
static func oku(yol: String) -> Dictionary:
	var f := FileAccess.open(yol, FileAccess.READ); var r := {}; f.get_32(); var n := f.get_32()
	for i in n:
		var ad := f.get_buffer(f.get_8()).get_string_from_utf8(); var nv := f.get_32(); var ni := f.get_32(); var p := f.get_buffer(nv * 12); var no := f.get_buffer(nv * 12); var c := f.get_buffer(nv * 4); var u := f.get_buffer(nv * 8); var ix := f.get_buffer(ni * 4)
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = p.to_vector3_array(); ar[Mesh.ARRAY_NORMAL] = no.to_vector3_array(); ar[Mesh.ARRAY_TEX_UV] = u.to_vector2_array(); ar[Mesh.ARRAY_INDEX] = ix.to_int32_array(); var co := PackedColorArray(); co.resize(nv)
		for k in nv: co[k] = Color8(c[k * 4], c[k * 4 + 1], c[k * 4 + 2], c[k * 4 + 3])
		ar[Mesh.ARRAY_COLOR] = co; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); r[ad] = m
	return r
func kur(dunya: Dunya) -> void:
	d = dunya; aglar = oku("res://data/yapilar.bin"); var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/yapilar.json")); yer = j["yer"]; camiler = j["cami"]
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/yapi.gdshader"); mat.set_shader_parameter("detay", d.tex_detay)
	for y in yer:
		var mi := MeshInstance3D.new(); mi.mesh = aglar[y["m"]]; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = Vector3(y["p"][0], y["p"][1], y["p"][2]); mi.rotation.y = y["r"]; mi.visibility_range_end = y["uz"]; add_child(mi)
		var g := MeshInstance3D.new(); g.mesh = mi.mesh; g.material_override = d.m_golge; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visibility_range_end = 2600.0; g.extra_cull_margin = 300.0; mi.add_child(g)
	for k in ["cami", "minare", "cami_u", "minare_u"]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = aglar[k]; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-5e4, -100, -5e4), Vector3(1e5, 900, 1e5)); add_child(mi); _mm[k] = mm
func guncelle(kam: Vector3) -> void:
	position = -d.koken
	if (kam - _son).length() < 250.0: return
	_son = kam; var l := {"cami": [], "minare": [], "cami_u": [], "minare_u": []}
	for c in camiler:
		var dx: float = c[0] - kam.x; var dz: float = c[2] - kam.z; var q := dx * dx + dz * dz; if q > 2.6e8: continue
		var e := "" if q < 6.2e6 else "_u"; var s: float = c[4]; var b := Basis(Vector3.UP, c[3]); var p := Vector3(c[0], c[1], c[2]); l["cami" + e].append(Transform3D(b.scaled(Vector3(s, s, s)), p)); var h: float = c[5] / 40.0; var r: float = clampf(h, 0.7, 1.3); var n: int = c[6]
		for i in n: var ox := -10.6 * s if i < 2 else 10.0 * s; var oz := (10.6 if i % 2 == 0 else -10.6) * s; l["minare" + e].append(Transform3D(Basis().scaled(Vector3(r, h, r)), p + b * Vector3(ox, 0, oz)))
	for k in l:
		var mm: MultiMesh = _mm[k]; if mm.instance_count < l[k].size(): mm.instance_count = l[k].size() + 64
		for i in l[k].size(): mm.set_instance_transform(i, l[k][i])
		mm.visible_instance_count = l[k].size()

# ------------------------------------------------ çarpışma
func _carpis_oku() -> void:
	var f := FileAccess.open("res://data/carpis.bin", FileAccess.READ); f.get_32(); var n := f.get_32()
	for i in n:
		var ad := f.get_buffer(f.get_8()).get_string_from_utf8(); var o := Vector3(f.get_float(), f.get_float(), f.get_float()); var d_ := Vector3i(f.get_32(), f.get_32(), f.get_32()); var c := f.get_float(); _vok[ad] = [o, d_, c, f.get_buffer(f.get_32())]
	for i in camiler.size():
		var k := Vector2i(floori(camiler[i][0] / 512.0), floori(camiler[i][2] / 512.0)); if not _ck.has(k): _ck[k] = []
		_ck[k].append(i)
func _dolu(ad: String, q: Vector3) -> bool:
	var v = _vok.get(ad); if v == null: return false
	var g := Vector3i(((q - v[0]) / v[2]).floor()); var s: Vector3i = v[1]
	if g.x < 0 or g.y < 0 or g.z < 0 or g.x >= s.x or g.y >= s.y or g.z >= s.z: return false
	var i := (g.y * s.z + g.z) * s.x + g.x; return (v[3][i >> 3] >> (i & 7)) & 1 == 1
## dünya noktası bir simge yapının içinde mi? Adını döndürür ("" = boş)
func carpis(p: Vector3) -> String:
	if _vok.is_empty(): _carpis_oku()
	for y in yer:
		var o := Vector3(y["p"][0], y["p"][1], y["p"][2]); var r := p - o; if absf(r.x) > 1150.0 or absf(r.z) > 1150.0: continue
		if _dolu(y["m"], r.rotated(Vector3.UP, -float(y["r"]))): return y["ad"]
	if p.y > 420.0: return ""
	var k := Vector2i(floori(p.x / 512.0), floori(p.z / 512.0))
	for dz in 3:
		for dx in 3:
			for i in _ck.get(k + Vector2i(dx - 1, dz - 1), []):
				var c: Array = camiler[i]; var r := p - Vector3(c[0], c[1], c[2]); if r.x * r.x + r.z * r.z > 900.0: continue
				var s: float = c[4]; var q := r.rotated(Vector3.UP, -float(c[3])); if _dolu("cami", q / s): return "Cami"
				var h: float = c[5] / 40.0; var n: int = c[6]
				for m in n:
					var t := q - Vector3(-10.6 * s if m < 2 else 10.0 * s, 0, (10.6 if m % 2 == 0 else -10.6) * s); if absf(t.x) < 2.5 and absf(t.z) < 2.5 and t.y < 40.0 * h: return "Minare"
	return ""
