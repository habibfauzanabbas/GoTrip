import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/core/constants/app_constants.dart';
import 'package:gotrip/data/datasources/seed_data.dart';
import 'package:gotrip/data/models/admin_notification_model.dart';
import 'package:gotrip/data/models/booking_model.dart';
import 'package:gotrip/data/models/support_chat_model.dart';
import 'package:gotrip/services/app_service.dart';
import 'package:gotrip/ui/screens/admin/admin_chat_list_screen.dart';
import 'package:gotrip/ui/screens/admin/admin_dashboard_screen.dart';
import 'package:gotrip/ui/screens/admin/admin_notifications_screen.dart';
import 'package:gotrip/ui/screens/chat/support_chat_screen.dart';
import 'package:gotrip/ui/screens/eticket/eticket_screen.dart';
import 'package:gotrip/ui/screens/main/main_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
    await AppService().initialize();
  });

  group('Model Notifikasi Admin & Chat', () {
    test('AdminNotificationModel & SupportChatModel parse Timestamp Firestore', () {
      final ts = Timestamp.fromDate(DateTime.utc(2026, 12, 21, 12, 0));

      final notif = AdminNotificationModel.fromJson({
        'id': 'GT-2027-00001_PAID',
        'type': 'PAYMENT_PAID',
        'bookingId': 'GT-2027-00001',
        'travelerUid': 'u_1',
        'travelerName': 'Rani',
        'tripId': 'trip_008',
        'tripName': 'Open Trip Pulau Pahawang',
        'participants': 2,
        'totalPrice': 700000,
        'paymentStatus': 'PAID',
        'isRead': false,
        'createdAt': ts,
      });

      expect(notif.bookingId, 'GT-2027-00001');
      expect(notif.travelerName, 'Rani');
      expect(notif.participants, 2);
      expect(notif.totalPrice, 700000);
      expect(notif.isRead, isFalse);

      final thread = SupportChatThread.fromJson({
        'travelerUid': 'u_1',
        'travelerName': 'Rani',
        'lastMessage': 'Halo Admin',
        'unreadByAdmin': 3,
        'unreadByTraveler': 0,
        'lastMessageAt': ts,
      });
      expect(thread.unreadByAdmin, 3);
    });
  });

  group('Admin Bell, Notification Detail -> Chat Traveler, dan Chat List', () {
    final sampleNotifications = [
      AdminNotificationModel(
        id: 'GT-2027-00010_NEW_BOOKING',
        type: 'NEW_BOOKING',
        bookingId: 'GT-2027-00010',
        travelerUid: 'uid_rani',
        travelerName: 'Rani Kusuma',
        tripId: 'trip_008',
        tripName: 'Open Trip Pulau Pahawang',
        participants: 2,
        totalPrice: 700000,
        paymentStatus: AppConstants.paymentPending,
        isRead: false,
        createdAt: DateTime(2026, 12, 21, 16, 0),
      ),
      AdminNotificationModel(
        id: 'GT-2027-00010_PAYMENT_PAID',
        type: 'PAYMENT_PAID',
        bookingId: 'GT-2027-00010',
        travelerUid: 'uid_rani',
        travelerName: 'Rani Kusuma',
        tripId: 'trip_008',
        tripName: 'Open Trip Pulau Pahawang',
        participants: 2,
        totalPrice: 700000,
        paymentStatus: AppConstants.paymentPaid,
        isRead: true,
        createdAt: DateTime(2026, 12, 21, 16, 5),
      ),
    ];

    testWidgets(
      'AdminDashboardScreen menampilkan ikon lonceng dengan jumlah unread realtime',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: AdminDashboardScreen(
              usersStream: Stream.value([SeedData.demoUser, SeedData.demoAdmin]),
              tripsStream: Stream.value(SeedData.openTrips),
              bookingsStream: Stream.value(const []),
              notificationsStream: Stream.value(sampleNotifications),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
      },
    );

    testWidgets(
      'Klik notifikasi membuka Detail Booking & menampilkan tombol Chat Traveler',
      (tester) async {
        String? markedReadId;
        final sampleBooking = BookingModel(
          id: 'GT-2027-00010',
          userId: 'uid_rani',
          tripId: 'trip_008',
          destinationId: 'dest_008',
          tripName: 'Open Trip Pulau Pahawang',
          destinationName: 'Pulau Pahawang',
          organizerId: 'org_001',
          organizerName: 'Lampung Adventure',
          tripDate: DateTime(2027, 1, 26),
          duration: '2 Hari 1 Malam',
          meetingPoint: 'Pelabuhan Ketapang',
          participants: 2,
          participantData: const [
            ParticipantData(
              name: 'Rani Kusuma',
              phone: '0812',
              email: 'rani@example.com',
            ),
          ],
          pricePerPerson: 350000,
          totalPrice: 700000,
          paymentMethod: 'MIDTRANS_SNAP',
          paymentStatus: AppConstants.paymentPending,
          bookingStatus: AppConstants.bookingPendingPayment,
          qrCode: 'GT-2027-00010',
          imageUrl: '',
          createdAt: DateTime(2026, 12, 21, 16, 0),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: AdminNotificationsScreen(
              notificationsStream: Stream.value([sampleNotifications.first]),
              onMarkReadOverride: (id) async {
                markedReadId = id;
              },
              bookingStreamFactory: (_) => Stream.value(sampleBooking),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Rani Kusuma'), findsOneWidget);
        expect(find.text('Open Trip Pulau Pahawang'), findsOneWidget);
        expect(find.textContaining('2 peserta'), findsOneWidget);
        expect(find.textContaining('Rp700.000'), findsOneWidget);

        await tester.tap(find.text('Rani Kusuma'));
        await tester.pumpAndSettle();

        expect(markedReadId, 'GT-2027-00010_NEW_BOOKING');
        expect(find.text('Detail Booking'), findsOneWidget);
        expect(find.text('Chat Rani Kusuma'), findsOneWidget);
      },
    );

    testWidgets('Admin memiliki tab Chat & daftar percakapan dengan badge unread',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: MainScreen(userOverride: SeedData.demoAdmin)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Chat'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: AdminChatListScreen(
            threadsStream: Stream.value([
              SupportChatThread(
                travelerUid: 'uid_rani',
                travelerName: 'Rani Kusuma',
                travelerEmail: 'rani@example.com',
                lastMessage: 'Kak, apakah titik kumpul di Dermaga Ketapang?',
                lastSenderRole: 'USER',
                lastMessageAt: DateTime.now(),
                unreadByAdmin: 2,
                unreadByTraveler: 0,
              ),
            ]),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Rani Kusuma'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('Traveler melihat tombol Chat Admin di E-Ticket dan dapat mengirim pesan',
        (tester) async {
      final paidBooking = BookingModel(
        id: 'GT-2027-00010',
        userId: 'uid_rani',
        tripId: 'trip_008',
        destinationId: 'dest_008',
        tripName: 'Open Trip Pulau Pahawang',
        destinationName: 'Pulau Pahawang',
        tripDate: DateTime(2027, 1, 26),
        duration: '2 Hari 1 Malam',
        meetingPoint: 'Pelabuhan Ketapang',
        participants: 2,
        participantData: const [
          ParticipantData(name: 'Rani', phone: '0812', email: 'rani@example.com'),
        ],
        pricePerPerson: 350000,
        totalPrice: 700000,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentStatus: AppConstants.paymentPaid,
        bookingStatus: AppConstants.bookingConfirmed,
        qrCode: 'GT-2027-00010',
        imageUrl: '',
        createdAt: DateTime(2026, 12, 21),
      );

      await tester.pumpWidget(
        MaterialApp(home: ETicketScreen(booking: paidBooking)),
      );
      await tester.pump();

      expect(find.text('Chat Admin'), findsOneWidget);

      String? sentText;
      await tester.pumpWidget(
        MaterialApp(
          home: SupportChatScreen(
            travelerUid: 'uid_rani',
            travelerName: 'Rani',
            initialBookingId: 'GT-2027-00010',
            messagesStream: Stream.value([
              SupportChatMessage(
                id: 'm1',
                senderId: 'uid_rani',
                senderName: 'Rani',
                senderRole: 'USER',
                text: 'Halo Admin, izin tanya keberangkatan.',
                bookingId: 'GT-2027-00010',
                createdAt: DateTime(2026, 12, 21, 16, 10),
              ),
            ]),
            onSendOverride: (text) async {
              sentText = text;
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Terkait booking GT-2027-00010'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Terima kasih Admin');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      expect(sentText, 'Terima kasih Admin');
    });
  });
}
