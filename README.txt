TiktokDL (Flutter) - light & dark, liquid glass
==========================================
API: https://www.tikwm.com/api/ (lihat lib/api.dart). Tidak butuh backend sendiri.

CARA BUAT APK RELEASE (tanpa PC, cukup GitHub)
1. Buat repo baru di GitHub, upload semua isi folder ini (termasuk folder .github).
2. Tab Actions -> "Build APK (release)" -> Run workflow (atau otomatis tiap push).
3. Selesai ~5-8 menit: buka run-nya -> Artifacts -> TiktokDL-apk -> download zip.
4. Pasang TiktokDL-arm64-v8a.apk (untuk hampir semua HP modern).

CARA BUAT DI PC (kalau ada Flutter)
  flutter create --platforms=android --org com.eqsvsall --project-name tiktok_download .
  (tambahkan izin INTERNET di android/app/src/main/AndroidManifest.xml)
  flutter pub get
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
  flutter build apk --release --split-per-abi

CATATAN
- APK release otomatis ditandatangani debug key bawaan Flutter. Bisa dipasang, tapi untuk Play Store
  perlu keystore sendiri.
- Video/foto disimpan ke galeri. mp3 lewat dialog "simpan sebagai".
