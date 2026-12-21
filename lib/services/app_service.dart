// GoTrip - lib/services/app_service.dart
// Central service managing Firebase Auth, Firestore realtime streams,
// and offline fallback data for AI Assistant / VR / destinations.

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../data/datasources/seed_data.dart';
import '../data/models/admin_notification_model.dart';
import '../data/models/booking_model.dart';
import '../data/models/chat_models.dart';
import '../data/models/destination_model.dart';
import '../data/models/open_trip_model.dart';
import '../data/models/review_model.dart';
import '../data/models/support_chat_model.dart';
import '../data/models/user_model.dart';

class AppService {
  static final AppService _instance = AppService._internal();
  factory AppService() => _instance;
  AppService._internal();

  final _uuid = const Uuid();

  // Local cache (keeps sync helpers for AI Assistant, Destinations, Reviews, VR)
  List<DestinationModel> _destinations = [];
  List<OpenTripModel> _openTrips = [];
  List<BookingModel> _bookings = [];
  List<ReviewModel> _reviews = [];
  final List<ChatSession> _chatSessions = [];
  final List<ChatMessage> _chatMessages = [];
  UserModel? _currentUser;
  final Set<String> _favoriteIds = {};

  bool _initialized = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _destinationsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _tripsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reviewsSub;

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // =====================================================
  // INITIALIZATION
  // =====================================================
  Future<void> initialize() async {
    if (_initialized) return;
    _destinations = List.from(SeedData.destinations);
    _openTrips = List.from(SeedData.openTrips);
    _reviews = List.from(SeedData.reviews);
    _bookings = [];

    if (_isFirebaseReady) {
      await _syncCurrentUserFromFirebase();
      _listenDestinationsCache();
      _listenOpenTripsCache();
      _listenReviewsCache();
    }

    _initialized = true;
  }

  void _listenDestinationsCache() {
    _destinationsSub?.cancel();
    _destinationsSub = _db
        .collection(AppConstants.destinationsCollection)
        .snapshots()
        .listen(
      (snapshot) {
        if (snapshot.docs.isEmpty) return;
        _destinations = snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = data['id'] ?? doc.id;
          return DestinationModel.fromJson(data);
        }).toList()
          ..sort((a, b) => a.id.compareTo(b.id));
      },
      onError: (e) {
        debugPrint('Firestore destinations listener error: $e');
      },
    );
  }

  void _listenReviewsCache() {
    _reviewsSub?.cancel();
    _reviewsSub = _db
        .collection(AppConstants.reviewsCollection)
        .snapshots()
        .listen(
      (snapshot) {
        if (snapshot.docs.isEmpty) return;
        _reviews = snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = data['id'] ?? doc.id;
          return ReviewModel.fromJson(data);
        }).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      },
      onError: (e) {
        debugPrint('Firestore reviews listener error: $e');
      },
    );
  }

  void _listenOpenTripsCache() {
    _tripsSub?.cancel();
    _tripsSub = _db
        .collection(AppConstants.openTripsCollection)
        .snapshots()
        .listen(
      (snapshot) {
        if (snapshot.docs.isEmpty) return;
        _openTrips = snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = data['id'] ?? doc.id;
          return OpenTripModel.fromJson(data);
        }).toList();
      },
      onError: (e) {
        debugPrint('Firestore open_trips listener error: $e');
      },
    );
  }

  Future<void> _syncCurrentUserFromFirebase() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) {
      _currentUser = null;
      return;
    }
    _currentUser = await _loadOrCreateUserProfile(fbUser);
  }

  Future<UserModel> _loadOrCreateUserProfile(User fbUser, {String? fallbackName}) async {
    final docRef = _db.collection(AppConstants.usersCollection).doc(fbUser.uid);
    final snap = await docRef.get();

    if (snap.exists && snap.data() != null) {
      final data = Map<String, dynamic>.from(snap.data()!);
      data['id'] = fbUser.uid;
      return UserModel.fromJson(data);
    }

    final displayName = (fallbackName != null && fallbackName.trim().isNotEmpty)
        ? fallbackName.trim()
        : (fbUser.displayName?.trim().isNotEmpty == true
            ? fbUser.displayName!.trim()
            : (fbUser.email?.split('@').first ?? 'Traveler'));

    final newProfile = UserModel(
      id: fbUser.uid,
      name: displayName,
      email: fbUser.email ?? '',
      phone: fbUser.phoneNumber ?? '',
      role: AppConstants.roleUser,
      createdAt: DateTime.now(),
    );

    await docRef.set({
      'id': fbUser.uid,
      'name': newProfile.name,
      'email': newProfile.email,
      'phone': newProfile.phone,
      'role': AppConstants.roleUser,
      'organizerId': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return newProfile;
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }

  // =====================================================
  // AUTH (Firebase Auth Email/Password)
  // =====================================================
  UserModel? get currentUser => _currentUser;

  bool get isSignedIn =>
      _isFirebaseReady ? _auth.currentUser != null : _currentUser != null;

  Future<UserModel> refreshUserProfile() async {
    if (!_isFirebaseReady) {
      if (_currentUser == null) throw Exception('Belum login');
      return _currentUser!;
    }
    await _syncCurrentUserFromFirebase();
    if (_currentUser == null) throw Exception('Belum login');
    return _currentUser!;
  }

  Future<UserModel> register(String name, String email, String password) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (!_isFirebaseReady) {
      throw Exception('Firebase belum diinisialisasi.');
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Exception('Gagal membuat akun.');
      }
      await user.updateDisplayName(cleanName);
      _currentUser = await _loadOrCreateUserProfile(user, fallbackName: cleanName);
      return _currentUser!;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  Future<UserModel> login(String email, String password) async {
    final cleanEmail = email.trim();
    if (!_isFirebaseReady) {
      throw Exception('Firebase belum diinisialisasi.');
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Exception('Gagal masuk ke akun.');
      }
      _currentUser = await _loadOrCreateUserProfile(user);
      return _currentUser!;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    if (_isFirebaseReady) {
      await _auth.signOut();
    }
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
  // OPEN TRIPS (Firestore realtime + local cache fallback)
  // =====================================================
  Stream<List<OpenTripModel>> watchOpenTrips() {
    if (!_isFirebaseReady) {
      return Stream.value(getAllOpenTrips());
    }
    return _db
        .collection(AppConstants.openTripsCollection)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return getAllOpenTrips();
      }
      final trips = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        return OpenTripModel.fromJson(data);
      }).toList();
      _openTrips = trips;
      return trips.where((t) => t.status == 'active').toList();
    });
  }

  Stream<OpenTripModel?> watchOpenTripById(String tripId) {
    if (!_isFirebaseReady) {
      return Stream.value(getOpenTripById(tripId));
    }
    return _db
        .collection(AppConstants.openTripsCollection)
        .doc(tripId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) {
        return getOpenTripById(tripId);
      }
      final data = Map<String, dynamic>.from(doc.data()!);
      data['id'] = data['id'] ?? doc.id;
      return OpenTripModel.fromJson(data);
    });
  }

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
  // BOOKINGS (Firestore realtime streams)
  // =====================================================
  BookingModel _bookingFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = data['id'] ?? doc.id;
    return BookingModel.fromJson(data);
  }

  Stream<List<BookingModel>> watchUserBookings() {
    if (!_isFirebaseReady) {
      return Stream.value(getUserBookings());
    }
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.bookingsCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final items = snap.docs.map(_bookingFromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _bookings = items;
      return items;
    });
  }

  Stream<BookingModel?> watchBookingById(String bookingId) {
    if (!_isFirebaseReady) {
      return Stream.value(getBookingById(bookingId));
    }
    return _db
        .collection(AppConstants.bookingsCollection)
        .doc(bookingId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return _bookingFromDoc(doc);
    });
  }

  /// Khusus role ORGANIZER: memantau trip miliknya secara realtime
  Stream<List<OpenTripModel>> watchOrganizerTrips(String organizerId) {
    if (!_isFirebaseReady || organizerId.isEmpty) {
      return Stream.value(
        _openTrips.where((t) => t.organizerId == organizerId).toList(),
      );
    }
    return _db
        .collection(AppConstants.openTripsCollection)
        .where('organizerId', isEqualTo: organizerId)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        return OpenTripModel.fromJson(data);
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
    });
  }

  /// Khusus role ORGANIZER: memantau booking untuk trip miliknya
  Stream<List<BookingModel>> watchOrganizerBookings(String organizerId) {
    if (!_isFirebaseReady || organizerId.isEmpty) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.bookingsCollection)
        .where('organizerId', isEqualTo: organizerId)
        .snapshots()
        .map((snap) {
      return snap.docs.map(_bookingFromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Khusus role ADMIN: memantau semua transaksi secara realtime
  Stream<List<BookingModel>> watchAllBookings() {
    if (!_isFirebaseReady) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.bookingsCollection)
        .snapshots()
        .map((snap) {
      return snap.docs.map(_bookingFromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Khusus role ADMIN: memantau seluruh pengguna terdaftar secara realtime
  Stream<List<UserModel>> watchAllUsers() {
    if (!_isFirebaseReady) {
      return Stream.value([
        SeedData.demoUser,
        SeedData.demoOrganizer,
        SeedData.demoAdmin,
      ]);
    }
    return _db
        .collection(AppConstants.usersCollection)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        return UserModel.fromJson(data);
      }).toList();
    });
  }

  List<BookingModel> getUserBookings() {
    if (_currentUser == null) return [];
    return _bookings.where((b) => b.userId == _currentUser!.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<BookingModel> getUpcomingBookings() {
    return getUserBookings()
        .where((b) =>
            (b.bookingStatus == AppConstants.bookingConfirmed ||
                b.bookingStatus == AppConstants.bookingPendingPayment ||
                b.paymentStatus == AppConstants.paymentPending) &&
            b.tripDate.isAfter(DateTime.now().subtract(const Duration(days: 1))))
        .toList();
  }

  List<BookingModel> getCompletedBookings() {
    return getUserBookings()
        .where((b) =>
            b.bookingStatus == AppConstants.bookingCompleted ||
            (b.bookingStatus == AppConstants.bookingConfirmed &&
                b.tripDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))))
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

  /// Fallback simulasi hanya dipakai jika PAYMENT_MODE=simulation (offline demo).
  Future<BookingModel> createSimulatedBooking({
    required String tripId,
    required int participants,
    required List<ParticipantData> participantData,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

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
      organizerId: trip.organizerId,
      organizerName: trip.organizerName,
      tripDate: trip.date,
      duration: trip.duration,
      meetingPoint: trip.meetingPoint,
      participants: participants,
      participantData: participantData,
      pricePerPerson: trip.price,
      totalPrice: trip.price * participants,
      paymentMethod: 'SIMULATION',
      paymentStatus: AppConstants.paymentPaid,
      bookingStatus: AppConstants.bookingConfirmed,
      qrCode: bookingId,
      imageUrl: trip.imageUrl,
      paidAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    _bookings.add(booking);
    final tripIndex = _openTrips.indexWhere((t) => t.id == tripId);
    if (tripIndex != -1) {
      _openTrips[tripIndex] = _openTrips[tripIndex].copyWith(
        bookedSlots: _openTrips[tripIndex].bookedSlots + participants,
        availableSlots: _openTrips[tripIndex].availableSlots - participants,
      );
    }
    return booking;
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
    if (_currentUser == null) throw Exception('Silakan login terlebih dahulu');

    final reviewId = 'rev_${_uuid.v4().substring(0, 8)}';
    final review = ReviewModel(
      id: reviewId,
      userId: _currentUser!.id,
      userName: _currentUser!.name,
      tripId: tripId,
      tripName: tripName,
      rating: rating,
      comment: comment,
      photos: photos,
      createdAt: DateTime.now(),
    );

    if (_isFirebaseReady) {
      await _db.collection(AppConstants.reviewsCollection).doc(reviewId).set({
        'id': reviewId,
        'userId': review.userId,
        'userName': review.userName,
        'userPhotoUrl': review.userPhotoUrl,
        'tripId': review.tripId,
        'tripName': review.tripName,
        'rating': review.rating,
        'comment': review.comment,
        'photos': review.photos,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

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

  // =====================================================
  // ADMIN NOTIFICATIONS (Firestore realtime, dibuat oleh server Vercel)
  // =====================================================
  Stream<List<AdminNotificationModel>> watchAdminNotifications() {
    if (!_isFirebaseReady) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.notificationsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        return AdminNotificationModel.fromJson(data);
      }).toList();
    });
  }

  Future<void> markAdminNotificationRead(String notificationId) async {
    if (!_isFirebaseReady || notificationId.isEmpty) return;
    await _db
        .collection(AppConstants.notificationsCollection)
        .doc(notificationId)
        .update({
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAllAdminNotificationsRead(List<String> ids) async {
    if (!_isFirebaseReady || ids.isEmpty) return;
    final batch = _db.batch();
    for (final id in ids) {
      final ref = _db.collection(AppConstants.notificationsCollection).doc(id);
      batch.update(ref, {
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  // =====================================================
  // DIRECT SUPPORT CHAT (Traveler <-> Admin di chats/{travelerUid}/messages)
  // Terpisah dari chatbot Gemini (Asisten GoTrip).
  // =====================================================
  Stream<SupportChatThread?> watchSupportThread(String travelerUid) {
    if (!_isFirebaseReady || travelerUid.isEmpty) {
      return Stream.value(null);
    }
    return _db
        .collection(AppConstants.chatsCollection)
        .doc(travelerUid)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      final data = Map<String, dynamic>.from(doc.data()!);
      data['travelerUid'] = data['travelerUid'] ?? doc.id;
      return SupportChatThread.fromJson(data);
    });
  }

  Stream<List<SupportChatThread>> watchAllSupportThreads() {
    if (!_isFirebaseReady) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.chatsCollection)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['travelerUid'] = data['travelerUid'] ?? doc.id;
        return SupportChatThread.fromJson(data);
      }).toList();
    });
  }

  Stream<List<SupportChatMessage>> watchSupportMessages(String travelerUid) {
    if (!_isFirebaseReady || travelerUid.isEmpty) {
      return Stream.value([]);
    }
    return _db
        .collection(AppConstants.chatsCollection)
        .doc(travelerUid)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        return SupportChatMessage.fromJson(data);
      }).toList();
    });
  }

  Future<void> sendSupportMessage({
    required String travelerUid,
    required String travelerName,
    String? travelerEmail,
    required String text,
    String? bookingId,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      throw Exception('Pesan tidak boleh kosong.');
    }
    if (cleanText.length > 1000) {
      throw Exception('Pesan terlalu panjang (maksimal 1000 karakter).');
    }
    if (!_isFirebaseReady) {
      throw Exception('Firebase belum diinisialisasi.');
    }

    final fbUser = _auth.currentUser;
    final user = _currentUser;
    if (fbUser == null || user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final isAdminSender = user.role.toUpperCase() == AppConstants.roleAdmin;
    final threadRef =
        _db.collection(AppConstants.chatsCollection).doc(travelerUid);
    final msgRef = threadRef.collection('messages').doc();

    final batch = _db.batch();
    batch.set(
      threadRef,
      {
        'travelerUid': travelerUid,
        if (!isAdminSender || travelerName.isNotEmpty)
          'travelerName': travelerName,
        if (travelerEmail != null && travelerEmail.isNotEmpty)
          'travelerEmail': travelerEmail,
        'lastMessage': cleanText,
        'lastSenderRole': isAdminSender ? 'ADMIN' : 'USER',
        'lastMessageAt': FieldValue.serverTimestamp(),
        if (isAdminSender)
          'unreadByTraveler': FieldValue.increment(1)
        else
          'unreadByAdmin': FieldValue.increment(1),
        if (isAdminSender) 'unreadByAdmin': 0 else 'unreadByTraveler': 0,
      },
      SetOptions(merge: true),
    );

    batch.set(msgRef, {
      'id': msgRef.id,
      'senderId': fbUser.uid,
      'senderName': user.name,
      'senderRole': isAdminSender ? 'ADMIN' : 'USER',
      'text': cleanText,
      if (bookingId != null && bookingId.isNotEmpty) 'bookingId': bookingId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> markSupportThreadRead({
    required String travelerUid,
    required bool byAdmin,
  }) async {
    if (!_isFirebaseReady || travelerUid.isEmpty) return;
    final threadRef =
        _db.collection(AppConstants.chatsCollection).doc(travelerUid);
    final snap = await threadRef.get();
    if (!snap.exists) return;

    await threadRef.update({
      if (byAdmin) 'unreadByAdmin': 0 else 'unreadByTraveler': 0,
    });
  }
}
