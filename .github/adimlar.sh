# dokunuş adımları (2400x1080 yatay)
ek(){ adb exec-out screencap -p > cikti/$1.png; }
sleep 45; ek 03_menu2
# "Serbest uçuş" → uçuş kartı → Uç
adb shell input tap 430 770; sleep 20; ek 04_kart
adb shell input tap 2050 960; sleep 90; ek 05_ucus; sleep 30; ek 06_ucus2
adb shell input tap 2215 70; sleep 15; ek 07_kamera
