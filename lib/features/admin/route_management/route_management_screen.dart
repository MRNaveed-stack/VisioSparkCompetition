import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/services/app_providers.dart';
import '../../../models/location_model.dart';
import '../../../models/waypoint_model.dart';
import '../../../core/constants/campus_constants.dart';

class RouteManagementScreen extends ConsumerStatefulWidget {
  const RouteManagementScreen({super.key});

  @override
  ConsumerState<RouteManagementScreen> createState() =>
      _RouteManagementScreenState();
}

class _RouteManagementScreenState extends ConsumerState<RouteManagementScreen> {
  LocationModel? _selectedLocation;
  final MapController _mapController = MapController();

  List<WaypointModel> _waypoints = [];
  List<String> _steps = [];

  bool _isGpsRecording = false;
  StreamSubscription<Position>? _positionStreamSub;

  final TextEditingController _stepInputController = TextEditingController();

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    _stepInputController.dispose();
    super.dispose();
  }

  void _onLocationSelected(LocationModel? loc) {
    setState(() {
      _selectedLocation = loc;
      if (loc != null) {
        _waypoints = List.from(loc.routeWaypoints);
        _steps = List.from(loc.directionSteps);
      } else {
        _waypoints.clear();
        _steps.clear();
      }
    });

    if (loc != null) {
      _mapController.move(LatLng(loc.latitude, loc.longitude), 17.5);
    }
  }

  // Method A: GPS Live Route Recording
  void _toggleGpsRecording() async {
    if (_isGpsRecording) {
      // Stop recording
      await _positionStreamSub?.cancel();
      setState(() => _isGpsRecording = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'GPS route recording stopped. ${_waypoints.length} waypoints saved to preview.',
          ),
          backgroundColor: Colors.teal,
        ),
      );
    } else {
      // Start recording
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission required for GPS recording'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isGpsRecording = true;
      });

      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 3, // Record every 3 meters
      );

      _positionStreamSub =
          Geolocator.getPositionStream(
            locationSettings: locationSettings,
          ).listen(
            (pos) {
              setState(() {
                _waypoints.add(
                  WaypointModel(
                    lat: pos.latitude,
                    lng: pos.longitude,
                    label: 'GPS Point ${_waypoints.length + 1}',
                  ),
                );
              });
              _mapController.move(LatLng(pos.latitude, pos.longitude), 18.0);
            },
            onError: (err) {
              setState(() => _isGpsRecording = false);
            },
          );
    }
  }

  // Method B: Manual Interactive Map Tap Waypoint
  void _onMapTap(TapPosition tapPos, LatLng point) {
    setState(() {
      _waypoints.add(
        WaypointModel(
          lat: point.latitude,
          lng: point.longitude,
          label: 'Waypoint ${_waypoints.length + 1}',
        ),
      );
    });
  }

  void _addDirectionStep() {
    final text = _stepInputController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _steps.add(text);
        _stepInputController.clear();
      });
    }
  }

  Future<void> _saveRoute() async {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a destination location first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final updatedLoc = _selectedLocation!.copyWith(
      routeWaypoints: _waypoints,
      directionSteps: _steps,
    );

    final repo = ref.read(campusRepositoryProvider);
    await repo.saveLocation(updatedLoc);

    setState(() {
      _selectedLocation = updatedLoc;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Route and ${_waypoints.length} waypoints saved for "${updatedLoc.name}"!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(locationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route & Waypoint Studio'),
        actions: [
          IconButton(
            tooltip: 'Save Route to Firestore',
            icon: const Icon(Icons.save),
            onPressed: _saveRoute,
          ),
        ],
      ),
      body: locationsAsync.when(
        data: (locations) {
          return Column(
            children: [
              // 1. Destination Selector & Recording Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                color: Colors.white,
                child: Column(
                  children: [
                    DropdownButtonFormField<LocationModel>(
                      value: locations.any((l) => l.id == _selectedLocation?.id)
                          ? locations.firstWhere(
                              (l) => l.id == _selectedLocation?.id,
                            )
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Destination Location to Map Route',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      hint: const Text('Choose a room/location...'),
                      items: locations.map((loc) {
                        return DropdownMenuItem<LocationModel>(
                          value: loc,
                          child: Text('${loc.name} (${loc.sectionName})'),
                        );
                      }).toList(),
                      onChanged: _onLocationSelected,
                    ),
                    const SizedBox(height: 8),
                    // Action Buttons (GPS Walk vs Clear)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isGpsRecording
                                  ? Colors.red
                                  : Colors.deepPurple,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            icon: Icon(
                              _isGpsRecording
                                  ? Icons.stop_circle
                                  : Icons.directions_walk,
                              size: 18,
                            ),
                            label: Text(
                              _isGpsRecording
                                  ? 'Stop GPS Walk'
                                  : 'Record GPS Walk',
                              style: const TextStyle(fontSize: 13),
                            ),
                            onPressed: _toggleGpsRecording,
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _waypoints.clear();
                              _steps.clear();
                            });
                          },
                          icon: const Icon(Icons.clear_all, size: 16),
                          label: const Text(
                            'Clear',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Interactive Map Container
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(
                          _selectedLocation?.latitude ??
                              CampusConstants.comsatsWahLat,
                          _selectedLocation?.longitude ??
                              CampusConstants.comsatsWahLng,
                        ),
                        initialZoom: 17.0,
                        onTap: _onMapTap,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.comsats.wah.campus_navigator',
                        ),
                        // Polyline for waypoints
                        if (_waypoints.length >= 2)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: _waypoints
                                    .map((w) => LatLng(w.lat, w.lng))
                                    .toList(),
                                strokeWidth: 5.0,
                                color: Colors.indigo,
                              ),
                            ],
                          ),
                        // Markers
                        MarkerLayer(
                          markers: [
                            // Waypoint Markers
                            for (int i = 0; i < _waypoints.length; i++)
                              Marker(
                                point: LatLng(
                                  _waypoints[i].lat,
                                  _waypoints[i].lng,
                                ),
                                width: 28,
                                height: 28,
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.indigo,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            // Destination Marker
                            if (_selectedLocation != null)
                              Marker(
                                point: LatLng(
                                  _selectedLocation!.latitude,
                                  _selectedLocation!.longitude,
                                ),
                                width: 40,
                                height: 40,
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 40,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    // Tap Instructions Overlay
                    Positioned(
                      top: 10,
                      left: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _isGpsRecording
                              ? '🔴 GPS Recording active... Walk along the campus path'
                              : '📍 Tap anywhere on map to add sequential waypoints (${_waypoints.length} added)',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Sequential Human-readable Turn-by-Turn Steps Editor
              Expanded(
                flex: 4,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Step-by-Step Directions',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _stepInputController,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                hintText: 'e.g. Enter CS Block and turn right',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              onSubmitted: (_) => _addDirectionStep(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            onPressed: _addDirectionStep,
                            child: const Text(
                              'Add Step',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: _steps.isEmpty
                            ? const Center(
                                child: Text(
                                  'No text instructions yet. Type a step above.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _steps.length,
                                itemBuilder: (ctx, i) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 9,
                                          backgroundColor: Colors.blue.shade100,
                                          child: Text(
                                            '${i + 1}',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _steps[i],
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            size: 14,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            setState(() => _steps.removeAt(i));
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
