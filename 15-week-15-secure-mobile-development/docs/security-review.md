# Security Review

## SEC-001: Penyimpanan API key menggunakan secure storage

- OWASP: M1, M9.
- Sebelum: API key disimpan melalui `flutter_secure_storage`, tetapi namespace dan opsi migrasi Android belum dikunci eksplisit.
- Sesudah: `SecureAiKeyStore` memakai `AndroidOptions` dengan `storageNamespace: 'week5_secure'` dan `migrateWithBackup: false`.
- Bukti: konfigurasi pada `lib/ai/ai_service.dart`.
- Verifikasi: test unit tetap memastikan key store palsu dapat menyimpan/menghapus tanpa membuka penyimpanan nyata; build Android lulus.
- Status: diperbaiki.

## SEC-002: Backup dan cleartext Android

- OWASP: M5, M8, M9.
- Sebelum: manifest belum menonaktifkan backup atau cleartext secara eksplisit.
- Sesudah: manifest memiliki `allowBackup=false`, `usesCleartextTraffic=false`, dan network security config.
- Bukti: `AndroidManifest.xml` serta `res/xml/network_security_config.xml`.
- Status: diperbaiki.

## SEC-003: Konfigurasi API dan secret

- OWASP: M1, M8.
- Sebelum: base URL API hardcoded.
- Sesudah: endpoint dapat dioverride lewat `GEMINI_API_BASE_URL` atau `POSTS_API_BASE_URL` menggunakan `String.fromEnvironment`.
- Catatan: `dart-define` bukan tempat rahasia; API key tetap tidak disimpan sebagai secret build.
- Status: diperbaiki.

## SEC-004: Obfuscation dan simbol debug

- OWASP: M7.
- Sebelum: workflow membangun APK/AAB tanpa obfuscation.
- Sesudah: workflow menjalankan APK/AAB dengan `--obfuscate --split-debug-info`, dan menyimpan simbol sebagai artefak.
- Status: diperbaiki.

## SEC-005: Certificate pinning

- OWASP: M5.
- Keputusan: tidak mem-pin sertifikat Gemini atau JSONPlaceholder pada tahap ini.
- Alasan: aplikasi tidak mengendalikan rotasi sertifikat ketiga pihak dan pinning tanpa proses rotasi dapat memblokir pengguna saat sertifikat diperbarui.
- Kontrol: TLS tetap aktif, cleartext ditolak, dan network security config hanya mempercayai CA sistem.
- Status: risiko diterima sementara dengan rencana peninjauan saat domain backend milik sendiri tersedia.

## SEC-006: Log dan payload pribadi

- OWASP: M6, M9.
- Pemeriksaan: tidak ada `print`, `debugPrint`, atau developer logging pada alur API pada kode sumber.
- Penanganan Dio hanya mengembalikan pesan pengguna yang generic dan tidak mencetak API key atau payload.
- Status: dipertahankan.

## Verifikasi AI

Prompt review awal memetakan kode ke M1/M5/M6/M8/M9/M10. Hasil berikut diverifikasi manual:

- Diterima: secure storage perlu diperkeras dan manifest perlu menonaktifkan backup/cleartext.
- Ditolak: rekomendasi kriptografi buatan sendiri tidak diperlukan karena Flutter/Android menyediakan secure storage dan TLS.
- Ditolak: hardcoded API key tidak ditemukan; API key memang dikirim melalui header dan disimpan secure storage.
- Batasan: otorisasi server dan keamanan backend tidak dapat diuji dari repository klien.

## Hasil verifikasi lokal

- `flutter analyze`: lulus.
- `flutter test`: 25 unit/widget test lulus.
- APK release obfuscated berhasil dibangun pada `build/app/outputs/flutter-apk/app-release.apk`.
- AAB release obfuscated berhasil dibangun pada `build/app/outputs/bundle/release/app-release.aab`.
- Simbol split disimpan pada `build/symbols/apk` dan `build/symbols/appbundle`.
- Pemindaian manual tidak menemukan API key atau password nyata pada kode proyek target.

## Bukti GitHub Actions

- Workflow lulus pada [run 50637261232](https://github.com/YikeCahya/244107020146-mobile-course/actions/runs/50637261232).
- Commit: `ce6e6ec`.
- Artefak `android-builds` berhasil diunggah berisi APK/AAB dan simbol build.
