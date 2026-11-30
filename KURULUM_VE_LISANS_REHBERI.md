# KPSS 2027 Pro — Android Studio Kurulum Rehberi

## 1. Projeyi Açma
Android Studio'da **File → Open** ile bu klasörü açın ve Gradle senkronizasyonunun bitmesini bekleyin.

## 2. Stil Dosyası (tailwind.css)
Uygulama internetsiz çalışır; stiller `app/src/main/assets/tailwind.css` dosyasındadır.
`index.html` içine yeni Tailwind sınıfları eklerseniz bu dosyayı yeniden derleyin:

    npx tailwindcss@3.4.17 -c tailwind.config.js -i tailwind.input.css -o app/src/main/assets/tailwind.css --minify

(GitHub'a gönderildiğinde bu adım otomatik yapılır.)

## 3. Play Store İçin İmzalı AAB
**Build → Generate Signed App Bundle / APK → Android App Bundle** → `kpss-upload.jks` dosyasını seçin,
şifre ve alias (`kpss`) bilgilerini girin → **release** → **Create**.
Çıktı: `app/release/app-release.aab`

## 4. Güncelleme Yayınlarken
`app/build.gradle.kts` içindeki `versionCode` değerini her yüklemede 1 artırın.
