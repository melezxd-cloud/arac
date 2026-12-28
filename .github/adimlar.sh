#!/bin/bash
# uçuşa giriş, zorla çökertme, kapanma nedeninin okunması (1200x540; dok koordinatları 1600x720 üzerinden)
set -x; P=com.istanbulsemalari.ucus; F=/data/data/$P/files; ek(){ adb exec-out screencap -p > cikti/$1.png; }
kutu(){ echo "KUTU: $(adb shell cat $F/kara_kutu.json)"; }; iz(){ for i in $(seq 1 $1); do kutu; [ -n "$(adb shell cat $F/kara_kutu.json | grep '"ucus"')" ] && break; [ -z "$(adb shell pidof $P)" ] && break; sleep 3; done; }
adb install --no-streaming -r --abi arm64-v8a son/oyun.apk 2>&1 | tail -3; adb shell dumpsys package $P | grep primaryCpu; adb shell am start -n $P/com.godot.game.GodotAppLauncher; sleep 25
python3 .github/bas.py 400 289 0; [ $? = 3 ] && exit 0; date +%T; sleep 8          # "Sonra" → ana menü
python3 .github/bas.py 60; iz 60; sleep 12; ek 04_ucus; date +%T
adb shell kill -SEGV $(adb shell pidof $P); sleep 15; adb shell am start -n $P/com.godot.game.GodotAppLauncher
python3 .github/bas.py 400 9999 0; sleep 5; kutu; ek 06_kapanma; adb shell dumpsys activity exit-info $P | head -30
adb logcat -d | grep -E "KARA KUTU|SCRIPT|Fatal signal"; echo "çökme denetimi bitti"
