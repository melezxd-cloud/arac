#!/bin/bash
# dokunuş adımları
set -x; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }; F=/data/data/$P/files
python3 .github/bas.py 400; [ $? = 3 ] && exit 0; date +%T; ek 02_menu0; sleep 6; ek 03_menu          # "Şimdi indir" → ana menü
adb shell ls -la $F/harita; python3 .github/bas.py 60 0 90; sleep 8; ek 04_kart      # "Serbest uçuş" → uçuş kartı
python3 .github/bas.py 60; date +%T; sleep 100; ek 05_ucus; adb shell ls -la $F/harita | tail -5
adb shell input swipe 262 842 262 760 4000; ek 06_cubuk; sleep 15; ek 07_ucus
adb shell input tap 2220 70; sleep 12; ek 08_kamera; adb shell input keyevent 4; sleep 10; ek 09_durak
adb shell ls -la $F $F/harita | tail -20; adb shell pidof $P
