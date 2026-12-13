# Week 9: AI-Assisted Development

## Fitur
Pencarian judul catatan pada `week5_offline_notes` beserta empty state.
Pencarian tidak case-sensitive dan tetap berjalan tanpa panggilan database
tambahan.

## Stack
Flutter, Dart, SQLite, Dio, Riverpod

## Struktur
- `docs/ai-log.md`: prompt, output awal, verifikasi, keputusan AI
- `screenshots/`: bukti pencarian dan empty state

## Cara menjalankan
```powershell
Set-Location 05-week-5-local-storage-offline-first/week5_offline_notes
flutter pub get
flutter run
```

## Quality gate
```powershell
dart format --set-exit-if-changed lib/core/search_notes.dart lib/main.dart test/search_filter_test.dart test/widget_test.dart
flutter analyze
flutter test test/search_filter_test.dart
flutter test test/widget_test.dart
flutter test
```

## Bukti status
Isi status hasil aktual setelah verifikasi selesai:

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Lolos, 0 issues |
| Unit search test | 3 test lulus |
| Widget search test | 5 test lulus |
| Full `flutter test` | 14 test lulus |
| Query cocok: `selasa` | [Screenshot](screenshots/search-match.jpeg) |
| Query tak cocok: `makan` | [Screenshot](screenshots/search-empty.jpeg) |
| Query kosong | [Screenshot](screenshots/search-all.jpeg) |
