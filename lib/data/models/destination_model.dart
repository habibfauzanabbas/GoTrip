// GoTrip - lib/data/models/destination_model.dart
import '../../core/utils/date_parser.dart';
import '../../core/utils/destination_image_resolver.dart';

class DestinationModel {
  final String id;
  final String name;
  final String description;
  final String location;
  final double latitude;
  final double longitude;
  final String category;
  final List<String> images;
  final List<String> facilities;
  final double rating;
  final int reviewCount;
  final bool hasVR;
  final String? vrUrl;
  final DateTime createdAt;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.images,
    required this.facilities,
    required this.rating,
    required this.reviewCount,
    required this.hasVR,
    this.vrUrl,
    required this.createdAt,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    final rawImages = List<String>.from(json['images'] ?? []);
    final resolvedImages = DestinationImageResolver.resolveImages(
      rawImages,
      id: id,
      name: name,
    );
    final rawVrUrl = json['vrUrl'] as String?;
    final resolvedVrUrl = rawVrUrl == null
        ? null
        : DestinationImageResolver.resolveImageUrl(
            id: id,
            name: name,
            fallbackUrl: rawVrUrl,
          );

    return DestinationModel(
      id: id,
      name: name,
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String? ?? '',
      images: resolvedImages,
      facilities: List<String>.from(json['facilities'] ?? []),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      hasVR: json['hasVR'] as bool? ?? false,
      vrUrl: resolvedVrUrl,
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'category': category,
      'images': images,
      'facilities': facilities,
      'rating': rating,
      'reviewCount': reviewCount,
      'hasVR': hasVR,
      'vrUrl': vrUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  DestinationModel copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    double? latitude,
    double? longitude,
    String? category,
    List<String>? images,
    List<String>? facilities,
    double? rating,
    int? reviewCount,
    bool? hasVR,
    String? vrUrl,
    DateTime? createdAt,
  }) {
    return DestinationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      images: images ?? this.images,
      facilities: facilities ?? this.facilities,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      hasVR: hasVR ?? this.hasVR,
      vrUrl: vrUrl ?? this.vrUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get imageUrl => DestinationImageResolver.resolveImageUrl(
        id: id,
        name: name,
        fallbackUrl: images.isNotEmpty ? images.first : '',
      );
  String get panoramaUrl => vrUrl ?? imageUrl;
  String get bestTimeToVisit => 'Sepanjang Tahun';
  int get ticketPrice => 0;
  List<String> get highlights => facilities;
}
