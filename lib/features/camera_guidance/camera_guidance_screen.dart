import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../../models/location_model.dart';
import '../../../models/waypoint_model.dart';
import '../../../app/theme/app_theme.dart';

class CameraGuidanceScreen extends StatefulWidget {
  final LocationModel destination;
  final List<WaypointModel> waypoints;
  final List<String> steps;

  const CameraGuidanceScreen({
    super.key,
    required this.destination,
    required this.waypoints,
    required this.steps,
  });

  @override
  State<CameraGuidanceScreen> createState() => _CameraGuidanceScreenState();
}

class _CameraGuidanceScreenState extends State<CameraGuidanceScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _hasPermissionError = false;
  int _activeWaypointIndex = 0;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _hasPermissionError = true);
        return;
      }

      final firstCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        firstCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() => _isCameraInitialized = true);
    } catch (e) {
      if (mounted) {
        setState(() => _hasPermissionError = true);
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasWaypoints = widget.waypoints.isNotEmpty;
    final currentTarget =
        hasWaypoints && _activeWaypointIndex < widget.waypoints.length
        ? widget.waypoints[_activeWaypointIndex].label ??
              'Waypoint ${_activeWaypointIndex + 1}'
        : widget.destination.name;

    final currentInstruction =
        widget.steps.isNotEmpty && _activeWaypointIndex < widget.steps.length
        ? widget.steps[_activeWaypointIndex]
        : 'Walk towards ${widget.destination.name}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          if (_isCameraInitialized && _cameraController != null)
            CameraPreview(_cameraController!)
          else
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _hasPermissionError
                          ? Icons.no_photography
                          : Icons.camera_alt_outlined,
                      size: 64,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _hasPermissionError
                          ? 'Camera feed unavailable (or desktop/simulator mode)'
                          : 'Initializing AR camera preview...',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Directional HUD overlay active',
                      style: TextStyle(color: Colors.tealAccent, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          // Top Header Bar
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.tealAccent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.view_in_ar,
                        size: 16,
                        color: Colors.tealAccent,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'AR CAMERA GUIDANCE',
                        style: TextStyle(
                          color: Colors.tealAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Central Directional Arrow HUD
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryNavy.withValues(alpha: 0.75),
                    border: Border.all(color: Colors.tealAccent, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.tealAccent.withValues(alpha: 0.4),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.straight,
                    size: 64,
                    color: Colors.tealAccent,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Target: $currentTarget',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Guidance HUD Card
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Destination: ${widget.destination.name}',
                        style: const TextStyle(
                          color: Colors.tealAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        hasWaypoints
                            ? '${_activeWaypointIndex + 1}/${widget.waypoints.length} Points'
                            : 'Direct Guidance',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentInstruction,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white30),
                        ),
                        onPressed: _activeWaypointIndex > 0
                            ? () => setState(() => _activeWaypointIndex--)
                            : null,
                        icon: const Icon(Icons.arrow_back, size: 14),
                        label: const Text('Back'),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent.shade700,
                          foregroundColor: Colors.black,
                        ),
                        onPressed:
                            hasWaypoints &&
                                _activeWaypointIndex <
                                    widget.waypoints.length - 1
                            ? () => setState(() => _activeWaypointIndex++)
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Reached final waypoint destination!',
                                    ),
                                    backgroundColor: Colors.teal,
                                  ),
                                );
                              },
                        icon: const Icon(Icons.check, size: 16),
                        label: Text(
                          hasWaypoints &&
                                  _activeWaypointIndex <
                                      widget.waypoints.length - 1
                              ? 'Next Point'
                              : 'Arrived',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
