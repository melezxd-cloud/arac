extends SceneTree
## Geliştirme: uçuş dinamiği doğrulama (kalkış, seyir, perdövites, ILS inişi)
func _z0(_x, _z): return 0.0
func _e0(_x, _z, _y): return 0.0
func _p0(_x, _z): return true
func _init() -> void:
	for t in ["marti", "bogazici", "poyraz"]:
		var u := Ucus.new(); u.kur(t); u.zemin = _z0; u.engel = _e0; u.pist = _p0; var pl := Pilot.new(); pl.u = u; u.yerlestir(0, 0, 0); var dt := 1.0 / 60.0; var s := 0.0
		for i in 120: pl.guncelle(dt); u.adim(dt)
		print("== ", t, " yerde y=", snappedf(u.y, .001), " yük ", u.yuk, " yunus ", snappedf(u.yunus(), .01)); u.gaz = 1.0; u.flap_h = 0.33; pl.cubuk = Vector2(0, 0); var kalk := -1.0; var zb := u.z
		while s < 90.0:
			pl.guncelle(dt); u.adim(dt); s += dt
			if not u.yerde and kalk < 0 and u.hava_yuk > 1.0: kalk = s; print("  kalkış ", snappedf(s, .1), " sn, mesafe ", int(absf(u.z - zb)), " m, IAS ", snappedf(u.ias * 3.6, 1), " km/s")
			if u.hava_yuk > 120: u.flap_h = 0.0; u.takim_h = 0.0 if u.p.takim else 1.0
			if fmod(s, 15.0) < dt: print("  t=", int(s), " y=", int(u.y), " ias=", int(u.ias * 3.6), " vs=", snappedf(u.v.y, .1), " yunus=", snappedf(u.yunus(), .1), " a=", snappedf(rad_to_deg(u.alfa), .1), " yatış=", snappedf(u.yatis(), .1), " bas=", snappedf(u.bas(), .1), " elev=", snappedf(u.kum.z, .02), " g=", snappedf(u.gy, .02), " ", u.kaza)
			if u.kaza != "": print("  KAZA ", u.kaza, " ", u.konum()); break
		pl.cubuk = Vector2(0.6, 0)
		for i in 60 * 12: pl.guncelle(dt); u.adim(dt)
		print("  dönüş: yatış ", snappedf(u.yatis(), .1), " bas ", int(u.bas()), " y ", int(u.y), " beta ", snappedf(rad_to_deg(u.beta), .1)); pl.cubuk = Vector2.ZERO
		for i in 60 * 8: pl.guncelle(dt); u.adim(dt)
		print("  bırakınca yatış ", snappedf(u.yatis(), .1), " vs ", snappedf(u.v.y, .1)); pl.ac(); pl.op_bas = 90; pl.op_irt = u.y + 200; pl.op_hiz = u.p.hizm
		for i in 60 * 80: pl.guncelle(dt); u.adim(dt)
		print("  OP: bas ", snappedf(u.iz(), .1), " irtifa hata ", snappedf(u.y - pl.op_irt, .1), " ias ", int(u.ias * 3.6), "/", int(pl.op_hiz * 3.6), " gaz ", snappedf(u.gaz, .01)); 
		# ILS: pist kuzeye, eşik (0,0)
		u.yerlestir(900.0, 11000.0, 0, 520.0, u.p.vapp * 1.25); pl.sifirla(); pl.ils = {"x": 0.0, "z": 0.0, "y": 0.0, "dx": 0.0, "dz": -1.0}; pl.op = true; pl.op_mod = "ILS"; pl.op_gaz = true; pl.op_irt = 520; pl.op_bas = 0; pl.op_hiz = u.p.vapp; u.flap_h = 1.0; u.takim_h = 1.0; pl._iy = 0.1; s = 0
		while s < 420 and not u.yerde and u.kaza == "": pl.guncelle(dt); u.adim(dt); s += dt
		print("  ILS iniş: x=", snappedf(u.x, .1), " eşikten ", int(-u.z), " m, olay ", u.olay, " ias ", int(u.ias * 3.6), " ", u.kaza, " t ", int(s))
	quit()
