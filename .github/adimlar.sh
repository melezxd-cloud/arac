#!/bin/bash
# kısa tur (1200x540; dok koordinatları 1600x720 üzerinden): menüler ve geri tuşuyla çıkış
set -x; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }; dok(){ adb shell input tap $(($1*3/4)) $(($2*3/4)); }
python3 .github/bas.py 400 289 0; [ $? = 3 ] && exit 0; date +%T; sleep 8; ek 03_menu          # "Sonra" → ana menü
dok 188 571; sleep 10; ek 09_gorevler; adb shell input swipe 900 300 200 300 600; sleep 6; ek 10_gorevler2; adb shell input keyevent 4; sleep 8
dok 360 571; sleep 10; ek 11_ayarlar; adb shell input keyevent 4; sleep 8
dok 225 647; sleep 10; ek 12_harita; adb shell input keyevent 4; sleep 8; ek 13_menu
echo "çıkıştan önce süreç: [$(adb shell pidof $P)]"; adb shell input keyevent 4; sleep 15; ek 14_cikis; echo "çıkıştan sonra süreç: [$(adb shell pidof $P)]"
adb logcat -d | grep -E "Fatal signal|Abort message|FATAL EXCEPTION" | tail -5; echo "çökme denetimi bitti"
