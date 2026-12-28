#!/bin/bash
# uçuşa giriş (x86_64 ve arm64), kamera/kokpit, zorla çökertme ve kapanma kaydı (1200x540; dok koordinatları 1600x720 üzerinden)
set -x; P=com.istanbulsemalari.ucus; F=/data/data/$P/files; ek(){ adb exec-out screencap -p > cikti/$1.png; }; dok(){ adb shell input tap $(($1*3/4)) $(($2*3/4)); }
kutu(){ echo "KUTU: $(adb shell cat $F/kara_kutu.json)"; }; iz(){ for i in $(seq 1 $1); do kutu; [ -n "$(adb shell cat $F/kara_kutu.json | grep '"ucus"')" ] && break; [ -z "$(adb shell pidof $P)" ] && break; sleep 3; done; }
python3 .github/bas.py 400 289 0; [ $? = 3 ] && exit 0; date +%T; sleep 8; ek 03_menu          # "Sonra" → ana menü
python3 .github/bas.py 60; iz 60; sleep 12; ek 04_ucus; date +%T
for k in 1 2 3 4; do dok 1480 47; sleep 8; kutu; ek 05_kamera$k; done
adb shell kill -SEGV $(adb shell pidof $P); sleep 12; adb logcat -d | grep -E "Fatal signal" | tail -2; adb shell am start -n $P/com.godot.game.GodotAppLauncher
python3 .github/bas.py 400 9999 0; sleep 5; kutu; ek 06_kapanma
# aynı APK'nın arm64 derlemesi (telefondaki işlemci türü), emülatörün çevirmeniyle
adb logcat -d | grep -i -E "godot|JNI|java" | grep -v -i leaked | tail -25; adb logcat -c; adb shell getprop ro.product.cpu.abilist
adb install --no-streaming -r --abi arm64-v8a son/oyun.apk 2>&1 | tail -3; adb shell dumpsys package $P | grep -i abi; adb shell am start -n $P/com.godot.game.GodotAppLauncher
sleep 60; ek 07_arm; python3 .github/bas.py 500; sleep 10; ek 08_arm_menu; python3 .github/bas.py 60; iz 100; sleep 15; ek 09_arm_ucus; kutu; echo "arm64 süreç: [$(adb shell pidof $P)]"
adb logcat -d | grep -E "Fatal signal|Abort message|FATAL EXCEPTION" | tail -5; echo "çökme denetimi bitti"
