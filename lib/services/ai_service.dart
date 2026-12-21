// GoTrip - lib/services/ai_service.dart
// GoTrip AI Assistant terhubung ke Vercel serverless /api/chat (Gemini Flash free tier).

import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../core/config/app_config.dart';
import '../data/models/chat_models.dart';
import '../data/models/open_trip_model.dart';
import 'app_service.dart';

class AIServiceException implements Exception {
  final String message;
  const AIServiceException(this.message);

  @override
  String toString() => message;
}

class AIService {
  // Disimpan untuk kompatibilitas konstruktor yang ada.
  // ignore: unused_field
  final AppService _appService;
  final http.Client _client;
  final Future<String?> Function()? _idTokenProvider;
  final String? _apiBaseUrlOverride;
  final _uuid = const Uuid();

  AIService(
    this._appService, {
    http.Client? client,
    Future<String?> Function()? idTokenProvider,
    String? apiBaseUrl,
  })  : _client = client ?? http.Client(),
        _idTokenProvider = idTokenProvider,
        _apiBaseUrlOverride = apiBaseUrl;

  void setDestinationContext(String destinationId) {}

  void setTripContext(OpenTripModel trip) {}

  void clearContext() {}

  String get _effectiveBaseUrl {
    final raw = (_apiBaseUrlOverride ?? AppConfig.normalizedApiBaseUrl).trim();
    if (raw.endsWith('/')) {
      return raw.substring(0, raw.length - 1);
    }
    return raw;
  }

  /// Mengirim pesan user + beberapa pesan terakhir sebagai konteks ke POST /api/chat.
  Future<ChatMessage> processMessage(
    String userMessage,
    String sessionId, {
    List<ChatMessage> history = const [],
  }) async {
    final trimmed = userMessage.trim();
    if (trimmed.isEmpty) {
      throw const AIServiceException('Pesan tidak boleh kosong.');
    }
    if (trimmed.length > 1000) {
      throw const AIServiceException(
        'Pesan terlalu panjang (maksimal 1000 karakter).',
      );
    }

    final baseUrl = _effectiveBaseUrl;
    if (baseUrl.isEmpty ||
        (!baseUrl.startsWith('https://') &&
            !baseUrl.startsWith('http://localhost') &&
            !baseUrl.startsWith('http://10.0.2.2') &&
            !baseUrl.startsWith('http://127.0.0.1'))) {
      throw const AIServiceException(
        'API_BASE_URL belum dikonfigurasi. Jalankan aplikasi dengan '
        '--dart-define=API_BASE_URL=https://<domain-vercel-anda>',
      );
    }

    String? idToken;
    if (_idTokenProvider != null) {
      idToken = await _idTokenProvider();
    } else {
      if (Firebase.apps.isEmpty) {
        throw const AIServiceException('Firebase belum diinisialisasi.');
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw const AIServiceException(
          'Silakan login terlebih dahulu untuk menggunakan Asisten GoTrip.',
        );
      }
      idToken = await user.getIdToken();
    }

    if (idToken == null || idToken.isEmpty) {
      throw const AIServiceException(
        'Sesi login tidak valid. Silakan login ulang.',
      );
    }

    // Kirim maksimal 8 pesan terakhir sebagai konteks percakapan (tanpa data pribadi user)
    final filteredHistory = history
        .where((m) =>
            !m.messageId.startsWith('welcome_') &&
            !m.messageId.startsWith('err_') &&
            m.message.trim().isNotEmpty)
        .toList();
    final recentHistory = filteredHistory.length > 8
        ? filteredHistory.sublist(filteredHistory.length - 8)
        : filteredHistory;

    final historyPayload = recentHistory
        .map((m) => {
              'role': m.isUser ? 'user' : 'model',
              'text': m.message,
            })
        .toList();

    final uri = Uri.parse('$baseUrl/api/chat');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'message': trimmed,
              'history': historyPayload,
            }),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const AIServiceException(
        'Koneksi ke Asisten GoTrip timeout. Silakan coba lagi.',
      );
    } catch (_) {
      throw const AIServiceException(
        'Tidak dapat terhubung ke server Asisten GoTrip. Periksa koneksi internet Anda.',
      );
    }

    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Abaikan jika body bukan JSON valid
    }

    if (response.statusCode != 200) {
      final serverError = data['error']?.toString();
      if (serverError != null && serverError.isNotEmpty) {
        throw AIServiceException(serverError);
      }
      if (response.statusCode == 429) {
        throw const AIServiceException(
          'Kuota gratis Gemini sedang habis atau terlalu banyak permintaan. '
          'Tunggu sebentar lalu coba lagi.',
        );
      }
      if (response.statusCode == 401) {
        throw const AIServiceException(
          'Sesi login berakhir. Silakan login ulang.',
        );
      }
      throw AIServiceException(
        'Asisten GoTrip gagal menjawab (HTTP ${response.statusCode}).',
      );
    }

    final reply = data['reply']?.toString().trim() ?? '';
    if (reply.isEmpty) {
      throw const AIServiceException(
        'Asisten tidak memberikan jawaban. Coba ajukan ulang pertanyaanmu.',
      );
    }

    return ChatMessage(
      messageId: 'msg_${_uuid.v4().substring(0, 8)}',
      sessionId: sessionId,
      sender: 'assistant',
      message: reply,
      createdAt: DateTime.now(),
      metadata: {
        if (data['model'] != null) 'model': data['model'],
      },
    );
  }
}
