class_name KaraKutu
extends RefCounted
## Uçuşa girişin hangi adımında olduğunu diske yazar. Oyun beklenmedik kapanırsa sonraki açılışta nedeni okunur ve takılan parça sade çizime alınır.
const Y := "user://kara_kutu.json"; const PARCA := {"govde": 11, "cam": 12, "pervane": 13, "isik": 14, "golge": 15, "kokpit": 16}
const AD := {"ucak": "uçağın yüklenmesi", "bekle": "haritanın yüklenmesi", "govde": "uçak gövdesinin ilk çizimi", "cam": "uçak camlarının ilk çizimi", "pervane": "pervanenin ilk çizimi", "isik": "uçak ışıklarının ilk çizimi", "golge": "uçak gölgesinin ilk çizimi", "kokpit": "kokpitin ilk çizimi", "gosterge": "göstergelerin ilk çizimi", "ses": "motor sesinin başlaması", "ucus": "uçuş sırası"}
static var d := {"adim": "", "sade": {}, "surum": ""}; static var rapor := {}; static var _son := ""
static func _yaz() -> void:
	var f := FileAccess.open(Y, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d)); f.close()
static func adim(a: String) -> void: if d.adim != a: d.adim = a; _son = a if a != "" else _son; _yaz()
static func ara(v: bool) -> void: adim("" if v else _son)   # arka plana geçiş: orada kapanmak olağandır
static func sade(k: String) -> bool: return d.sade.has(k)
static func surum() -> String: return str(ProjectSettings.get_setting("application/config/version", "?"))
## açılışta bir kez: önceki oturum yarım mı kaldı?
static func ac() -> void:
	if FileAccess.file_exists(Y): var j = JSON.parse_string(FileAccess.get_file_as_string(Y)); if j is Dictionary: d.merge(j, true)
	var yeni: bool = d.surum != surum(); if yeni: d.sade = {}
	d.surum = surum()
	var a: String = d.adim; d.adim = ""; var n := _android(); var kotu: bool = n.is_empty() or int(n.get("kod", 0)) in [2, 3, 4, 5, 6, 7, 9, 13]
	if yeni and a == "" and not n.is_empty() and int(n.kod) in [2, 3, 4, 5, 6]: rapor = {"adim": "", "neden": n}
	elif a != "" and kotu:
		rapor = {"adim": a, "neden": n}
		if a in ["govde", "cam", "pervane", "isik", "golge", "kokpit", "ses"]: d.sade[a] = 1
	_yaz()
	if not rapor.is_empty(): print("KARA KUTU: ", rapor)
const NEDEN := {2: "sistem kapattı (sinyal)", 3: "bellek yetmedi", 4: "uygulama hatası", 5: "yerel çökme", 6: "uygulama yanıt vermedi", 7: "başlatma hatası", 9: "aşırı kaynak kullanımı", 13: "sistem kapattı"}
## Android'in tuttuğu son kapanma kaydı (Android 11 ve sonrası)
static func _android() -> Dictionary:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"): return {}
	var ak = Engine.get_singleton("AndroidRuntime").getActivity(); if ak == null: return {}
	var sv = JavaClassWrapper.wrap("android.os.Build$VERSION"); if sv == null or int(sv.SDK_INT) < 30: return {}
	var am = ak.getSystemService("activity"); if am == null: return {}
	var l = am.getHistoricalProcessExitReasons(ak.getPackageName(), 0, 4); if l == null or int(l.size()) == 0: return {}
	var li = l.toArray(); if not li is Array or li.is_empty() or li[0] == null: return {}   # l.get(0) Godot'un kendi get işlevine takılıyor
	var e = li[0]
	var r := {"kod": int(e.getReason()), "durum": int(e.getStatus()), "acik": str(e.getDescription()).left(160), "bellek": int(e.getRss()) / 1024, "yer": []}
	if r.kod == 5 and int(sv.SDK_INT) >= 33:
		var g = e.getTraceInputStream()
		if g != null: var b = g.readAllBytes(); g.close(); if b is PackedByteArray: r.yer = _ayikla(b)
	return r
## çökme dökümünden kitaplık ve işlev adlarını ayıkla
static func _ayikla(b: PackedByteArray) -> Array:
	var o := []; var i := 0; var n := mini(b.size(), 400000)
	while i < n and o.size() < 7:
		var j := i
		while j < n and b[j] >= 32 and b[j] < 127: j += 1
		if j - i > 5:
			var s := b.slice(i, j).get_string_from_ascii(); var ad := s.get_file()
			if (s.contains(".so") and s.contains("/")) or s.contains("abort") or s.contains("glsl") or s.begins_with("SIG"):
				if ad != "" and not ad.left(60) in o: o.append(ad.left(60))
		i = j + 1
	return o
static func metin() -> String:
	var s := "Sürüm %s  ·  %s  ·  Android %s\nEkran kartı: %s\n" % [surum(), OS.get_model_name(), OS.get_version(), RenderingServer.get_video_adapter_name()]
	if rapor.is_empty(): return s + "Kapanma kaydı yok."
	if rapor.adim != "": s += "Kapandığı yer: %s\n" % AD.get(rapor.adim, rapor.adim)
	var n: Dictionary = rapor.neden
	if not n.is_empty():
		s += "Neden: %s (%d/%d), bellek %d MB\n" % [NEDEN.get(n.kod, "bilinmiyor"), n.kod, n.durum, n.bellek]
		if n.acik != "" and n.acik != "<null>": s += n.acik + "\n"
		if n.yer.size() > 0: s += "İz: " + ", ".join(n.yer)
	return s
