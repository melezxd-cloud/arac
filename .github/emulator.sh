#!/bin/bash
# Emülatörde kurulum + menü + uçuş denemesi; her adımda ekran görüntüsü
set -x; mkdir -p cikti; P=com.istanbulsemalari.ucus
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1
adb shell df -h /data | tail -1; time adb install --no-streaming *.apk 2>&1 | tail -3
adb logcat -c; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1; ek(){ adb exec-out screencap -p > cikti/$1.png; }
sleep 25; ek 01_acilis; sleep 60; ek 02_menu; adb shell wm size | tee cikti/ekran.txt
bash .github/adimlar.sh
adb shell dumpsys meminfo $P | head -40 > cikti/bellek.txt; adb logcat -d -v brief | grep -i -E "godot|istanbul|AndroidRuntime|libc|DEBUG" > cikti/gunluk.txt; tail -60 cikti/gunluk.txt
