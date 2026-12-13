# Review Checklist Week 8

## Git dan branching
- [ ] Branch kerja pendek berasal dari `develop`: `feat/notes-validation`
- [ ] Commit memakai format Conventional Commits
- [ ] PR membatasi satu fitur dan kurang dari 300 baris perubahan
- [ ] Issue ditutup otomatis oleh PR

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
- [ ] Feature-first dan dependency rule diperiksa
- [ ] Validasi judul diuji untuk `null`, spasi, dan judul valid
- [ ] Dialog menolak penyimpanan judul kosong
- [ ] Tidak ada dependency infrastructure pada helper validasi

## Peer review
- [ ] Minimal 2 temuan kebenaran
- [ ] 1 temuan arsitektur
- [ ] 1 temuan test
- [ ] 1 saran keterbacaan
- [ ] Request changes ditindaklanjuti sampai approve
