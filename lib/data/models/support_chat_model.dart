// GoTrip - lib/data/models/support_chat_model.dart
import '../../core/utils/date_parser.dart';

class SupportChatThread {
  final String travelerUid;
  final String travelerName;
  final String travelerEmail;
  final String lastMessage;
  final String lastSenderRole;
  final DateTime lastMessageAt;
  final int unreadByAdmin;
  final int unreadByTraveler;

  const SupportChatThread({
    required this.travelerUid,
    required this.travelerName,
    required this.travelerEmail,
    required this.lastMessage,
    required this.lastSenderRole,
    required this.lastMessageAt,
    required this.unreadByAdmin,
    required this.unreadByTraveler,
  });

  factory SupportChatThread.fromJson(Map<String, dynamic> json) {
    return SupportChatThread(
      travelerUid: json['travelerUid'] as String? ?? '',
      travelerName: json['travelerName'] as String? ?? 'Traveler',
      travelerEmail: json['travelerEmail'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      lastSenderRole: (json['lastSenderRole'] as String? ?? 'USER').toUpperCase(),
      lastMessageAt: parseFirestoreDate(json['lastMessageAt']) ?? DateTime.now(),
      unreadByAdmin: (json['unreadByAdmin'] as num?)?.toInt() ?? 0,
      unreadByTraveler: (json['unreadByTraveler'] as num?)?.toInt() ?? 0,
    );
  }
}

class SupportChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String text;
  final String? bookingId;
  final DateTime createdAt;

  const SupportChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    this.bookingId,
    required this.createdAt,
  });

  bool get isAdmin => senderRole.toUpperCase() == 'ADMIN';

  factory SupportChatMessage.fromJson(Map<String, dynamic> json) {
    return SupportChatMessage(
      id: json['id'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      senderRole: (json['senderRole'] as String? ?? 'USER').toUpperCase(),
      text: json['text'] as String? ?? '',
      bookingId: json['bookingId'] as String?,
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
    );
  }
}
