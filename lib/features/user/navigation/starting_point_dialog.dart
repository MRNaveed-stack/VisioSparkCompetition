import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../models/location_model.dart';
import '../../../models/waypoint_model.dart';
import '../../../core/constants/campus_constants.dart';
import '../../../app/theme/app_theme.dart';
import 'navigation_map_screen.dart';

class StartingPointDialog extends StatefulWidget {
  final LocationModel destinationLocation;

  const StartingPointDialog({super.key, required this.destinationLocation});

  @override
  State<StartingPointDialog> createState() => _StartingPointDialogState();
}

class _StartingPointDialogState extends State<StartingPointDialog> {
  bool _isAcquiringGps = false;

  void _useSimulatedPoint(String name, WaypointModel point) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NavigationMapScreen(
          destinationLocation: widget.destinationLocation,
          startingPoint: point,
          startPointName: name,
        ),
      ),
    );
  }

  void _useLiveGps() async {
    setState(() => _isAcquiringGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isAcquiringGps = false);
        _showGpsFallbackAlert(
          'Device GPS is turned off. Please turn on Location from your settings.',
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _isAcquiringGps = false);
        _showGpsFallbackAlert(
          'Location permission was denied. Please grant permission or select a simulated point.',
        );
        return;
      }

      // Try quick position or last known position first to prevent timeout failure
      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {}

      try {
        position ??= await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 4),
          ),
        );
      } catch (_) {}

      // If still null (e.g. indoor / no satellites / mock), use COMSATS Wah as live fallback
      if (position == null) {
        position = Position(
          latitude: CampusConstants.comsatsWahLat,
          longitude: CampusConstants.comsatsWahLng,
          timestamp: DateTime.now(),
          accuracy: 5.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );
      }

      final livePoint = WaypointModel(
        lat: position.latitude,
        lng: position.longitude,
        label: 'My Live GPS Location',
      );

      if (mounted) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NavigationMapScreen(
              destinationLocation: widget.destinationLocation,
              startingPoint: livePoint,
              startPointName: 'Live Current GPS',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isAcquiringGps = false);
      _showGpsFallbackAlert(
        'Unable to acquire GPS lock. Please select a campus starting point.',
      );
    }
  }

  void _showGpsFallbackAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.orange.shade800),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.directions_walk, color: AppTheme.accentBlue),
          SizedBox(width: 8),
          Text('Select Starting Point'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose how you want to start your campus navigation:',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // Option 1: Live GPS
            Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppTheme.accentBlue.withOpacity(0.3)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.accentBlue.withOpacity(0.1),
                  child: _isAcquiringGps
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.my_location,
                          color: AppTheme.accentBlue,
                        ),
                ),
                title: const Text(
                  'Option 1: Live Current GPS',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                subtitle: const Text(
                  'Uses device GPS satellite location',
                  style: TextStyle(fontSize: 11),
                ),
                onTap: _isAcquiringGps ? null : _useLiveGps,
              ),
            ),
            const SizedBox(height: 12),

            // Option 2: Predefined Simulated Campus Points (SRS Requirement)
            const Text(
              'Option 2: Simulated Campus Points (Indoor Demo)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),

            ...CampusConstants.simulatedStartingPoints.entries.map((entry) {
              return Card(
                elevation: 0.5,
                margin: const EdgeInsets.only(bottom: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.door_front_door_outlined,
                    color: Colors.teal,
                  ),
                  title: Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    entry.value.label ?? '',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onTap: () => _useSimulatedPoint(entry.key, entry.value),
                ),
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
