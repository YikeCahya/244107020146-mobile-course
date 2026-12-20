import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const aiSystemPrompt =
    'Kamu asisten catatan yang ramah. Jawab dalam Bahasa Indonesia, ringkas, '
    'maksimal tiga kalimat. Jangan meminta atau mengungkap data pribadi.';

class AiServiceException implements Exception {
  const AiServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AiKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

class AiChatTurn {
  const AiChatTurn({required this.role, required this.text});

  final String role;
  final String text;
}

abstract interface class AiTextGenerator {
  Stream<String> generate({
    required String apiKey,
    required String systemPrompt,
    required List<AiChatTurn> history,
    required String question,
  });
}

class AiService {
  static const maxQuestionLength = 1000;

  AiService({required this.keyStore, required this.generator});

  factory AiService.platform() {
    return AiService(
      keyStore: SecureAiKeyStore(),
      generator: GeminiTextGenerator(),
    );
  }

  final AiKeyStore keyStore;
  final AiTextGenerator generator;

  Future<void> saveApiKey(String key) async {
    final trimmedKey = key.trim();
    if (trimmedKey.isEmpty) {
      throw const AiServiceException('API key tidak boleh kosong.');
    }

    await keyStore.write(trimmedKey);
  }

  Future<void> clearApiKey() => keyStore.delete();

  Stream<String> ask(
    String question, {
    List<AiChatTurn> history = const [],
  }) async* {
    final trimmedQuestion = question.trim();
    if (trimmedQuestion.isEmpty) {
      throw const AiServiceException('Pertanyaan tidak boleh kosong.');
    }
    if (trimmedQuestion.length > maxQuestionLength) {
      throw const AiServiceException(
        'Pertanyaan terlalu panjang. Batasnya 1000 karakter.',
      );
    }

    final apiKey = await keyStore.read();
    if (apiKey == null || apiKey.isEmpty) {
      throw const AiServiceException(
        'Atur API key terlebih dahulu melalui pengaturan chat.',
      );
    }

    yield* generator.generate(
      apiKey: apiKey,
      systemPrompt: aiSystemPrompt,
      history: history,
      question: trimmedQuestion,
    );
  }
}

class SecureAiKeyStore implements AiKeyStore {
  SecureAiKeyStore({
    this.storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        storageNamespace: 'week5_secure',
        migrateWithBackup: false,
      ),
    ),
  });

  static const _storageKey = 'gemini_api_key';
  final FlutterSecureStorage storage;

  @override
  Future<String?> read() async {
    try {
      return await storage.read(key: _storageKey);
    } on PlatformException {
      throw const AiServiceException('Tidak dapat membaca API key tersimpan.');
    }
  }

  @override
  Future<void> write(String key) async {
    try {
      await storage.write(key: _storageKey, value: key);
    } on PlatformException {
      throw const AiServiceException(
        'Tidak dapat menyimpan API key dengan aman.',
      );
    }
  }

  @override
  Future<void> delete() async {
    try {
      await storage.delete(key: _storageKey);
    } on PlatformException {
      throw const AiServiceException(
        'Tidak dapat menghapus API key tersimpan.',
      );
    }
  }
}

class GeminiTextGenerator implements AiTextGenerator {
  GeminiTextGenerator({Dio? dio}) : _dio = dio ?? Dio();

  static const _baseUrl = String.fromEnvironment(
    'GEMINI_API_BASE_URL',
    defaultValue: 'https://generativelanguage.googleapis.com',
  );
  static const _model = 'gemini-3.5-flash-lite';
  static const _endpoint =
      '$_baseUrl/v1beta/models/$_model:streamGenerateContent';

  final Dio _dio;

  @override
  Stream<String> generate({
    required String apiKey,
    required String systemPrompt,
    required List<AiChatTurn> history,
    required String question,
  }) async* {
    try {
      final response = await _dio.post<ResponseBody>(
        _endpoint,
        queryParameters: const {'alt': 'sse'},
        data: {
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt},
            ],
          },
          'contents': [
            ...history.map(
              (turn) => {
                'role': turn.role,
                'parts': [
                  {'text': turn.text},
                ],
              },
            ),
            {
              'role': 'user',
              'parts': [
                {'text': question},
              ],
            },
          ],
          'generationConfig': {'maxOutputTokens': 256, 'temperature': 0.4},
        },
        options: Options(
          responseType: ResponseType.stream,
          headers: {'x-goog-api-key': apiKey},
          sendTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );

      final body = response.data;
      if (body == null) {
        throw const AiServiceException('AI tidak mengirimkan respons.');
      }

      var receivedText = false;
      await for (final line
          in body.stream
              .cast<List<int>>()
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty || payload == '[DONE]') continue;

        final decoded = jsonDecode(payload);
        final text = _responseText(decoded);
        if (text.isNotEmpty) {
          receivedText = true;
          yield text;
        }
      }

      if (!receivedText) {
        throw const AiServiceException('AI tidak menghasilkan jawaban teks.');
      }
    } on DioException {
      throw const AiServiceException(
        'Layanan AI tidak tersedia. Periksa koneksi atau API key, lalu coba lagi.',
      );
    } on FormatException {
      throw const AiServiceException('Respons AI tidak dapat dibaca.');
    }
  }

  String _responseText(Object? decoded) {
    if (decoded is! Map<String, dynamic>) return '';
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) return '';
    final candidate = candidates.first;
    if (candidate is! Map<String, dynamic>) return '';
    final content = candidate['content'];
    if (content is! Map<String, dynamic>) return '';
    final parts = content['parts'];
    if (parts is! List) return '';

    return parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .join();
  }
}
