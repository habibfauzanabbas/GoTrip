// GoTrip - lib/ui/screens/admin/admin_notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/admin_notification_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../services/app_service.dart';
import 'admin_booking_detail_screen.dart';

class AdminNotificationsScreen extends StatelessWidget {
  final Stream<List<AdminNotificationModel>>? notificationsStream;
  final Future<void> Function(String id)? onMarkReadOverride;
  final Stream<BookingModel?> Function(String bookingId)? bookingStreamFactory;

  const AdminNotificationsScreen({
    super.key,
    this.notificationsStream,
    this.onMarkReadOverride,
    this.bookingStreamFactory,
  });

  @override
  Widget build(BuildContext context) {
    final appService = AppService();
    final stream = notificationsStream ?? appService.watchAdminNotifications();

    return StreamBuilder<List<AdminNotificationModel>>(
      stream: stream,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        final unreadIds =
            items.where((n) => !n.isRead).map((n) => n.id).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            title: Text(
              'Notifikasi Admin',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            actions: [
              if (unreadIds.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    try {
                      await appService.markAllAdminNotificationsRead(unreadIds);
                    } catch (_) {}
                  },
                  child: const Text('Tandai Dibaca'),
                ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Gagal memuat notifikasi: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          size: 56,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum Ada Notifikasi',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Notifikasi akan masuk otomatis dari server saat traveler booking atau pembayaran PAID.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final notif = items[idx];
                  final isPaid =
                      notif.paymentStatus == AppConstants.paymentPaid;
                  final badgeColor =
                      isPaid ? AppColors.accentGreen : AppColors.warning;

                  return Container(
                    decoration: BoxDecoration(
                      color: notif.isRead
                          ? AppColors.white
                          : AppColors.primary.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: notif.isRead
                            ? AppColors.border
                            : AppColors.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () async {
                          if (!notif.isRead) {
                            try {
                              if (onMarkReadOverride != null) {
                                await onMarkReadOverride!(notif.id);
                              } else {
                                await appService
                                    .markAdminNotificationRead(notif.id);
                              }
                            } catch (_) {}
                          }
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminBookingDetailScreen(
                                bookingId: notif.bookingId,
                                fallbackNotification: notif,
                                bookingStream:
                                    bookingStreamFactory?.call(notif.bookingId),
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isPaid
                                      ? Icons.paid_rounded
                                      : Icons.receipt_long_rounded,
                                  color: badgeColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (!notif.isRead) ...[
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppColors.accentRed,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            notif.travelerName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeColor.withValues(
                                              alpha: 0.12,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            notif.paymentStatus,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: badgeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      notif.tripName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${notif.participants} peserta • '
                                      '${CurrencyFormatter.formatRupiah(notif.totalPrice)}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${notif.bookingId} • ${DateFormatter.relativeTime(notif.createdAt)}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
