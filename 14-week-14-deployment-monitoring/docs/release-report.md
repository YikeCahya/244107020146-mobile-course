# Kandidat Rilis dan Monitoring

## Kandidat beta

- Versi aplikasi: `1.2.0`
- Build number: `3`
- Branch pekerjaan: `feat/week14-deployment-monitoring`
- Artefak: AAB release dibangun secara lokal pada commit kandidat; distribusi publik tidak dilakukan.
- Signing: masih memakai konfigurasi signing debug yang disediakan Flutter. Bukan rilis Play Store produksi.

## Pemeriksaan

Catatan hasil sebelum rilis:

- `dart format --output=none --set-exit-if-changed lib test integration_test`
- `flutter analyze`
- `flutter test --coverage` — 25 unit/widget test lulus.
- `flutter build appbundle --release`
- AAB berhasil dibuat pada `build/app/outputs/bundle/release/app-release.aab`.
- Integration test pada perangkat Android tersedia pada pekerjaan Week 12.

Jalankan pemeriksaan yang sama pada commit kandidat sebelum distribusi dan tautkan hasil CI pada catatan rilis.

## Hasil GitHub Actions

- Workflow berhasil pada [run 50630961316](https://github.com/YikeCahya/244107020146-mobile-course/actions/runs/50630961316).
- Commit run: `3b0023d`.
- Artefak `android-builds` berisi APK dan AAB dari pipeline.

## Distribusi

Internal testing Google Play dan Firebase App Distribution tidak dapat dijalankan karena proyek Firebase serta akses Play Console tidak tersedia di workspace. Sebagai alternatif terdokumentasi, artefak build dapat disimpan sebagai artefak GitHub Actions dan dibagikan privat kepada tester setelah peninjauan manual.

Pengujian beta di perangkat tidak dilakukan sebagai bukti distribusi resmi pada tugas ini.

## Telemetry

Implementasi menyediakan:

- inisialisasi Firebase hanya lewat `BETA_TELEMETRY_ENABLED=true`;
- penanganan Flutter fatal error dan platform error melalui Crashlytics;
- satu fungsi pengujian error non-fatal;
- event non-sensitif `note_created` dan `notes_synced`.

Tidak ada `google-services.json` atau konfigurasi Firebase project milik aplikasi ini di repository. Karena itu dashboard Crashlytics/Analytics dan bukti penerimaan event belum tersedia dan tidak diklaim sebagai hasil yang benar-benar diverifikasi.

## Temuan dan keputusan

Keputusan saat ini: **tahan perluasan distribusi beta**. Kandidat perlu pengujian internal hanya setelah:

1. Firebase project dan aplikasi Android dibuat dengan package name yang sesuai.
2. Konfigurasi FlutterFire ditambahkan secara aman.
3. Build kandidat ditandatangani untuk rilis.
4. Build dipasang pada Internal testing atau Firebase App Distribution.
5. Error uji dan event Analytics diverifikasi pada dashboard.

## Monitoring dan triage

Bandingkan crash-free users/sessions, issue baru, jumlah pengguna terdampak, versi, perangkat, dan OS. Jangan menyimpulkan akar masalah hanya dari dashboard; cocokkan stack trace dengan reproduksi dan test.

Jika crash berdampak pada alur utama, tahan perluasan distribusi, catat versi terdampak, dan tindaklanjuti dengan commit perbaikan dan versi baru.

## Penggunaan AI

AI tidak dipakai untuk menghasilkan dashboard atau laporan telemetri palsu. Sebelum analisis log, keluarkan token, API key, email, identifier pengguna, URL privat, dan isi catatan. Saran AI harus diverifikasi melalui stack trace, test, dan reproduksi pada perangkat.
