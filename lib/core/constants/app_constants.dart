// GoTrip - lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'GoTrip';
  static const String appTagline = 'Explore More, Travel Together';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String destinationsCollection = 'destinations';
  static const String openTripsCollection = 'open_trips';
  static const String bookingsCollection = 'bookings';
  static const String reviewsCollection = 'reviews';
  static const String favoritesCollection = 'favorites';
  static const String chatSessionsCollection = 'chat_sessions';
  static const String chatMessagesCollection = 'chat_messages';
  static const String notificationsCollection = 'notifications';
  static const String chatsCollection = 'chats';
  static const String organizersCollection = 'organizers';

  // Booking Status
  static const String bookingConfirmed = 'CONFIRMED';
  static const String bookingPending = 'PENDING';
  static const String bookingPendingPayment = 'PENDING_PAYMENT';
  static const String bookingCancelled = 'CANCELLED';
  static const String bookingCompleted = 'COMPLETED';

  // Payment Status
  static const String paymentPaid = 'PAID';
  static const String paymentPending = 'PENDING';
  static const String paymentUnpaid = 'UNPAID';
  static const String paymentExpired = 'EXPIRED';
  static const String paymentCancelled = 'CANCELLED';
  static const String paymentFailed = 'FAILED';
  static const String paymentRefundRequested = 'REFUND_REQUESTED';
  static const String paymentRefunded = 'REFUNDED';

  // Trip Status
  static const String tripActive = 'active';
  static const String tripCompleted = 'completed';
  static const String tripCancelled = 'cancelled';
  static const String tripFull = 'full';

  // User Roles
  static const String roleUser = 'USER';
  static const String roleOrganizer = 'ORGANIZER';
  static const String roleAdmin = 'ADMIN';

  // Categories
  static const List<Map<String, String>> tripCategories = [
    {'icon': '🏝️', 'label': 'Pantai', 'value': 'pantai'},
    {'icon': '🏔️', 'label': 'Gunung', 'value': 'gunung'},
    {'icon': '🌳', 'label': 'Alam', 'value': 'alam'},
    {'icon': '🏕️', 'label': 'Camping', 'value': 'camping'},
    {'icon': '🤿', 'label': 'Snorkeling', 'value': 'snorkeling'},
    {'icon': '🏛️', 'label': 'Budaya', 'value': 'budaya'},
    {'icon': '🎡', 'label': 'Rekreasi', 'value': 'rekreasi'},
    {'icon': '🕌', 'label': 'Religi', 'value': 'religi'},
  ];

  // Payment Methods
  static const List<Map<String, String>> paymentMethods = [
    {'id': 'bca', 'name': 'BCA', 'type': 'bank', 'icon': '🏦'},
    {'id': 'mandiri', 'name': 'Mandiri', 'type': 'bank', 'icon': '🏦'},
    {'id': 'bri', 'name': 'BRI', 'type': 'bank', 'icon': '🏦'},
    {'id': 'bni', 'name': 'BNI', 'type': 'bank', 'icon': '🏦'},
    {'id': 'gopay', 'name': 'GoPay', 'type': 'ewallet', 'icon': '💳'},
    {'id': 'ovo', 'name': 'OVO', 'type': 'ewallet', 'icon': '💳'},
    {'id': 'dana', 'name': 'DANA', 'type': 'ewallet', 'icon': '💳'},
    {'id': 'qris', 'name': 'QRIS', 'type': 'qris', 'icon': '📱'},
  ];

  // AI Quick Actions
  static const List<Map<String, String>> aiQuickActions = [
    {'icon': '🔎', 'label': 'Cari Open Trip'},
    {'icon': '🏝️', 'label': 'Rekomendasi Wisata'},
    {'icon': '💰', 'label': 'Sesuai Budget'},
    {'icon': '📅', 'label': 'Cari Berdasarkan Tanggal'},
    {'icon': '👥', 'label': 'Untuk Saya dan Teman'},
    {'icon': '🎟️', 'label': 'Cek Booking Saya'},
    {'icon': '🗺️', 'label': 'Wisata Terdekat'},
    {'icon': '🥽', 'label': 'Destinasi dengan VR'},
  ];

  // Booking ID Prefix
  static const String bookingIdPrefix = 'GT';
}
