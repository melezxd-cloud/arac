#!/bin/bash
# dokunuş adımları (1200x540): harita indirme, serbest uçuş, kumanda, kameralar, görev, ayarlar
set -x; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }; F=/data/data/$P/files; dok(){ adb shell input tap $(($1*3/4)) $(($2*3/4)); }
python3 .github/bas.py 400; [ $? = 3 ] && exit 0; date +%T; sleep 6; ek 03_menu          # "Şimdi indir" → ana menü
python3 .github/bas.py 60 0 90; sleep 8; ek 04_kart      # "Serbest uçuş" → uçuş kartı
python3 .github/bas.py 60; date +%T; sleep 80; ek 05_ucus
adb shell input swipe 131 421 176 405 6000; ek 06_yatis; dok 1390 47; sleep 6; ek 07_otopilot
dok 1480 47; sleep 6; ek 08_kamera2; dok 1480 47; sleep 6; ek 09_kamera3; dok 1480 47; sleep 6; ek 10_kamera4; dok 1480 47; sleep 12; ek 11_kokpit
adb shell input keyevent 3; sleep 6; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1; sleep 12; ek 12_geri_donus   # ana ekrana çıkıp dönme
adb shell input keyevent 4; sleep 6; ek 13_durak; adb shell input keyevent 4; sleep 4
adb shell ls -la $F/harita | tail -5; adb shell pidof $P; ek 14_son
