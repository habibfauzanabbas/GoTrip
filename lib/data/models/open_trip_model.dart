// GoTrip - lib/data/models/open_trip_model.dart
import '../../core/utils/date_parser.dart';
import '../../core/utils/destination_image_resolver.dart';

class ItineraryItem {
  final String time;
  final String activity;

  const ItineraryItem({required this.time, required this.activity});

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    return ItineraryItem(
      time: json['time'] as String? ?? '',
      activity: json['activity'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'time': time, 'activity': activity};
}

class OpenTripModel {
  final String id;
  final String destinationId;
  final String destinationName;
  final String organizerId;
  final String organizerName;
  final DateTime date;
  final DateTime endDate;
  final String duration;
  final int price;
  final int capacity;
  final int bookedSlots;
  final int availableSlots;
  final String meetingPoint;
  final List<String> facilities;
  final List<Map<String, List<ItineraryItem>>> itinerary;
  final String imageUrl;
  final String status;
  final double rating;
  final int reviewCount;
  final String category;
  final String description;
  final DateTime createdAt;

  const OpenTripModel({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.organizerId,
    required this.organizerName,
    required this.date,
    required this.endDate,
    required this.duration,
    required this.price,
    required this.capacity,
    required this.bookedSlots,
    required this.availableSlots,
    required this.meetingPoint,
    required this.facilities,
    required this.itinerary,
    required this.imageUrl,
    required this.status,
    required this.rating,
    required this.reviewCount,
    required this.category,
    required this.description,
    required this.createdAt,
  });

  factory OpenTripModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final destinationId = json['destinationId'] as String? ?? '';
    final destinationName = json['destinationName'] as String? ?? '';
    final resolvedImageUrl = DestinationImageResolver.resolveImageUrl(
      id: id,
      destinationId: destinationId,
      name: destinationName,
      fallbackUrl: json['imageUrl'] as String?,
    );

    return OpenTripModel(
      id: id,
      destinationId: destinationId,
      destinationName: destinationName,
      organizerId: json['organizerId'] as String? ?? '',
      organizerName: json['organizerName'] as String? ?? '',
      date: parseFirestoreDate(json['date']) ?? DateTime.now(),
      endDate: parseFirestoreDate(json['endDate']) ?? DateTime.now(),
      duration: json['duration'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      bookedSlots: (json['bookedSlots'] as num?)?.toInt() ?? 0,
      availableSlots: (json['availableSlots'] as num?)?.toInt() ?? 0,
      meetingPoint: json['meetingPoint'] as String? ?? '',
      facilities: List<String>.from(json['facilities'] ?? []),
      itinerary: _parseItinerary(json['itinerary']),
      imageUrl: resolvedImageUrl,
      status: json['status'] as String? ?? 'active',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  static List<Map<String, List<ItineraryItem>>> _parseItinerary(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return (data).map<Map<String, List<ItineraryItem>>>((dayMap) {
        if (dayMap is Map) {
          return dayMap.map<String, List<ItineraryItem>>((key, value) {
            final items = (value as List)
                .map((item) => ItineraryItem.fromJson(item as Map<String, dynamic>))
                .toList();
            return MapEntry(key as String, items);
          });
        }
        return <String, List<ItineraryItem>>{};
      }).toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'date': date.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'duration': duration,
      'price': price,
      'capacity': capacity,
      'bookedSlots': bookedSlots,
      'availableSlots': availableSlots,
      'meetingPoint': meetingPoint,
      'facilities': facilities,
      'itinerary': itinerary
          .map((dayMap) => dayMap.map((key, items) =>
              MapEntry(key, items.map((i) => i.toJson()).toList())))
          .toList(),
      'imageUrl': imageUrl,
      'status': status,
      'rating': rating,
      'reviewCount': reviewCount,
      'category': category,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  OpenTripModel copyWith({
    String? id,
    String? destinationId,
    String? destinationName,
    String? organizerId,
    String? organizerName,
    DateTime? date,
    DateTime? endDate,
    String? duration,
    int? price,
    int? capacity,
    int? bookedSlots,
    int? availableSlots,
    String? meetingPoint,
    List<String>? facilities,
    List<Map<String, List<ItineraryItem>>>? itinerary,
    String? imageUrl,
    String? status,
    double? rating,
    int? reviewCount,
    String? category,
    String? description,
    DateTime? createdAt,
  }) {
    return OpenTripModel(
      id: id ?? this.id,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      date: date ?? this.date,
      endDate: endDate ?? this.endDate,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      capacity: capacity ?? this.capacity,
      bookedSlots: bookedSlots ?? this.bookedSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      facilities: facilities ?? this.facilities,
      itinerary: itinerary ?? this.itinerary,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      category: category ?? this.category,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get location => destinationName;
  String get meetingTime => '07:00 WIB';
  List<String> get includes => facilities;
  List<String> get excludes => const [
        'Pengeluaran pribadi & belanja oleh-oleh',
        'Tiket transportasi dari kota asal ke titik kumpul',
        'Obat-obatan dan asuransi pribadi tambahan'
      ];
  String get organizerAvatar =>
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150';
  double get organizerRating => 4.9;
  String? get vrUrl => null;
}
