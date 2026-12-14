import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:week5_offline_notes/ai/ai_service.dart';
import 'package:week5_offline_notes/data/models/post.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';
import 'package:week5_offline_notes/data/sync.dart';
import 'package:week5_offline_notes/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menyimpan catatan ke database lokal', (
    tester,
  ) async {
    final databasePath = p.join(
      await getDatabasesPath(),
      'qa_integration_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    final database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL DEFAULT '',
            updated_at TEXT NOT NULL,
            dirty INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    addTearDown(() async {
      await database.close();
      await deleteDatabase(databasePath);
    });

    await tester.pumpWidget(
      MyApp(
        noteRepository: NoteRepository(openDb: () async => database),
        syncService: _FakeSyncService(),
        aiService: AiService(
          keyStore: _FakeKeyStore(),
          generator: _FakeGenerator(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = 'QA catatan ${DateTime.now().microsecondsSinceEpoch}';
    const body = 'Tersimpan di SQLite lokal';
    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, title);
    await tester.enterText(fields.last, body);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
    expect(find.text(body), findsOneWidget);
    expect(await database.query('notes'), hasLength(1));
  });
}

class _FakeSyncService extends SyncService {
  @override
  Future<List<Post>> readCachedPosts() async => const [];

  @override
  Future<List<Post>> refreshPosts() async => const [];

  @override
  Future<int> syncNotes() async => 0;
}

class _FakeKeyStore implements AiKeyStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> delete() async {}
}

class _FakeGenerator implements AiTextGenerator {
  @override
  Stream<String> generate({
    required String apiKey,
    required String systemPrompt,
    required List<AiChatTurn> history,
    required String question,
  }) async* {}
}
