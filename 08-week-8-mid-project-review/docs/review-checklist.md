# Review Checklist Week 8

## Git dan branching
- [x] Branch kerja pendek berasal dari `develop`: `feat/notes-validation`
- [x] Commit memakai format Conventional Commits
- [x] PR membatasi satu fitur dan kurang dari 300 baris perubahan
- [ ] Issue ditutup otomatis oleh PR (akan divalidasi setelah PR dibuat)

## Git history audit
Isi hasil audit dari `git log --oneline -15`, `git branch -a`, dan `git status`.

| Sebelum | Sesudah |
|---|---|
| `fix bug` | `fix(notes): cegah simpan catatan berjudul kosong + test` |
| `update` | `docs(notes): tambahkan cara uji validasi judul` |
| `final fix beneran` | `fix(notes): reset pesan error setelah judul diperbaiki` |

## Quality gate
- [x] `dart format --set-exit-if-changed` pada file berubah
- [x] `flutter analyze` — 0 issues
- [x] `flutter test` — 10 tests passed
- [x] CI tersedia di `.github/workflows/ci.yml`

## Arsitektur dan testing
- [x] Feature-first dan dependency rule diperiksa
- [x] Validasi judul diuji untuk `null`, spasi, dan judul valid
- [x] Dialog menolak penyimpanan judul kosong
- [x] Tidak ada dependency infrastructure pada helper validasi

## Peer review
- [x] Simulasi 2 temuan kebenaran: test batas judul null/spasi dan feedback error UI
- [x] Simulasi 1 temuan arsitektur: helper tetap di `core`, bukan repository
- [x] Simulasi 1 temuan test: test unit dan widget mencakup judul invalid
- [x] Simulasi 1 saran keterbacaan: pisahkan pemanggilan validasi dan penyimpanan
- [ ] Approval sejawat nyata

## Simulasi review mandiri

1. **Observasi:** dialog lama hanya menutup saat judul non-empty.
   **Dampak:** pengguna tidak mendapat feedback untuk judul kosong/spasi.
   **Usulan:** panggil `validateNoteTitle` dan tampilkan `errorText`.
   **Keputusan:** diterima dan diterapkan.

2. **Observasi:** helper validasi dapat dipanggil tanpa widget.
   **Dampak:** aturan dapat diuji cepat sebagai unit test.
   **Usulan:** pertahankan helper di `core`.
   **Keputusan:** diterima dan diterapkan.

3. **Observasi:** test lama belum menguji nilai ruang putih.
   **Dampak:** edge case judul spasi dapat lolos apabila validasi memakai `isNotEmpty`.
   **Usulan:** tambah test unit dan widget untuk spasi.
   **Keputusan:** diterima dan diterapkan.

Keputusan final: **Approve sebagai simulasi mandiri**. Ini belum merupakan
review sejawat nyata dan harus dinyatakan demikian pada dokumentasi PR.
