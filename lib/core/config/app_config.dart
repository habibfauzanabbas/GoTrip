// GoTrip - lib/core/config/app_config.dart

enum PaymentMode { midtrans, simulation }

class AppConfig {
  AppConfig._();

  /// Base URL backend Vercel tanpa trailing slash, contoh:
  /// flutter run --dart-define=API_BASE_URL=https://gotrip-api.vercel.app
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String _paymentModeEnv = String.fromEnvironment(
    'PAYMENT_MODE',
    defaultValue: 'midtrans',
  );

  static PaymentMode get paymentMode => _paymentModeEnv == 'simulation'
      ? PaymentMode.simulation
      : PaymentMode.midtrans;

  static String get normalizedApiBaseUrl {
    final trimmed = apiBaseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static bool get hasApiBaseUrl =>
      normalizedApiBaseUrl.startsWith('https://') ||
      normalizedApiBaseUrl.startsWith('http://localhost') ||
      normalizedApiBaseUrl.startsWith('http://10.0.2.2') ||
      normalizedApiBaseUrl.startsWith('http://127.0.0.1');
}
