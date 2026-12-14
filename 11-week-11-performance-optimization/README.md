# Week 11 — Performance Optimization

Implementasi dilakukan pada aplikasi Week 5: [week5_offline_notes](../05-week-5-local-storage-offline-first/week5_offline_notes/).

## Optimasi

- Memuat catatan bertahap: 40 catatan per halaman, dengan satu baris lookahead.
- Debounce pencarian 250 ms agar perubahan teks tidak langsung memicu query.
- Membatasi rebuild input pencarian dan memperbarui jumlah catatan belum tersinkron hanya saat data berubah.
- Menangani kegagalan pemuatan halaman dengan opsi retry.

## Verifikasi

- `flutter analyze` — lulus.
- `flutter test` — 21 tes lulus.
- `flutter build apk --debug` — berhasil.
- Bukti profil dan daftar ada di [screenshots](screenshots/README.md); analisisnya di [laporan performa](docs/performance-report.md).

Grafik sebelum dan sesudah berasal dari sesi/kondisi berbeda. Angkanya tidak digunakan untuk mengklaim kenaikan FPS.
