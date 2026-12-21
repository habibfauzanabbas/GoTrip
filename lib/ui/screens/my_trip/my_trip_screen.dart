// GoTrip - lib/ui/screens/my_trip/my_trip_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/booking_model.dart';
import '../../../services/app_service.dart';
import '../booking/booking_status_screen.dart';
import '../chat/support_chat_screen.dart';
import '../eticket/eticket_screen.dart';
import '../review/write_review_screen.dart';
import '../trip_detail/trip_detail_screen.dart';

class MyTripScreen extends StatefulWidget {
  const MyTripScreen({super.key});

  @override
  State<MyTripScreen> createState() => _MyTripScreenState();
}

class _MyTripScreenState extends State<MyTripScreen>
    with SingleTickerProviderStateMixin {
  final _appService = AppService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BookingModel>>(
      stream: _appService.watchUserBookings(),
      builder: (context, snapshot) {
        final all = snapshot.data ?? [];
        final now = DateTime.now().subtract(const Duration(days: 1));

        final upcoming = all
            .where((b) =>
                (b.bookingStatus == AppConstants.bookingConfirmed ||
                    b.bookingStatus == AppConstants.bookingPendingPayment ||
                    b.paymentStatus == AppConstants.paymentPending) &&
                b.tripDate.isAfter(now))
            .toList();
        final completed = all
            .where((b) =>
                b.bookingStatus == AppConstants.bookingCompleted ||
                (b.bookingStatus == AppConstants.bookingConfirmed &&
                    b.tripDate.isBefore(now)))
            .toList();
        final cancelled = all
            .where((b) => b.bookingStatus == AppConstants.bookingCancelled)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'Perjalanan Saya',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: 'Akan Datang (${upcoming.length})'),
                Tab(text: 'Selesai (${completed.length})'),
                Tab(text: 'Dibatalkan (${cancelled.length})'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildBookingList(upcoming, isUpcoming: true),
              _buildBookingList(completed, isCompleted: true),
              _buildBookingList(cancelled, isCancelled: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookingList(
    List<BookingModel> bookings, {
    bool isUpcoming = false,
    bool isCompleted = false,
    bool isCancelled = false,
  }) {
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isUpcoming
                    ? Icons.luggage_outlined
                    : (isCompleted ? Icons.task_alt_rounded : Icons.cancel_outlined),
                size: 64,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: 16),
              Text(
                isUpcoming
                    ? 'Belum Ada Trip Akan Datang'
                    : (isCompleted
                        ? 'Belum Ada Riwayat Trip Selesai'
                        : 'Tidak Ada Reservasi Dibatalkan'),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isUpcoming
                    ? 'Yuk cari dan ikuti open trip seru bersama teman-teman baru!'
                    : 'Semua perjalananmu yang telah selesai akan tercatat di sini.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(
          booking,
          isUpcoming: isUpcoming,
          isCompleted: isCompleted,
          isCancelled: isCancelled,
        );
      },
    );
  }

  Widget _buildBookingCard(
    BookingModel booking, {
    bool isUpcoming = false,
    bool isCompleted = false,
    bool isCancelled = false,
  }) {
    final badge = _statusBadge(booking);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: booking.imageUrl,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.background),
                    errorWidget: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: const Color(0xFFF1F5F9),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.landscape_rounded,
                        size: 28,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badge.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badge.label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: badge.color,
                              ),
                            ),
                          ),
                          Text(
                            booking.id,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        booking.tripName,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 12,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormatter.formatShort(booking.tripDate),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Text('•', style: TextStyle(color: Colors.grey.shade400)),
                          Text(
                            '${booking.participants} Peserta',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.formatRupiah(booking.totalPrice),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 6,
              children: [
                if (isUpcoming && booking.isPendingPayment) ...[
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingStatusScreen(
                            bookingId: booking.id,
                            fallbackRedirectUrl: booking.redirectUrl,
                          ),
                        ),
                      );
                    },
                    child: const Text('Cek Status', style: TextStyle(fontSize: 12)),
                  ),
                  if (booking.canContinuePayment)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingStatusScreen(
                              bookingId: booking.id,
                              fallbackRedirectUrl: booking.redirectUrl,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.payment_rounded, size: 16),
                      label: const Text('Lanjutkan Bayar', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                    ),
                ],
                if (isUpcoming && booking.isPaid)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ETicketScreen(booking: booking),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code, size: 16),
                    label: const Text('Lihat E-Ticket', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                  ),
                if (isCompleted) ...[
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripDetailScreen(tripId: booking.tripId),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Detail Trip', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WriteReviewScreen(booking: booking),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review_rounded, size: 16),
                    label: const Text('Beri Ulasan', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
                if (isCancelled)
                  Text(
                    booking.paymentStatus == AppConstants.paymentExpired
                        ? 'Pembayaran kedaluwarsa • Slot dikembalikan'
                        : 'Status: ${booking.paymentStatus}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () {
                    final user = _appService.currentUser;
                    final uid = user?.id.isNotEmpty == true
                        ? user!.id
                        : booking.userId;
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
                  icon: const Icon(Icons.support_agent_rounded, size: 16),
                  label: const Text('Chat Admin', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _BadgeStyle _statusBadge(BookingModel booking) {
    switch (booking.paymentStatus.toUpperCase()) {
      case AppConstants.paymentPaid:
        return const _BadgeStyle('LUNAS', AppColors.accentGreen);
      case AppConstants.paymentPending:
        return const _BadgeStyle('Menunggu pembayaran', AppColors.warning);
      case AppConstants.paymentExpired:
        return const _BadgeStyle('EXPIRED', AppColors.warning);
      case AppConstants.paymentFailed:
        return const _BadgeStyle('GAGAL', AppColors.accentRed);
      case AppConstants.paymentCancelled:
        return const _BadgeStyle('DIBATALKAN', AppColors.accentRed);
      default:
        return _BadgeStyle(booking.paymentStatus, AppColors.primary);
    }
  }
}

class _BadgeStyle {
  final String label;
  final Color color;
  const _BadgeStyle(this.label, this.color);
}
