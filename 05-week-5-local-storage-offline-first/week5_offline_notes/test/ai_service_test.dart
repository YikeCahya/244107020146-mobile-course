import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/ai/ai_service.dart';

void main() {
  test('ask requires an API key before calling the generator', () async {
    final generator = _FakeGenerator();
    final service = AiService(keyStore: _FakeKeyStore(), generator: generator);

    await expectLater(
      service.ask('Bagaimana merangkum catatan?'),
      emitsError(isA<AiServiceException>()),
    );
    expect(generator.wasCalled, isFalse);
  });

  test('ask streams prompt and response through the generator', () async {
    final keyStore = _FakeKeyStore()..key = 'test-key';
    final generator = _FakeGenerator();
    final service = AiService(keyStore: keyStore, generator: generator);

    await expectLater(
      service.ask(
        '  Ringkas catatan  ',
        history: const [AiChatTurn(role: 'user', text: 'Hai')],
      ),
      emitsInOrder(['Jawaban ', 'AI', emitsDone]),
    );

    expect(generator.apiKey, 'test-key');
    expect(generator.question, 'Ringkas catatan');
    expect(generator.systemPrompt, aiSystemPrompt);
    expect(generator.history, hasLength(1));
    expect(generator.history!.single.role, 'user');
    expect(generator.history!.single.text, 'Hai');
  });

  test('saveApiKey trims whitespace and rejects an empty key', () async {
    final keyStore = _FakeKeyStore();
    final service = AiService(keyStore: keyStore, generator: _FakeGenerator());

    await service.saveApiKey('  secret  ');
    expect(keyStore.key, 'secret');

    await expectLater(
      service.saveApiKey('  '),
      throwsA(isA<AiServiceException>()),
    );
  });

  test('ask rejects questions beyond the configured input limit', () async {
    final service = AiService(
      keyStore: _FakeKeyStore()..key = 'test-key',
      generator: _FakeGenerator(),
    );

    await expectLater(
      service.ask('x' * (AiService.maxQuestionLength + 1)),
      emitsError(isA<AiServiceException>()),
    );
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
  bool wasCalled = false;
  String? apiKey;
  String? systemPrompt;
  String? question;
  List<AiChatTurn>? history;

  @override
  Stream<String> generate({
    required String apiKey,
    required String systemPrompt,
    required List<AiChatTurn> history,
    required String question,
  }) async* {
    wasCalled = true;
    this.apiKey = apiKey;
    this.systemPrompt = systemPrompt;
    this.history = history;
    this.question = question;
    yield 'Jawaban ';
    yield 'AI';
  }
}
