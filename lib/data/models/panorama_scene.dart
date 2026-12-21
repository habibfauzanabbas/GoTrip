// GoTrip - lib/data/models/panorama_scene.dart
import '../datasources/surroundings_data.dart';

/// Link navigasi antar-scene ala Google Street View (panah chevron di lantai)
class SceneLink {
  final String targetSceneId;
  final double heading; // Yaw dalam derajat (-180 s/d 180)
  final double pitch; // Pitch dalam derajat (-25 s/d -35 untuk panah di tanah)
  final String label; // Label scene tujuan (mis. 'Menuju Bibir Pantai')
  final String distanceMeters; // Estimasi jarak (mis. '80 m', '1.2 km')

  const SceneLink({
    required this.targetSceneId,
    required this.heading,
    this.pitch = -28.0,
    required this.label,
    required this.distanceMeters,
  });
}

/// Model data scene panorama 360°
class PanoramaScene {
  final String id;
  final String title;
  final String subtitle;
  final String? assetPath;
  final String? url;
  final double initialHeading; // Sudut pandang awal (yaw) dalam derajat
  final double initialPitch; // Sudut kemiringan awal (pitch) dalam derajat
  final double latitude; // Koordinat latitude untuk radar/minimap
  final double longitude; // Koordinat longitude untuk radar/minimap
  final bool isPlaceholder;
  final List<SceneLink> links;
  final List<SurroundingsPin> infoPins;

  const PanoramaScene({
    required this.id,
    required this.title,
    required this.subtitle,
    this.assetPath,
    this.url,
    this.initialHeading = 0.0,
    this.initialPitch = 0.0,
    required this.latitude,
    required this.longitude,
    this.isPlaceholder = true,
    this.links = const [],
    this.infoPins = const [],
  });

  bool get hasAsset => assetPath != null && assetPath!.isNotEmpty;
}

