// GoTrip - lib/ui/screens/booking/booking_status_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/booking_model.dart';
import '../../../services/app_service.dart';
import '../chat/support_chat_screen.dart';
import '../eticket/eticket_screen.dart';
import '../main/main_screen.dart';

class BookingStatusScreen extends StatefulWidget {
  final String bookingId;
  final String? fallbackRedirectUrl;

  const BookingStatusScreen({
    super.key,
    required this.bookingId,
    this.fallbackRedirectUrl,
  });

  @override
  State<BookingStatusScreen> createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends State<BookingStatusScreen> {
  final _appService = AppService();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _openPaymentUrl(String? rawUrl) async {
    final target = (rawUrl != null && rawUrl.isNotEmpty)
        ? rawUrl
        : widget.fallbackRedirectUrl;
    if (target == null || !target.startsWith('https://')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan pembayaran tidak valid.')),
      );
      return;
    }

    final ok = await launchUrl(
      Uri.parse(target),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka halaman pembayaran.')),
      );
    }
  }

  String _formatCountdown(DateTime? expiresAt) {
    if (expiresAt == null) return '--:--';
    final diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) return '00:00 (habis)';
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Status Pembayaran',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainScreen()),
              (_) => false,
            );
          },
        ),
      ),
      body: StreamBuilder<BookingModel?>(
        stream: _appService.watchBookingById(widget.bookingId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorState(
              'Gagal membaca status booking dari Firestore.\n${snapshot.error}',
            );
          }

          final booking = snapshot.data;
          if (booking == null) {
            return _buildErrorState(
              'Booking ${widget.bookingId} belum ditemukan.',
            );
          }

          return _buildContent(booking);
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textTertiary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MainScreen()),
                (_) => false,
              ),
              child: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BookingModel booking) {
    final statusMeta = _getStatusMeta(booking.paymentStatus);
    final isPaid = booking.isPaid;
    final canContinue = booking.isPendingPayment &&
        !booking.isExpiredByTime &&
        ((booking.redirectUrl ?? widget.fallbackRedirectUrl)?.startsWith('https://') ??
            false);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: statusMeta.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusMeta.icon, color: statusMeta.color, size: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  statusMeta.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: statusMeta.color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  statusMeta.subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (booking.isPendingPayment && booking.expiresAt != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 18, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Text(
                          'Batas bayar: ${_formatCountdown(booking.expiresAt)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Detail Ringkasan
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detail Reservasi',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow('Kode Booking', booking.id),
                _detailRow('Trip', booking.tripName),
                _detailRow('Jumlah Peserta', '${booking.participants} orang'),
                _detailRow('Total Tagihan', CurrencyFormatter.formatRupiah(booking.totalPrice)),
                _detailRow('Status Bayar', booking.paymentStatus),
                _detailRow('Status Booking', booking.bookingStatus),
                if (booking.paymentType != null && booking.paymentType!.isNotEmpty)
                  _detailRow('Metode', booking.displayPaymentLabel),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (isPaid)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ETicketScreen(booking: booking),
                    ),
                  );
                },
                icon: const Icon(Icons.qr_code_rounded),
                label: const Text('Lihat E-Ticket'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

          if (canContinue) ...[
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _openPaymentUrl(booking.redirectUrl),
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Lanjutkan Bayar (Midtrans)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Halaman ini akan diperbarui otomatis begitu Midtrans mengirim '
              'konfirmasi pembayaran ke server.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                final user = _appService.currentUser;
                final uid = user?.id.isNotEmpty == true ? user!.id : booking.userId;
                final name = user?.name.isNotEmpty == true
                    ? user!.name
                    : (booking.participantData.isNotEmpty
                        ? booking.participantData.first.name
                        : 'Traveler');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupportChatScreen(
                      travelerUid: uid,
                      travelerName: name,
                      travelerEmail: user?.email,
                      initialBookingId: booking.id,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: const Text('Chat Admin'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                  (_) => false,
                );
              },
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _StatusMeta _getStatusMeta(String status) {
    switch (status.toUpperCase()) {
      case AppConstants.paymentPaid:
        return const _StatusMeta(
          title: 'Pembayaran Berhasil',
          subtitle: 'Status terverifikasi oleh server dari Midtrans. E-Ticket siap dibuka.',
          icon: Icons.check_circle_rounded,
          color: AppColors.accentGreen,
        );
      case AppConstants.paymentExpired:
        return const _StatusMeta(
          title: 'Pembayaran Kedaluwarsa',
          subtitle: 'Batas waktu pembayaran berakhir. Slot trip telah dikembalikan ke kuota publik.',
          icon: Icons.timer_off_rounded,
          color: AppColors.warning,
        );
      case AppConstants.paymentCancelled:
        return const _StatusMeta(
          title: 'Transaksi Dibatalkan',
          subtitle: 'Pembayaran dibatalkan atau ditolak. Slot trip telah dikembalikan.',
          icon: Icons.cancel_rounded,
          color: AppColors.accentRed,
        );
      case AppConstants.paymentFailed:
        return const _StatusMeta(
          title: 'Pembayaran Gagal',
          subtitle: 'Transaksi gagal diproses. Silakan buat pemesanan baru.',
          icon: Icons.error_rounded,
          color: AppColors.accentRed,
        );
      default:
        return const _StatusMeta(
          title: 'Menunggu Pembayaran',
          subtitle:
              'Slot Anda sedang ditahan sementara. Selesaikan pembayaran di halaman Midtrans Sandbox.',
          icon: Icons.hourglass_top_rounded,
          color: AppColors.primary,
        );
    }
  }
}

class _StatusMeta {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatusMeta({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
