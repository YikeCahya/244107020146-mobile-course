# AI Review vs Keputusan Final

## Prompt

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

## Verifikasi temuan

| Temuan AI | Bukti | Keputusan | Alasan |
|---|---|---|---|
| Judul kosong dari spasi lolos | `trim().isEmpty` pada helper lama dan dialog lama tidak memakai helper | Diterima | Unit test `null`/spasi dan widget test membuktikan edge case; dialog sekarang menampilkan error |
| UI lama diam saja saat judul invalid | Tombol Simpan langsung menutup dialog hanya jika judul tidak kosong, sehingga tidak ada feedback | Diterima | Tambah `errorText` dan `setState`; penyimpanan tidak dijalankan |
| Validasi harus dipindah ke repository | Repository tidak boleh memiliki aturan UI; helper sudah berada di `core` dan dipanggil presentation | Ditolak | Menambahkan aturan ke repository mencampur domain/infrastruktur dan sulit dipakai untuk feedback UI |
| Tambahkan batas panjang 100 karakter | Tidak ada batasan di requirement atau model data | Ditolak | Batas baru tanpa kebutuhan teknis akan mengubah perilaku tanpa bukti |
| Rapikan formatting dan import style | Terdapat `dart format` dan analyzer sebagai quality gate | Ditolak sebagai PR kode | Dijadikan otomatisasi CI, bukan edit manual berulang |
