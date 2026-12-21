// GoTrip - lib/ui/screens/vr_panorama/vr_panorama_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/destination_model.dart';
import '../../../data/models/panorama_scene.dart';
import '../../../data/datasources/panorama_scenes.dart';
import '../../../data/datasources/surroundings_data.dart';

class VRPanoramaScreen extends StatefulWidget {
  final DestinationModel destination;

  const VRPanoramaScreen({super.key, required this.destination});

  @override
  State<VRPanoramaScreen> createState() => _VRPanoramaScreenState();
}

class _VRPanoramaScreenState extends State<VRPanoramaScreen>
    with TickerProviderStateMixin {
  late PanoramaController _panoramaController;
  late List<PanoramaScene> _scenes;
  int _currentSceneIndex = 0;

  SensorControl _sensorControl = SensorControl.none;
  bool _isLoading = true;
  bool _isAutoRotating = false; // Street View default OFF
  bool _showControls = true;
  bool _isTransitioning = false;
  bool _isEquirectangularValid = true;

  double _currentHeading = 0.0;
  double _currentPitch = 0.0;
  double _zoomLevel = 1.0;

  Timer? _hideControlsTimer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  PanoramaScene get _currentScene => _scenes[_currentSceneIndex];

  @override
  void initState() {
    super.initState();
    _panoramaController = PanoramaController();
    _scenes = PanoramaScenesRepository.getScenesForDestination(
      widget.destination.id,
      category: widget.destination.category,
      name: widget.destination.name,
    );

    // Initial heading from first scene
    if (_scenes.isNotEmpty) {
      _currentHeading = _scenes.first.initialHeading;
      _currentPitch = _scenes.first.initialPitch;
    }

    _setupAnimations();
    _enterImmersiveMode();
    _resetHideControlsTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheNeighborScenes();
    _checkCurrentSceneRatio();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _enterImmersiveMode() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _exitImmersiveMode() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  void _resetHideControlsTimer() {
    _hideControlsTimer?.cancel();
    if (!_showControls) {
      setState(() => _showControls = true);
    }
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControlsVisibility() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _resetHideControlsTimer();
    } else {
      _hideControlsTimer?.cancel();
    }
  }

  void _precacheNeighborScenes() {
    for (final link in _currentScene.links) {
      final target = _scenes.firstWhere(
        (s) => s.id == link.targetSceneId,
        orElse: () => _currentScene,
      );
      if (target.assetPath != null) {
        precacheImage(AssetImage(target.assetPath!), context);
      }
    }
  }

  void _toggleSensor() {
    _resetHideControlsTimer();
    setState(() {
      _sensorControl = _sensorControl == SensorControl.none
          ? SensorControl.orientation
          : SensorControl.none;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _sensorControl == SensorControl.orientation
              ? '🥽 Sensor Gyroscope aktif: Gerakkan ponselmu untuk melihat sekeliling'
              : '👆 Mode sentuh aktif: Geser layar dengan jari untuk melihat sekeliling',
          style: GoogleFonts.plusJakartaSans(fontSize: 12),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleAutoRotate() {
    _resetHideControlsTimer();
    setState(() {
      _isAutoRotating = !_isAutoRotating;
    });
  }

  void _handleDoubleTap() {
    _resetHideControlsTimer();
    setState(() {
      _zoomLevel = _zoomLevel > 1.2 ? 1.0 : 2.0;
      _panoramaController.setZoom(_zoomLevel);
    });
  }

  void _zoomIn() {
    _resetHideControlsTimer();
    setState(() {
      _zoomLevel = (_zoomLevel + 0.5).clamp(1.0, 3.5);
      _panoramaController.setZoom(_zoomLevel);
    });
  }

  void _zoomOut() {
    _resetHideControlsTimer();
    setState(() {
      _zoomLevel = (_zoomLevel - 0.5).clamp(1.0, 3.5);
      _panoramaController.setZoom(_zoomLevel);
    });
  }

  void _resetToNorth() {
    _resetHideControlsTimer();
    _panoramaController.setView(0.0, 0.0);
    setState(() {
      _currentHeading = 0.0;
      _currentPitch = 0.0;
    });
  }

  Future<void> _navigateToScene(String targetSceneId, [double? targetHeading]) async {
    final targetIndex = _scenes.indexWhere((s) => s.id == targetSceneId);
    if (targetIndex == -1 || targetIndex == _currentSceneIndex) return;

    _resetHideControlsTimer();

    // Transisi crossfade ~400ms sambil zoom-in searah panah
    setState(() {
      _isTransitioning = true;
    });
    await _fadeController.forward();

    final nextHeading = targetHeading ?? _scenes[targetIndex].initialHeading;

    setState(() {
      _currentSceneIndex = targetIndex;
      _currentHeading = nextHeading;
      _currentPitch = _scenes[targetIndex].initialPitch;
      _zoomLevel = 1.0;
      _isEquirectangularValid = true;
      _isLoading = true;
    });

    _panoramaController.setView(_currentPitch, _currentHeading);
    _panoramaController.setZoom(1.0);
    _precacheNeighborScenes();
    _checkCurrentSceneRatio();

    await _fadeController.reverse();
    setState(() {
      _isTransitioning = false;
    });
  }

  void _checkCurrentSceneRatio() {
    final path = _currentScene.assetPath;
    if (path == null || path.isEmpty) return;
    final stream = AssetImage(path).resolve(const ImageConfiguration());
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        _validateEquirectangularRatio(info);
        stream.removeListener(listener);
      },
      onError: (_, __) {
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
  }

  void _validateEquirectangularRatio(ImageInfo info) {
    final width = info.image.width;
    final height = info.image.height;
    final ratio = width / height;

    // Rasio equirectangular standar adalah 2:1 (~1.85 s/d 2.15 toleransi)
    final isValid = ratio >= 1.85 && ratio <= 2.15;
    if (mounted && _isEquirectangularValid != isValid) {
      setState(() {
        _isEquirectangularValid = isValid;
        _isLoading = false;
      });
    }
  }

  void _showPinDetail(SurroundingsPin pin) {
    _resetHideControlsTimer();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(pin.icon, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          pin.category.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.secondaryDark,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pin.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              pin.description,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (pin.tip != null && pin.tip!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.amber.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_rounded, size: 18, color: AppColors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pin.tip!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: const Color(0xFF92400E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.near_me_rounded, size: 15, color: AppColors.textTertiary),
                const SizedBox(width: 6),
                Text(
                  'Lokasi: ${pin.distance}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _fadeController.dispose();
    _pulseController.dispose();
    _exitImmersiveMode();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _currentScene;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _toggleControlsVisibility,
        onDoubleTap: _handleDoubleTap,
        child: Stack(
          children: [
            // Panorama 360° Viewer
            if (_isEquirectangularValid)
              PanoramaViewer(
                key: ValueKey(scene.id), // Key HANYA berdasarkan scene id
                panoramaController: _panoramaController,
                animSpeed: _isAutoRotating ? 0.6 : 0.0,
                sensorControl: _sensorControl,
                zoom: _zoomLevel,
                latitude: _currentPitch,
                longitude: _currentHeading,
                onViewChanged: (longitude, latitude, tilt) {
                  _currentHeading = longitude;
                  _currentPitch = latitude;
                },
                onImageLoad: () {
                  if (mounted && _isLoading) {
                    setState(() => _isLoading = false);
                  }
                },
                hotspots: _buildAllHotspots(scene),
                child: Image.asset(
                  scene.assetPath!,
                  fit: BoxFit.cover,
                ),
              )
            else
              _buildNonEquirectangularFallback(),

            // Crossfade transition overlay (~400ms)
            IgnorePointer(
              ignoring: !_isTransitioning,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  color: Colors.black,
                ),
              ),
            ),

            // Loading Indicator (only while decoding image)
            if (_isLoading && _isEquirectangularValid) _buildLoadingOverlay(scene),

            // Google Street View UI Controls Overlay (auto-hides after 3s)
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Stack(
                  children: [
                    // Top Left Street View Info Card
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12,
                      left: 16,
                      right: 76,
                      child: _buildTopStreetViewCard(scene),
                    ),

                    // Top Right Controls (Compass & Gyroscope)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12,
                      right: 16,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildCompassWidget(),
                          const SizedBox(height: 10),
                          _buildGyroControlButton(),
                        ],
                      ),
                    ),

                    // Right Side Zoom & Rotation Controls
                    Positioned(
                      right: 16,
                      bottom: 120,
                      child: _buildZoomAndRotateControls(),
                    ),

                    // Bottom Left Radar Minimap
                    Positioned(
                      left: 16,
                      bottom: 110,
                      child: _buildMinimapCard(),
                    ),

                    // Bottom Scenes Thumbnail Strip
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 16,
                      child: _buildBottomThumbnailStrip(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hotspots: Floor Navigation Chevrons + Surroundings Info Pins
  List<Hotspot> _buildAllHotspots(PanoramaScene scene) {
    final hotspots = <Hotspot>[];

    // 1. Navigation chevrons on floor
    for (final link in scene.links) {
      hotspots.add(
        Hotspot(
          longitude: link.heading,
          latitude: link.pitch,
          width: 140,
          height: 85,
          widget: _buildStreetViewFloorChevron(link),
        ),
      );
    }

    // 2. Info pins from SurroundingsRepository
    for (final pin in scene.infoPins) {
      hotspots.add(
        Hotspot(
          longitude: pin.longitude,
          latitude: pin.latitude,
          width: 140,
          height: 48,
          widget: _buildSurroundingsPinHotspot(pin),
        ),
      );
    }

    return hotspots;
  }

  // Google Street View navigation arrow lying on the ground (pitch -28 with rotateX)
  Widget _buildStreetViewFloorChevron(SceneLink link) {
    return GestureDetector(
      onTap: () => _navigateToScene(link.targetSceneId, link.heading),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Destination label bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white38, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  link.label,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '• ${link.distanceMeters}',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.secondaryLight,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Floor chevron lying flat on ground via 3D perspective rotation
          ScaleTransition(
            scale: _pulseAnimation,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002) // 3D Perspective
                ..rotateX(1.15), // Laying flat on ground plane
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.45),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.9),
                    width: 2.2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.keyboard_double_arrow_up_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hotspot for authentic surroundings data
  Widget _buildSurroundingsPinHotspot(SurroundingsPin pin) {
    return GestureDetector(
      onTap: () => _showPinDetail(pin),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.4),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(pin.icon, size: 14, color: AppColors.secondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                pin.title,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Left Google Street View Style Card
  Widget _buildTopStreetViewCard(PanoramaScene scene) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    // Badge 360° (menggantikan VR 360° LIVE)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '360°',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (scene.isPlaceholder) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Foto contoh',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  widget.destination.name,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  scene.title,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Compass widget rotating with view heading (tap resets to North)
  Widget _buildCompassWidget() {
    return GestureDetector(
      onTap: _resetToNorth,
      child: Tooltip(
        message: 'Ketuk untuk hadap Utara',
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.75),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
              ),
            ],
          ),
          child: Transform.rotate(
            angle: -_currentHeading * (math.pi / 180),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.navigation_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                Positioned(
                  top: 4,
                  child: Text(
                    'U',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.coral,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Gyroscope toggle control
  Widget _buildGyroControlButton() {
    return GestureDetector(
      onTap: _toggleSensor,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _sensorControl == SensorControl.orientation
              ? AppColors.secondary
              : Colors.black.withValues(alpha: 0.75),
          shape: BoxShape.circle,
          border: Border.all(
            color: _sensorControl == SensorControl.orientation
                ? AppColors.secondary
                : Colors.white24,
            width: 1,
          ),
        ),
        child: Icon(
          _sensorControl == SensorControl.orientation
              ? Icons.screen_rotation_rounded
              : Icons.touch_app_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  // Zoom and rotation floating buttons on right side
  Widget _buildZoomAndRotateControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 20),
            tooltip: 'Perbesar',
            onPressed: _zoomIn,
          ),
          const Divider(height: 1, color: Colors.white24),
          IconButton(
            icon: const Icon(Icons.remove, color: Colors.white, size: 20),
            tooltip: 'Perkecil',
            onPressed: _zoomOut,
          ),
          const Divider(height: 1, color: Colors.white24),
          IconButton(
            icon: Icon(
              _isAutoRotating ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            tooltip: _isAutoRotating ? 'Jeda Putar Otomatis' : 'Putar Otomatis',
            onPressed: _toggleAutoRotate,
          ),
        ],
      ),
    );
  }

  // Radar Minimap card at bottom left
  Widget _buildMinimapCard() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _MinimapPainter(
            scenes: _scenes,
            currentIndex: _currentSceneIndex,
            currentHeading: _currentHeading,
          ),
          child: GestureDetector(
            onTapUp: (details) {
              _handleMinimapTap(details.localPosition, 110, 110);
            },
          ),
        ),
      ),
    );
  }

  void _handleMinimapTap(Offset localPos, double width, double height) {
    if (_scenes.isEmpty) return;
    final center = Offset(width / 2, height / 2);

    for (int i = 0; i < _scenes.length; i++) {
      if (i == _currentSceneIndex) continue;
      final angle = (i * (2 * math.pi / _scenes.length)) - math.pi / 2;
      final dotPos = Offset(
        center.dx + 34 * math.cos(angle),
        center.dy + 34 * math.sin(angle),
      );
      if ((localPos - dotPos).distance <= 20) {
        _navigateToScene(_scenes[i].id);
        break;
      }
    }
  }

  // Bottom thumbnail strip
  Widget _buildBottomThumbnailStrip() {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _scenes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final isSelected = idx == _currentSceneIndex;
          final scene = _scenes[idx];

          return GestureDetector(
            onTap: () {
              if (idx != _currentSceneIndex) {
                _navigateToScene(scene.id);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 110,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.secondary : Colors.white24,
                  width: isSelected ? 2.0 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.4),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      scene.assetPath!,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      left: 6,
                      right: 6,
                      child: Text(
                        scene.title,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Loading state (shown only until image texture is decoded)
  Widget _buildLoadingOverlay(PanoramaScene scene) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.vrpano_rounded,
                  size: 54,
                  color: AppColors.secondary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: AppColors.secondary,
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Menyiapkan Panorama 360°...',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              scene.title,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fallback if image aspect ratio is not 2:1
  Widget _buildNonEquirectangularFallback() {
    return Container(
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Panorama belum tersedia',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Foto yang tersedia belum memiliki rasio 360° equirectangular (2:1). '
              'Silakan pilih scene 360° lainnya yang telah terkalibrasi.',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white70,
                fontSize: 13,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Buka Scene Standar 360°'),
              onPressed: () {
                setState(() {
                  _isEquirectangularValid = true;
                  _currentSceneIndex = 0;
                  _isLoading = true;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter untuk Minimap Radar dengan Kerucut Arah Pandang (Field of View)
class _MinimapPainter extends CustomPainter {
  final List<PanoramaScene> scenes;
  final int currentIndex;
  final double currentHeading;

  _MinimapPainter({
    required this.scenes,
    required this.currentIndex,
    required this.currentHeading,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background radar circles
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, radius, gridPaint);
    canvas.drawCircle(center, radius * 0.6, gridPaint);

    // Crosshairs
    canvas.drawLine(
      Offset(center.dx, 8),
      Offset(center.dx, size.height - 8),
      gridPaint,
    );
    canvas.drawLine(
      Offset(8, center.dy),
      Offset(size.width - 8, center.dy),
      gridPaint,
    );

    if (scenes.isEmpty) return;

    // Posisi scene saat ini (di center atau offset)
    final currentPos = center;

    // Kerucut arah pandang (Field of view cone ~60°)
    final headingRad = (currentHeading - 90) * (math.pi / 180);
    const fovAngle = 60 * (math.pi / 180);
    final coneRadius = radius * 0.95;

    final conePath = Path()
      ..moveTo(currentPos.dx, currentPos.dy)
      ..arcTo(
        Rect.fromCircle(center: currentPos, radius: coneRadius),
        headingRad - fovAngle / 2,
        fovAngle,
        false,
      )
      ..close();

    final conePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.secondary.withValues(alpha: 0.45),
          AppColors.secondary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: currentPos, radius: coneRadius))
      ..style = PaintingStyle.fill;

    canvas.drawPath(conePath, conePaint);

    // Gambar titik-titik scene lainnya di minimap
    for (int i = 0; i < scenes.length; i++) {
      if (i == currentIndex) continue;

      final angle = (i * (2 * math.pi / scenes.length)) - math.pi / 2;
      final dotPos = Offset(
        center.dx + 34 * math.cos(angle),
        center.dy + 34 * math.sin(angle),
      );

      // Garis hubung ke scene lain
      final linePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..strokeWidth = 1.0;
      canvas.drawLine(currentPos, dotPos, linePaint);

      // Titik scene lain
      final dotPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(dotPos, 4.0, dotPaint);

      final dotBorder = Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(dotPos, 4.0, dotBorder);
    }

    // Titik scene saat ini (Cyan glowing dot)
    final currentOuterPaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 9.0, currentOuterPaint);

    final currentDotPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 5.0, currentDotPaint);

    final currentCenterDot = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 2.0, currentCenterDot);
  }

  @override
  bool shouldRepaint(covariant _MinimapPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.currentHeading != currentHeading;
  }
}
