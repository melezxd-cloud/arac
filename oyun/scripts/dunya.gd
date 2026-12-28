class_name Dunya
extends Node3D
## İstanbul dünyası: arazi dörtlü ağacı, bina/ışık/ağaç akışı, kayan başlangıç noktası
const YARI := 40960.0
const BOY := 81920.0
var veri := "res://data/"
var kam_d := Vector3.ZERO          # kameranın dünya konumu (origin eklenmiş)
var koken := Vector3.ZERO          # kayan başlangıç (yalnız x,z)
var gece := 0.0
# kalite
var bolme := 1.7
var r0 := 1300.0; var r1 := 4500.0; var r2 := 19000.0; var golge_r := 1500.0; var agac_r := 850.0; var agac_uzak := 2000.0
var doku_siniri := 700
# kaynaklar
var zemin := Paket.new(); var bina := [Paket.new(), Paket.new(), Paket.new()]; var isik := Paket.new(); var yard := Paket.new(); var carp := Paket.new()
var yuk := PackedByteArray(); var tex_yuk: ImageTexture; var tex_norm: ImageTexture; var tex_dis: ImageTexture; var tex_dish: ImageTexture
var sh_arazi: Shader; var m_bina: ShaderMaterial; var m_golge: ShaderMaterial; var m_isik: ShaderMaterial; var m_isik1: ShaderMaterial; var tex_dalga: ImageTexture; var tex_detay: ImageTexture; var tex_agac: Texture2D
var ag33 := RID(); var ag17 := RID(); var _agtut := []
var siyah: ImageTexture
# akış
var _is := []; var _bek := {}; var _bitti := []; var _kilit := Mutex.new(); var _sem := Semaphore.new(); var _ipler := []; var _dur := false
var dokular := {}      # anahtar -> [ImageTexture, son kullanım]
var yardoku := {}
var etkin := {}        # anahtar -> dict(inst, mat, ...)
var _havuz := []
var hucre := {}        # L5 bina hücreleri
var agim := {}         # "lod:anahtar" -> {mesh, inst, golge, t}
var isiklar := {}
var agaclar := {}; var _agac_mat := {}; var _agac_ag := []; var _agac_son := Vector2i(99999, 99999)
var carpis := {}
var kapat := []; var _kare := 0; var _bic := 0
var senaryo: RID
var sayac := {"karo": 0, "bina": 0, "bekleyen": 0}

static func blob(yol: String) -> PackedByteArray: return FileAccess.get_file_as_bytes(yol)
static func doku(yol: String, w: int, h: int, bic: int, mip := true) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(w, h, mip, bic, blob(yol)))
static func dizi(yol: String, s: int, n: int, bic: int) -> Texture2DArray:
	var b := blob(yol); var p := b.size() / n; var im: Array[Image] = []
	for i in n: im.append(Image.create_from_data(s, s, true, bic, b.slice(i * p, (i + 1) * p)))
	var t := Texture2DArray.new(); t.create_from_images(im); return t

func paketleri_ac(ek: PackedStringArray = []) -> void:
	hd_ekle(veri + "temel.pak")
	for y in ek: hd_ekle(y)
var eksik := true
func hd_ekle(y: String) -> bool: eksik = not Paketci.hepsi_tamam(); return Paket.karma(y, [zemin, bina[0], bina[1], bina[2], isik, yard, carp])

func hazirla() -> void:
	senaryo = get_world_3d().scenario
	yuk = blob(veri + "yukseklik.bin")
	tex_yuk = ImageTexture.create_from_image(Image.create_from_data(4096, 4096, false, Image.FORMAT_RG8, yuk))
	tex_norm = doku(veri + "normal.bin", 4096, 4096, Image.FORMAT_ETC2_RG11)
	tex_dis = doku(veri + "dis_renk.bin", 4096, 4096, Image.FORMAT_ETC2_RGB8)
	tex_dish = ImageTexture.create_from_image(Image.create_from_data(2048, 2048, false, Image.FORMAT_RG8, blob(veri + "dis_yukseklik.bin")))
	tex_dalga = doku("res://tex/dalga.bin", 1024, 1024, Image.FORMAT_RGBA8); tex_detay = doku("res://tex/detay.bin", 512, 512, Image.FORMAT_ETC2_RGB8)
	var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color(0, 0, 0, 0)); siyah = ImageTexture.create_from_image(im)
	sh_arazi = load("res://shaders/arazi.gdshader")
	m_bina = ShaderMaterial.new(); m_bina.shader = load("res://shaders/bina.gdshader")
	m_bina.set_shader_parameter("cephe", dizi("res://tex/cephe.bin", 1024, 17, Image.FORMAT_ETC2_RGBA8)); m_bina.set_shader_parameter("catilar", dizi("res://tex/cati.bin", 512, 4, Image.FORMAT_ETC2_RGB8))
	m_golge = ShaderMaterial.new(); m_golge.shader = load("res://shaders/golge.gdshader"); m_golge.set_shader_parameter("htex", tex_yuk); m_golge.render_priority = -20
	m_isik = ShaderMaterial.new(); m_isik.shader = load("res://shaders/isik.gdshader"); m_isik1 = ShaderMaterial.new(); m_isik1.shader = m_isik.shader; m_isik1.set_shader_parameter("gain", 3.0)
	ag33 = _izgara(32); ag17 = _izgara(16); _agac_aglari(); _dis_dunya()
	var om := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.ONE, Vector3(2, 0, 3)]); ar[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE, Color.RED, Color.BLUE]); ar[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2(3, 4), Vector2(5, 1)]); ar[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	om.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); _bic = RenderingServer.mesh_get_surface(om.get_rid(), 0)["format"]
	for i in clampi(OS.get_processor_count() / 3, 1, 3): var t := Thread.new(); t.start(_isci); _ipler.append(t)

func _exit_tree() -> void:
	_dur = true
	for i in _ipler: _sem.post()
	for t in _ipler: t.wait_to_finish()
	_ipler.clear(); _bosalt()
## RenderingServer nesnelerini geri ver: yoksa motor kapanırken hata verir
func _bosalt() -> void:
	var R := RenderingServer
	for k in agaclar: R.free_rid(agaclar[k][0])
	for n in agim:
		var e = agim[n]; R.free_rid(e.inst)
		if e.golge.is_valid(): R.free_rid(e.golge)
		R.free_rid(e.mesh)
	for e in etkin.values() + _havuz: R.free_rid(e.inst); R.free_rid(e.mat)
	agaclar.clear(); agim.clear(); etkin.clear(); _havuz.clear()
	for g in [ag33, ag17]: if g.is_valid(): R.free_rid(g)

func _izgara(n: int) -> RID:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var m := n + 3
	for j in m:
		for i in m:
			var gx := clampi(i - 1, 0, n); var gz := clampi(j - 1, 0, n); var et := i == 0 or j == 0 or i == m - 1 or j == m - 1
			v.append(Vector3(float(gx) / n, 1.0 if et else 0.0, float(gz) / n))
	for j in m - 1:
		for i in m - 1:
			var a := j * m + i; var b := a + 1; var c := a + m; var d := c + 1
			if (i + j) % 2 == 0: ix.append_array([a, b, d, a, d, c])
			else: ix.append_array([a, b, c, b, d, c])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _agtut.append(me); return me.get_rid()

# ------------------------------------------------ yükseklik sorguları
func h20(i: int, j: int) -> float:
	i = clampi(i, 0, 4095); j = clampi(j, 0, 4095); var o := (j * 4096 + i) * 2; return (yuk[o] * 256 + yuk[o + 1]) * 0.01
func zemin_y(x: float, z: float) -> float:
	var u := (x + YARI) / 20.0; var v := (z + YARI) / 20.0; var i := int(floor(u)); var j := int(floor(v)); var fu := u - i; var fv := v - j
	return lerpf(lerpf(h20(i, j), h20(i + 1, j), fu), lerpf(h20(i, j + 1), h20(i + 1, j + 1), fu), fv)
func egim(x: float, z: float) -> Vector3:
	return Vector3(zemin_y(x - 6, z) - zemin_y(x + 6, z), 12.0, zemin_y(x, z - 6) - zemin_y(x, z + 6)).normalized()
func su_mu(x: float, z: float) -> bool: return zemin_y(x, z) < 0.25
func bina_y(x: float, z: float) -> float:
	var tx := int((x + YARI) / 1280.0); var ty := int((z + YARI) / 1280.0)
	if tx < 0 or ty < 0 or tx > 63 or ty > 63: return 0.0
	var k := Paket.anahtar(6, tx, ty); var d = carpis.get(k)
	if d == null:
		if not carp.var_mi(k): return 0.0
		d = carp.oku(k, {}).decompress(65536, FileAccess.COMPRESSION_DEFLATE); if carpis.size() > 24: carpis.clear()
		carpis[k] = d
	if d.size() < 65536: return 0.0
	var px := clampi(int((x + YARI - tx * 1280.0) / 5.0), 0, 255); var py := clampi(int((z + YARI - ty * 1280.0) / 5.0), 0, 255); return d[py * 256 + px] * 2.0

# ------------------------------------------------ işçi iş parçacıkları
func _iste(tur: String, pk: Paket, k: int, on: float) -> void:
	var ad := tur + str(k)
	if _bek.has(ad): return
	_bek[ad] = true; _kilit.lock(); _is.append([on, tur, pk, k]); _kilit.unlock(); _sem.post()
func _isci() -> void:
	var kulp := {}
	while true:
		_sem.wait()
		if _dur: return
		_kilit.lock(); var en := -1; var eo := 1e30
		for i in _is.size():
			if _is[i][0] < eo: eo = _is[i][0]; en = i
		var j = null
		if en >= 0: j = _is[en]; _is[en] = _is[-1]; _is.pop_back()
		_kilit.unlock()
		if j == null: continue
		var b: PackedByteArray = j[2].oku(j[3], kulp); var s = null
		if b.size() > 0:
			match j[1]:
				"z": s = Image.create_from_data(512, 512, true, Image.FORMAT_ETC2_RGB8, b)
				"y": s = Image.create_from_data(256, 256, true, Image.FORMAT_ETC2_RGBA8, b)
				"i": s = _ag_coz(b, Vector4.ZERO)
				_: s = _ag_coz(b)
		_kilit.lock(); _bitti.append([j[1], j[3], s]); _kilit.unlock()
func _ag_coz(b: PackedByteArray, uvs := Vector4(2048, 1024, 0, 0)) -> Array:
	var n := b.decode_u32(0); var o := 4; var r := []
	for i in n:
		var nv := b.decode_u32(o); var ni := b.decode_u32(o + 4); var mn := Vector3(b.decode_float(o + 8), b.decode_float(o + 12), b.decode_float(o + 16)); var sz := Vector3(b.decode_float(o + 20), b.decode_float(o + 24), b.decode_float(o + 28)); o += 32
		var buyuk := nv > 65535; var ib := ni * (4 if buyuk else 2)
		r.append({"primitive": Mesh.PRIMITIVE_TRIANGLES, "format": _bic, "vertex_data": b.slice(o, o + nv * 8), "attribute_data": b.slice(o + nv * 8, o + nv * 16), "vertex_count": nv, "index_data": b.slice(o + nv * 16, o + nv * 16 + ib), "index_count": ni, "aabb": AABB(mn, sz), "uv_scale": uvs}); o += nv * 16 + ib; o = (o + 3) & ~3
	return r
func _isle() -> void:
	var t0 := Time.get_ticks_usec(); var but := 3500 if _kare > 200 else 60000
	while Time.get_ticks_usec() - t0 < but:
		_kilit.lock(); var j = _bitti.pop_front() if _bitti.size() > 0 else null; _kilit.unlock()
		if j == null: break
		_bek.erase(j[0] + str(j[1])); if j[2] == null: continue
		match j[0]:
			"z": dokular[j[1]] = [ImageTexture.create_from_image(j[2]), _kare]
			"y": yardoku[j[1]] = [ImageTexture.create_from_image(j[2]), _kare]
			_:
				var me := RenderingServer.mesh_create()
				for s in j[2]: RenderingServer.mesh_add_surface(me, s)
				var kk: String = j[0] + str(j[1]); var ins := RenderingServer.instance_create2(me, senaryo); RenderingServer.instance_geometry_set_cast_shadows_setting(ins, RenderingServer.SHADOW_CASTING_SETTING_OFF)
				var e := {"mesh": me, "inst": ins, "golge": RID(), "t": _kare, "gor": false, "k": j[1]}
				if j[0] == "i": RenderingServer.instance_geometry_set_material_override(ins, (m_isik if (int(j[1]) >> 20) == 7 else m_isik1).get_rid())
				else: RenderingServer.instance_geometry_set_material_override(ins, m_bina.get_rid())
				RenderingServer.instance_set_visible(ins, false); _yerles(e); agim[kk] = e
func _yerles(e: Dictionary) -> void:
	var k: int = e.k; var l := k >> 20; var x := k & 1023; var y := (k >> 10) & 1023; var s := BOY / (1 << l)
	var tr := Transform3D(Basis(), Vector3(-YARI + (x + 0.5) * s - koken.x, 0, -YARI + (y + 0.5) * s - koken.z)); RenderingServer.instance_set_transform(e.inst, tr)
	if e.golge.is_valid(): RenderingServer.instance_set_transform(e.golge, tr)

# ------------------------------------------------ her kare
func guncelle(kam: Vector3, zorla := false) -> void:
	kam_d = kam; _kare += 1
	if absf(kam.x - koken.x) > 3000.0 or absf(kam.z - koken.z) > 3000.0: pass
	_isle()
	if _kare % 3 == 0 or zorla: _arazi()
	if _kare % 7 == 1 or zorla: _binalar()
	if _kare % 5 == 2 or zorla: _agac()
	if _kare % 60 == 3: _temizle()
	for k in _solma.keys():
		var e = etkin.get(k)
		if e == null: _solma.erase(k); continue
		e.f = minf(e.f + 0.07, 1.0); RenderingServer.material_set_param(e.mat, "fade", e.f)
		if e.f >= 1.0: _solma.erase(k)
	sayac.karo = etkin.size(); sayac.bekleyen = _bek.size()
var _solma := {}
func koken_kaydir(yeni: Vector3) -> void:
	koken = Vector3(yeni.x, 0, yeni.z); RenderingServer.global_shader_parameter_set("g_origin", koken)
	for e in agim.values(): _yerles(e)
	for k in etkin: _aabb(etkin[k], k)
	for a in agaclar.values(): RenderingServer.instance_set_transform(a[0], Transform3D(Basis(), Vector3(a[1].x - koken.x, 0, a[1].y - koken.z)))
func _uzak(x: int, y: int, s: float) -> float:
	var x0 := -YARI + x * s; var z0 := -YARI + y * s; var dx := maxf(maxf(x0 - kam_d.x, kam_d.x - x0 - s), 0.0); var dz := maxf(maxf(z0 - kam_d.z, kam_d.z - z0 - s), 0.0)
	return sqrt(dx * dx + dz * dz + _dy * _dy)
var _dy := 0.0; var _liste := {}
func _gez(l: int, x: int, y: int) -> void:
	var s := BOY / (1 << l); var d := _uzak(x, y, s); var k := Paket.anahtar(l, x, y)
	var bolunur := l < 5 or (l < 7 and zemin.var_mi(k) and l == 5) or (l == 6 and zemin.var_mi(k)) or (l == 7 and zemin.var_mi(Paket.anahtar(8, x * 2, y * 2)))
	if bolunur and d < s * bolme:
		for j in 2:
			for i in 2: _gez(l + 1, x * 2 + i, y * 2 + j)
	else: _liste[k] = d
func _arazi() -> void:
	_dy = maxf(kam_d.y - zemin_y(kam_d.x, kam_d.z) - 40.0, 0.0) if absf(kam_d.x) < YARI and absf(kam_d.z) < YARI else kam_d.y
	_liste = {}; _gez(0, 0, 0)
	for k in etkin.keys():
		if not _liste.has(k): var e = etkin[k]; RenderingServer.instance_set_visible(e.inst, false); _havuz.append(e); etkin.erase(k)
	for k in _liste:
		var e = etkin.get(k); var d: float = _liste[k]
		if e == null: e = _yeni_karo(k); etkin[k] = e
		_doku_ayarla(e, k, d)
func _aabb(e: Dictionary, k: int) -> void:
	var l := k >> 20; var s := BOY / (1 << l); var x := -YARI + (k & 1023) * s - koken.x; var z := -YARI + ((k >> 10) & 1023) * s - koken.z
	RenderingServer.instance_set_custom_aabb(e.inst, AABB(Vector3(x, -120.0, z), Vector3(s, 680.0, s)))
func _yeni_karo(k: int) -> Dictionary:
	var l := k >> 20; var x := k & 1023; var y := (k >> 10) & 1023; var s := BOY / (1 << l); var e: Dictionary
	if _havuz.size() > 0: e = _havuz.pop_back()
	else:
		var mat := RenderingServer.material_create(); RenderingServer.material_set_shader(mat, sh_arazi.get_rid())
		for p in [["htex", tex_yuk], ["ntex", tex_norm], ["waves", tex_dalga], ["detay", tex_detay]]: RenderingServer.material_set_param(mat, p[0], p[1].get_rid())
		var ins := RenderingServer.instance_create2(ag33, senaryo); RenderingServer.instance_geometry_set_material_override(ins, mat); RenderingServer.instance_geometry_set_cast_shadows_setting(ins, RenderingServer.SHADOW_CASTING_SETTING_OFF); e = {"inst": ins, "mat": mat}
	RenderingServer.instance_set_base(e.inst, ag17 if l >= 8 else ag33); RenderingServer.instance_set_visible(e.inst, true); RenderingServer.material_set_param(e.mat, "tile", Vector4(-YARI + x * s, -YARI + y * s, s, 0.0))
	e.tk = -1; e.f = 1.0; e.ak = -2; _aabb(e, k); return e
static func _uv(l: int, x: int, y: int, L: int) -> Vector4:
	var n := 1 << (l - L); var q := 1.0 / n; return Vector4((x & (n - 1)) * q, (y & (n - 1)) * q, q, q)
func _doku_ayarla(e: Dictionary, k: int, d: float) -> void:
	var l := k >> 20; var x := k & 1023; var y := (k >> 10) & 1023; var L := l; var bul := -1
	while L >= 0:
		var q := Paket.anahtar(L, x >> (l - L), y >> (l - L)); var t = dokular.get(q)
		if t != null: bul = q; t[1] = _kare; break
		if zemin.var_mi(q) and L >= l - 3: _iste("z", zemin, q, d / (BOY / (1 << L)) + (l - L) * -0.6)
		L -= 1
	if bul != -1 and bul != e.tk:
		var lb := bul >> 20; var t: ImageTexture = dokular[bul][0]
		if e.tk != -1 and dokular.has(e.tk): var lp: int = e.tk >> 20; if lp < lb: RenderingServer.material_set_param(e.mat, "texp", dokular[e.tk][0].get_rid()); RenderingServer.material_set_param(e.mat, "uvp", _uv(l, x, y, lp)); e.f = 0.0; RenderingServer.material_set_param(e.mat, "fade", 0.0); _solma[k] = true
		if not _solma.has(k): RenderingServer.material_set_param(e.mat, "texp", t.get_rid()); RenderingServer.material_set_param(e.mat, "fade", 1.0); RenderingServer.material_set_param(e.mat, "uvp", _uv(l, x, y, lb))
		RenderingServer.material_set_param(e.mat, "tex", t.get_rid()); RenderingServer.material_set_param(e.mat, "uvt", _uv(l, x, y, lb)); e.tk = bul
	elif bul == -1 and e.tk != -2: RenderingServer.material_set_param(e.mat, "tex", siyah.get_rid()); e.tk = -1
	# gece ışığı / ağaç dokusu
	var ak := -1
	if l >= 6 and gece > 0.02 and not ("yard" in kapat): 
		var q := Paket.anahtar(6, x >> (l - 6), y >> (l - 6)); var t = yardoku.get(q)
		if t != null: ak = q; t[1] = _kare
		elif yard.var_mi(q): _iste("y", yard, q, d / 1280.0 + 0.5)
	if ak != e.ak:
		RenderingServer.material_set_param(e.mat, "aux", (yardoku[ak][0] if ak != -1 else siyah).get_rid()); RenderingServer.material_set_param(e.mat, "uva", _uv(l, x, y, 6) if ak != -1 else Vector4(0, 0, 1, 1)); e.ak = ak

# ------------------------------------------------ binalar ve lambalar
func _ist_ag(tur: String, pk: Paket, k: int, d: float) -> Variant:
	var e = agim.get(tur + str(k))
	if e != null: e.t = _kare; return e
	if pk.var_mi(k): _iste(tur, pk, k, d / 900.0 + 0.8)
	return null
func _goster(e, v: bool, g: bool) -> void:
	if e == null: return
	if e.gor != v: e.gor = v; RenderingServer.instance_set_visible(e.inst, v)
	if g and v and not e.golge.is_valid():
		e.golge = RenderingServer.instance_create2(e.mesh, senaryo); RenderingServer.instance_geometry_set_material_override(e.golge, m_golge.get_rid()); RenderingServer.instance_geometry_set_cast_shadows_setting(e.golge, RenderingServer.SHADOW_CASTING_SETTING_OFF); RenderingServer.instance_set_extra_visibility_margin(e.golge, 160.0); _yerles(e)
	if e.golge.is_valid(): RenderingServer.instance_set_visible(e.golge, v and g)
func _binalar() -> void:
	var gun := gece < 0.6; var gor := {}
	for y in 32:
		for x in 32:
			var d := _uzak(x, y, 2560.0)
			if d > r2: continue
			var k5 := Paket.anahtar(5, x, y)
			if not bina[2].var_mi(k5) and d > r1: continue
			if d > r1:
				var e = _ist_ag("c", bina[2], k5, d); if e != null: gor["c" + str(k5)] = false
			else:
				var hazir := true; var sec := []; var olan := 0; var yakin := false
				for j in 4:
					for i in 4:
						var tx := x * 4 + i; var ty := y * 4 + j; var k7 := Paket.anahtar(7, tx, ty)
						var v1: bool = bina[1].var_mi(k7); if not v1 and not (eksik and bina[2].var_mi(k7)): continue
						var d7 := _uzak(tx, ty, 640.0); var a = null; var ad := ""; olan += 1; if v1 and d7 < r0: yakin = true
						if v1 and d7 < r0: a = _ist_ag("a", bina[0], k7, d7); ad = "a"
						if a == null and v1 and d7 < r1 + 300.0: a = _ist_ag("b", bina[1], k7, d7); ad = "b"
						if a == null and (d7 >= r1 + 300.0 or not v1):
							if not bina[2].var_mi(k7): continue
							a = _ist_ag("c", bina[2], k7, d7); ad = "c"
						if a == null: hazir = false
						else: sec.append([ad + str(k7), d7])
				if eksik and olan < 8 and not yakin and bina[2].var_mi(k5):      # harita tam inmediyse basit modele düş
					if _ist_ag("c", bina[2], k5, d) != null: gor["c" + str(k5)] = false
				elif not hazir:
					var e = _ist_ag("c", bina[2], k5, d)
					if e != null and sec.size() < 10: gor["c" + str(k5)] = false; 
					for s in sec: if s[1] < r0 * 1.4: gor[s[0]] = gun and s[1] < golge_r
				else:
					for s in sec: gor[s[0]] = gun and s[1] < golge_r
			if gece > 0.03 and d < 15000.0 and not ("isik" in kapat):
				if d > 2600.0 or (eksik and not isik.var_mi(Paket.anahtar(7, x * 4 + 1, y * 4 + 1)) and not isik.var_mi(Paket.anahtar(7, x * 4 + 2, y * 4 + 2))):
					if _ist_ag("i", isik, k5, d) != null: gor["i" + str(k5)] = false
				else:
					for j in 4:
						for i in 4:
							var k7 := Paket.anahtar(7, x * 4 + i, y * 4 + j)
							if isik.var_mi(k7) and _ist_ag("i", isik, k7, d) != null: gor["i" + str(k7)] = false
	for n in agim:
		var e = agim[n]
		if gor.has(n): _goster(e, true, gor[n]); e.t = _kare
		elif e.gor: _goster(e, false, false)
	sayac.bina = gor.size()
func _temizle() -> void:
	for n in agim.keys():
		var e = agim[n]
		if not e.gor and _kare - e.t > 600:
			RenderingServer.free_rid(e.inst); if e.golge.is_valid(): RenderingServer.free_rid(e.golge)
			RenderingServer.free_rid(e.mesh); agim.erase(n)
	if dokular.size() > doku_siniri:
		var s := []
		for k in dokular: if (k >> 20) > 3 and _kare - dokular[k][1] > 90: s.append([dokular[k][1], k])
		s.sort(); for i in mini(s.size(), dokular.size() - doku_siniri): dokular.erase(s[i][1])
	for k in yardoku.keys(): if _kare - yardoku[k][1] > 1800: yardoku.erase(k); _agac_mat.erase(k)

# ------------------------------------------------ ağaçlar
func _agac_aglari() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for t in 2:
		var n := 22 if t == 0 else 24; var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array()
		for j in n:
			for i in n:
				var c := Vector2((i + 0.1 + 0.8 * rng.randf()) / n, (j + 0.1 + 0.8 * rng.randf()) / n); var r := Vector2(rng.randf(), rng.randf())
				for q in (2 if t == 0 else 1):
					var b := v.size()
					for p in [Vector3(-0.5, 0, q), Vector3(0.5, 0, q), Vector3(0.5, 1, q), Vector3(-0.5, 1, q)]: v.append(p); u.append(c); u2.append(r)
					ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _agac_ag.append(me)
func _agac_m(k: int, uzak: bool) -> ShaderMaterial:
	var a = yardoku.get(k); if a == null: return null
	a[1] = _kare; var m = _agac_mat.get(k)
	if m == null:
		m = []
		for t in 2:
			var s := ShaderMaterial.new(); s.shader = load("res://shaders/agac.gdshader"); s.set_shader_parameter("htex", tex_yuk); s.set_shader_parameter("aux", a[0]); s.set_shader_parameter("atlas", tex_agac)
			s.set_shader_parameter("karo", Vector4(-YARI + (k & 1023) * 1280.0, -YARI + ((k >> 10) & 1023) * 1280.0, 1280.0, 0)); s.set_shader_parameter("boy", 160.0 if t == 0 else 320.0); s.set_shader_parameter("sz", 1.0 if t == 0 else 1.55); m.append(s)
		_agac_mat[k] = m
	m[0].set_shader_parameter("far_", agac_r); m[1].set_shader_parameter("far_", agac_uzak); m[1].set_shader_parameter("near_", agac_r * 0.9); return m[1 if uzak else 0]
func _agac() -> void:
	if tex_agac == null: return
	if kam_d.y - zemin_y(kam_d.x, kam_d.z) > 1800.0:
		for k in agaclar: RenderingServer.free_rid(agaclar[k][0])
		agaclar.clear(); return
	var ist := {}
	for t in 2:
		var s := 160.0 if t == 0 else 320.0; var R := agac_r if t == 0 else agac_uzak; var ri := agac_r * 0.9 if t == 1 else 0.0; var cx := int((kam_d.x + YARI) / s); var cz := int((kam_d.z + YARI) / s); var n := int(R / s) + 1
		for j in range(cz - n, cz + n + 1):
			for i in range(cx - n, cx + n + 1):
				if i < 0 or j < 0 or i >= BOY / s or j >= BOY / s: continue
				var mx := -YARI + (i + 0.5) * s; var mz := -YARI + (j + 0.5) * s; var d := Vector2(mx - kam_d.x, mz - kam_d.z).length()
				if d > R + s * 0.7 or d < ri - s * 0.72: continue
				var k6 := Paket.anahtar(6, int(i * s / 1280.0), int(j * s / 1280.0)); if not yard.var_mi(k6): continue
				ist[(t << 24) | (j << 12) | i] = [d, k6, mx - s * 0.5, mz - s * 0.5, s]
	for k in agaclar.keys(): if not ist.has(k): RenderingServer.free_rid(agaclar[k][0]); agaclar.erase(k)
	var yeni := 0
	for k in ist:
		if agaclar.has(k): 
			var q = yardoku.get(ist[k][1]); if q != null: q[1] = _kare
			continue
		var e = ist[k]; var m := _agac_m(e[1], (k >> 24) == 1)
		if m == null: _iste("y", yard, e[1], e[0] / 1280.0); continue
		if yeni > 30: break
		yeni += 1; var ins := RenderingServer.instance_create2(_agac_ag[k >> 24].get_rid(), senaryo); RenderingServer.instance_geometry_set_material_override(ins, m.get_rid()); RenderingServer.instance_geometry_set_cast_shadows_setting(ins, RenderingServer.SHADOW_CASTING_SETTING_OFF)
		RenderingServer.instance_set_custom_aabb(ins, AABB(Vector3(-10, -5, -10), Vector3(e[4] + 20, 600, e[4] + 20))); RenderingServer.instance_set_transform(ins, Transform3D(Basis(), Vector3(e[2] - koken.x, 0, e[3] - koken.z))); agaclar[k] = [ins, Vector2(e[2], e[3])]

# ------------------------------------------------ ufuktaki dış dünya (246 km)
func _dis_dunya() -> void:
	var D := 122880.0; var v := PackedVector3Array(); var ix := PackedInt32Array(); var xs := []
	var n := 96; for i in n + 1: xs.append(-D + 2.0 * D * i / n)
	for z in xs: for x in xs: v.append(Vector3((x + D) / (2 * D), 0, (z + D) / (2 * D)))
	for j in n:
		for i in n:
			var mx: float = (xs[i] + xs[i + 1]) * 0.5; var mz: float = (xs[j] + xs[j + 1]) * 0.5
			if absf(mx) < YARI and absf(mz) < YARI: continue
			var a := j * (n + 1) + i; ix.append_array([a, a + 1, a + n + 2, a, a + n + 2, a + n + 1])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); me.custom_aabb = AABB(Vector3(-3e5, -5000, -3e5), Vector3(6e5, 9000, 6e5))
	var m := ShaderMaterial.new(); m.shader = sh_arazi
	for p in [["htex", tex_dish], ["ntex", tex_norm], ["waves", tex_dalga], ["detay", tex_detay], ["tex", tex_dis], ["texp", tex_dis], ["aux", siyah]]: m.set_shader_parameter(p[0], p[1])
	m.set_shader_parameter("tile", Vector4(-D, -D, 2 * D, 1.0)); m.set_shader_parameter("uvt", Vector4(0, 0, 1, 1)); m.set_shader_parameter("uvp", Vector4(0, 0, 1, 1)); m.set_shader_parameter("uva", Vector4(0, 0, 1, 1)); m.set_shader_parameter("hscale", 0.05); m.set_shader_parameter("hcell", 120.0); m.set_shader_parameter("hsize", 2048.0)
	var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = me.custom_aabb; add_child(mi); mi.name = "Dis"
