// GoTrip - lib/services/ai_service.dart
// GoTrip AI Assistant with intent detection, context memory, and data integration.

import 'package:uuid/uuid.dart';
import '../data/models/open_trip_model.dart';
import '../data/models/destination_model.dart';
import '../data/models/chat_models.dart';
import '../core/utils/currency_formatter.dart';
import 'app_service.dart';

enum GoTripIntent {
  searchOpenTrip,
  searchDestination,
  recommendOpenTrip,
  recommendGunung,
  recommendPantai,
  listAllTrips,
  budgetRecommendation,
  dateSearch,
  checkPrice,
  checkSlot,
  checkFacility,
  destinationInfo,
  createBooking,
  checkBooking,
  cancelBooking,
  vrSearch,
  generalChat,
}

class AIService {
  final AppService _appService;
  final _uuid = const Uuid();

  // Context memory
  OpenTripModel? _lastMentionedTrip;
  String? _lastDestinationContext;
  int? _lastParticipantCount;

  AIService(this._appService);

  void setDestinationContext(String destinationId) {
    _lastDestinationContext = destinationId;
    final trips = _appService.getTripsByDestination(destinationId);
    if (trips.isNotEmpty) _lastMentionedTrip = trips.first;
  }

  void setTripContext(OpenTripModel trip) {
    _lastMentionedTrip = trip;
    _lastDestinationContext = trip.destinationId;
  }

  void clearContext() {
    _lastMentionedTrip = null;
    _lastDestinationContext = null;
    _lastParticipantCount = null;
  }

  /// Process user message and generate response
  Future<ChatMessage> processMessage(String userMessage, String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final normalized = _normalizeText(userMessage);
    var detectedDest = _findDestinationInText(normalized);
    if (detectedDest != null) {
      _lastDestinationContext = detectedDest.id;
      final trips = _appService.getTripsByDestination(detectedDest.id);
      if (trips.isNotEmpty) {
        _lastMentionedTrip = trips.first;
      }
    } else if (_lastDestinationContext != null) {
      detectedDest = _appService.getDestinationById(_lastDestinationContext!);
    }

    final intent = _detectIntent(normalized, detectedDest);
    final response = _generateResponse(intent, userMessage, detectedDest);

    return ChatMessage(
      messageId: 'msg_${_uuid.v4().substring(0, 8)}',
      sessionId: sessionId,
      sender: 'assistant',
      message: response['message'] as String,
      createdAt: DateTime.now(),
      metadata: response['metadata'] as Map<String, dynamic>?,
    );
  }

  String _normalizeText(String text) {
    var s = text.toLowerCase().trim();
    // Normalize abbreviations
    s = s.replaceAll(RegExp(r'\bgn\b\.?'), 'gunung');
    s = s.replaceAll(RegExp(r'\bpt\b\.?'), 'pantai');
    s = s.replaceAll(RegExp(r'\bpl\b\.?'), 'pulau');
    return s;
  }

  DestinationModel? _findDestinationInText(String text) {
    final destinations = _appService.getAllDestinations();

    // Map of special aliases
    const aliases = {
      'pesawaran': 'dest_001',
      'ratai': 'dest_002',
      'nirwana': 'dest_003',
      'seribu': 'dest_004',
      'rajabasa': 'dest_005',
      'pesagi': 'dest_006',
      'tanggamus': 'dest_007',
      'pahawang': 'dest_008',
      'tegal mas': 'dest_009',
      'tegalmas': 'dest_009',
      'mahitam': 'dest_010',
      'pantai mutun': 'dest_011',
      'sari ringgung': 'dest_012',
      'ringgung': 'dest_012',
      'ketapang': 'dest_013',
      'pulau mutun': 'dest_014',
      'mutun': 'dest_011',
    };

    for (final entry in aliases.entries) {
      if (text.contains(entry.key)) {
        return _appService.getDestinationById(entry.value);
      }
    }

    for (final dest in destinations) {
      final nameLower = dest.name.toLowerCase();
      final cleanName = nameLower
          .replaceAll('gunung ', '')
          .replaceAll('pantai ', '')
          .replaceAll('pulau ', '');

      if (text.contains(nameLower) || (cleanName.length > 3 && text.contains(cleanName))) {
        return dest;
      }
    }

    return null;
  }

  GoTripIntent _detectIntent(String m, DestinationModel? detectedDest) {
    // Specific destination mentioned with action
    if (_containsAny(m, ['vr', '360', 'virtual', 'preview', 'kacamata'])) {
      return GoTripIntent.vrSearch;
    }
    if (_containsAny(m, ['cek booking', 'booking saya', 'status booking', 'tiket saya', 'pesanan saya'])) {
      return GoTripIntent.checkBooking;
    }
    if (_containsAny(m, ['batal', 'cancel', 'batalkan'])) {
      return GoTripIntent.cancelBooking;
    }
    if (_containsAny(m, ['mau booking', 'mau ikut', 'mau join', 'pesan tiket', 'daftar trip', 'booking'])) {
      final match = RegExp(r'(\d+)\s*orang').firstMatch(m);
      if (match != null) _lastParticipantCount = int.tryParse(match.group(1)!);
      return GoTripIntent.createBooking;
    }
    if (_containsAny(m, ['berapa harga', 'harganya', 'biaya', 'tarif', 'ongkos'])) {
      return GoTripIntent.checkPrice;
    }
    if (_containsAny(m, ['slot', 'kuota', 'tersedia', 'kosong', 'sisa'])) {
      return GoTripIntent.checkSlot;
    }
    if (_containsAny(m, ['fasilitas', 'include', 'dapat apa', 'termasuk', 'fasilitasnya'])) {
      return GoTripIntent.checkFacility;
    }
    if (_containsAny(m, ['budget', 'anggaran', 'murah', 'terjangkau', 'hemat'])) {
      return GoTripIntent.budgetRecommendation;
    }
    if (_containsAny(m, ['jadwal', 'tanggal', 'kapan', 'minggu ini', 'bulan ini'])) {
      return GoTripIntent.dateSearch;
    }

    // List categories
    if (_containsAny(m, ['trip gunung', 'wisata gunung', 'rekomendasi gunung', 'semua gunung', 'daftar gunung'])) {
      return GoTripIntent.recommendGunung;
    }
    if (_containsAny(m, ['trip pantai', 'wisata pantai', 'rekomendasi pantai', 'semua pantai', 'daftar pantai', 'pulau'])) {
      return GoTripIntent.recommendPantai;
    }
    if (_containsAny(m, ['list trip', 'daftar trip', 'semua trip', 'ada trip apa', 'pilihan trip', 'paket trip'])) {
      return GoTripIntent.listAllTrips;
    }

    // Recommendation
    if (_containsAny(m, ['rekomendasi', 'saran', 'suggest', 'terbaik', 'populer', 'favorit'])) {
      return GoTripIntent.recommendOpenTrip;
    }

    // If destination is explicitly mentioned, return searchOpenTrip
    if (detectedDest != null) {
      return GoTripIntent.searchOpenTrip;
    }

    if (_containsAny(m, ['open trip', 'trip ke', 'cari trip', 'wisata'])) {
      return GoTripIntent.searchOpenTrip;
    }

    if (_containsAny(m, ['destinasi', 'tempat', 'lokasi', 'tentang', 'info'])) {
      return GoTripIntent.destinationInfo;
    }

    return GoTripIntent.generalChat;
  }

  Map<String, dynamic> _generateResponse(
    GoTripIntent intent,
    String rawMessage,
    DestinationModel? detectedDest,
  ) {
    switch (intent) {
      case GoTripIntent.searchOpenTrip:
        return _handleSearchTrip(detectedDest, rawMessage);
      case GoTripIntent.recommendGunung:
        return _handleCategoryTrips('gunung', 'Gunung di Lampung');
      case GoTripIntent.recommendPantai:
        return _handleCategoryTrips('pantai', 'Pantai & Pulau di Lampung');
      case GoTripIntent.listAllTrips:
        return _handleListAllTrips();
      case GoTripIntent.checkPrice:
        return _handleCheckPrice(detectedDest);
      case GoTripIntent.checkSlot:
        return _handleCheckSlot(detectedDest);
      case GoTripIntent.checkFacility:
        return _handleCheckFacility(detectedDest);
      case GoTripIntent.budgetRecommendation:
        return _handleBudgetRecommendation(rawMessage);
      case GoTripIntent.recommendOpenTrip:
        return _handleRecommendation(rawMessage);
      case GoTripIntent.createBooking:
        return _handleCreateBooking(rawMessage, detectedDest);
      case GoTripIntent.checkBooking:
        return _handleCheckBooking();
      case GoTripIntent.cancelBooking:
        return _handleCancelBooking();
      case GoTripIntent.vrSearch:
        return _handleVRSearch(detectedDest);
      case GoTripIntent.destinationInfo:
        return _handleDestinationInfo(detectedDest, rawMessage);
      case GoTripIntent.dateSearch:
        return _handleDateSearch();
      case GoTripIntent.searchDestination:
        return _handleSearchDestination(rawMessage);
      default:
        return _handleGeneralChat(rawMessage);
    }
  }

  Map<String, dynamic> _handleSearchTrip(DestinationModel? dest, String rawMessage) {
    if (dest != null) {
      final trips = _appService.getTripsByDestination(dest.id);
      if (trips.isNotEmpty) {
        final trip = trips.first;
        _lastMentionedTrip = trip;
        return {
          'message': 'Ketemu! Berikut jadwal Open Trip untuk **${dest.name}**:\n\n'
              '📅 Tanggal: ${_formatDate(trip.date)}\n'
              '⏱️ Durasi: ${trip.duration}\n'
              '💰 Harga: ${CurrencyFormatter.formatPerPerson(trip.price)}\n'
              '👥 Sisa Slot: ${trip.availableSlots} dari ${trip.capacity} orang\n'
              '📍 Meeting Point: ${trip.meetingPoint}\n'
              '⭐ Rating: ${trip.rating} (${trip.reviewCount} ulasan)\n'
              '${dest.hasVR ? "🥽 Pratinjau VR 360° siap dijelajahi!" : ""}',
          'metadata': {
            'tripCard': trip.toJson(),
            'vrDestination': dest.hasVR ? dest.toJson() : null,
            'actions': [
              'Lihat Detail Trip',
              if (dest.hasVR) 'Buka VR 360°',
              'Cek Fasilitas',
              'Mau Booking',
            ],
          },
        };
      }
    }

    final allTrips = _appService.getAllOpenTrips();
    return {
      'message': 'Berikut beberapa open trip terpopuler yang tersedia saat ini. '
          'Kamu juga bisa sebutkan nama gunung (seperti GN Pesawaran, Ratai, Rajabasa) '
          'atau pantai (seperti Pahawang, Tegal Mas, Sari Ringgung)! 😊',
      'metadata': {
        'tripCards': allTrips.take(4).map((t) => t.toJson()).toList(),
        'actions': [
          'Trip Gunung 🏔️',
          'Trip Pantai 🏖️',
          'Trip dengan VR 360° 🥽',
          'Trip Murah (<500rb)',
        ],
      },
    };
  }

  Map<String, dynamic> _handleCategoryTrips(String category, String label) {
    final trips = _appService.getAllOpenTrips()
        .where((t) => t.category.toLowerCase() == category.toLowerCase())
        .toList();

    return {
      'message': 'Berikut daftar lengkap paket Open Trip **$label** yang tersedia:\n\n'
          'Pilih salah satu trip di bawah untuk melihat detail itinerary, fasilitas, dan slot yang tersisa! ✨',
      'metadata': {
        'tripCards': trips.map((t) => t.toJson()).toList(),
        'actions': [
          category == 'gunung' ? 'Lihat Trip Pantai 🏖️' : 'Lihat Trip Gunung 🏔️',
          'Trip dengan VR 360° 🥽',
          'Cek Jadwal Terdekat',
        ],
      },
    };
  }

  Map<String, dynamic> _handleListAllTrips() {
    final allTrips = _appService.getAllOpenTrips();
    return {
      'message': 'Total ada **${allTrips.length} Open Trip** aktif di Lampung (7 Wisata Gunung & 7 Wisata Pantai/Pulau):\n\n'
          '🏔️ **Gunung**: GN Pesawaran, GN Ratai, GN Nirwana, GN Seribu, GN Rajabasa, GN Pesagi, GN Tanggamus\n\n'
          '🏖️ **Pantai**: Pahawang, Tegal Mas, Mahitam, Pantai Mutun, Sari Ringgung, Ketapang, Pulau Mutun\n\n'
          'Silakan pilih atau tanyakan trip yang kamu inginkan!',
      'metadata': {
        'tripCards': allTrips.take(6).map((t) => t.toJson()).toList(),
        'actions': [
          'Semua Trip Gunung 🏔️',
          'Semua Trip Pantai 🏖️',
          'Cek VR 360° 🥽',
        ],
      },
    };
  }

  Map<String, dynamic> _handleCheckPrice(DestinationModel? dest) {
    final trip = (dest != null ? _appService.getTripsByDestination(dest.id).firstOrNull : null) ??
        _lastMentionedTrip;

    if (trip != null) {
      return {
        'message': 'Biaya Open Trip **${trip.destinationName}** adalah '
            '**${CurrencyFormatter.formatPerPerson(trip.price)}**.\n\n'
            '💵 Rincian estimasi:\n'
            '• 1 orang: ${CurrencyFormatter.formatRupiah(trip.price)}\n'
            '• 2 orang: ${CurrencyFormatter.formatRupiah(trip.price * 2)}\n'
            '• 4 orang: ${CurrencyFormatter.formatRupiah(trip.price * 4)}\n\n'
            'Sudah termasuk pemandu, tiket masuk, dan dokumentasi! Mau langsung booking?',
        'metadata': {
          'tripCard': trip.toJson(),
          'actions': ['Mau Booking', 'Cek Fasilitas', 'Cek Sisa Slot'],
        },
      };
    }

    return {
      'message': 'Kamu ingin cek harga open trip yang mana? '
          'Misalnya: *Berapa harga trip Pahawang?* atau *Harga open trip GN Pesawaran?*',
      'metadata': {
        'actions': ['Harga GN Pesawaran', 'Harga Pahawang', 'Harga Tegal Mas'],
      },
    };
  }

  Map<String, dynamic> _handleCheckSlot(DestinationModel? dest) {
    final trip = (dest != null ? _appService.getTripsByDestination(dest.id).firstOrNull : null) ??
        _lastMentionedTrip;

    if (trip != null) {
      final isUrgent = trip.availableSlots <= 4;
      return {
        'message': 'Status kuota untuk Open Trip **${trip.destinationName}**:\n\n'
            '👥 Total Kapasitas: ${trip.capacity} orang\n'
            '✅ Sudah Terisi: ${trip.bookedSlots} orang\n'
            '🟢 **Slot Tersedia: ${trip.availableSlots} orang**\n\n'
            '${isUrgent ? "⚡ Slot hampir habis! Segera amankan kuotamu sekarang!" : "Slot masih cukup aman untuk grup kamu!"}',
        'metadata': {
          'tripCard': trip.toJson(),
          'actions': trip.availableSlots > 0 ? ['Mau Booking Sekarang', 'Lihat Detail Trip'] : [],
        },
      };
    }

    return {
      'message': 'Open trip mana yang ingin kamu cek slotnya? '
          'Sebutkan nama destinasi seperti GN Ratai, Pahawang, atau Mahitam.',
      'metadata': null,
    };
  }

  Map<String, dynamic> _handleCheckFacility(DestinationModel? dest) {
    final trip = (dest != null ? _appService.getTripsByDestination(dest.id).firstOrNull : null) ??
        _lastMentionedTrip;

    if (trip != null) {
      final facilityList = trip.facilities.map((f) => '  ✓ $f').join('\n');
      return {
        'message': 'Fasilitas include Open Trip **${trip.destinationName}**:\n\n$facilityList\n\n'
            'Semua sudah diurus oleh tour organizer terpercaya GoTrip! 🎒',
        'metadata': {
          'tripCard': trip.toJson(),
          'actions': ['Cek Harga', 'Mau Booking Sekarang'],
        },
      };
    }

    return {
      'message': 'Kamu ingin cek fasilitas open trip apa? Sebutkan nama destinasinya ya!',
      'metadata': null,
    };
  }

  Map<String, dynamic> _handleBudgetRecommendation(String rawMessage) {
    int? budget;
    final match = RegExp(r'(\d+)').firstMatch(rawMessage);
    if (match != null) {
      budget = int.tryParse(match.group(1)!);
      if (budget != null && budget < 1000) budget *= 1000;
      if (budget != null && budget < 10000) budget *= 1000;
    }

    final trips = _appService.getRecommendedTrips(budget: budget);
    if (trips.isEmpty) {
      return {
        'message': 'Belum ada open trip dengan budget di bawah '
            '${budget != null ? CurrencyFormatter.formatRupiah(budget) : ""}. '
            'Rata-rata trip hemat kami mulai dari Rp 180.000 (seperti Pantai Mutun atau Ketapang)!',
        'metadata': {
          'actions': ['Trip Hemat (<300rb)', 'Rekomendasi Trip Pantai', 'Semua Trip'],
        },
      };
    }

    return {
      'message': budget != null
          ? 'Berikut open trip pilihan dengan budget di bawah **${CurrencyFormatter.formatRupiah(budget)}**:'
          : 'Berikut rekomendasi open trip hemat & terjangkau:',
      'metadata': {
        'tripCards': trips.take(4).map((t) => t.toJson()).toList(),
        'actions': ['Trip Gunung 🏔️', 'Trip Pantai 🏖️'],
      },
    };
  }

  Map<String, dynamic> _handleRecommendation(String rawMessage) {
    final m = rawMessage.toLowerCase();
    String? category;
    if (m.contains('pantai') || m.contains('pulau') || m.contains('laut')) category = 'pantai';
    if (m.contains('gunung') || m.contains('daki') || m.contains('puncak')) category = 'gunung';

    final trips = _appService.getRecommendedTrips(category: category);
    return {
      'message': category != null
          ? 'Berikut rekomendasi open trip **${category.toUpperCase()}** rating tertinggi di Lampung:'
          : 'Berikut rekomendasi open trip terfavorit dengan rating terbaik:',
      'metadata': {
        'tripCards': trips.take(4).map((t) => t.toJson()).toList(),
        'actions': [
          'Trip Gunung 🏔️',
          'Trip Pantai 🏖️',
          'Yang Ada VR 360° 🥽',
        ],
      },
    };
  }

  Map<String, dynamic> _handleCreateBooking(String rawMessage, DestinationModel? dest) {
    final trip = (dest != null ? _appService.getTripsByDestination(dest.id).firstOrNull : null) ??
        _lastMentionedTrip;

    if (trip == null) {
      return {
        'message': 'Mau booking open trip yang mana? '
            'Silakan pilih dari daftar berikut atau sebutkan tujuannya (misal: *Booking Pahawang untuk 2 orang*):',
        'metadata': {
          'tripCards': _appService.getAllOpenTrips().take(3).map((t) => t.toJson()).toList(),
        },
      };
    }

    final match = RegExp(r'(\d+)\s*orang').firstMatch(rawMessage);
    int participants = _lastParticipantCount ?? 1;
    if (match != null) {
      participants = int.tryParse(match.group(1)!) ?? participants;
      _lastParticipantCount = participants;
    }

    final total = trip.price * participants;
    return {
      'message': 'Siap! Berikut ringkasan pemesanan Open Trip:\n\n'
          '🏝️ **${trip.destinationName}**\n'
          '📅 Tanggal: ${_formatDate(trip.date)}\n'
          '👥 Jumlah Peserta: **$participants orang**\n'
          '💰 Biaya per orang: ${CurrencyFormatter.formatPerPerson(trip.price)}\n'
          '💳 **Total Biaya: ${CurrencyFormatter.formatRupiah(total)}**\n\n'
          'Tekan tombol **Lanjut ke Checkout** di bawah untuk memilih metode pembayaran!',
      'metadata': {
        'tripCard': trip.toJson(),
        'bookingData': {
          'tripId': trip.id,
          'participants': participants,
          'total': total,
        },
        'actions': ['Lanjut ke Checkout 🚀', 'Ganti Jumlah Peserta', 'Batal'],
      },
    };
  }

  Map<String, dynamic> _handleCheckBooking() {
    final bookings = _appService.getUpcomingBookings();
    if (bookings.isEmpty) {
      return {
        'message': 'Kamu belum memiliki pemesanan aktif saat ini. '
            'Mau saya carikan rekomendasi open trip seru akhir pekan ini? 😊',
        'metadata': {
          'actions': ['Rekomendasi Trip', 'Trip Gunung Terdekat', 'Trip Pantai'],
        },
      };
    }

    final b = bookings.first;
    return {
      'message': 'Kamu memiliki **${bookings.length} booking aktif**:\n\n'
          '📍 Destinasi: **${b.tripName}**\n'
          '📅 Tanggal: ${_formatDate(b.tripDate)}\n'
          '👥 Peserta: ${b.participants} orang\n'
          '💳 Status Bayar: **${b.paymentStatus == 'PAID' ? 'LUNAS ✅' : 'MENUNGGU PEMBAYARAN ⏳'}**\n'
          '🎫 Status Tiket: ${b.bookingStatus}',
      'metadata': {
        'actions': ['Lihat Tiket', 'Cari Trip Lain'],
      },
    };
  }

  Map<String, dynamic> _handleCancelBooking() {
    final bookings = _appService.getUpcomingBookings();
    if (bookings.isEmpty) {
      return {
        'message': 'Kamu tidak memiliki pesanan aktif yang perlu dibatalkan.',
        'metadata': null,
      };
    }

    return {
      'message': 'Untuk pembatalan booking **${bookings.first.tripName}**, '
          'kamu dapat melakukannya melalui halaman Pesanan Saya sebelum H-3 keberangkatan.',
      'metadata': {
        'actions': ['Buka Pesanan Saya', 'Hubungi CS'],
      },
    };
  }

  Map<String, dynamic> _handleVRSearch(DestinationModel? dest) {
    if (dest != null && dest.hasVR) {
      return {
        'message': '🥽 Pratinjau VR 360° untuk **${dest.name}** tersedia!\n\n'
            'Kamu bisa menjelajahi sudut panorama 360°, merasakan keindahan puncaknya/pantainya, '
            'dan mengaktifkan mode Gyroscope ponsel kamu langsung!',
        'metadata': {
          'vrDestination': dest.toJson(),
          'actions': ['Buka VR 360° Sekarang 🥽', 'Lihat Jadwal Trip'],
        },
      };
    }

    final vrDests = _appService.getVRDestinations();
    return {
      'message': 'Berikut destinasi wisata Lampung yang mendukung fitur **VR 360° Virtual Tour**:\n\n'
          '🏔️ **Gunung**: GN Pesawaran, GN Ratai, GN Seribu, GN Rajabasa, GN Pesagi\n'
          '🏖️ **Pantai**: Pulau Pahawang, Pulau Tegal Mas, Pantai Mutun, Pantai Sari Ringgung\n\n'
          'Pilih destinasi di bawah untuk langsung mencoba pengalaman VR 360°!',
      'metadata': {
        'destinations': vrDests.take(4).map((d) => d.toJson()).toList(),
        'actions': [
          'VR GN Pesawaran',
          'VR Pahawang',
          'VR Tegal Mas',
          'VR GN Rajabasa',
        ],
      },
    };
  }

  Map<String, dynamic> _handleDestinationInfo(DestinationModel? dest, String rawMessage) {
    if (dest != null) {
      return {
        'message': '📍 **${dest.name}** (${dest.category.toUpperCase()})\n\n'
            '${dest.description}\n\n'
            '📌 Lokasi: ${dest.location}\n'
            '⭐ Rating: ${dest.rating} (${dest.reviewCount} ulasan)\n'
            '🎒 Aktivitas: ${dest.facilities.join(', ')}\n'
            '${dest.hasVR ? "🥽 Fitur VR 360°: Tersedia!" : ""}',
        'metadata': {
          'vrDestination': dest.hasVR ? dest.toJson() : null,
          'actions': [
            'Cek Open Trip ${dest.name}',
            if (dest.hasVR) 'Buka VR 360° 🥽',
            'Lihat Foto Destinasi',
          ],
        },
      };
    }

    return {
      'message': 'Destinasi mana yang ingin kamu tanyakan? '
          'Saya memiliki informasi lengkap tentang 7 Gunung dan 7 Pantai di Lampung!',
      'metadata': {
        'actions': ['Info GN Pesawaran', 'Info Pahawang', 'Info GN Rajabasa', 'Info Tegal Mas'],
      },
    };
  }

  Map<String, dynamic> _handleDateSearch() {
    final trips = _appService.getNearestTrips();
    return {
      'message': 'Berikut jadwal Open Trip terdekat yang akan segera berangkat:',
      'metadata': {
        'tripCards': trips.take(4).map((t) => t.toJson()).toList(),
        'actions': ['Trip Gunung', 'Trip Pantai', 'Cek Semua'],
      },
    };
  }

  Map<String, dynamic> _handleSearchDestination(String rawMessage) {
    final results = _appService.searchDestinations(rawMessage);
    if (results.isEmpty) {
      return {
        'message': 'Destinasi tidak ditemukan. '
            'Coba cari wisata gunung (GN Pesawaran, Ratai, Nirwana, Seribu, Rajabasa, Pesagi, Tanggamus) '
            'atau pantai (Pahawang, Tegal Mas, Mahitam, Mutun, Sari Ringgung, Ketapang).',
        'metadata': null,
      };
    }

    return {
      'message': 'Ditemukan **${results.length} destinasi** yang cocok:',
      'metadata': {
        'destinations': results.take(3).map((d) => d.toJson()).toList(),
        'actions': ['Lihat Open Trip'],
      },
    };
  }

  Map<String, dynamic> _handleGeneralChat(String rawMessage) {
    final m = rawMessage.toLowerCase();

    if (_containsAny(m, ['halo', 'hi', 'hey', 'hello', 'hai', 'pagi', 'siang', 'malam'])) {
      return {
        'message': 'Halo traveler! 👋 Saya GoTrip AI Assistant.\n\n'
            'Mau eksplor wisata alam Lampung? Saya siap bantu mencarikan Open Trip Gunung & Pantai, '
            'cek sisa slot, estimasi harga, hingga mengajakmu keliling dengan teknologi VR 360°! 🚀\n\n'
            'Ada yang ingin kamu cari hari ini?',
        'metadata': {
          'actions': [
            'Daftar Semua Trip 🗺️',
            'Trip Gunung 🏔️',
            'Trip Pantai 🏖️',
            'Jelajah VR 360° 🥽',
          ],
        },
      };
    }

    if (_containsAny(m, ['makasih', 'terima kasih', 'thanks', 'keren', 'mantap'])) {
      return {
        'message': 'Sama-sama! Senang bisa membantu rencanamu liburan di Lampung. '
            'Kapan pun butuh rekomendasi atau mau booking trip, kabari saya ya! 🌴✨',
        'metadata': {
          'actions': ['Cari Trip Lain', 'Cek VR 360°'],
        },
      };
    }

    return {
      'message': 'Saya dapat membantu kamu seputar wisata Lampung:\n\n'
          '🏔️ **7 Gunung**: Pesawaran, Ratai, Nirwana, Seribu, Rajabasa, Pesagi, Tanggamus\n'
          '🏖️ **7 Pantai**: Pahawang, Tegal Mas, Mahitam, Mutun, Sari Ringgung, Ketapang\n'
          '🥽 **VR 360° Preview** langsung di layar ponselmu\n'
          '💰 **Cek Harga & Slot** open trip\n\n'
          'Ketik pertanyaanmu atau pilih tombol di bawah ya! 😊',
      'metadata': {
        'actions': [
          'Daftar Semua Trip 🗺️',
          'Trip Gunung 🏔️',
          'Trip Pantai 🏖️',
          'Trip dengan VR 360° 🥽',
        ],
      },
    };
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  String _formatDate(DateTime date) {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }
}
