// GoTrip - lib/data/models/booking_model.dart
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_parser.dart';
import '../../core/utils/destination_image_resolver.dart';

class ParticipantData {
  final String name;
  final String phone;
  final String email;

  const ParticipantData({
    required this.name,
    required this.phone,
    required this.email,
  });

  factory ParticipantData.fromJson(Map<String, dynamic> json) {
    return ParticipantData(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'email': email,
      };
}

class BookingModel {
  final String id;
  final String userId;
  final String tripId;
  final String destinationId;
  final String tripName;
  final String destinationName;
  final String organizerId;
  final String organizerName;
  final DateTime tripDate;
  final String duration;
  final String meetingPoint;
  final int participants;
  final List<ParticipantData> participantData;
  final int pricePerPerson;
  final int totalPrice;
  final String paymentMethod;
  final String? paymentType;
  final String paymentStatus;
  final String bookingStatus;
  final String? midtransTransactionStatus;
  final String? transactionId;
  final String? redirectUrl;
  final String? snapToken;
  final bool slotReleased;
  final String qrCode;
  final String imageUrl;
  final DateTime? expiresAt;
  final DateTime? paidAt;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.tripId,
    required this.destinationId,
    required this.tripName,
    required this.destinationName,
    this.organizerId = '',
    this.organizerName = '',
    required this.tripDate,
    required this.duration,
    required this.meetingPoint,
    required this.participants,
    required this.participantData,
    required this.pricePerPerson,
    required this.totalPrice,
    required this.paymentMethod,
    this.paymentType,
    required this.paymentStatus,
    required this.bookingStatus,
    this.midtransTransactionStatus,
    this.transactionId,
    this.redirectUrl,
    this.snapToken,
    this.slotReleased = false,
    required this.qrCode,
    required this.imageUrl,
    this.expiresAt,
    this.paidAt,
    required this.createdAt,
  });

  bool get isPaid => paymentStatus.toUpperCase() == AppConstants.paymentPaid;

  bool get isPendingPayment =>
      paymentStatus.toUpperCase() == AppConstants.paymentPending;

  bool get isExpiredByTime =>
      expiresAt != null && DateTime.now().isAfter(expiresAt!);

  bool get canContinuePayment =>
      isPendingPayment &&
      !isExpiredByTime &&
      redirectUrl != null &&
      redirectUrl!.startsWith('https://');

  String get displayPaymentLabel {
    if (paymentType != null && paymentType!.isNotEmpty) {
      return paymentType!.replaceAll('_', ' ').toUpperCase();
    }
    if (paymentMethod.isNotEmpty) return paymentMethod;
    return 'MIDTRANS SNAP';
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final tripId = json['tripId'] as String? ?? '';
    final destinationId = json['destinationId'] as String? ?? '';
    final tripName = json['tripName'] as String? ?? '';
    final destinationName = json['destinationName'] as String? ?? '';
    final resolvedImageUrl = DestinationImageResolver.resolveImageUrl(
      id: tripId,
      destinationId: destinationId,
      name: destinationName.isNotEmpty ? destinationName : tripName,
      fallbackUrl: json['imageUrl'] as String?,
    );

    return BookingModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      tripId: tripId,
      destinationId: destinationId,
      tripName: tripName,
      destinationName: destinationName,
      organizerId: json['organizerId'] as String? ?? '',
      organizerName: json['organizerName'] as String? ?? '',
      tripDate: parseFirestoreDate(json['tripDate']) ?? DateTime.now(),
      duration: json['duration'] as String? ?? '',
      meetingPoint: json['meetingPoint'] as String? ?? '',
      participants: (json['participants'] as num?)?.toInt() ?? 0,
      participantData: (json['participantData'] as List?)
              ?.map((e) => ParticipantData.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      pricePerPerson: (json['pricePerPerson'] as num?)?.toInt() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      paymentMethod: json['paymentMethod'] as String? ?? 'MIDTRANS_SNAP',
      paymentType: json['paymentType'] as String?,
      paymentStatus: (json['paymentStatus'] as String? ?? AppConstants.paymentPending).toUpperCase(),
      bookingStatus: (json['bookingStatus'] as String? ?? AppConstants.bookingPendingPayment).toUpperCase(),
      midtransTransactionStatus: json['midtransTransactionStatus'] as String?,
      transactionId: json['transactionId'] as String?,
      redirectUrl: json['redirectUrl'] as String?,
      snapToken: json['snapToken'] as String?,
      slotReleased: json['slotReleased'] as bool? ?? false,
      qrCode: json['qrCode'] as String? ?? (json['id'] as String? ?? ''),
      imageUrl: resolvedImageUrl,
      expiresAt: parseFirestoreDate(json['expiresAt']),
      paidAt: parseFirestoreDate(json['paidAt']),
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'tripId': tripId,
      'destinationId': destinationId,
      'tripName': tripName,
      'destinationName': destinationName,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'tripDate': tripDate.toIso8601String(),
      'duration': duration,
      'meetingPoint': meetingPoint,
      'participants': participants,
      'participantData': participantData.map((e) => e.toJson()).toList(),
      'pricePerPerson': pricePerPerson,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentType': paymentType,
      'paymentStatus': paymentStatus,
      'bookingStatus': bookingStatus,
      'midtransTransactionStatus': midtransTransactionStatus,
      'transactionId': transactionId,
      'redirectUrl': redirectUrl,
      'snapToken': snapToken,
      'slotReleased': slotReleased,
      'qrCode': qrCode,
      'imageUrl': imageUrl,
      if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
      if (paidAt != null) 'paidAt': paidAt!.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  BookingModel copyWith({
    String? id,
    String? userId,
    String? tripId,
    String? destinationId,
    String? tripName,
    String? destinationName,
    String? organizerId,
    String? organizerName,
    DateTime? tripDate,
    String? duration,
    String? meetingPoint,
    int? participants,
    List<ParticipantData>? participantData,
    int? pricePerPerson,
    int? totalPrice,
    String? paymentMethod,
    String? paymentType,
    String? paymentStatus,
    String? bookingStatus,
    String? midtransTransactionStatus,
    String? transactionId,
    String? redirectUrl,
    String? snapToken,
    bool? slotReleased,
    String? qrCode,
    String? imageUrl,
    DateTime? expiresAt,
    DateTime? paidAt,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tripId: tripId ?? this.tripId,
      destinationId: destinationId ?? this.destinationId,
      tripName: tripName ?? this.tripName,
      destinationName: destinationName ?? this.destinationName,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      tripDate: tripDate ?? this.tripDate,
      duration: duration ?? this.duration,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      participants: participants ?? this.participants,
      participantData: participantData ?? this.participantData,
      pricePerPerson: pricePerPerson ?? this.pricePerPerson,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentType: paymentType ?? this.paymentType,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      midtransTransactionStatus:
          midtransTransactionStatus ?? this.midtransTransactionStatus,
      transactionId: transactionId ?? this.transactionId,
      redirectUrl: redirectUrl ?? this.redirectUrl,
      snapToken: snapToken ?? this.snapToken,
      slotReleased: slotReleased ?? this.slotReleased,
      qrCode: qrCode ?? this.qrCode,
      imageUrl: imageUrl ?? this.imageUrl,
      expiresAt: expiresAt ?? this.expiresAt,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
