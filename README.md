# İstanbul Semaları

Gerçek İstanbul haritası üzerinde uçulan, özgün bir Android uçuş simülatörü. Godot 4.7.2 ile yapıldı.

- `oyun/`: Godot projesi (kod, gölgelendiriciler, uçak modelleri, sesler)
- `harita-araclari/`: açık veriden haritayı, binaları ve uçakları üreten Python araçları
- `test/temel_kucuk.pak`: emülatör denemesi için küçük harita
- `.github/`: kaynaktan derleyip Android emülatöründe açan deneme akışı

Harita paketleri (29 dosya, 2,7 GB) `istanbul-semalari-harita` dalında durur; oyun bunları içinden indirir.

## Derleme

1. `oyun/data/temel.pak` yerine bir harita koy (deneme için `test/temel_kucuk.pak`).
2. `.github/derle.sh` dosyasındaki adımları izle: dışa aktar, `apk_yap.py` ile haritayı ekle, `zipalign`, `apksigner`.

## Kaynaklar ve lisanslar

- Uydu görüntüsü: Contains modified Copernicus Sentinel data 2025.
- Arazi yüksekliği: Copernicus DEM GLO-30, © DLR e.V. 2010-2014 ve © Airbus Defence and Space GmbH 2014-2018, Avrupa Birliği ve ESA tarafından COPERNICUS kapsamında sağlanmıştır; tüm hakları saklıdır.
- Binalar, yollar, su, arazi kullanımı: © OpenStreetMap katkıcıları ve Overture Maps Foundation, ODbL. Bir bölümü Microsoft ML Buildings verisidir. Bu depodaki türetilmiş harita verisi de ODbL ile sunulur.
- Arazi örtüsü: © ESA WorldCover projesi 2021 (CC BY 4.0). Bina yükseklikleri: World Settlement Footprint 3D, © DLR (CC BY 4.0).
- Pistler: OurAirports (kamu malı). Yüzey dokuları: ambientCG (CC0). Yazı tipleri: Barlow ve B612 Mono (SIL OFL 1.1).
- Uçaklar, işaretler, sesler ve müzik bu oyun için üretilmiş özgün içeriktir. Gerçek hava yolu, uçak üreticisi veya başka bir oyunla ilgisi yoktur.
