# Week 8: Mid Project Review & Code Review

## Status
Minggu tengah semester difokuskan pada kualitas kolaborasi dan kesiapan
rilis. Scope diterapkan pada aplikasi offline-first `week5_offline_notes`,
bukan membuat proyek baru.

## Fitur utama
- Penyimpanan catatan lokal dengan SQLite
- Mode offline-first dan cache post
- Validasi judul catatan kosong/spasi
- Unit test dan widget test
- CI Flutter untuk format, analyze, dan test

## Stack
Flutter, Dart, Riverpod, SQLite, Dio, GitHub Actions

## Struktur
- `docs/review-checklist.md`
- `docs/ai-review-vs-keputusan.md`
- `screenshots/`

## Cara menjalankan
```powershell
Set-Location 05-week-5-local-storage-offline-first/week5_offline_notes
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

## Quality evidence
| Pemeriksaan | Status |
|---|---|
| `dart format --set-exit-if-changed` pada file berubah | Lolos |
| `flutter analyze` | Lolos, 0 issues |
| `flutter test` | Lolos, 10 tests |

## Bukti manual
Ambil screenshot dari dialog validasi saat judul berisi spasi. Simpan sebagai
`screenshots/notes-validation.png`, lalu lampirkan pada PR.

## Peta kolaborasi
- Branch: `feat/notes-validation`
- PR: satu fitur validasi judul catatan
- Target: `develop`
- Issue: ditutup dengan `Closes #<nomor-issue>`
- Review: simulasi mandiri untuk tes, arsitektur, edge case, dan keterbacaan
- Status review: belum ada peer review nyata; reviewer sejawat belum tersedia
