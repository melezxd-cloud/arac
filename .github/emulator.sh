#!/bin/bash
# Emülatörde kurulum, menü, harita indirme ve uçuş denemesi; her adımda ekran görüntüsü
set -x; mkdir -p cikti; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }
pip3 install -q pillow numpy 2>/dev/null || pip3 install -q --break-system-packages pillow numpy
adb root; sleep 3; adb wait-for-device
# yazılımsal ekran kartı yavaş: sistemin "yanıt vermiyor" sınırlarını genişletip arayüzü yeniden başlat
adb shell setprop ro.hw_timeout_multiplier 40; adb shell setprop sys.boot_completed 0; adb shell stop; sleep 3; adb shell start
for i in $(seq 1 60); do [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && break; sleep 3; done; sleep 40
for p in com.google.android.googlequicksearchbox com.google.android.apps.wellbeing com.google.android.apps.messaging com.google.android.youtube com.google.android.apps.photos com.google.android.apps.maps; do adb shell pm disable-user --user 0 $p >/dev/null 2>&1; done
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size 540x1200; adb shell wm density 240; sleep 20
time adb install --no-streaming son/oyun.apk 2>&1 | tail -3; sleep 10
adb logcat -c; adb shell am start -n $P/com.godot.game.GodotAppLauncher || adb shell monkey -p $P -c android.intent.category.LAUNCHER 1; sleep 15; ek 01_acilis; adb shell wm size | tee cikti/ekran.txt
bash .github/adimlar.sh
adb shell dumpsys meminfo $P | head -40 > cikti/bellek.txt; adb logcat -d -v time | grep -i -E "godot|istanbul|AndroidRuntime|libc  |DEBUG  |ActivityManager: (Process|Killing|ANR)" > cikti/gunluk.txt; grep -v -i "leaked" cikti/gunluk.txt | tail -70
