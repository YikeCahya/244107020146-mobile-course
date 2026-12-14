# Testing dan Quality Assurance

Pengujian berfokus pada fitur catatan di [aplikasi Week 5](../05-week-5-local-storage-offline-first/week5_offline_notes/).

## Skenario

| Jenis | Skenario |
|---|---|
| Unit | Judul valid diterima; nilai `null`, kosong, dan hanya spasi ditolak. |
| Unit | `fetchNotesPage` menolak `limit` nol dan `offset` negatif sebelum membuka database. |
| Unit | Fake repository menguji data sukses dan error tanpa jaringan atau database nyata. |
| Widget | Input judul tidak valid tidak disimpan; daftar sukses ditampilkan; kegagalan memuat catatan ditampilkan sebagai error. |
| Integrasi | Catatan baru dibuat melalui UI dan diverifikasi tersimpan pada SQLite lokal sementara. |

Pengujian integrasi memakai database unik dan fake untuk layanan post serta AI, sehingga tidak menyentuh data pengguna atau memerlukan jaringan.

## Perintah

Jalankan dari folder aplikasi:

```powershell
cd 05-week-5-local-storage-offline-first\week5_offline_notes
flutter test
flutter test --coverage
flutter analyze
flutter test integration_test\app_test.dart -d <device_id>
```

## Hasil

- `flutter test` — 23 unit/widget test lulus.
- `flutter test --coverage` — 23 test lulus; line coverage 404/633 (63,8%). Angka ini petunjuk area yang perlu ditinjau, bukan target kualitas.
- `flutter analyze` — tidak ada masalah.
- `flutter test integration_test\app_test.dart -d 4726827000003343` — 1 integration test lulus pada Infinix X6840, Android 16.

Tidak ada kegagalan tes yang belum terselesaikan. Integration test memakai database sementara khusus, lalu menghapusnya saat teardown.
