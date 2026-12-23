// GoTrip - lib/core/utils/destination_image_resolver.dart

/// Memetakan destinasi dan open trip tertentu ke foto lokal di `assets/images/`,
/// termasuk saat data berasal dari Firestore dengan URL stok lama.
class DestinationImageResolver {
  DestinationImageResolver._();

  static const Map<String, String> _byId = {
    'dest_001': 'assets/images/pesawaran.jpeg',
    'trip_001': 'assets/images/pesawaran.jpeg',
    'dest_002': 'assets/images/ratai.jpg',
    'trip_002': 'assets/images/ratai.jpg',
    'dest_003': 'assets/images/nirwana.jpg',
    'trip_003': 'assets/images/nirwana.jpg',
    'dest_004': 'assets/images/seribu.jpg',
    'trip_004': 'assets/images/seribu.jpg',
    'dest_005': 'assets/images/rajabasa.jpeg',
    'trip_005': 'assets/images/rajabasa.jpeg',
    'dest_006': 'assets/images/pesagi.jpg',
    'trip_006': 'assets/images/pesagi.jpg',
    'dest_007': 'assets/images/tanggamus.jpg',
    'trip_007': 'assets/images/tanggamus.jpg',
    'dest_008': 'assets/images/pahawang.jpg',
    'trip_008': 'assets/images/pahawang.jpg',
    'dest_009': 'assets/images/tegal_mas.jpeg',
    'trip_009': 'assets/images/tegal_mas.jpeg',
  };

  static const Map<String, String> _byKeyword = {
    'pesawaran': 'assets/images/pesawaran.jpeg',
    'pesagi': 'assets/images/pesagi.jpg',
    'rajabasa': 'assets/images/rajabasa.jpeg',
    'seribu': 'assets/images/seribu.jpg',
    'nirwana': 'assets/images/nirwana.jpg',
    'tanggamus': 'assets/images/tanggamus.jpg',
    'ratai': 'assets/images/ratai.jpg',
    'pahawang': 'assets/images/pahawang.jpg',
    'tegal mas': 'assets/images/tegal_mas.jpeg',
  };

  static String? findLocalAsset({
    String? id,
    String? destinationId,
    String? name,
  }) {
    final cleanId = id?.trim().toLowerCase();
    if (cleanId != null && _byId.containsKey(cleanId)) {
      return _byId[cleanId];
    }

    final cleanDestId = destinationId?.trim().toLowerCase();
    if (cleanDestId != null && _byId.containsKey(cleanDestId)) {
      return _byId[cleanDestId];
    }

    final cleanName = name?.trim().toLowerCase();
    if (cleanName != null && cleanName.isNotEmpty) {
      for (final entry in _byKeyword.entries) {
        if (cleanName.contains(entry.key)) {
          return entry.value;
        }
      }
    }

    return null;
  }

  static String resolveImageUrl({
    String? id,
    String? destinationId,
    String? name,
    String? fallbackUrl,
  }) {
    final local = findLocalAsset(
      id: id,
      destinationId: destinationId,
      name: name,
    );
    if (local != null) return local;
    return (fallbackUrl ?? '').trim();
  }

  static List<String> resolveImages(
    List<String> rawImages, {
    String? id,
    String? name,
  }) {
    final local = findLocalAsset(id: id, name: name);
    if (local != null) {
      return [local];
    }
    return rawImages;
  }
}
