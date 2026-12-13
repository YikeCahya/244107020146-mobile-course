import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/search_notes.dart';
import 'package:week5_offline_notes/data/local/note.dart';

void main() {
  final notes = [
    Note(title: 'Belanja Mingguan', updatedAt: DateTime(2026, 10, 1)),
    Note(title: 'Belajar Flutter', updatedAt: DateTime(2026, 10, 2)),
  ];

  test('pencarian mengabaikan huruf besar dan kecil', () {
    expect(searchNotesByTitle(notes, 'BELANJA'), hasLength(1));
  });

  test('query kosong mengembalikan semua catatan', () {
    expect(searchNotesByTitle(notes, '   '), hasLength(2));
  });

  test('query tak cocok mengembalikan daftar kosong', () {
    expect(searchNotesByTitle(notes, 'zzz-tidak-ada'), isEmpty);
  });
}
