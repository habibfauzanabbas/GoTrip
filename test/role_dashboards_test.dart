import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gotrip/core/constants/app_constants.dart';
import 'package:gotrip/data/datasources/seed_data.dart';
import 'package:gotrip/data/models/booking_model.dart';
import 'package:gotrip/data/models/destination_model.dart';
import 'package:gotrip/data/models/review_model.dart';
import 'package:gotrip/data/models/user_model.dart';
import 'package:gotrip/services/app_service.dart';
import 'package:gotrip/ui/screens/admin/admin_dashboard_screen.dart';
import 'package:gotrip/ui/screens/main/main_screen.dart';
import 'package:gotrip/ui/screens/organizer/organizer_dashboard_screen.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
    await AppService().initialize();
  });

  group('Firestore Timestamp parsing pada DestinationModel & ReviewModel', () {
    test('DestinationModel dan ReviewModel mendukung Timestamp Firestore', () {
      final ts = Timestamp.fromDate(DateTime.utc(2027, 1, 24));

      final dest = DestinationModel.fromJson({
        'id': 'dest_001',
        'name': 'Gunung Pesawaran',
        'category': 'gunung',
        'rating': 4.6,
        'reviewCount': 84,
        'hasVR': true,
        'createdAt': ts,
      });
      expect(dest.createdAt.toUtc(), DateTime.utc(2027, 1, 24));

      final review = ReviewModel.fromJson({
        'id': 'rev_001',
        'userId': 'u1',
        'userName': 'Andi',
        'tripId': 'trip_008',
        'tripName': 'Open Trip Pulau Pahawang',
        'rating': 5,
        'comment': 'Mantap',
        'createdAt': ts,
      });
      expect(review.createdAt.toUtc(), DateTime.utc(2027, 1, 24));
    });

    test('SeedData openTrips sudah digeser ke awal 2027 (24 Jan - 8 Mar 2027)', () {
      final dates = SeedData.openTrips.map((t) => t.date).toList()..sort();
      expect(dates.first, DateTime(2027, 1, 24));
      expect(dates.last, DateTime(2027, 3, 8));
    });
  });

  group('Navigasi bawah MainScreen sesuai peran', () {
    testWidgets('USER menampilkan navigasi Traveler + FAB GoTrip AI', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: MainScreen(userOverride: SeedData.demoUser)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('My Trip'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('GoTrip AI'), findsOneWidget);
    });

    testWidgets('ORGANIZER menampilkan navigasi Organizer (tanpa tampilan Traveler)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: MainScreen(userOverride: SeedData.demoOrganizer)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Peserta & Tiket'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('GoTrip AI'), findsNothing);
    });

    testWidgets('ADMIN menampilkan navigasi Admin (tanpa tampilan Traveler)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: MainScreen(userOverride: SeedData.demoAdmin)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Transaksi'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('GoTrip AI'), findsNothing);
    });
  });

  group('Dashboard Organizer & Admin', () {
    final sampleBookings = [
      BookingModel(
        id: 'GT-2027-90001',
        userId: 'u_traveler',
        tripId: 'trip_001',
        destinationId: 'dest_001',
        tripName: 'Open Trip Gunung Pesawaran',
        destinationName: 'Gunung Pesawaran',
        organizerId: 'org_001',
        organizerName: 'Lampung Adventure',
        tripDate: DateTime(2027, 1, 24),
        duration: '2 Hari 1 Malam',
        meetingPoint: 'Terminal Rajabasa',
        participants: 2,
        participantData: const [
          ParticipantData(name: 'Budi', phone: '0812', email: 'budi@example.com'),
        ],
        pricePerPerson: 275000,
        totalPrice: 550000,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentStatus: AppConstants.paymentPaid,
        bookingStatus: AppConstants.bookingConfirmed,
        qrCode: 'GT-2027-90001',
        imageUrl: '',
        createdAt: DateTime(2026, 12, 21),
      ),
      BookingModel(
        id: 'GT-2027-90002',
        userId: 'u_traveler',
        tripId: 'trip_002',
        destinationId: 'dest_002',
        tripName: 'Open Trip Gunung Ratai',
        destinationName: 'Gunung Ratai',
        organizerId: 'org_001',
        organizerName: 'Lampung Adventure',
        tripDate: DateTime(2027, 1, 31),
        duration: '1 Hari',
        meetingPoint: 'Terminal Rajabasa',
        participants: 1,
        participantData: const [
          ParticipantData(name: 'Siti', phone: '0813', email: 'siti@example.com'),
        ],
        pricePerPerson: 175000,
        totalPrice: 175000,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentStatus: AppConstants.paymentPending,
        bookingStatus: AppConstants.bookingPendingPayment,
        qrCode: 'GT-2027-90002',
        imageUrl: '',
        createdAt: DateTime(2026, 12, 21),
      ),
      BookingModel(
        id: 'GT-2027-90003',
        userId: 'u_traveler',
        tripId: 'trip_003',
        destinationId: 'dest_003',
        tripName: 'Open Trip Gunung Nirwana',
        destinationName: 'Gunung Nirwana',
        organizerId: 'org_002',
        organizerName: 'Krakatau Explorer',
        tripDate: DateTime(2027, 2, 7),
        duration: '2 Hari 1 Malam',
        meetingPoint: 'Terminal Rajabasa',
        participants: 1,
        participantData: const [],
        pricePerPerson: 325000,
        totalPrice: 325000,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentStatus: AppConstants.paymentExpired,
        bookingStatus: AppConstants.bookingCancelled,
        qrCode: 'GT-2027-90003',
        imageUrl: '',
        createdAt: DateTime(2026, 12, 21),
      ),
    ];

    testWidgets(
      'OrganizerDashboardScreen menampilkan trip, sisa kuota, peserta, dan cek E-Ticket',
      (tester) async {
        final orgTrips = SeedData.openTrips
            .where((t) => t.organizerId == 'org_001')
            .toList();
        final orgBookings = sampleBookings
            .where((b) => b.organizerId == 'org_001')
            .toList();

        await tester.pumpWidget(
          MaterialApp(
            home: OrganizerDashboardScreen(
              organizerId: 'org_001',
              organizerName: 'Lampung Adventure',
              tripsStream: Stream.value(orgTrips),
              bookingsStream: Stream.value(orgBookings),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.text('Trip Saya & Sisa Kuota'), findsOneWidget);
        expect(find.text('Cek Kode E-Ticket'), findsOneWidget);
        expect(find.text('Open Trip Gunung Pesawaran'), findsWidgets);

        await tester.enterText(find.byType(TextField), 'GT-2027-90001');
        await tester.pump();
        expect(find.text('TIKET VALID (GT-2027-90001)'), findsOneWidget);
      },
    );

    testWidgets(
      'AdminDashboardScreen menampilkan jumlah user, trip, transaksi, total PAID, dan list realtime',
      (tester) async {
        final users = <UserModel>[
          SeedData.demoUser,
          SeedData.demoOrganizer,
          SeedData.demoAdmin,
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: AdminDashboardScreen(
              usersStream: Stream.value(users),
              tripsStream: Stream.value(SeedData.openTrips),
              bookingsStream: Stream.value(sampleBookings),
              notificationsStream: Stream.value(const []),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.text('Dashboard Administrator'), findsOneWidget);
        expect(find.text('Jumlah User'), findsOneWidget);
        expect(find.text('Jumlah Trip'), findsOneWidget);
        expect(find.text('Jumlah Transaksi'), findsOneWidget);
        expect(find.text('Total PAID'), findsOneWidget);
        expect(find.text('Rp550.000'), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('GT-2027-90001'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        expect(find.text('GT-2027-90001'), findsOneWidget);
      },
    );
  });
}
