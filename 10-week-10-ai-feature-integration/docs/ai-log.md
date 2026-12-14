# Week 10 AI Feature Log

## Fitur

Chat asisten AI pada aplikasi catatan offline, memakai Gemini streaming.
Pertanyaan pengguna dan riwayat percakapan dikirim ke provider untuk membuat
jawaban; percakapan tidak disimpan lokal.

## Prompt

**System prompt**

```text
Kamu asisten catatan yang ramah. Jawab dalam Bahasa Indonesia, ringkas,
maksimal tiga kalimat. Jangan meminta atau mengungkap data pribadi.
```

**Contoh user prompt**

```text
Bantu saya membuat judul catatan yang jelas untuk rencana belajar Flutter.
```

**Batas aplikasi:** pertanyaan maksimal 1.000 karakter; output maksimal 256
token; jangan masukkan isi catatan otomatis atau data pribadi ke prompt.

## Rancangan awal dan keputusan

| Usulan awal | Verifikasi/risiko | Keputusan |
|---|---|---|
| Menaruh API key pada konstanta aplikasi | Key dapat terambil dari source atau binary | Ditolak; key dimasukkan pengguna dan disimpan dengan secure storage |
| Mengirim key sebagai query string | Bisa muncul di URL/log jaringan | Ditolak; key dikirim lewat header `x-goog-api-key` |
| Memanggil API langsung dari widget | UI akan terikat ke provider dan sulit diuji | Ditolak; UI memakai `AiService` dan interface generator |
| Mengirim satu pertanyaan tanpa konteks percakapan | Chat lanjutan kehilangan konteks | Ditolak; service mengirim riwayat turn chat |
| Memproses stream Gemini dan memperbarui bubble | Cocok dengan UX chat dan bisa diuji via fake stream | Diterima |
| Mencatat isi percakapan di log lokal | Berisiko menyimpan data sensitif | Ditolak |

## Output AI aktual

Uji manual pada perangkat menghasilkan respons live Gemini untuk prompt
`harus ngapain aku?`:

> Tarik napas dalam-dalam dan tentukan satu prioritas utama untuk dikerjakan
> hari ini. Tuliskan dalam daftar catatan agar pikiranmu lebih tenang dan fokus.
> Butuh bantuan merinci tugasmu?

Bukti ada di `screenshots/AI Chat.jpg`. Screenshot tidak menampilkan API key.

## Provider dan API

- Model default: `gemini-3.5-flash-lite`.
- Endpoint: `POST ...:streamGenerateContent?alt=sse`.
- Kredensial ada pada header, bukan URL.
- Referensi:
  - [Gemini streaming API](https://ai.google.dev/api/generate-content/stream-generate-content)
  - [Gemini models](https://ai.google.dev/gemini-api/docs/models)
  - [Gemini API key guidance](https://ai.google.dev/gemini-api/docs/api-key)

## Privasi, keamanan, dan biaya

- Tidak ada key di source, README, test fixture, atau commit.
- Secure storage melindungi key tersimpan pada perangkat, tetapi tidak dapat
  membuat secret di aplikasi client sepenuhnya kebal dari reverse engineering.
  Ini prototipe pembelajaran; gunakan backend proxy untuk aplikasi produksi.
- UI mengingatkan pengguna agar tidak mengirim data pribadi. Isi catatan tidak
  disisipkan otomatis.
- Riwayat chat hanya berada di memori selama halaman terbuka.
- Panjang input dan output dibatasi. Tetapkan quota/budget pada provider;
  batas client saja bukan proteksi biaya yang kuat.
- Error jaringan/API memberi pesan fallback; fitur catatan offline tetap bisa
  dipakai.

## Bukti verifikasi

- Uji manual pada perangkat: respons live Gemini tampil di tab AI Chat;
  screenshot disimpan di `screenshots/AI Chat.jpg`.
- Uji fallback pada perangkat tanpa menghapus key pengguna; screenshot
  disimpan di `screenshots/AI Chat fallback.png`.
- Unit test: key wajib, trim key, input kosong/panjang, prompt dan streaming.
- Widget test: fallback tanpa key dan render respons bertahap.
- `flutter analyze`: tidak ada isu.
- `flutter test`: seluruh 20 tes lulus.
- `flutter build apk --debug`: berhasil.
