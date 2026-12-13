# AI Assisted Development Log

## Prompt 5 slot

```text
Peran: senior Flutter developer
Konteks: project offline notes dengan feature-first structure, Riverpod,
SQLite/Dio, dan class Note yang sudah ada.
Tugas: tambah pencarian judul catatan dengan empty state.
Batas: jangan ubah repository/SQLite, jangan panggil database dari widget,
dan pertahankan satu use case murni.
Output: implementasi ringkas, 3 test sukses/gagal, dan langkah uji.
```

## Konteks yang ditempel

- `Note`: judul, isi, tanggal, dan flag dirty.
- `NotesPage`: memuat `_notes` lewat `NoteRepository`.
- `flutter_test` dan Riverpod tersedia.
- Tidak ada package search tambahan.

## Output awal yang diajukan

Usulan awal terdiri dari filter langsung di widget, pencarian
case-insensitive, serta text widget untuk empty state. Output tersebut
memenuhi kebutuhan UI tetapi masih mencampurkan aturan pencarian dengan
widget.

## Verifikasi dan keputusan

| Temuan/saran | Bukti | Keputusan |
|---|---|---|
| Gunakan `where` pada judul catatan | API Dart `Iterable.where` tersedia dan tidak membutuhkan package | Terima + refactor ke `core/search_notes.dart` |
| Filter harus case-insensitive | Test dengan query `BELANJA` membuktikan bug tanpa normalisasi | Terima |
| Empty state terpisah untuk list kosong dan no-result | Widget test membedakan kedua kondisi | Terima |
| Tambahkan package search baru | Tidak ada kebutuhan; mempersulit dependency | Tolak dengan alasan |
| Panggil SQLite di widget saat query berubah | Melanggar batas UI/repository dan memperlambat pencarian lokal | Tolak |
| Tambahkan pencarian di repository | Tidak salah, tetapi use case murni lebih mudah diuji tanpa database | Terima + sederhanakan |

## Bukti berhasil

- Unit test berhasil untuk query kosong, case-insensitive, dan no-result.
- Widget test berhasil untuk pencarian dan empty state.
- Static analysis dipakai untuk mengecek import lintas layer dan API.
- Uji manual HP:
  - [query cocok `selasa`](../screenshots/search-match.jpeg)
  - [query tak cocok `makan`](../screenshots/search-empty.jpeg)
  - [query kosong menampilkan semua catatan](../screenshots/search-all.jpeg)

## Refleksi

- Halusinasi yang diperiksa: saran package pencarian eksternal tidak
  diperlukan dan method search khusus belum tentu tersedia.
- Refactor inti: memindahkan filter ke `core/search_notes.dart` agar murni
  dan dapat diuji.
- Prompt paling membantu: batas `jangan panggil SQLite dari widget`.
- Keputusan paling sulit: memilih use case murni daripada
  meletakkan pencarian di repository.
