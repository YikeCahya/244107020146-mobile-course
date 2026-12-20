# Threat Model

## Aset kritis

1. API key Gemini yang memberi akses ke akun/kuota pengguna.
2. Catatan dan riwayat chat yang dapat berisi data pribadi.
3. Build Android, proses rilis, dan kepercayaan pengguna terhadap aplikasi.

## Ancaman dan jalur serangan

| Ancaman | Jalur | Dampak awal | Kemungkinan |
|---|---|---|---|
| Ekstraksi API key atau sesi | Binary, log, backup, perangkat root | Penyalahgunaan kuota atau akses akun | Sedang |
| Request HTTPS yang disadap/diarahkan | Jaringan publik, proxy palsu | Kebocoran pertanyaan dan respons | Rendah-Sedang |
| Data catatan terbaca melalui backup | Backup Android atau akses fisik | Kebocoran catatan | Sedang |
| Modifikasi atau pembongkaran rilis | Binary release yang tidak obfuscated | Penyalahgunaan fitur/API atau reverse engineering | Sedang |
| Secret tercatat atau dicommit | Git, CI log, konfigurasi lokal | Rotasi panjang, penyalahgunaan kredensial | Rendah |

## Kontrol

- Secure storage untuk API key.
- TLS, penolakan cleartext, dan network security config.
- Minimisasi logging serta penyimpanan catatan lokal tanpa credential.
- Backup aplikasi dinonaktifkan.
- Obfuscation release dan pemisahan simbol.
- `.gitignore` untuk signing material dan konfigurasi rahasia.

Otorisasi server tidak dapat diwujudkan sepenuhnya karena API eksternal dan backend belum tersedia dalam proyek. Risiko tersebut tetap dicatat sebagai risiko sisa.
