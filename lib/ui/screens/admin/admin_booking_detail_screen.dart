// GoTrip - lib/ui/screens/admin/admin_booking_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/admin_notification_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../services/app_service.dart';
import '../chat/support_chat_screen.dart';

class AdminBookingDetailScreen extends StatelessWidget {
  final String bookingId;
  final AdminNotificationModel? fallbackNotification;
  final Stream<BookingModel?>? bookingStream;

  const AdminBookingDetailScreen({
    super.key,
    required this.bookingId,
    this.fallbackNotification,
    this.bookingStream,
  });

  @override
  Widget build(BuildContext context) {
    final stream = bookingStream ?? AppService().watchBookingById(bookingId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'Detail Booking',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: StreamBuilder<BookingModel?>(
        stream: stream,
        builder: (context, snapshot) {
          final booking = snapshot.data;
          final notif = fallbackNotification;

          if (snapshot.connectionState == ConnectionState.waiting &&
              booking == null &&
              notif == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (booking == null && notif == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Data booking $bookingId tidak ditemukan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }

          final travelerUid = booking?.userId ?? notif?.travelerUid ?? '';
          final travelerName = (booking != null &&
                  booking.participantData.isNotEmpty &&
                  booking.participantData.first.name.isNotEmpty)
              ? booking.participantData.first.name
              : (notif?.travelerName ?? 'Traveler');
          final travelerEmail = booking != null &&
                  booking.participantData.isNotEmpty
              ? booking.participantData.first.email
              : null;
          final tripName = booking?.tripName ?? notif?.tripName ?? '-';
          final participants =
              booking?.participants ?? notif?.participants ?? 1;
          final totalPrice = booking?.totalPrice ?? notif?.totalPrice ?? 0;
          final paymentStatus =
              booking?.paymentStatus ?? notif?.paymentStatus ?? 'PENDING';
          final statusColor = _statusColor(paymentStatus);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bookingId,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            paymentStatus,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tripName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoRow('Nama Traveler', travelerName),
                    _infoRow('Jumlah Peserta', '$participants orang'),
                    _infoRow(
                      'Total Tagihan',
                      CurrencyFormatter.formatRupiah(totalPrice),
                    ),
                    if (booking != null) ...[
                      _infoRow('Status Booking', booking.bookingStatus),
                      _infoRow('Organizer', booking.organizerName),
                      _infoRow(
                        'Jadwal Trip',
                        DateFormatter.formatShort(booking.tripDate),
                      ),
                      _infoRow('Meeting Point', booking.meetingPoint),
                      _infoRow('Metode Bayar', booking.displayPaymentLabel),
                      _infoRow(
                        'Dibuat',
                        DateFormatter.dateTime(booking.createdAt),
                      ),
                    ],
                  ],
                ),
              ),
              if (booking != null && booking.participantData.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daftar Peserta',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...booking.participantData.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '• ${p.name}'
                            '${p.phone.isNotEmpty ? " • ${p.phone}" : ""}'
                            '${p.email.isNotEmpty ? " • ${p.email}" : ""}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: travelerUid.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SupportChatScreen(
                                travelerUid: travelerUid,
                                travelerName: travelerName,
                                travelerEmail: travelerEmail,
                                initialBookingId: bookingId,
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.chat_rounded),
                  label: Text('Chat $travelerName'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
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

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case AppConstants.paymentPaid:
        return AppColors.accentGreen;
      case AppConstants.paymentPending:
        return AppColors.warning;
      case AppConstants.paymentExpired:
        return Colors.deepOrange;
      default:
        return AppColors.accentRed;
    }
  }
}
