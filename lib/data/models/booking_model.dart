// GoTrip - lib/data/models/booking_model.dart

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
  final DateTime tripDate;
  final String duration;
  final String meetingPoint;
  final int participants;
  final List<ParticipantData> participantData;
  final int pricePerPerson;
  final int totalPrice;
  final String paymentMethod;
  final String paymentStatus;
  final String bookingStatus;
  final String qrCode;
  final String imageUrl;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.tripId,
    required this.destinationId,
    required this.tripName,
    required this.destinationName,
    required this.tripDate,
    required this.duration,
    required this.meetingPoint,
    required this.participants,
    required this.participantData,
    required this.pricePerPerson,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.bookingStatus,
    required this.qrCode,
    required this.imageUrl,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      tripId: json['tripId'] as String? ?? '',
      destinationId: json['destinationId'] as String? ?? '',
      tripName: json['tripName'] as String? ?? '',
      destinationName: json['destinationName'] as String? ?? '',
      tripDate: json['tripDate'] != null
          ? DateTime.parse(json['tripDate'] as String)
          : DateTime.now(),
      duration: json['duration'] as String? ?? '',
      meetingPoint: json['meetingPoint'] as String? ?? '',
      participants: json['participants'] as int? ?? 0,
      participantData: (json['participantData'] as List?)
              ?.map((e) => ParticipantData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pricePerPerson: json['pricePerPerson'] as int? ?? 0,
      totalPrice: json['totalPrice'] as int? ?? 0,
      paymentMethod: json['paymentMethod'] as String? ?? '',
      paymentStatus: json['paymentStatus'] as String? ?? 'UNPAID',
      bookingStatus: json['bookingStatus'] as String? ?? 'PENDING',
      qrCode: json['qrCode'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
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
      'tripDate': tripDate.toIso8601String(),
      'duration': duration,
      'meetingPoint': meetingPoint,
      'participants': participants,
      'participantData': participantData.map((e) => e.toJson()).toList(),
      'pricePerPerson': pricePerPerson,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'bookingStatus': bookingStatus,
      'qrCode': qrCode,
      'imageUrl': imageUrl,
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
    DateTime? tripDate,
    String? duration,
    String? meetingPoint,
    int? participants,
    List<ParticipantData>? participantData,
    int? pricePerPerson,
    int? totalPrice,
    String? paymentMethod,
    String? paymentStatus,
    String? bookingStatus,
    String? qrCode,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tripId: tripId ?? this.tripId,
      destinationId: destinationId ?? this.destinationId,
      tripName: tripName ?? this.tripName,
      destinationName: destinationName ?? this.destinationName,
      tripDate: tripDate ?? this.tripDate,
      duration: duration ?? this.duration,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      participants: participants ?? this.participants,
      participantData: participantData ?? this.participantData,
      pricePerPerson: pricePerPerson ?? this.pricePerPerson,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      qrCode: qrCode ?? this.qrCode,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
