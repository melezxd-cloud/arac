class_name Paketci
extends Node
## Ek harita paketlerini indirir (kaldığı yerden devam eder)
const TEMEL := "https://raw.githubusercontent.com/melezxd-cloud/arac/istanbul-semalari-harita/"
static var LISTE: Array = []
static var ben: Paketci
var ip: Thread; var dur_ := false; var durum := "bos"; var inen := 0; var toplam := 0; var hiz := 0.0; var hata := ""; signal bitti_paket(yol: String)
static func liste() -> Array:
	if LISTE.is_empty() and FileAccess.file_exists("res://data/ekpaket.json"): LISTE = JSON.parse_string(FileAccess.get_file_as_string("res://data/ekpaket.json"))
	return LISTE
static func yol(p: Dictionary) -> String: return "user://harita/" + str(p["ad"])
static func var_mi(p: Dictionary) -> bool:
	if not FileAccess.file_exists(yol(p)): return false
	var f := FileAccess.open(yol(p), FileAccess.READ); return f != null and f.get_length() == int(p["boy"])
static func hazirlar() -> PackedStringArray:
	var r := PackedStringArray()
	for p in liste(): if var_mi(p): r.append(yol(p))
	return r
static func oran() -> float: return float(inmis()) / maxf(toplam_boy(), 1.0)
static func hepsi_tamam() -> bool: return liste().size() > 0 and hazirlar().size() == liste().size()
static func toplam_boy() -> int:
	var t := 0; for p in liste(): t += int(p["boy"])
	return t
static func inmis() -> int:
	var t := 0
	for p in liste():
		if var_mi(p): t += int(p["boy"])
		elif FileAccess.file_exists(yol(p) + ".part"): var f := FileAccess.open(yol(p) + ".part", FileAccess.READ); if f: t += f.get_length()
	return t
func _ready() -> void: ben = self
func basla() -> void:
	if durum == "iniyor": return
	if ip and ip.is_started(): ip.wait_to_finish()
	DirAccess.make_dir_recursive_absolute("user://harita"); dur_ = false; hata = ""; durum = "iniyor"; toplam = toplam_boy(); inen = inmis(); ip = Thread.new(); ip.start(_calis)
func durdur() -> void: dur_ = true
func sil() -> void:
	durdur(); if ip and ip.is_started(): ip.wait_to_finish()
	for p in liste(): for e in ["", ".part"]: if FileAccess.file_exists(yol(p) + e): DirAccess.remove_absolute(yol(p) + e)
	durum = "bos"; inen = 0
func _exit_tree() -> void: dur_ = true; if ip and ip.is_started(): ip.wait_to_finish()
func _calis() -> void:
	for p in liste():
		if var_mi(p): continue
		var dene := 0
		while not dur_:
			var h := _indir(TEMEL + str(p["ad"]), yol(p) + ".part", int(p["boy"]))
			if h == "":
				if FileAccess.get_md5(yol(p) + ".part") == str(p["md5"]): break
				DirAccess.remove_absolute(yol(p) + ".part"); inen = inmis(); h = "Dosya bozuk indi"
			hata = h; dene += 1
			if dene > 8: durum = "hata"; return
			for i in 20 + dene * 10:
				if dur_: break
				OS.delay_msec(100)
		if dur_: durum = "durdu"; return
		DirAccess.rename_absolute(yol(p) + ".part", yol(p)); bitti_paket.emit.call_deferred(yol(p))
	durum = "tamam"
func _indir(url: String, hedef: String, boy: int) -> String:
	var bas := 0; var f: FileAccess
	if FileAccess.file_exists(hedef): f = FileAccess.open(hedef, FileAccess.READ_WRITE); bas = f.get_length(); f.seek_end()
	else: f = FileAccess.open(hedef, FileAccess.WRITE)
	if f == null: return "Dosya yazılamadı"
	if bas >= boy: return ""
	for yon in 6:
		var h := HTTPClient.new(); h.read_chunk_size = 262144; var a := url.trim_prefix("https://"); var k := a.find("/"); var host := a.substr(0, k); var yol_ := a.substr(k); if h.connect_to_host(host, 443, TLSOptions.client()) != OK: return "Bağlantı kurulamadı"
		var t0 := Time.get_ticks_msec()
		while h.get_status() in [HTTPClient.STATUS_CONNECTING, HTTPClient.STATUS_RESOLVING]:
			h.poll(); OS.delay_msec(20); if dur_ or Time.get_ticks_msec() - t0 > 20000: return "Bağlantı zaman aşımı"
		if h.get_status() != HTTPClient.STATUS_CONNECTED: return "İnternet bağlantısı yok"
		h.request(HTTPClient.METHOD_GET, yol_, ["Range: bytes=%d-" % bas, "User-Agent: IstanbulSemalari/1.0", "Accept: */*"])
		while h.get_status() == HTTPClient.STATUS_REQUESTING: h.poll(); OS.delay_msec(15); if dur_ or Time.get_ticks_msec() - t0 > 40000: return "Sunucu yanıt vermedi"
		var kod := h.get_response_code()
		if kod in [301, 302, 303, 307, 308]:
			var y := ""; for s in h.get_response_headers(): if s.to_lower().begins_with("location:"): y = s.substr(9).strip_edges()
			if y == "": return "Yönlendirme hatası"
			url = y if y.begins_with("http") else "https://" + host + y; continue
		if kod == 200 and bas > 0: f = null; f = FileAccess.open(hedef, FileAccess.WRITE); bas = 0
		elif kod != 206 and kod != 200: return "Sunucu hatası (%d)" % kod
		var son := Time.get_ticks_msec(); var say := 0; var sn := son
		while h.get_status() == HTTPClient.STATUS_BODY:
			h.poll(); if h.get_status() != HTTPClient.STATUS_BODY: break
			var c := h.read_response_body_chunk()
			if c.size() > 0:
				f.store_buffer(c); bas += c.size(); inen += c.size(); say += c.size(); son = Time.get_ticks_msec()
				if f.get_error() != OK: return "Depolama alanı yetersiz"
			else:
				OS.delay_msec(4)
				if Time.get_ticks_msec() - son > 25000: return "Bağlantı kesildi"
			var sm := Time.get_ticks_msec()
			if sm - sn > 700: hiz = say * 1000.0 / (sm - sn); say = 0; sn = sm
			if dur_: f.flush(); return "Durduruldu"
		f.flush(); return "" if bas >= boy else "Bağlantı kesildi"
	return "Çok fazla yönlendirme"
