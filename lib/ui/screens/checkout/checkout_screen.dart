// GoTrip - lib/ui/screens/checkout/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/open_trip_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../services/app_service.dart';
import '../eticket/eticket_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final OpenTripModel trip;
  final int participantCount;
  final List<String> participantNames;
  final String contactPhone;
  final String contactEmail;
  final String? specialRequests;

  const CheckoutScreen({
    super.key,
    required this.trip,
    required this.participantCount,
    required this.participantNames,
    required this.contactPhone,
    required this.contactEmail,
    this.specialRequests,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _appService = AppService();
  String _selectedPaymentMethod = 'QRIS';
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _paymentOptions = [
    {
      'id': 'QRIS',
      'name': 'QRIS (Semua E-Wallet / Mobile Banking)',
      'icon': Icons.qr_code_scanner_rounded,
      'badge': 'Instan',
      'desc': 'Scan QR Code langsung dari BCA Mobile, GoPay, OVO, ShopeePay, DANA',
    },
    {
      'id': 'BCA_VA',
      'name': 'BCA Virtual Account',
      'icon': Icons.account_balance_rounded,
      'badge': 'Otomatis',
      'desc': 'Transfer bebas biaya via myBCA, BCA Mobile, atau ATM',
    },
    {
      'id': 'MANDIRI_VA',
      'name': 'Mandiri Virtual Account',
      'icon': Icons.account_balance_rounded,
      'badge': 'Otomatis',
      'desc': 'Transfer melalui Livin by Mandiri atau ATM',
    },
    {
      'id': 'GOPAY',
      'name': 'GoPay / GoPay Coins',
      'icon': Icons.account_balance_wallet_rounded,
      'badge': null,
      'desc': 'Buka aplikasi Gojek untuk verifikasi pembayaran',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.trip.price * widget.participantCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Metode Pembayaran',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Payment Timer Notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: AppColors.secondary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Selesaikan pembayaran dalam 23:59:00 untuk mengamankan slot trip kamu.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Total Due Box
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Tagihan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatRupiah(totalPrice),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${widget.participantCount} Peserta',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Pilih Cara Pembayaran',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Payment Options List
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _paymentOptions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final opt = _paymentOptions[index];
                      final isSelected = _selectedPaymentMethod == opt['id'];

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedPaymentMethod = opt['id'] as String;
                          });
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  opt['icon'] as IconData,
                                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            opt['name'] as String,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        if (opt['badge'] != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.accentGreen.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              opt['badge'] as String,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.accentGreen,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      opt['desc'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Radio<String>(
                                value: opt['id'] as String,
                                groupValue: _selectedPaymentMethod,
                                activeColor: AppColors.primary,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedPaymentMethod = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Security Guarantee
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.security, size: 16, color: AppColors.accentGreen),
                      const SizedBox(width: 6),
                      Text(
                        'Pembayaran Aman Terenkripsi 256-Bit SSL',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Action Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        'Bayar ${CurrencyFormatter.formatRupiah(totalPrice)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _processPayment() async {
    setState(() => _isProcessing = true);

    try {
      final participantData = widget.participantNames.map((name) {
        return ParticipantData(
          name: name,
          phone: widget.contactPhone,
          email: widget.contactEmail,
        );
      }).toList();

      final booking = await _appService.createBooking(
        tripId: widget.trip.id,
        participants: widget.participantCount,
        participantData: participantData,
        paymentMethod: _selectedPaymentMethod,
      );

      if (!mounted) return;

      // Navigate to ETicketScreen and clear previous booking screens from stack
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ETicketScreen(booking: booking),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses reservasi: $e'),
          backgroundColor: AppColors.accentRed,
        ),
      );
    }
  }
}
