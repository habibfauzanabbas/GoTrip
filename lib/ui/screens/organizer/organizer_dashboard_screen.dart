// GoTrip - lib/ui/screens/organizer/organizer_dashboard_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/open_trip_model.dart';
import '../../../services/app_service.dart';

class OrganizerDashboardScreen extends StatefulWidget {
  final String organizerId;
  final String organizerName;
  final Stream<List<OpenTripModel>>? tripsStream;
  final Stream<List<BookingModel>>? bookingsStream;

  const OrganizerDashboardScreen({
    super.key,
    required this.organizerId,
    required this.organizerName,
    this.tripsStream,
    this.bookingsStream,
  });

  @override
  State<OrganizerDashboardScreen> createState() =>
      _OrganizerDashboardScreenState();
}

class _OrganizerDashboardScreenState extends State<OrganizerDashboardScreen> {
  final _appService = AppService();
  final _ticketController = TextEditingController();
  String _ticketQuery = '';
  String? _selectedTripId;

  @override
  void dispose() {
    _ticketController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripsStream = widget.tripsStream ??
        _appService.watchOrganizerTrips(widget.organizerId);
    final bookingsStream = widget.bookingsStream ??
        _appService.watchOrganizerBookings(widget.organizerId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<List<OpenTripModel>>(
          stream: tripsStream,
          builder: (context, tripsSnap) {
            return StreamBuilder<List<BookingModel>>(
              stream: bookingsStream,
              builder: (context, bookingsSnap) {
                final trips = tripsSnap.data ?? [];
                final bookings = bookingsSnap.data ?? [];

                final totalAvailableSlots = trips.fold<int>(
                  0,
                  (sum, t) => sum + t.availableSlots,
                );
                final paidBookings = bookings
                    .where((b) => b.paymentStatus == AppConstants.paymentPaid)
                    .toList();
                final totalParticipants = paidBookings.fold<int>(
                  0,
                  (sum, b) => sum + b.participants,
                );

                final visibleBookings = _filterBookings(bookings);

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      _buildStatsGrid(
                        tripCount: trips.length,
                        availableSlots: totalAvailableSlots,
                        paidCount: paidBookings.length,
                        totalParticipants: totalParticipants,
                      ),
                      const SizedBox(height: 20),
                      _buildTicketChecker(bookings),
                      const SizedBox(height: 20),
                      _buildSectionTitle(
                        'Trip Saya & Sisa Kuota',
                        'Ketuk trip untuk menyaring daftar peserta',
                      ),
                      const SizedBox(height: 10),
                      if (tripsSnap.connectionState == ConnectionState.waiting &&
                          !tripsSnap.hasData)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (trips.isEmpty)
                        _buildEmptyBox(
                          'Belum ada open trip terdaftar untuk ID ${widget.organizerId}.',
                        )
                      else
                        ...trips.map((trip) => _buildTripQuotaCard(trip)),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSectionTitle(
                              'Daftar Peserta',
                              _selectedTripId == null
                                  ? 'Semua peserta pada trip Anda'
                                  : 'Difilter untuk trip terpilih',
                            ),
                          ),
                          if (_selectedTripId != null)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _selectedTripId = null),
                              child: const Text('Tampilkan Semua'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (bookingsSnap.hasError)
                        _buildEmptyBox(
                          'Gagal memuat peserta: ${bookingsSnap.error}',
                        )
                      else if (visibleBookings.isEmpty)
                        _buildEmptyBox(
                          _ticketQuery.isNotEmpty
                              ? 'Kode E-Ticket atau nama peserta tidak ditemukan.'
                              : 'Belum ada peserta yang memesan trip Anda.',
                        )
                      else
                        ...visibleBookings.map(_buildBookingParticipantCard),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  List<BookingModel> _filterBookings(List<BookingModel> bookings) {
    return bookings.where((b) {
      if (_selectedTripId != null && b.tripId != _selectedTripId) {
        return false;
      }
      if (_ticketQuery.isEmpty) return true;
      final q = _ticketQuery.toLowerCase();
      final matchId = b.id.toLowerCase().contains(q) ||
          b.qrCode.toLowerCase().contains(q);
      final matchTrip = b.tripName.toLowerCase().contains(q);
      final matchParticipant = b.participantData.any(
        (p) => p.name.toLowerCase().contains(q),
      );
      return matchId || matchTrip || matchParticipant;
    }).toList();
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
              Icons.tour_rounded,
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
                    'ORGANIZER • ${widget.organizerId.isEmpty ? "-" : widget.organizerId}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.organizerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Kelola kuota trip, peserta, dan verifikasi E-Ticket',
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
        ],
      ),
    );
  }

  Widget _buildStatsGrid({
    required int tripCount,
    required int availableSlots,
    required int paidCount,
    required int totalParticipants,
  }) {
    return Column(
      children: [
        Row(
          children: [
            _statCard(
              'Trip Saya',
              '$tripCount Paket',
              Icons.hiking_rounded,
              AppColors.primary,
            ),
            const SizedBox(width: 10),
            _statCard(
              'Sisa Kuota',
              '$availableSlots Slot',
              Icons.event_seat_rounded,
              AppColors.secondaryDark,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _statCard(
              'Tiket Lunas',
              '$paidCount Booking',
              Icons.verified_rounded,
              AppColors.accentGreen,
            ),
            const SizedBox(width: 10),
            _statCard(
              'Peserta Terkonfirmasi',
              '$totalParticipants Orang',
              Icons.groups_rounded,
              Colors.indigo,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketChecker(List<BookingModel> bookings) {
    final trimmed = _ticketQuery.trim();
    BookingModel? exactMatch;
    if (trimmed.isNotEmpty) {
      for (final b in bookings) {
        if (b.id.toLowerCase() == trimmed.toLowerCase() ||
            b.qrCode.toLowerCase() == trimmed.toLowerCase()) {
          exactMatch = b;
          break;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cek Kode E-Ticket',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Masukkan kode booking (mis. GT-2027-90001) atau nama peserta',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ticketController,
            onChanged: (val) => setState(() => _ticketQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Cari kode E-Ticket / nama peserta...',
              prefixIcon: const Icon(Icons.qr_code_scanner_rounded),
              suffixIcon: _ticketQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _ticketController.clear();
                        setState(() => _ticketQuery = '');
                      },
                    )
                  : null,
            ),
          ),
          if (exactMatch != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (exactMatch.isPaid
                        ? AppColors.accentGreen
                        : AppColors.warning)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: exactMatch.isPaid
                      ? AppColors.accentGreen
                      : AppColors.warning,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    exactMatch.isPaid
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_top_rounded,
                    color: exactMatch.isPaid
                        ? AppColors.accentGreen
                        : AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exactMatch.isPaid
                              ? 'TIKET VALID (${exactMatch.id})'
                              : 'STATUS: ${exactMatch.paymentStatus} (${exactMatch.id})',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: exactMatch.isPaid
                                ? AppColors.accentGreen
                                : AppColors.warning,
                          ),
                        ),
                        Text(
                          '${exactMatch.tripName} • ${exactMatch.participants} peserta',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTripQuotaCard(OpenTripModel trip) {
    final isSelected = _selectedTripId == trip.id;
    final ratio = trip.capacity > 0
        ? (trip.bookedSlots / trip.capacity).clamp(0.0, 1.0)
        : 0.0;
    final lowSlots = trip.availableSlots <= 5;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTripId = isSelected ? null : trip.id;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 68,
                height: 68,
                child: CachedNetworkImage(
                  imageUrl: trip.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.background,
                    child: const Icon(
                      Icons.landscape_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Open Trip ${trip.destinationName}',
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
                          color: (lowSlots
                                  ? AppColors.accentRed
                                  : AppColors.accentGreen)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Sisa ${trip.availableSlots}/${trip.capacity}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: lowSlots
                                ? AppColors.accentRed
                                : AppColors.accentGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormatter.formatShort(trip.date)} • ${trip.duration} • '
                    '${CurrencyFormatter.formatPerPerson(trip.price)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        lowSlots ? AppColors.accentRed : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingParticipantCard(BookingModel b) {
    final isValid = b.paymentStatus == AppConstants.paymentPaid;
    final statusColor = isValid
        ? AppColors.accentGreen
        : (b.isPendingPayment ? AppColors.warning : AppColors.accentRed);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
      ),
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isValid ? 'TIKET VALID (PAID)' : b.paymentStatus,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            b.tripName,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${DateFormatter.formatShort(b.tripDate)} • ${b.participants} peserta • '
            '${CurrencyFormatter.formatRupiah(b.totalPrice)}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (b.participantData.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            ...b.participantData.map(
              (p) => Text(
                '• ${p.name}${p.phone.isNotEmpty ? " (${p.phone})" : ""}',
                style: GoogleFonts.plusJakartaSans(fontSize: 12),
              ),
            ),
          ],
        ],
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
}
