// GoTrip - lib/services/app_service.dart
// Central service managing data access with offline/demo mode support.

import '../data/models/destination_model.dart';
import '../data/models/open_trip_model.dart';
import '../data/models/booking_model.dart';
import '../data/models/review_model.dart';
import '../data/models/user_model.dart';
import '../data/models/chat_models.dart';
import '../data/datasources/seed_data.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';

class AppService {
  static final AppService _instance = AppService._internal();
  factory AppService() => _instance;
  AppService._internal();

  final _uuid = const Uuid();

  // In-memory data store (presentation/offline mode)
  List<DestinationModel> _destinations = [];
  List<OpenTripModel> _openTrips = [];
  List<BookingModel> _bookings = [];
  List<ReviewModel> _reviews = [];
  final List<ChatSession> _chatSessions = [];
  final List<ChatMessage> _chatMessages = [];
  UserModel? _currentUser;
  final Set<String> _favoriteIds = {};

  bool _initialized = false;

  // =====================================================
  // INITIALIZATION
  // =====================================================
  Future<void> initialize() async {
    if (_initialized) return;
    _destinations = List.from(SeedData.destinations);
    _openTrips = List.from(SeedData.openTrips);
    _reviews = List.from(SeedData.reviews);
    _bookings = [];
    _currentUser = SeedData.demoUser;
    _initialized = true;
  }

  // =====================================================
  // AUTH
  // =====================================================
  UserModel? get currentUser => _currentUser;

  Future<UserModel> loginDemo({String role = 'USER'}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    switch (role) {
      case 'ORGANIZER':
        _currentUser = SeedData.demoOrganizer;
        break;
      case 'ADMIN':
        _currentUser = SeedData.demoAdmin;
        break;
      default:
        _currentUser = SeedData.demoUser;
    }
    return _currentUser!;
  }

  Future<UserModel> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _currentUser = UserModel(
      id: 'user_${_uuid.v4().substring(0, 8)}',
      name: name,
      email: email,
      phone: '',
      role: 'USER',
      createdAt: DateTime.now(),
    );
    return _currentUser!;
  }

  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _currentUser = SeedData.demoUser;
    return _currentUser!;
  }

  void logout() {
    _currentUser = null;
  }

  // =====================================================
  // FAVORITES
  // =====================================================
  bool isFavorite(String tripId) => _favoriteIds.contains(tripId);

  bool toggleFavorite(String tripId) {
    if (_favoriteIds.contains(tripId)) {
      _favoriteIds.remove(tripId);
      return false;
    } else {
      _favoriteIds.add(tripId);
      return true;
    }
  }

  List<OpenTripModel> getFavoriteTrips() {
    return _openTrips.where((t) => _favoriteIds.contains(t.id)).toList();
  }

  // =====================================================
  // DESTINATIONS
  // =====================================================
  List<DestinationModel> getAllDestinations() => List.unmodifiable(_destinations);

  DestinationModel? getDestinationById(String id) {
    try {
      return _destinations.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  List<DestinationModel> getDestinationsByCategory(String category) {
    final cat = category.toLowerCase().trim();
    return _destinations.where((d) => d.category.toLowerCase() == cat).toList();
  }

  List<DestinationModel> getVRDestinations() {
    return _destinations.where((d) => d.hasVR).toList();
  }

  List<DestinationModel> searchDestinations(String query) {
    var q = query.toLowerCase().trim();
    if (q.startsWith('gn.') || q.startsWith('gn ')) {
      q = q.replaceFirst(RegExp(r'^gn\.?\s*'), 'gunung ');
    }
    final cleanQuery = q.replaceAll('gunung ', '').replaceAll('pulau ', '').replaceAll('pantai ', '');

    return _destinations.where((d) {
      final nameLower = d.name.toLowerCase();
      final locLower = d.location.toLowerCase();
      final catLower = d.category.toLowerCase();
      final descLower = d.description.toLowerCase();
      return nameLower.contains(q) ||
          (cleanQuery.isNotEmpty && nameLower.contains(cleanQuery)) ||
          locLower.contains(q) ||
          catLower.contains(q) ||
          descLower.contains(q);
    }).toList();
  }

  // =====================================================
  // OPEN TRIPS
  // =====================================================
  List<OpenTripModel> getAllOpenTrips() =>
      _openTrips.where((t) => t.status == 'active').toList();

  OpenTripModel? getOpenTripById(String id) {
    try {
      return _openTrips.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  List<OpenTripModel> getPopularTrips() {
    final trips = getAllOpenTrips();
    trips.sort((a, b) => b.rating.compareTo(a.rating));
    return trips.take(5).toList();
  }

  List<OpenTripModel> getNearestTrips() {
    final trips = getAllOpenTrips();
    trips.sort((a, b) => a.date.compareTo(b.date));
    return trips.take(5).toList();
  }

  List<OpenTripModel> getTripsByDestination(String destinationId) {
    return _openTrips
        .where((t) => t.destinationId == destinationId && t.status == 'active')
        .toList();
  }

  List<OpenTripModel> searchTrips({
    String? query,
    String? category,
    int? maxPrice,
    int? minPrice,
    String? location,
    double? minRating,
    bool? hasSlots,
  }) {
    var results = getAllOpenTrips();

    if (query != null && query.trim().isNotEmpty) {
      var q = query.toLowerCase().trim();
      if (q.startsWith('gn.') || q.startsWith('gn ')) {
        q = q.replaceFirst(RegExp(r'^gn\.?\s*'), 'gunung ');
      }
      final cleanQuery = q.replaceAll('gunung ', '').replaceAll('pulau ', '').replaceAll('pantai ', '');

      results = results.where((t) {
        final nameLower = t.destinationName.toLowerCase();
        final meetLower = t.meetingPoint.toLowerCase();
        final descLower = t.description.toLowerCase();
        final catLower = t.category.toLowerCase();
        return nameLower.contains(q) ||
            (cleanQuery.isNotEmpty && nameLower.contains(cleanQuery)) ||
            meetLower.contains(q) ||
            descLower.contains(q) ||
            catLower.contains(q);
      }).toList();
    }

    if (category != null && category.isNotEmpty && category != 'Semua') {
      final cat = category.toLowerCase().trim();
      results = results.where((t) => t.category.toLowerCase() == cat).toList();
    }

    if (maxPrice != null) {
      results = results.where((t) => t.price <= maxPrice).toList();
    }

    if (minPrice != null) {
      results = results.where((t) => t.price >= minPrice).toList();
    }

    if (location != null && location.isNotEmpty) {
      final loc = location.toLowerCase();
      results = results.where((t) =>
          t.meetingPoint.toLowerCase().contains(loc)).toList();
    }

    if (minRating != null) {
      results = results.where((t) => t.rating >= minRating).toList();
    }

    if (hasSlots == true) {
      results = results.where((t) => t.availableSlots > 0).toList();
    }

    return results;
  }

  List<OpenTripModel> getRecommendedTrips({
    int? budget,
    String? category,
    int? participants,
  }) {
    var results = getAllOpenTrips();

    if (budget != null) {
      results = results.where((t) => t.price <= budget).toList();
    }
    if (category != null && category.isNotEmpty && category != 'Semua') {
      final cat = category.toLowerCase().trim();
      results = results.where((t) => t.category.toLowerCase() == cat).toList();
    }
    if (participants != null) {
      results = results.where((t) => t.availableSlots >= participants).toList();
    }

    results.sort((a, b) => b.rating.compareTo(a.rating));
    return results;
  }

  // =====================================================
  // BOOKINGS
  // =====================================================
  List<BookingModel> getUserBookings() {
    if (_currentUser == null) return [];
    return _bookings.where((b) => b.userId == _currentUser!.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<BookingModel> getUpcomingBookings() {
    return getUserBookings()
        .where((b) =>
            b.bookingStatus == AppConstants.bookingConfirmed &&
            b.tripDate.isAfter(DateTime.now()))
        .toList();
  }

  List<BookingModel> getCompletedBookings() {
    return getUserBookings()
        .where((b) =>
            b.bookingStatus == AppConstants.bookingCompleted ||
            (b.bookingStatus == AppConstants.bookingConfirmed &&
                b.tripDate.isBefore(DateTime.now())))
        .toList();
  }

  List<BookingModel> getCancelledBookings() {
    return getUserBookings()
        .where((b) => b.bookingStatus == AppConstants.bookingCancelled)
        .toList();
  }

  BookingModel? getBookingById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<BookingModel> createBooking({
    required String tripId,
    required int participants,
    required List<ParticipantData> participantData,
    required String paymentMethod,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final trip = getOpenTripById(tripId);
    if (trip == null) throw Exception('Open trip tidak ditemukan');
    if (trip.availableSlots < participants) {
      throw Exception('Jumlah peserta melebihi slot yang tersedia');
    }
    if (_currentUser == null) throw Exception('Silakan login terlebih dahulu');

    final bookingId =
        '${AppConstants.bookingIdPrefix}-${DateTime.now().year}-${(_bookings.length + 1).toString().padLeft(5, '0')}';

    final booking = BookingModel(
      id: bookingId,
      userId: _currentUser!.id,
      tripId: tripId,
      destinationId: trip.destinationId,
      tripName: 'Open Trip ${trip.destinationName}',
      destinationName: trip.destinationName,
      tripDate: trip.date,
      duration: trip.duration,
      meetingPoint: trip.meetingPoint,
      participants: participants,
      participantData: participantData,
      pricePerPerson: trip.price,
      totalPrice: trip.price * participants,
      paymentMethod: paymentMethod,
      paymentStatus: AppConstants.paymentPaid,
      bookingStatus: AppConstants.bookingConfirmed,
      qrCode: bookingId,
      imageUrl: trip.imageUrl,
      createdAt: DateTime.now(),
    );

    _bookings.add(booking);

    // Update trip slots
    final tripIndex = _openTrips.indexWhere((t) => t.id == tripId);
    if (tripIndex != -1) {
      final updatedTrip = _openTrips[tripIndex].copyWith(
        bookedSlots: _openTrips[tripIndex].bookedSlots + participants,
        availableSlots: _openTrips[tripIndex].availableSlots - participants,
      );
      _openTrips[tripIndex] = updatedTrip;
    }

    return booking;
  }

  Future<void> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) throw Exception('Booking tidak ditemukan');

    final booking = _bookings[idx];
    _bookings[idx] = booking.copyWith(
      bookingStatus: AppConstants.bookingCancelled,
      paymentStatus: AppConstants.paymentRefunded,
    );

    // Restore slots
    final tripIdx = _openTrips.indexWhere((t) => t.id == booking.tripId);
    if (tripIdx != -1) {
      final trip = _openTrips[tripIdx];
      _openTrips[tripIdx] = trip.copyWith(
        bookedSlots: trip.bookedSlots - booking.participants,
        availableSlots: trip.availableSlots + booking.participants,
      );
    }
  }

  // =====================================================
  // REVIEWS
  // =====================================================
  List<ReviewModel> getReviewsByTrip(String tripId) {
    return _reviews.where((r) => r.tripId == tripId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<ReviewModel> addReview({
    required String tripId,
    required String tripName,
    required double rating,
    required String comment,
    List<String> photos = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (_currentUser == null) throw Exception('Silakan login terlebih dahulu');

    final review = ReviewModel(
      id: 'rev_${_uuid.v4().substring(0, 8)}',
      userId: _currentUser!.id,
      userName: _currentUser!.name,
      tripId: tripId,
      tripName: tripName,
      rating: rating,
      comment: comment,
      photos: photos,
      createdAt: DateTime.now(),
    );

    _reviews.add(review);
    return review;
  }

  // =====================================================
  // CHAT
  // =====================================================
  List<ChatSession> getChatSessions() {
    if (_currentUser == null) return [];
    return _chatSessions
        .where((s) => s.userId == _currentUser!.id)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  ChatSession createChatSession() {
    final session = ChatSession(
      sessionId: 'chat_${_uuid.v4().substring(0, 8)}',
      userId: _currentUser?.id ?? 'guest',
      title: 'Percakapan Baru',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _chatSessions.add(session);
    return session;
  }

  List<ChatMessage> getChatMessages(String sessionId) {
    return _chatMessages
        .where((m) => m.sessionId == sessionId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  void addChatMessage(ChatMessage message) {
    _chatMessages.add(message);
    // Update session
    final idx = _chatSessions.indexWhere((s) => s.sessionId == message.sessionId);
    if (idx != -1) {
      final session = _chatSessions[idx];
      _chatSessions[idx] = ChatSession(
        sessionId: session.sessionId,
        userId: session.userId,
        title: session.title,
        lastMessage: message.message,
        createdAt: session.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

  void deleteChatSession(String sessionId) {
    _chatSessions.removeWhere((s) => s.sessionId == sessionId);
    _chatMessages.removeWhere((m) => m.sessionId == sessionId);
  }
}
