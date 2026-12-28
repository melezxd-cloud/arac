#!/bin/bash
# dokunuş adımları (1200x540): harita indirme, serbest uçuş, kumanda, kameralar, görev, ayarlar
set -x; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }; F=/data/data/$P/files; dok(){ adb shell input tap $(($1*3/4)) $(($2*3/4)); }
python3 .github/bas.py 400; [ $? = 3 ] && exit 0; date +%T; sleep 6; ek 03_menu          # "Şimdi indir" → ana menü
# uçuş okulu: kehribar düğme
python3 .github/bas.py 60; date +%T; sleep 75; ek 04_okul; adb shell input swipe 1130 500 1130 330 1500; sleep 25; ek 05_gaz; sleep 25; ek 06_hiz
adb shell input keyevent 4; sleep 6; ek 07_durak; dok 800 595; sleep 14; ek 08_menu; dok 490 470; sleep 8; ek 09_gorevler; adb shell input swipe 900 300 200 300 600; sleep 5; ek 10_gorevler2
dok 240 60; sleep 6; dok 640 470; sleep 8; ek 11_ayarlar; adb shell input keyevent 4; sleep 5; ek 12_menu; dok 480 545; sleep 8; ek 13_harita
adb shell ls -la $F/harita | tail -4; adb shell pidof $P; ek 14_son
