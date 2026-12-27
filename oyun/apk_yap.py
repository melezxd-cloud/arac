#!/usr/bin/env python3
"""apk_yap.py <ham.apk> <harita.pak> <çıktı.apk> — haritayı sıkıştırmadan APK'ya ekler (oyun onu doğrudan bellekten okur)."""
import os, shutil, sys, zipfile
ham, harita, cikti = sys.argv[1:4]
a = zipfile.ZipFile(ham); o = zipfile.ZipFile(cikti, 'w', zipfile.ZIP_STORED, allowZip64=True)
for i in a.infolist():
    if i.filename.startswith('META-INF/') and i.filename.split('.')[-1] in ('RSA', 'SF', 'MF', 'DSA', 'EC'): continue
    n = zipfile.ZipInfo(i.filename, (1981, 1, 1, 1, 1, 2)); n.external_attr = i.external_attr
    n.compress_type = zipfile.ZIP_STORED if i.filename.endswith(('.arsc', '.ogg', '.png', '.oggvorbisstr')) else (zipfile.ZIP_DEFLATED if i.filename.endswith(('.so', '.ctex', '.bin', '.dex')) else i.compress_type)
    o.writestr(n, a.read(i.filename), compresslevel=9 if n.compress_type else None)
n = zipfile.ZipInfo('assets/data/temel.pak', (1981, 1, 1, 1, 1, 2)); n.compress_type = zipfile.ZIP_STORED; n.file_size = os.path.getsize(harita)
with o.open(n, 'w') as f, open(harita, 'rb') as s: shutil.copyfileobj(s, f, 1 << 22)
o.close(); print(cikti, os.path.getsize(cikti))
