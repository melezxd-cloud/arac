class_name Paket
extends RefCounted
## Karo dizini: APK içi temel paket + indirilen paketler. Tek dosyada her katman türü bulunabilir.
var dosyalar: PackedStringArray = []
var dizin: Dictionary = {}   # anahtar -> [dosya no, konum, boyut]
var kilit := Mutex.new()
## karışık paketi türlerine göre dağıtır (0 zemin, 1-3 bina, 4 ışık, 5 yardımcı, 6 çarpışma)
static func karma(yol: String, P: Array) -> bool:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null or f.get_32() != 0x4B545349: return false
	f.get_32(); var n := f.get_32(); f.get_32(); var b := f.get_buffer(16 * n)
	if b.size() < 16 * n: return false
	var yeni := []; var no := []
	for p in P: yeni.append(p.dizin.duplicate()); no.append(p.dosyalar.size())
	for i in n:
		var o := i * 16; var k := b.decode_u32(o); var t := k >> 24
		yeni[t][k & 0xFFFFFF] = [no[t], b.decode_u64(o + 8), b.decode_u32(o + 4)]
	for t in P.size():
		var p: Paket = P[t]; var d := p.dosyalar.duplicate(); d.append(yol); p.kilit.lock(); p.dizin = yeni[t]; p.dosyalar = d; p.kilit.unlock()
	return true
func var_mi(k: int) -> bool: return dizin.has(k)
func oku(k: int, kulplar: Dictionary) -> PackedByteArray:
	kilit.lock(); var e = dizin.get(k); var yol: String = dosyalar[e[0]] if e != null else ""; kilit.unlock()
	if e == null: return PackedByteArray()
	var f: FileAccess = kulplar.get(yol)
	if f == null:
		f = FileAccess.open(yol, FileAccess.READ); kulplar[yol] = f
		if f == null: return PackedByteArray()
	f.seek(e[1]); return f.get_buffer(e[2])
static func anahtar(l: int, x: int, y: int) -> int: return (l << 20) | (y << 10) | x
