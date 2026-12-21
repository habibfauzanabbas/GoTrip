import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/data/models/chat_models.dart';
import 'package:gotrip/services/ai_service.dart';
import 'package:gotrip/services/app_service.dart';
import 'package:gotrip/ui/screens/assistant/assistant_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AIService Gemini /api/chat', () {
    late AppService appService;

    setUp(() async {
      appService = AppService();
      await appService.initialize();
    });

    test('mengirim pertanyaan trip beserta riwayat terbatas ke /api/chat', () async {
      late Uri capturedUri;
      late Map<String, String> capturedHeaders;
      late Map<String, dynamic> capturedBody;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        capturedHeaders = request.headers;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;

        return http.Response(
          jsonEncode({
            'reply':
                'Open Trip Pulau Pahawang tersedia dengan harga Rp350.000/orang.',
            'model': 'gemini-3.8-flash',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = AIService(
        appService,
        client: mockClient,
        idTokenProvider: () async => 'firebase-id-token-123',
        apiBaseUrl: 'https://gotrip-api.example.com/',
      );

      final history = <ChatMessage>[
        ChatMessage(
          messageId: 'welcome_1',
          sessionId: 'sess_1',
          sender: 'assistant',
          message: 'Pesan selamat datang',
          createdAt: DateTime(2026, 12, 21),
        ),
        ChatMessage(
          messageId: 'err_1',
          sessionId: 'sess_1',
          sender: 'assistant',
          message: 'Error sementara',
          createdAt: DateTime(2026, 12, 21),
        ),
        for (int i = 0; i < 10; i++)
          ChatMessage(
            messageId: 'msg_$i',
            sessionId: 'sess_1',
            sender: i.isEven ? 'user' : 'assistant',
            message: 'Pesan riwayat ke-$i',
            createdAt: DateTime(2026, 12, 21),
          ),
      ];

      final reply = await service.processMessage(
        'Berapa harga open trip Pulau Pahawang?',
        'sess_1',
        history: history,
      );

      expect(capturedUri.toString(), 'https://gotrip-api.example.com/api/chat');
      expect(capturedHeaders['Authorization'], 'Bearer firebase-id-token-123');
      expect(capturedBody['message'], 'Berapa harga open trip Pulau Pahawang?');

      final sentHistory = capturedBody['history'] as List<dynamic>;
      expect(sentHistory.length, 8);
      expect(sentHistory.first['text'], 'Pesan riwayat ke-2');
      expect(sentHistory.last['text'], 'Pesan riwayat ke-9');

      expect(reply.isAssistant, isTrue);
      expect(reply.message, contains('Rp350.000'));
    });

    test('mendukung pertanyaan umum non-GoTrip dalam bahasa user', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['message'], 'What are 3 packing tips for an island trip?');
        return http.Response(
          jsonEncode({
            'reply': '1. Bring dry bags. 2. Pack reef-safe sunscreen. 3. Light clothes.',
            'model': 'gemini-3.8-flash',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = AIService(
        appService,
        client: mockClient,
        idTokenProvider: () async => 'firebase-id-token-123',
        apiBaseUrl: 'https://gotrip-api.example.com',
      );

      final reply = await service.processMessage(
        'What are 3 packing tips for an island trip?',
        'sess_general',
      );

      expect(reply.isAssistant, isTrue);
      expect(reply.message, contains('Bring dry bags'));
    });

    test('menampilkan pesan jelas saat kuota gratis habis (HTTP 429)', () async {
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': 'Kuota gratis Gemini sedang habis, coba beberapa saat lagi.',
          }),
          429,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = AIService(
        appService,
        client: mockClient,
        idTokenProvider: () async => 'firebase-id-token-123',
        apiBaseUrl: 'https://gotrip-api.example.com',
      );

      expect(
        () => service.processMessage('Halo', 'sess_1'),
        throwsA(
          isA<AIServiceException>().having(
            (e) => e.message,
            'message',
            contains('Kuota gratis Gemini'),
          ),
        ),
      );
    });

    test('menolak jika API_BASE_URL belum dikonfigurasi atau token kosong', () async {
      final noUrlService = AIService(
        appService,
        client: MockClient((_) async => http.Response('{}', 200)),
        idTokenProvider: () async => 'token',
        apiBaseUrl: '',
      );

      await expectLater(
        noUrlService.processMessage('Halo', 'sess_1'),
        throwsA(
          isA<AIServiceException>().having(
            (e) => e.message,
            'message',
            contains('API_BASE_URL'),
          ),
        ),
      );

      final noTokenService = AIService(
        appService,
        client: MockClient((_) async => http.Response('{}', 200)),
        idTokenProvider: () async => '',
        apiBaseUrl: 'https://gotrip-api.example.com',
      );

      await expectLater(
        noTokenService.processMessage('Halo', 'sess_1'),
        throwsA(
          isA<AIServiceException>().having(
            (e) => e.message,
            'message',
            contains('Sesi login tidak valid'),
          ),
        ),
      );
    });

    testWidgets(
      'AssistantScreen merender jawaban bot Markdown tanpa menampilkan simbol mentah ** atau *',
      (tester) async {
        final mockClient = MockClient((_) async {
          return http.Response(
            jsonEncode({
              'reply':
                  'Berikut detail **Open Trip Gunung Pesagi**:\n* Jadwal: 28 Feb 2027\n* Harga: **Rp650.000/orang**',
              'model': 'gemini-3.8-flash',
              'tripsCount': 14,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final aiService = AIService(
          appService,
          client: mockClient,
          idTokenProvider: () async => 'firebase-id-token-123',
          apiBaseUrl: 'https://gotrip-api.example.com',
        );

        await tester.pumpWidget(
          MaterialApp(home: AssistantScreen(aiServiceOverride: aiService)),
        );
        await tester.pump();

        // Pastikan bubble awal memakai MarkdownBody tanpa literal '**'
        expect(find.byType(MarkdownBody), findsWidgets);
        expect(find.textContaining('**'), findsNothing);

        await tester.enterText(
          find.byType(TextField),
          'Info trip Gunung Pesagi',
        );
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.textContaining('Open Trip Gunung Pesagi', findRichText: true), findsOneWidget);
        expect(find.textContaining('**'), findsNothing);
      },
    );
  });
}
