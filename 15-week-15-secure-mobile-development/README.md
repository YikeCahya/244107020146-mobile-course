# Secure Mobile Development

Ruang lingkup adalah aplikasi catatan Week 5 beserta API AI, cache post, penyimpanan lokal, dan proses rilis Android.

## Ringkasan hardening

- API key Gemini disimpan dengan `flutter_secure_storage` memakai namespace isolated dan algoritma Android AES-GCM/RSA OAEP bawaan paket.
- Konfigurasi base URL dipisahkan lewat `--dart-define`; secret tidak ditambahkan ke source atau pipeline.
- Android menolak cleartext, menonaktifkan backup aplikasi, dan memakai network security config yang hanya percaya CA sistem.
- Build CI menghasilkan APK/AAB dengan obfuscation dan menyimpan simbol terpisah sebagai artefak.
- Respons layanan catch tanpa mencetak API key, payload, atau detail Dio ke log aplikasi.

Dokumentasi detail:

- [Threat model](docs/threat-model.md)
- [Security review](docs/security-review.md)
- [Risk register](docs/risk-register.md)

## Hasil verifikasi

- `flutter analyze`: lulus.
- `flutter test`: 25 unit/widget test lulus.
- Release APK/AAB: build obfuscated berhasil.
- Build berhasil memakai `--obfuscate --split-debug-info`.
- API key tidak ditemukan di Git atau log aplikasi.
