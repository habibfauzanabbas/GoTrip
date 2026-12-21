// GoTrip - lib/ui/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/admin_notification_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/open_trip_model.dart';
import '../../../data/models/user_model.dart';
import '../../../services/app_service.dart';
import 'admin_booking_detail_screen.dart';
import 'admin_notifications_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Stream<List<UserModel>>? usersStream;
  final Stream<List<OpenTripModel>>? tripsStream;
  final Stream<List<BookingModel>>? bookingsStream;
  final Stream<List<AdminNotificationModel>>? notificationsStream;

  const AdminDashboardScreen({
    super.key,
    this.usersStream,
    this.tripsStream,
    this.bookingsStream,
    this.notificationsStream,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _appService = AppService();
  String _selectedStatus = 'ALL';

  @override
  Widget build(BuildContext context) {
    final usersStream = widget.usersStream ?? _appService.watchAllUsers();
    final tripsStream = widget.tripsStream ?? _appService.watchOpenTrips();
    final bookingsStream =
        widget.bookingsStream ?? _appService.watchAllBookings();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<List<UserModel>>(
          stream: usersStream,
          builder: (context, usersSnap) {
            return StreamBuilder<List<OpenTripModel>>(
              stream: tripsStream,
              builder: (context, tripsSnap) {
                return StreamBuilder<List<BookingModel>>(
                  stream: bookingsStream,
                  builder: (context, bookingsSnap) {
                    final users = usersSnap.data ?? [];
                    final trips = tripsSnap.data ?? [];
                    final bookings = bookingsSnap.data ?? [];

                    final pendingList = bookings
                        .where(
                          (b) => b.paymentStatus == AppConstants.paymentPending,
                        )
                        .toList();
                    final paidList = bookings
                        .where(
                          (b) => b.paymentStatus == AppConstants.paymentPaid,
                        )
                        .toList();
                    final expiredList = bookings
                        .where(
                          (b) => b.paymentStatus == AppConstants.paymentExpired,
                        )
                        .toList();

                    final totalPaidAmount = paidList.fold<int>(
                      0,
                      (sum, b) => sum + b.totalPrice,
                    );

                    final filteredBookings = _selectedStatus == 'ALL'
                        ? bookings
                        : bookings
                            .where((b) => b.paymentStatus == _selectedStatus)
                            .toList();

                    return RefreshIndicator(
                      onRefresh: () async => setState(() {}),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 16),
                          _buildOverviewCards(
                            userCount: users.length,
                            tripCount: trips.length,
                            txCount: bookings.length,
                            totalPaidAmount: totalPaidAmount,
                            paidTxCount: paidList.length,
                          ),
                          const SizedBox(height: 16),
                          _buildStatusBar(
                            pendingCount: pendingList.length,
                            paidCount: paidList.length,
                            expiredCount: expiredList.length,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Transaksi Realtime',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pantau status pembayaran PENDING, PAID, dan EXPIRED',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                'ALL',
                                AppConstants.paymentPending,
                                AppConstants.paymentPaid,
                                AppConstants.paymentExpired,
                                AppConstants.paymentCancelled,
                              ].map((status) {
                                final isSelected = _selectedStatus == status;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      status == 'ALL'
                                          ? 'Semua (${bookings.length})'
                                          : status,
                                    ),
                                    selected: isSelected,
                                    onSelected: (_) =>
                                        setState(() => _selectedStatus = status),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (bookingsSnap.connectionState ==
                                  ConnectionState.waiting &&
                              !bookingsSnap.hasData)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (bookingsSnap.hasError)
                            _buildEmptyBox(
                              'Gagal memuat transaksi: ${bookingsSnap.error}',
                            )
                          else if (filteredBookings.isEmpty)
                            _buildEmptyBox(
                              'Belum ada transaksi untuk filter $_selectedStatus.',
                            )
                          else
                            ...filteredBookings.map(_buildBookingTile),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ADMIN PANEL',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Dashboard Administrator',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Ringkasan pengguna, open trip, dan transaksi realtime',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildNotificationBellButton(),
        ],
      ),
    );
  }

  Widget _buildNotificationBellButton() {
    final stream =
        widget.notificationsStream ?? _appService.watchAdminNotifications();

    return StreamBuilder<List<AdminNotificationModel>>(
      stream: stream,
      builder: (context, snapshot) {
        final notifications = snapshot.data ?? [];
        final unreadCount = notifications.where((n) => !n.isRead).length;

        return Material(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            tooltip: 'Notifikasi Admin',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminNotificationsScreen(
                    notificationsStream: widget.notificationsStream,
                  ),
                ),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentRed,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCards({
    required int userCount,
    required int tripCount,
    required int txCount,
    required int totalPaidAmount,
    required int paidTxCount,
  }) {
    return Column(
      children: [
        Row(
          children: [
            _metricCard(
              label: 'Jumlah User',
              value: '$userCount',
              subLabel: 'Akun terdaftar',
              icon: Icons.people_alt_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            _metricCard(
              label: 'Jumlah Trip',
              value: '$tripCount',
              subLabel: 'Paket open trip',
              icon: Icons.explore_rounded,
              color: AppColors.secondaryDark,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _metricCard(
              label: 'Jumlah Transaksi',
              value: '$txCount',
              subLabel: 'Semua booking',
              icon: Icons.receipt_long_rounded,
              color: Colors.indigo,
            ),
            const SizedBox(width: 10),
            _metricCard(
              label: 'Total PAID',
              value: CurrencyFormatter.formatRupiah(totalPaidAmount),
              subLabel: '$paidTxCount transaksi lunas',
              icon: Icons.payments_rounded,
              color: AppColors.accentGreen,
            ),
          ],
        ),
      ],
    );
  }

  Widget _metricCard({
    required String label,
    required String value,
    required String subLabel,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar({
    required int pendingCount,
    required int paidCount,
    required int expiredCount,
  }) {
    return Row(
      children: [
        _statusCounter('PENDING', pendingCount, AppColors.warning),
        const SizedBox(width: 8),
        _statusCounter('PAID', paidCount, AppColors.accentGreen),
        const SizedBox(width: 8),
        _statusCounter('EXPIRED', expiredCount, AppColors.accentRed),
      ],
    );
  }

  Widget _statusCounter(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingTile(BookingModel b) {
    final color = _colorForStatus(b.paymentStatus);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminBookingDetailScreen(bookingId: b.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        b.id,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        b.paymentStatus,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  b.tripName,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${b.organizerName} • ${b.participants} peserta • '
                  '${CurrencyFormatter.formatRupiah(b.totalPrice)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dibuat: ${DateFormatter.dateTime(b.createdAt)} • '
                  'Metode: ${b.displayPaymentLabel}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyBox(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Color _colorForStatus(String status) {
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
