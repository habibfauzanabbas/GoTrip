// GoTrip - lib/data/models/admin_notification_model.dart
import '../../core/utils/date_parser.dart';

class AdminNotificationModel {
  final String id;
  final String type; // NEW_BOOKING | PAYMENT_PAID
  final String bookingId;
  final String travelerUid;
  final String travelerName;
  final String tripId;
  final String tripName;
  final int participants;
  final int totalPrice;
  final String paymentStatus;
  final String? paymentType;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  const AdminNotificationModel({
    required this.id,
    required this.type,
    required this.bookingId,
    required this.travelerUid,
    required this.travelerName,
    required this.tripId,
    required this.tripName,
    required this.participants,
    required this.totalPrice,
    required this.paymentStatus,
    this.paymentType,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  factory AdminNotificationModel.fromJson(Map<String, dynamic> json) {
    return AdminNotificationModel(
      id: json['id'] as String? ?? '',
      type: (json['type'] as String? ?? 'NEW_BOOKING').toUpperCase(),
      bookingId: json['bookingId'] as String? ?? '',
      travelerUid: json['travelerUid'] as String? ?? '',
      travelerName: json['travelerName'] as String? ?? 'Traveler',
      tripId: json['tripId'] as String? ?? '',
      tripName: json['tripName'] as String? ?? '',
      participants: (json['participants'] as num?)?.toInt() ?? 1,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      paymentStatus: (json['paymentStatus'] as String? ?? 'PENDING').toUpperCase(),
      paymentType: json['paymentType'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
      readAt: parseFirestoreDate(json['readAt']),
    );
  }
}
