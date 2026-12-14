import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:week5_offline_notes/core/validate.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';

class FakeNoteRepository extends NoteRepository {
  FakeNoteRepository({this.items = const [], this.throwError = false})
    : super(openDb: () => throw UnimplementedError());

  final List<Note> items;
  final bool throwError;

  @override
  Future<List<Note>> fetchNotes() async {
    if (throwError) throw Exception('db locked (simulasi)');
    return items;
  }

  @override
  Future<int> countDirty() => Future.value(items.where((n) => n.dirty).length);
}

void main() {
  group('validateNoteTitle', () {
    test('menolak null, kosong, dan judul berisi spasi', () {
      expect(validateNoteTitle(null), 'Judul tidak boleh kosong');
      expect(validateNoteTitle(''), 'Judul tidak boleh kosong');
      expect(validateNoteTitle('   '), 'Judul tidak boleh kosong');
    });

    test('menerima judul yang memiliki karakter', () {
      expect(validateNoteTitle('Belajar Flutter'), isNull);
    });
  });

  test(
    'fetchNotesPage menolak limit dan offset tidak valid sebelum akses DB',
    () async {
      final repository = NoteRepository(
        openDb: () => throw StateError('Database tidak boleh dibuka'),
      );

      await expectLater(
        repository.fetchNotesPage(limit: 0, offset: 0),
        throwsArgumentError,
      );
      await expectLater(
        repository.fetchNotesPage(limit: 10, offset: -1),
        throwsArgumentError,
      );
    },
  );

  test('fromMap aman terhadap field yang hilang', () {
    final note = Note.fromMap({'title': 'Belanja'});
    expect(note.title, 'Belanja');
    expect(note.body, '');
    expect(note.dirty, isFalse);
  });

  test('flag dirty bertahan pada serialisasi', () {
    final note = Note(
      title: 'a',
      updatedAt: DateTime(2026, 9, 18),
      dirty: true,
    );
    final restored = Note.fromMap(note.toMap());
    expect(restored.dirty, isTrue);
  });

  test('provider sukses dengan repository palsu', () async {
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(
          FakeNoteRepository(
            items: [Note(title: 'Tes', updatedAt: DateTime.now())],
          ),
        ),
      ],
    );
    final subscription = container.listen(notesProvider, (_, _) {});
    addTearDown(container.dispose);
    addTearDown(subscription.close);
    final notes = await container.read(notesProvider.future);
    expect(notes.length, 1);
    expect(notes.first.title, 'Tes');
  });

  test('provider error dengan repository palsu', () async {
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(
          FakeNoteRepository(throwError: true),
        ),
      ],
    );
    final subscription = container.listen(notesProvider, (_, _) {});
    addTearDown(container.dispose);
    addTearDown(subscription.close);
    await expectLater(
      container.read(notesProvider.future),
      throwsA(isA<Exception>()),
    );
  });
}
