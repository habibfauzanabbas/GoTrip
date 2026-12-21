// GoTrip - lib/services/payment_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../core/config/app_config.dart';
import '../data/models/booking_model.dart';

class PaymentResult {
  final String bookingId;
  final String token;
  final String redirectUrl;
  final DateTime? expiresAt;
  final int totalPrice;

  const PaymentResult({
    required this.bookingId,
    required this.token,
    required this.redirectUrl,
    this.expiresAt,
    this.totalPrice = 0,
  });
}

class PaymentServiceException implements Exception {
  final String message;
  const PaymentServiceException(this.message);

  @override
  String toString() => message;
}

class PaymentService {
  final http.Client _client;
  final FirebaseAuth? _auth;

  PaymentService({http.Client? client, FirebaseAuth? auth})
      : _client = client ?? http.Client(),
        _auth = auth;

  /// Memanggil serverless function Vercel: POST /api/create-transaction
  /// Harga dan kuota TIDAK dikirim dari client (dihitung ulang di server).
  Future<PaymentResult> createSnapTransaction({
    required String tripId,
    required int participants,
    required List<ParticipantData> participantData,
    String? contactPhone,
    String? contactEmail,
    String? specialRequests,
  }) async {
    if (!AppConfig.hasApiBaseUrl) {
      throw const PaymentServiceException(
        'API_BASE_URL belum dikonfigurasi. Jalankan aplikasi dengan '
        '--dart-define=API_BASE_URL=https://<domain-vercel-anda>',
      );
    }

    final auth = _auth ?? FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) {
      throw const PaymentServiceException(
        'Silakan login terlebih dahulu sebelum melakukan pembayaran.',
      );
    }

    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const PaymentServiceException(
        'Sesi login tidak valid. Silakan login ulang.',
      );
    }

    final uri = Uri.parse('${AppConfig.normalizedApiBaseUrl}/api/create-transaction');
    final payload = {
      'tripId': tripId,
      'participants': participants,
      'participantData': participantData.map((e) => e.toJson()).toList(),
      if (contactPhone != null && contactPhone.isNotEmpty) 'contactPhone': contactPhone,
      if (contactEmail != null && contactEmail.isNotEmpty) 'contactEmail': contactEmail,
      if (specialRequests != null && specialRequests.isNotEmpty)
        'specialRequests': specialRequests,
    };

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const PaymentServiceException(
        'Koneksi ke server pembayaran timeout. Coba periksa jaringan Anda.',
      );
    } catch (_) {
      throw const PaymentServiceException(
        'Tidak dapat terhubung ke server pembayaran.',
      );
    }

    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Abaikan jika bukan JSON valid
    }

    if (response.statusCode != 200) {
      final serverMsg = data['error']?.toString();
      if (serverMsg != null && serverMsg.isNotEmpty) {
        throw PaymentServiceException(serverMsg);
      }
      if (response.statusCode == 401) {
        throw const PaymentServiceException('Sesi login berakhir. Silakan login ulang.');
      }
      throw PaymentServiceException(
        'Gagal membuat transaksi pembayaran (HTTP ${response.statusCode}).',
      );
    }

    final bookingId = data['bookingId']?.toString() ?? '';
    final token = data['token']?.toString() ?? '';
    final redirectUrl = data['redirectUrl']?.toString() ?? '';

    if (bookingId.isEmpty || redirectUrl.isEmpty) {
      throw const PaymentServiceException(
        'Respons server pembayaran tidak lengkap.',
      );
    }

    if (!redirectUrl.startsWith('https://')) {
      throw const PaymentServiceException(
        'URL pembayaran tidak aman (harus HTTPS).',
      );
    }

    return PaymentResult(
      bookingId: bookingId,
      token: token,
      redirectUrl: redirectUrl,
      expiresAt: data['expiresAt'] != null
          ? DateTime.tryParse(data['expiresAt'].toString())
          : null,
      totalPrice: (data['totalPrice'] as num?)?.toInt() ?? 0,
    );
  }
}
