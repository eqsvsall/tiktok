TiktokDL (Flutter) — modern light/dark
======================================
Aplikasi unduh TikTok (tanpa watermark, MP3, foto slideshow).

API: https://www.tikwm.com/api/  (POST url + hd=1)

Tema:
- Default light
- Mode gelap lewat Setelan (toggle glass)
- Bottom navbar glass (blur)
- Toggle & slider bergaya glass

CARA BUAT APK (GitHub Actions)
1. Upload isi folder ini ke repo GitHub.
2. Actions -> Build APK (release) -> Run workflow.
3. Download artifact tiktokdl-apk.

CARA BUAT DI PC
  flutter create --platforms=android --org com.tiktokdl --project-name tiktok_dl .
  # tambah INTERNET di AndroidManifest
  flutter pub get
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
  flutter build apk --release --split-per-abi
