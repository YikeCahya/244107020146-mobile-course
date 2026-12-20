# Deployment dan Monitoring

Implementasi dan bukti Week 14 berada pada aplikasi [week5_offline_notes](../05-week-5-local-storage-offline-first/week5_offline_notes/) dan laporan rilis di [docs/release-report.md](docs/release-report.md).

## Isi

- Versi kandidat beta `1.2.0+3`.
- Hook Firebase Core, Crashlytics, dan Analytics yang dinonaktifkan sampai konfigurasi beta diberikan.
- Event non-sensitif untuk pencatatan dan sinkronisasi.
- Pencatatan error non-fatal untuk verifikasi Crashlytics.
- Dokumen keputusan rilis yang tidak mengarang akses atau dashboard yang belum tersedia.

## Hasil lokal

- Format, analisis, dan 25 unit/widget test lulus.
- AAB release `1.2.0+3` berhasil dibuat.
- Telemetry dinonaktifkan pada build normal; Firebase dashboard belum dikonfigurasi atau diverifikasi.
