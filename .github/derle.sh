#!/bin/bash
# x86_64 deneme APK'sı: derle, küçük haritayı ekle, hizala, geçici anahtarla imzala
set -e; K=$PWD; SDK=${ANDROID_HOME:-/usr/local/lib/android/sdk}; BT=$(ls -d $SDK/build-tools/* | sort -V | tail -1); mkdir -p ~/.config/godot cikti
keytool -genkeypair -keystore ~/deneme.jks -storepass android -keypass android -alias androiddebugkey -dname "CN=Android Debug,O=Android,C=US" -keyalg RSA -keysize 2048 -validity 9999 2>/dev/null
cat > ~/.config/godot/editor_settings-4.7.tres <<A
[gd_resource type="EditorSettings" format=3]
[resource]
export/android/debug_keystore = "$HOME/deneme.jks"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
export/android/java_sdk_path = "${JAVA_HOME_17_X64:-$JAVA_HOME}"
export/android/android_sdk_path = "$SDK"
A
ls -la test; cd oyun; cp ../test/temel_kucuk.pak data/temel.pak
sed -i 's#^architectures/arm64-v8a=.*#architectures/arm64-v8a=false#; s#^architectures/x86_64=.*#architectures/x86_64=true#' export_presets.cfg
timeout 900 godot --headless --path . --import > ../cikti/import.txt 2>&1 || true
timeout 900 godot --headless --path . --export-release Android "$K/ham.apk" > ../cikti/export.txt 2>&1 || true; grep -E "ERROR|SCRIPT" ../cikti/export.txt | head -20 || true; ls -la $K/ham.apk
python3 apk_yap.py $K/ham.apk data/temel.pak $K/ara.apk; $BT/zipalign -P 16 4 $K/ara.apk $K/hiz.apk; mkdir -p $K/son
$BT/apksigner sign --ks ~/deneme.jks --ks-key-alias androiddebugkey --ks-pass pass:android --out $K/son/oyun.apk $K/hiz.apk; rm $K/ham.apk $K/ara.apk $K/hiz.apk; ls -la $K/son
