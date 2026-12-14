# Laporan Performa Week 11

## Lingkup

Optimasi diterapkan pada aplikasi Week 5 di perangkat Android Infinix X6840 (Android 16). Dataset sintetis digunakan untuk profiling agar catatan dan API key pribadi tidak berubah.

## Perubahan dan dampak yang dapat diverifikasi

| Area | Perubahan | Hasil yang dapat diverifikasi |
|---|---|---|
| Pemuatan daftar | Query memakai `LIMIT` dan `OFFSET`; UI memuat 40 catatan dan satu baris lookahead. | Request awal dibatasi maksimal 41 baris, bukan seluruh 10.000 catatan uji. |
| Pencarian | Debounce 250 ms dan escaping wildcard SQL. | Query baru berjalan setelah pengguna berhenti mengetik; `%` dan `_` dicari sebagai karakter biasa. |
| Rendering/status | Input pencarian memakai `ValueListenableBuilder`; jumlah catatan belum tersinkron dihitung saat data berubah. | Perubahan teks tidak membangun ulang seluruh halaman atau menghitung ulang status sinkronisasi. |

## Profiling

Screenshot DevTools tersedia di [before-profile.png](../screenshots/before-profile.png) dan [after-profile.png](../screenshots/after-profile.png). Grafik yang tertangkap menunjukkan sekitar 59 FPS sebelum dan 56 FPS sesudah. Sesi, dataset, dan aktivitas tidak identik, sehingga angka tersebut bukan perbandingan terkontrol dan tidak membuktikan peningkatan FPS. Tidak ada heap snapshot atau angka memori sebelum/sesudah yang dapat dibandingkan.

Daftar hasil setelah paging/pencarian dapat dilihat di [after-list.png](../screenshots/after-list.png).

## Kesimpulan dan tindak lanjut

Perubahan membatasi jumlah baris yang dibaca pada pemuatan awal dan mengurangi query pencarian yang berulang. Pengujian kode lulus, tetapi bukti yang ada belum cukup untuk menyimpulkan peningkatan FPS atau penggunaan memori. Untuk angka perbandingan, jalankan skenario input dan scroll yang sama pada build profile sebelum dan sesudah, lalu catat frame timing serta heap pada kondisi yang sama.
