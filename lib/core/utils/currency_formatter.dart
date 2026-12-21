// GoTrip - lib/core/utils/currency_formatter.dart
import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// Format integer to Rupiah string: 350000 → "Rp350.000"
  static String formatRupiah(int amount) {
    return _rupiahFormat.format(amount);
  }

  /// Format with /orang suffix: 350000 → "Rp350.000/orang"
  static String formatPerPerson(int amount) {
    return '${formatRupiah(amount)}/orang';
  }

  /// Format total with multiplication display:
  /// (350000, 2) → "Rp350.000 × 2 = Rp700.000"
  static String formatCalculation(int pricePerPerson, int participants) {
    final total = pricePerPerson * participants;
    return '${formatRupiah(pricePerPerson)} × $participants = ${formatRupiah(total)}';
  }

  /// Calculate total price
  static int calculateTotal(int pricePerPerson, int participants) {
    return pricePerPerson * participants;
  }
}
