import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/core/constants/app_constants.dart';
import 'package:gotrip/data/models/booking_model.dart';
import 'package:gotrip/data/models/open_trip_model.dart';
import 'package:gotrip/ui/screens/eticket/eticket_screen.dart';

void main() {
  group('BookingModel Firestore & payment parsing', () {
    test('parses Timestamp fields and Midtrans status accurately', () {
      final now = DateTime.utc(2026, 12, 21, 8, 0, 0);
      final expires = now.add(const Duration(minutes: 30));

      final booking = BookingModel.fromJson({
        'id': 'GT-2026-00001',
        'userId': 'uid_123',
        'tripId': 'trip_001',
        'destinationId': 'dest_001',
        'tripName': 'Open Trip Gunung Pesawaran',
        'destinationName': 'Gunung Pesawaran',
        'organizerId': 'org_001',
        'organizerName': 'Lampung Adventure',
        'tripDate': Timestamp.fromDate(now),
        'duration': '2 Hari 1 Malam',
        'meetingPoint': 'Terminal Rajabasa',
        'participants': 2,
        'participantData': [
          {'name': 'Budi', 'phone': '08123', 'email': 'budi@example.com'},
        ],
        'pricePerPerson': 275000,
        'totalPrice': 550000,
        'paymentMethod': 'MIDTRANS_SNAP',
        'paymentType': 'bank_transfer',
        'paymentStatus': 'PAID',
        'bookingStatus': 'CONFIRMED',
        'redirectUrl': 'https://app.sandbox.midtrans.com/snap/v4/redirection/abc',
        'slotReleased': false,
        'qrCode': 'GT-2026-00001',
        'imageUrl': 'https://example.com/a.jpg',
        'expiresAt': Timestamp.fromDate(expires),
        'paidAt': Timestamp.fromDate(now),
        'createdAt': Timestamp.fromDate(now),
      });

      expect(booking.id, 'GT-2026-00001');
      expect(booking.isPaid, isTrue);
      expect(booking.isPendingPayment, isFalse);
      expect(booking.totalPrice, 550000);
      expect(booking.displayPaymentLabel, 'BANK TRANSFER');
      expect(booking.organizerId, 'org_001');
      expect(booking.expiresAt?.toUtc(), expires);
      expect(booking.paidAt?.toUtc(), now);
    });

    test('canContinuePayment returns true only for active HTTPS pending bookings', () {
      final futureExpiry = DateTime.now().add(const Duration(minutes: 15));
      final pastExpiry = DateTime.now().subtract(const Duration(minutes: 5));

      final pendingValid = BookingModel.fromJson({
        'id': 'GT-2026-00002',
        'paymentStatus': AppConstants.paymentPending,
        'bookingStatus': AppConstants.bookingPendingPayment,
        'redirectUrl': 'https://app.sandbox.midtrans.com/snap/v4/redirection/xyz',
        'expiresAt': futureExpiry.toIso8601String(),
      });
      expect(pendingValid.canContinuePayment, isTrue);

      final pendingExpired = pendingValid.copyWith(expiresAt: pastExpiry);
      expect(pendingExpired.canContinuePayment, isFalse);

      final pendingHttp = pendingValid.copyWith(redirectUrl: 'http://insecure.example');
      expect(pendingHttp.canContinuePayment, isFalse);
    });
  });

  group('OpenTripModel Firestore parsing', () {
    test('parses Timestamp and numeric fields safely', () {
      final tripDate = DateTime.utc(2026, 11, 20);
      final trip = OpenTripModel.fromJson({
        'id': 'trip_008',
        'destinationId': 'dest_008',
        'destinationName': 'Pulau Pahawang',
        'organizerId': 'org_001',
        'organizerName': 'Lampung Adventure',
        'date': Timestamp.fromDate(tripDate),
        'endDate': Timestamp.fromDate(tripDate),
        'duration': '2 Hari 1 Malam',
        'price': 350000,
        'capacity': 20,
        'bookedSlots': 12,
        'availableSlots': 8,
        'meetingPoint': 'Pelabuhan Ketapang',
        'facilities': ['Kapal PP'],
        'itinerary': [],
        'imageUrl': 'https://example.com/pahawang.jpg',
        'status': 'active',
        'rating': 4.8,
        'reviewCount': 10,
        'category': 'pantai',
        'description': 'Trip Pahawang',
        'createdAt': Timestamp.fromDate(tripDate),
      });

      expect(trip.id, 'trip_008');
      expect(trip.price, 350000);
      expect(trip.availableSlots, 8);
      expect(trip.date.toUtc(), tripDate);
    });
  });

  group('ETicketScreen payment guard', () {
    testWidgets('blocks QR ticket when paymentStatus is PENDING', (tester) async {
      final pendingBooking = BookingModel(
        id: 'GT-2026-00099',
        userId: 'uid_test',
        tripId: 'trip_001',
        destinationId: 'dest_001',
        tripName: 'Open Trip Gunung Pesawaran',
        destinationName: 'Gunung Pesawaran',
        tripDate: DateTime(2026, 12, 30),
        duration: '2 Hari 1 Malam',
        meetingPoint: 'Terminal Rajabasa',
        participants: 1,
        participantData: const [
          ParticipantData(name: 'Tester', phone: '0812', email: 't@example.com'),
        ],
        pricePerPerson: 275000,
        totalPrice: 275000,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentStatus: AppConstants.paymentPending,
        bookingStatus: AppConstants.bookingPendingPayment,
        qrCode: 'GT-2026-00099',
        imageUrl: '',
        createdAt: DateTime(2026, 12, 21),
      );

      await tester.pumpWidget(
        MaterialApp(home: ETicketScreen(booking: pendingBooking)),
      );

      expect(find.text('E-Ticket Belum Tersedia'), findsOneWidget);
      expect(find.textContaining('PENDING'), findsOneWidget);
      expect(find.text('Scan QR Saat Check-in Keberangkatan'), findsNothing);
    });
  });
}
