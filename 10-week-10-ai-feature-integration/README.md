# Week 10: AI Feature Integration

## Fitur
Tab **AI Chat** pada aplikasi catatan: streaming jawaban Gemini, system prompt
Bahasa Indonesia, loading state, pengaturan API key, dan fallback error.

## Menjalankan
1. Buka aplikasi Week 5-9.
2. Pilih tab **AI Chat**, lalu ikon kunci.
3. Buat key Gemini sendiri di [Google AI Studio](https://aistudio.google.com/apikey)
   dan simpan melalui dialog aplikasi. Jangan tempel key ke source atau chat.
4. Kirim pertanyaan. Key dapat dihapus kembali melalui dialog yang sama.

```powershell
Set-Location 05-week-5-local-storage-offline-first/week5_offline_notes
flutter pub get
flutter run
```

## Quality gate
```powershell
dart format --set-exit-if-changed lib/ai/ai_service.dart lib/pages/ai_chat_page.dart lib/main.dart test/ai_service_test.dart test/ai_chat_widget_test.dart
flutter analyze
flutter test test/ai_service_test.dart
flutter test test/ai_chat_widget_test.dart
flutter test
```

Status verifikasi: `flutter analyze` tanpa isu; seluruh 20 tes lulus; build
APK debug berhasil. Respons Gemini live sudah diuji pada perangkat, buktinya
ada di `screenshots/AI Chat.jpg`. Fallback saat key tidak tersedia juga sudah
diuji pada perangkat; buktinya ada di `screenshots/AI Chat fallback.png`.

## Risiko dan mitigasi

| Risiko | Mitigasi |
|---|---|
| API key bocor | Input runtime + secure storage; jangan commit key. Untuk produksi gunakan backend proxy karena key di client tetap bisa diekstrak |
| Data pribadi terkirim | UI memberi peringatan; isi catatan tidak dikirim otomatis |
| Biaya/request melonjak | Batas input 1.000 karakter dan output 256 token; wajib pantau provider quota/budget |
| API offline/error | Pesan fallback dan catatan offline tetap berfungsi |
| Respons tidak akurat | Anggap jawaban sebagai saran AI, periksa sebelum digunakan |

## Isi folder
- `lib/README.md`: lokasi source fitur yang terintegrasi pada aplikasi Week 5-9
- `docs/ai-log.md`: prompt, keputusan desain, risiko, dan status verifikasi
- `screenshots/AI Chat.jpg`: bukti chat dengan respons Gemini live
- `screenshots/AI Chat fallback.png`: bukti fallback saat API key tidak tersedia
- `screenshots/README.md`: daftar bukti screenshot

## Batas prototipe
Key disimpan dengan secure storage dan tidak ada hard-coded secret. Namun
aplikasi mobile memanggil provider secara langsung sehingga key runtime tetap
berpotensi diekstrak. Jangan gunakan key produksi atau data sensitif.
