# CI/CD dan Otomatisasi

Pipeline GitHub Actions berada di [.github/workflows/ci.yml](../.github/workflows/ci.yml).

## Workflow

Workflow dijalankan untuk pull request ke `develop`/`main`, push ke `develop`, `main`, atau branch Week 13, serta lewat `workflow_dispatch`.

Flutter CI dipatok ke versi `3.47.2` agar hasil format, analisis, test, dan build tidak berubah saat channel stable diperbarui.

Pipeline melakukan:

1. Setup Flutter dengan cache.
2. `flutter pub get`.
3. Pemeriksaan format dengan `dart format`.
4. Analisis dengan `flutter analyze --fatal-infos`.
5. Semua unit dan widget test dengan cakupan.
6. Build APK release.
7. Build AAB release.
8. Penyimpanan `app-release.apk` dan `app-release.aab` sebagai artefak workflow.

## Versioning

Versi aplikasi dinaikkan menjadi `1.1.0+2`:

- `1` pada versi minor menandakan penambahan infrastruktur pengujian/CI yang kompatibel.
- `1.0.0` menjadi `1.1.0` untuk pengembangan fitur kompatibel.
- Build number `1` menjadi `2`.

## Keamanan dan rilis

Workflow tidak menggunakan secret. APK/AAB saat ini memakai signing debug yang dikonfigurasi project Flutter; artefak bukan rilis produksi bertanda tangan. Untuk rilis Play Store, keystore produksi harus disimpan sebagai GitHub Secret dan dipakai hanya pada workflow rilis yang dibatasi.

## Hasil pemeriksaan lokal

- Format: 23 file diperiksa, tidak ada perubahan tersisa.
- Analisis: `flutter analyze` lulus; pipeline tidak memaksa info deprecation menjadi kegagalan.
- Unit/widget test: 23 test lulus.
- Build: APK release dan AAB release berhasil dibuat.

## Hasil GitHub Actions

- Run berhasil: [Flutter CI run 50623955996](https://github.com/YikeCahya/244107020146-mobile-course/actions/runs/50623955996)
- Commit: `6c8550d`
- Artefak: `android-builds` berisi `app-release.apk` dan `app-release.aab`, berlaku 7 hari.
