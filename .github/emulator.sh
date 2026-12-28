#!/bin/bash
# Emülatörde kurulum, menü, harita indirme ve uçuş denemesi; her adımda ekran görüntüsü
set -x; mkdir -p cikti; P=com.istanbulsemalari.ucus; ek(){ adb exec-out screencap -p > cikti/$1.png; }
pip3 install -q pillow numpy 2>/dev/null || pip3 install -q --break-system-packages pillow numpy
adb root; sleep 3; adb wait-for-device; adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; adb shell settings put secure immersive_mode_confirmations confirmed; adb shell settings put global hide_error_dialogs 1; adb shell settings put secure anr_show_background 0; adb shell wm size 540x1200; adb shell wm density 240; adb shell am set-debug-app --persistent $P; sleep 25
adb shell df -h /data | tail -1; time adb install --no-streaming son/oyun.apk 2>&1 | tail -3
adb logcat -c; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1; sleep 12; ek 01_acilis; adb shell wm size | tee cikti/ekran.txt; adb shell dumpsys SurfaceFlinger | grep -i "GLES" | head -3 | tee -a cikti/ekran.txt
bash .github/adimlar.sh
adb shell dumpsys meminfo $P | head -40 > cikti/bellek.txt; adb logcat -d -v time | grep -i -E "godot|istanbul|AndroidRuntime|libc  |DEBUG  |ActivityManager: (Process|Killing|ANR)" > cikti/gunluk.txt; grep -v -i "leaked" cikti/gunluk.txt | tail -70
