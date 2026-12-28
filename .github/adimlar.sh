#!/bin/bash
# dokunuş adımları (1200x540; dok koordinatları 1600x720 üzerinden)
set -x; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }; F=/data/data/$P/files; dok(){ adb shell input tap $(($1*3/4)) $(($2*3/4)); }
python3 .github/bas.py 400; [ $? = 3 ] && exit 0; date +%T; sleep 6; ek 03_menu          # "Şimdi indir" → ana menü
python3 .github/bas.py 60; date +%T; sleep 70; ek 04_okul                                  # uçuş okulu
adb shell input swipe 1130 480 1130 300 1500; sleep 20; ek 05_gaz; sleep 25; ek 06_hiz
adb shell input keyevent 4; sleep 6; ek 07_durak; dok 797 477; sleep 14; ek 08_menu
dok 188 571; sleep 8; ek 09_gorevler; adb shell input swipe 900 300 200 300 600; sleep 5; ek 10_gorevler2; adb shell input keyevent 4; sleep 5
dok 360 571; sleep 8; ek 11_ayarlar; adb shell input keyevent 4; sleep 5
dok 225 647; sleep 8; ek 12_harita; adb shell input keyevent 4; sleep 5; ek 13_menu
adb shell ls -la $F/harita | tail -5; adb shell pidof $P; adb shell input keyevent 4; sleep 12; ek 14_cikis; echo "çıkıştan sonra süreç: [$(adb shell pidof $P)]"
adb logcat -d | grep -E "Fatal signal|Abort message|FATAL EXCEPTION" | tail -5; echo "çökme denetimi bitti"
