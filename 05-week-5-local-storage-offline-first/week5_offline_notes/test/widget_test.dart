import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/models/post.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';
import 'package:week5_offline_notes/data/sync.dart';
import 'package:week5_offline_notes/main.dart';

void main() {
  testWidgets('keeps cached posts visible when refresh fails', (tester) async {
    await tester.pumpWidget(
      MyApp(
        noteRepository: _FakeNoteRepository(),
        syncService: _OfflineSyncService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Posts'));
    await tester.pumpAndSettle();

    expect(find.text('Post tersimpan offline'), findsOneWidget);
    expect(
      find.text(
        'Tidak dapat memperbarui. Menampilkan post yang tersimpan di perangkat.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('DioException'), findsNothing);
  });

  testWidgets('menolak catatan dengan judul kosong', (tester) async {
    final repository = _FakeNoteRepository();
    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      '   ',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Judul tidak boleh kosong'), findsOneWidget);
    expect(repository.savedTitle, isNull);
  });

  testWidgets('menampilkan error saat daftar catatan gagal dimuat', (
    tester,
  ) async {
    final repository = _FakeNoteRepository()
      ..pageError = Exception('database tidak tersedia');

    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Catatan gagal dimuat:'), findsOneWidget);
    expect(find.textContaining('database tidak tersedia'), findsOneWidget);
  });

  testWidgets('mencari judul dan menampilkan empty state', (tester) async {
    final repository = _FakeNoteRepository()
      ..notes = [
        Note(title: 'Belanja Mingguan', updatedAt: DateTime.now()),
        Note(title: 'Belajar Flutter', updatedAt: DateTime.now()),
      ];

    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('note-search-field')),
      'belanja',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Mingguan'), findsOneWidget);
    expect(find.text('Belajar Flutter'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('note-search-field')),
      'tidak ada',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
  });

  testWidgets('shows a simple notes page', (tester) async {
    final repository = _FakeNoteRepository();
    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catatan'), findsOneWidget);
    expect(find.text('Posts'), findsOneWidget);
    expect(
      find.text('Belum ada catatan. Tekan + untuk menambah.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.first, 'Belajar Flutter');
    await tester.enterText(dialogFields.last, 'Catatan offline');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belajar Flutter'), findsOneWidget);
    expect(find.text('Catatan offline'), findsOneWidget);
    expect(find.text('Belum tersinkron'), findsOneWidget);
    expect(repository.savedTitle, 'Belajar Flutter');

    await tester.tap(find.text('Posts'));
    await tester.pumpAndSettle();
    expect(find.text('Post tersimpan offline'), findsOneWidget);
  });

  testWidgets('opens note detail using its local repository ID', (
    tester,
  ) async {
    final repository = _FakeNoteRepository()
      ..notes = [
        Note(
          id: 12,
          title: 'Catatan lokal',
          body: 'Isi dari repository',
          updatedAt: DateTime.now(),
          dirty: false,
        ),
      ];
    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Catatan lokal'));
    await tester.pumpAndSettle();

    expect(repository.requestedNoteId, 12);
    expect(find.text('Detail catatan'), findsOneWidget);
    expect(find.text('Isi dari repository'), findsOneWidget);
  });

  testWidgets('loads notes in pages and debounces search queries', (
    tester,
  ) async {
    final repository = _FakeNoteRepository()
      ..notes = List.generate(
        45,
        (index) => Note(
          id: index + 1,
          title: 'Catatan $index',
          updatedAt: DateTime(2026, 10, 1).add(Duration(minutes: index)),
        ),
      );

    await tester.pumpWidget(
      MyApp(noteRepository: repository, syncService: _FakeSyncService()),
    );
    await tester.pumpAndSettle();

    expect(repository.pageOffsets, [0]);
    await tester.drag(
      find.byKey(const Key('notes-list')),
      const Offset(0, -10000),
    );
    await tester.pumpAndSettle();

    expect(repository.pageOffsets, [0, 40]);
    await tester.drag(
      find.byKey(const Key('notes-list')),
      const Offset(0, -10000),
    );
    await tester.pumpAndSettle();
    expect(find.text('Catatan 44'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('note-search-field')),
      'catatan 4',
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(repository.pageOffsets, [0, 40]);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(repository.pageOffsets, [0, 40, 0]);
    expect(find.text('Catatan 4'), findsOneWidget);
    expect(find.text('Catatan 40'), findsOneWidget);
  });
}

class _FakeSyncService extends SyncService {
  @override
  Future<List<Post>> readCachedPosts() async => [
    const Post(id: 1, title: 'Post tersimpan offline', body: 'Isi post'),
  ];

  @override
  Future<List<Post>> refreshPosts() async => [
    const Post(id: 1, title: 'Post tersimpan offline', body: 'Isi post'),
  ];

  @override
  Future<int> syncNotes() async => 0;
}

class _OfflineSyncService extends _FakeSyncService {
  @override
  Future<List<Post>> readCachedPosts() async => [
    const Post(id: 1, title: 'Post tersimpan offline', body: 'Isi post'),
  ];

  @override
  Future<List<Post>> refreshPosts() async {
    throw Exception('DioException [connection error]');
  }
}

class _FakeNoteRepository extends NoteRepository {
  List<Note> notes = [];
  final List<int> pageOffsets = [];
  String? savedTitle;
  int? requestedNoteId;
  Object? pageError;

  @override
  Future<List<Note>> fetchNotes() async => notes;

  @override
  Future<List<Note>> fetchNotesPage({
    required int limit,
    required int offset,
    String query = '',
  }) async {
    pageOffsets.add(offset);
    if (pageError != null) throw pageError!;
    final normalizedQuery = query.trim().toLowerCase();
    final matchingNotes = notes.where(
      (note) => note.title.toLowerCase().contains(normalizedQuery),
    );
    return matchingNotes.skip(offset).take(limit).toList();
  }

  @override
  Future<int> countDirty() async => notes.where((note) => note.dirty).length;

  @override
  Future<Note?> fetchNoteById(int id) async {
    requestedNoteId = id;
    for (final note in notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  @override
  Future<Note> addNote({required String title, String body = ''}) async {
    savedTitle = title;
    final note = Note(
      id: 1,
      title: title,
      body: body,
      updatedAt: DateTime.now(),
      dirty: true,
    );
    notes = [note];
    return note;
  }
}
