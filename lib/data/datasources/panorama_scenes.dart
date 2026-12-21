// GoTrip - lib/data/datasources/panorama_scenes.dart
import '../models/panorama_scene.dart';
import 'surroundings_data.dart';

class PanoramaScenesRepository {
  PanoramaScenesRepository._();

  /// Mendapatkan daftar scene terhubung minimal 3 scene per destinasi
  static List<PanoramaScene> getScenesForDestination(
    String destinationId, {
    String category = '',
    String name = 'Destinasi Wisata',
  }) {
    final inferredIsGunung = category.isNotEmpty
        ? category.toLowerCase() == 'gunung'
        : (destinationId.startsWith('dest_00') &&
            int.tryParse(destinationId.replaceFirst('dest_00', '')) != null &&
            int.parse(destinationId.replaceFirst('dest_00', '')) <= 7);

    final surroundings = SurroundingsRepository.getSurroundings(
      destinationId,
      inferredIsGunung ? 'gunung' : 'pantai',
      name,
    );

    // Ambil infoPins dari surroundings_data
    final allPins = <SurroundingsPin>[];
    for (final spot in surroundings.spots) {
      allPins.addAll(spot.pins);
    }

    if (inferredIsGunung) {
      return _buildMountainScenes(destinationId, surroundings, allPins);
    } else {
      return _buildBeachScenes(destinationId, surroundings, allPins);
    }
  }

  static List<PanoramaScene> _buildMountainScenes(
    String destId,
    DestinationSurroundings surroundings,
    List<SurroundingsPin> pins,
  ) {
    final name = surroundings.destinationName;

    // Membagi pin surroundings yang ada ke masing-masing scene
    final basecampPins = pins.where((p) =>
        p.category.toLowerCase().contains('fasilitas') ||
        p.category.toLowerCase().contains('sumber') ||
        p.title.toLowerCase().contains('pos') ||
        p.title.toLowerCase().contains('mata air')).toList();

    final jalurPins = pins.where((p) =>
        p.category.toLowerCase().contains('flora') ||
        p.category.toLowerCase().contains('fauna') ||
        p.category.toLowerCase().contains('alam') ||
        p.title.toLowerCase().contains('rimba') ||
        p.title.toLowerCase().contains('pohon')).toList();

    final puncakPins = pins.where((p) =>
        p.category.toLowerCase().contains('pemandangan') ||
        p.category.toLowerCase().contains('camp') ||
        p.category.toLowerCase().contains('bentang') ||
        p.title.toLowerCase().contains('puncak') ||
        p.title.toLowerCase().contains('view')).toList();

    // Fallback jika pemisahan kategori kosong
    final s1Pins = basecampPins.isNotEmpty ? basecampPins : pins.take(2).toList();
    final s2Pins = jalurPins.isNotEmpty ? jalurPins : pins.skip(1).take(2).toList();
    final s3Pins = puncakPins.isNotEmpty ? puncakPins : pins.reversed.take(2).toList();

    return [
      PanoramaScene(
        id: '${destId}_basecamp',
        title: 'Basecamp & Gerbang Rimba',
        subtitle: 'Titik Awal Pendakian $name',
        assetPath: 'assets/panoramas/$destId/scene_basecamp.jpg',
        initialHeading: 20.0,
        initialPitch: -5.0,
        latitude: -5.4510,
        longitude: 105.0780,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_jalur',
            heading: 25.0,
            pitch: -28.0,
            label: 'Menuju Pos Jalur Rimba',
            distanceMeters: '800 m',
          ),
        ],
        infoPins: s1Pins,
      ),
      PanoramaScene(
        id: '${destId}_jalur',
        title: 'Pos Kanopi & Punggungan',
        subtitle: 'Zona Rimba Hutan Tropis $name',
        assetPath: 'assets/panoramas/$destId/scene_jalur.jpg',
        initialHeading: 40.0,
        initialPitch: 0.0,
        latitude: -5.4490,
        longitude: 105.0810,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_basecamp',
            heading: -155.0,
            pitch: -28.0,
            label: 'Turun ke Basecamp',
            distanceMeters: '800 m',
          ),
          SceneLink(
            targetSceneId: '${destId}_puncak',
            heading: 30.0,
            pitch: -30.0,
            label: 'Menuju Puncak & Samudera Awan',
            distanceMeters: '1.2 km',
          ),
        ],
        infoPins: s2Pins,
      ),
      PanoramaScene(
        id: '${destId}_puncak',
        title: 'Puncak Panorama 360°',
        subtitle: 'Sudut Pandang Utama Tertinggi $name',
        assetPath: 'assets/panoramas/$destId/scene_puncak.jpg',
        initialHeading: 0.0,
        initialPitch: 0.0,
        latitude: -5.4460,
        longitude: 105.0840,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_jalur',
            heading: -150.0,
            pitch: -28.0,
            label: 'Turun ke Pos Jalur Rimba',
            distanceMeters: '1.2 km',
          ),
        ],
        infoPins: s3Pins,
      ),
    ];
  }

  static List<PanoramaScene> _buildBeachScenes(
    String destId,
    DestinationSurroundings surroundings,
    List<SurroundingsPin> pins,
  ) {
    final name = surroundings.destinationName;

    final dermagaPins = pins.where((p) =>
        p.category.toLowerCase().contains('transportasi') ||
        p.category.toLowerCase().contains('fasilitas') ||
        p.title.toLowerCase().contains('dermaga') ||
        p.title.toLowerCase().contains('kapal') ||
        p.title.toLowerCase().contains('jembatan')).toList();

    final pantaiPins = pins.where((p) =>
        p.category.toLowerCase().contains('pantai') ||
        p.category.toLowerCase().contains('kuliner') ||
        p.category.toLowerCase().contains('rekreasi') ||
        p.title.toLowerCase().contains('pasir') ||
        p.title.toLowerCase().contains('santai')).toList();

    final spotPins = pins.where((p) =>
        p.category.toLowerCase().contains('olahraga') ||
        p.category.toLowerCase().contains('alam') ||
        p.category.toLowerCase().contains('pemandangan') ||
        p.title.toLowerCase().contains('snorkeling') ||
        p.title.toLowerCase().contains('karang') ||
        p.title.toLowerCase().contains('view')).toList();

    final s1Pins = dermagaPins.isNotEmpty ? dermagaPins : pins.take(2).toList();
    final s2Pins = pantaiPins.isNotEmpty ? pantaiPins : pins.skip(1).take(2).toList();
    final s3Pins = spotPins.isNotEmpty ? spotPins : pins.reversed.take(2).toList();

    return [
      PanoramaScene(
        id: '${destId}_dermaga',
        title: 'Dermaga Penyeberangan',
        subtitle: 'Pintu Masuk Bahari $name',
        assetPath: 'assets/panoramas/$destId/scene_dermaga.jpg',
        initialHeading: 15.0,
        initialPitch: -5.0,
        latitude: -5.5695,
        longitude: 105.1865,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_pantai',
            heading: 15.0,
            pitch: -28.0,
            label: 'Menuju Bibir Pantai Pasir Putih',
            distanceMeters: '120 m',
          ),
        ],
        infoPins: s1Pins,
      ),
      PanoramaScene(
        id: '${destId}_pantai',
        title: 'Bibir Pantai Pasir Putih',
        subtitle: 'Kawasan Pesisir & Rekreasi $name',
        assetPath: 'assets/panoramas/$destId/scene_pantai.jpg',
        initialHeading: 30.0,
        initialPitch: 0.0,
        latitude: -5.5680,
        longitude: 105.1880,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_dermaga',
            heading: -165.0,
            pitch: -28.0,
            label: 'Kembali ke Dermaga Utama',
            distanceMeters: '120 m',
          ),
          SceneLink(
            targetSceneId: '${destId}_spot',
            heading: 45.0,
            pitch: -28.0,
            label: 'Menuju Spot Snorkeling Karang',
            distanceMeters: '250 m',
          ),
        ],
        infoPins: s2Pins,
      ),
      PanoramaScene(
        id: '${destId}_spot',
        title: 'Spot Snorkeling & Coral Garden',
        subtitle: 'Laguna Bawah Laut $name',
        assetPath: 'assets/panoramas/$destId/scene_spot.jpg',
        initialHeading: 0.0,
        initialPitch: 0.0,
        latitude: -5.5660,
        longitude: 105.1905,
        isPlaceholder: true,
        links: [
          SceneLink(
            targetSceneId: '${destId}_pantai',
            heading: -135.0,
            pitch: -28.0,
            label: 'Kembali ke Bibir Pantai',
            distanceMeters: '250 m',
          ),
        ],
        infoPins: s3Pins,
      ),
    ];
  }
}

