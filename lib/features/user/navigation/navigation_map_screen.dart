import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../models/location_model.dart';
import '../../../models/waypoint_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../camera_guidance/camera_guidance_screen.dart';

class NavigationMapScreen extends StatefulWidget {
  final LocationModel destinationLocation;
  final WaypointModel startingPoint;
  final String startPointName;

  const NavigationMapScreen({
    super.key,
    required this.destinationLocation,
    required this.startingPoint,
    required this.startPointName,
  });

  @override
  State<NavigationMapScreen> createState() => _NavigationMapScreenState();
}

class _NavigationMapScreenState extends State<NavigationMapScreen> {
  final MapController _mapController = MapController();
  int _currentStepIndex = 0;
  bool _isOfflineMapMode = false;

  late List<LatLng> _fullRoutePoints;
  late List<String> _directionSteps;

  @override
  void initState() {
    super.initState();
    _buildFullRoute();
  }

  void _buildFullRoute() {
    final startLatLng = LatLng(
      widget.startingPoint.lat,
      widget.startingPoint.lng,
    );
    final destLatLng = LatLng(
      widget.destinationLocation.latitude,
      widget.destinationLocation.longitude,
    );

    _fullRoutePoints = [startLatLng];

    // Connect Start -> Ordered Admin Waypoints -> Destination
    if (widget.destinationLocation.routeWaypoints.isNotEmpty) {
      for (var wp in widget.destinationLocation.routeWaypoints) {
        _fullRoutePoints.add(LatLng(wp.lat, wp.lng));
      }
    }
    _fullRoutePoints.add(destLatLng);

    // Direction instructions
    if (widget.destinationLocation.directionSteps.isNotEmpty) {
      _directionSteps = [
        'Start at ${widget.startPointName}',
        ...widget.destinationLocation.directionSteps,
        'Arrive at ${widget.destinationLocation.name} (${widget.destinationLocation.buildingFloor})',
      ];
    } else {
      _directionSteps = [
        'Start at ${widget.startPointName}',
        'Follow highlighted campus walkway directly towards ${widget.destinationLocation.name}',
        'Reach ${widget.destinationLocation.name} (${widget.destinationLocation.buildingFloor})',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destinationLocation;
    final totalSteps = _directionSteps.length;
    final hasCustomRoute = destination.routeWaypoints.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text('Navigating to ${destination.name}'),
        actions: [
          // Offline Map Mode Switcher
          IconButton(
            tooltip: _isOfflineMapMode
                ? 'Switch to Live OpenStreetMap'
                : 'Switch to Campus Schematic (Offline Fallback)',
            icon: Icon(
              _isOfflineMapMode ? Icons.map : Icons.offline_bolt_outlined,
              color: _isOfflineMapMode ? Colors.amber : Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isOfflineMapMode = !_isOfflineMapMode;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isOfflineMapMode
                        ? 'Offline Campus Schematic Fallback Active'
                        : 'Live Online Map Active',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          // AR / Camera Guidance Button (Bonus requirement)
          IconButton(
            tooltip: 'AR Camera Guidance Mode',
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CameraGuidanceScreen(
                    destination: destination,
                    waypoints: destination.routeWaypoints,
                    steps: _directionSteps,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Navigation Status Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: hasCustomRoute ? Colors.green.shade50 : Colors.amber.shade50,
            child: Row(
              children: [
                Icon(
                  hasCustomRoute ? Icons.verified : Icons.info_outline,
                  size: 18,
                  color: hasCustomRoute
                      ? Colors.green.shade800
                      : Colors.amber.shade900,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasCustomRoute
                        ? 'Guided Route Active: ${destination.routeWaypoints.length} waypoints verified'
                        : 'Notice: Direct straight-line path fallback. Detailed waypoints not configured by admin.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: hasCustomRoute
                          ? Colors.green.shade900
                          : Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Interactive Map (or Schematic if offline)
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                _isOfflineMapMode
                    ? _buildOfflineSchematicMap()
                    : _buildLiveMap(),

                // Mode Indicator Badge
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isOfflineMapMode
                              ? Icons.cloud_off
                              : Icons.wifi_tethering,
                          size: 12,
                          color: _isOfflineMapMode
                              ? Colors.amber
                              : Colors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isOfflineMapMode
                              ? 'Offline Campus Schematic'
                              : 'Live OSM Map (Online)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Step-by-Step Directions Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Step Counter & Destination
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentBlue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'STEP ${_currentStepIndex + 1} OF $totalSteps',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          destination.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Direction Instruction Text
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.accentBlue,
                      child: Text(
                        '${_currentStepIndex + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _directionSteps[_currentStepIndex],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Navigation Controls (Prev / Next Step)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _currentStepIndex > 0
                          ? () => setState(() => _currentStepIndex--)
                          : null,
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Previous'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentStepIndex == totalSteps - 1
                            ? Colors.green
                            : AppTheme.accentBlue,
                      ),
                      onPressed: _currentStepIndex < totalSteps - 1
                          ? () => setState(() => _currentStepIndex++)
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'You have reached your destination!',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                      icon: Icon(
                        _currentStepIndex == totalSteps - 1
                            ? Icons.check
                            : Icons.arrow_forward,
                        size: 16,
                      ),
                      label: Text(
                        _currentStepIndex == totalSteps - 1
                            ? 'Finish'
                            : 'Next Step',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _fullRoutePoints.isNotEmpty
            ? _fullRoutePoints.first
            : LatLng(33.7845, 72.8228),
        initialZoom: 17.5,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.comsats.wah.campus_navigator',
        ),
        // Polyline connecting Start -> Waypoints -> Destination
        PolylineLayer(
          polylines: [
            Polyline(
              points: _fullRoutePoints,
              strokeWidth: 5.5,
              color: Colors.blue.shade800,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            // Start Marker
            Marker(
              point: _fullRoutePoints.first,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.trip_origin,
                color: Colors.green,
                size: 36,
              ),
            ),
            // Intermediate Waypoints
            for (
              int i = 0;
              i < widget.destinationLocation.routeWaypoints.length;
              i++
            )
              Marker(
                point: LatLng(
                  widget.destinationLocation.routeWaypoints[i].lat,
                  widget.destinationLocation.routeWaypoints[i].lng,
                ),
                width: 24,
                height: 24,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.indigo,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            // Destination Marker
            Marker(
              point: _fullRoutePoints.last,
              width: 44,
              height: 44,
              child: const Icon(Icons.location_on, color: Colors.red, size: 44),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOfflineSchematicMap() {
    return Container(
      color: const Color(0xFFE8EEF5),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.map_outlined,
                size: 70,
                color: AppTheme.accentBlue,
              ),
              const SizedBox(height: 12),
              const Text(
                'Campus Schematic Offline Plan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start: ${widget.startPointName} → Destination: ${widget.destinationLocation.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Text(
                      'All ${_directionSteps.length} navigation steps remain 100% available offline from cached repository.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Coordinates: (${widget.destinationLocation.latitude.toStringAsFixed(5)}, ${widget.destinationLocation.longitude.toStringAsFixed(5)})',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
