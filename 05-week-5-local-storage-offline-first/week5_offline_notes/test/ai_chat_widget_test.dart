import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/ai/ai_service.dart';
import 'package:week5_offline_notes/pages/ai_chat_page.dart';

void main() {
  testWidgets('shows an actionable fallback when the API key is missing', (
    tester,
  ) async {
    final service = AiService(
      keyStore: _FakeKeyStore(),
      generator: _FakeGenerator(),
    );
    await tester.pumpWidget(MaterialApp(home: AiChatPage(aiService: service)));

    await tester.enterText(
      find.byKey(const Key('ai-question-field')),
      'Bantu ringkas catatan',
    );
    await tester.tap(find.byKey(const Key('ai-send-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Atur API key terlebih dahulu melalui pengaturan chat.'),
      findsOneWidget,
    );
    expect(find.text('Bantu ringkas catatan'), findsOneWidget);
  });

  testWidgets('renders streamed response chunks in the chat', (tester) async {
    final service = AiService(
      keyStore: _FakeKeyStore()..key = 'test-key',
      generator: _FakeGenerator(),
    );
    await tester.pumpWidget(MaterialApp(home: AiChatPage(aiService: service)));

    await tester.enterText(
      find.byKey(const Key('ai-question-field')),
      'Halo AI',
    );
    await tester.tap(find.byKey(const Key('ai-send-button')));
    await tester.pumpAndSettle();

    expect(find.text('Halo AI'), findsOneWidget);
    expect(find.text('Halo dari AI.'), findsOneWidget);
  });
}

class _FakeKeyStore implements AiKeyStore {
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String value) async => key = value;

  @override
  Future<void> delete() async => key = null;
}

class _FakeGenerator implements AiTextGenerator {
  @override
  Stream<String> generate({
    required String apiKey,
    required String systemPrompt,
    required List<AiChatTurn> history,
    required String question,
  }) async* {
    yield 'Halo ';
    yield 'dari AI.';
  }
}
