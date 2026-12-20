# Risk Register

| ID | Risiko | Dampak | Kemungkinan | Severity | Keputusan | Status |
|---|---|---|---:|---:|---|---|
| RR-001 | API key pengguna diekstraksi dari perangkat atau log | Penyalahgunaan akun/kuota | Sedang | Tinggi | Secure storage dan redaksi error; dorong pengguna rotasi jika perangkat kompromi | Diproses |
| RR-002 | Certificate pinning tidak tersedia | MITM berbasis sertifikat berbahaya terhadap pengguna perangkat kompromi | Rendah-Sedang | Sedang | Terima sementara; TLS dan cleartext rejection aktif | Terbuka |
| RR-003 | Catatan disimpan di SQLite tanpa enkripsi | Catatan dibaca pada backup atau perangkat terkompromi | Sedang | Sedang-Tinggi | Pertahankan untuk offline; tambah kebijakan enkripsi saat requirement dan key lifecycle tersedia | Terbuka |
| RR-004 | Build tanpa signing produksi | Artefak debug signing tidak boleh didistribusikan sebagai rilis publik | Tinggi | Tinggi | Aset tetap tanda-tangan debug dan dicatat sebagai tidak produksi | Diterima sementara |
| RR-005 | Backend tidak memvalidasi otorisasi objek | API eksternal mengabaikan atau salah menegakkan otorisasi | Tidak dapat dinilai | Tinggi | Terima sebagai batas klien; verifikasi backend diperlukan | Tergantung backend |
| RR-006 | Pemakaian Google service project belum dikonfigurasi | Crash/analytics tidak tersedia untuk lingkungan beta | Rendah | Rendah | Dokumentasi dan telemetry opt-in diterapkan | Terbuka |

## Keputusan menerima risiko

Paket pihak ketiga tidak dipin karena tidak memiliki kontrol rotasi sertifikat. Risiko dianggap diterima sementara untuk build tanpa signing produksi karena artefak dipakai untuk uji internal, bukan publik.
