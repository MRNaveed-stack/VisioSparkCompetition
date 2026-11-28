import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/app_providers.dart';
import '../../../models/location_model.dart';
import '../../../models/section_model.dart';
import '../../../core/constants/campus_constants.dart';
import 'map_coordinate_picker_screen.dart';

class AddEditLocationScreen extends ConsumerStatefulWidget {
  final LocationModel? locationToEdit;

  const AddEditLocationScreen({super.key, this.locationToEdit});

  @override
  ConsumerState<AddEditLocationScreen> createState() =>
      _AddEditLocationScreenState();
}

class _AddEditLocationScreenState extends ConsumerState<AddEditLocationScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _buildingFloorController;
  late TextEditingController _roomDescController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  late TextEditingController _teacherController;
  late TextEditingController _keywordsController;

  String? _selectedSectionId;
  String? _selectedSectionName;
  bool _isFetchingGps = false;

  @override
  void initState() {
    super.initState();
    final loc = widget.locationToEdit;
    _nameController = TextEditingController(text: loc?.name ?? '');
    _buildingFloorController = TextEditingController(
      text: loc?.buildingFloor ?? '',
    );
    _roomDescController = TextEditingController(
      text: loc?.roomDescription ?? '',
    );
    _latController = TextEditingController(
      text: loc != null
          ? loc.latitude.toString()
          : CampusConstants.comsatsWahLat.toString(),
    );
    _lngController = TextEditingController(
      text: loc != null
          ? loc.longitude.toString()
          : CampusConstants.comsatsWahLng.toString(),
    );
    _teacherController = TextEditingController(text: loc?.teacherName ?? '');
    _keywordsController = TextEditingController(
      text: loc?.searchKeywords.join(', ') ?? '',
    );

    _selectedSectionId = loc?.sectionId;
    _selectedSectionName = loc?.sectionName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _buildingFloorController.dispose();
    _roomDescController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _teacherController.dispose();
    _keywordsController.dispose();
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final double initialLat =
        double.tryParse(_latController.text.trim()) ??
        CampusConstants.comsatsWahLat;
    final double initialLng =
        double.tryParse(_lngController.text.trim()) ??
        CampusConstants.comsatsWahLng;

    final LatLng? picked = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => MapCoordinatePickerScreen(
          initialLat: initialLat,
          initialLng: initialLng,
          title: 'Pin Location on Map',
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        _latController.text = picked.latitude.toStringAsFixed(6);
        _lngController.text = picked.longitude.toStringAsFixed(6);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pin coordinates applied to location!'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    }
  }

  Future<void> _captureLiveGps() async {
    setState(() => _isFetchingGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isFetchingGps = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Device Location (GPS) is turned off in Android settings.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location permission denied. Please grant location access.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() => _isFetchingGps = false);
        return;
      }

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

      if (position != null) {
        setState(() {
          _latController.text = position!.latitude.toStringAsFixed(6);
          _lngController.text = position.longitude.toStringAsFixed(6);
          _isFetchingGps = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Current GPS coordinates captured!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Fallback to campus coordinate
        setState(() {
          _latController.text = CampusConstants.comsatsWahLat.toString();
          _lngController.text = CampusConstants.comsatsWahLng.toString();
          _isFetchingGps = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS lock timed out indoors. Applied COMSATS Wah campus coordinates.'),
            backgroundColor: Colors.blueGrey,
          ),
        );
      }
    } catch (e) {
      // Fallback for emulator / mock testing
      setState(() {
        _latController.text = CampusConstants.comsatsWahLat.toString();
        _lngController.text = CampusConstants.comsatsWahLng.toString();
        _isFetchingGps = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS unavailable. Applied COMSATS Wah campus default.'),
          backgroundColor: Colors.blueGrey,
        ),
      );
    }
  }

  void _saveLocation(List<SectionModel> sections) async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSectionId == null && sections.isNotEmpty) {
      _selectedSectionId = sections.first.id;
      _selectedSectionName = sections.first.name;
    }

    if (_selectedSectionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or create a section first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final double? lat = double.tryParse(_latController.text.trim());
    final double? lng = double.tryParse(_lngController.text.trim());

    if (lat == null ||
        lat < -90 ||
        lat > 90 ||
        lng == null ||
        lng < -180 ||
        lng > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter valid latitude (-90 to 90) and longitude (-180 to 180).',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final keywords = _keywordsController.text
        .split(',')
        .map((k) => k.trim())
        .where((k) => k.isNotEmpty)
        .toList();

    final location = LocationModel(
      id: widget.locationToEdit?.id ?? '',
      sectionId: _selectedSectionId!,
      sectionName: _selectedSectionName ?? 'General',
      name: _nameController.text.trim(),
      buildingFloor: _buildingFloorController.text.trim(),
      roomDescription: _roomDescController.text.trim(),
      latitude: lat,
      longitude: lng,
      routeWaypoints: widget.locationToEdit?.routeWaypoints ?? [],
      directionSteps: widget.locationToEdit?.directionSteps ?? [],
      teacherName: _teacherController.text.trim().isNotEmpty
          ? _teacherController.text.trim()
          : null,
      searchKeywords: keywords,
    );

    final repo = ref.read(campusRepositoryProvider);
    await repo.saveLocation(location);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location "${location.name}" saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(sectionsStreamProvider);
    final isEditing = widget.locationToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Campus Location' : 'Add Campus Location'),
      ),
      body: sectionsAsync.when(
        data: (sections) {
          // Ensure selected section exists in current list to prevent Flutter DropdownButton assertion error
          final hasMatchingSection = sections.any(
            (s) => s.id == _selectedSectionId,
          );
          if (!hasMatchingSection) {
            _selectedSectionId = sections.isNotEmpty ? sections.first.id : null;
            _selectedSectionName = sections.isNotEmpty
                ? sections.first.name
                : null;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Location / Room Name *',
                      hintText: 'e.g. Lab 404, CS-101, Central Library',
                      prefixIcon: Icon(Icons.meeting_room_outlined),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Section Selection Dropdown
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Assign to Campus Section *',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isDense: true,
                        isExpanded: true,
                        value: _selectedSectionId,
                        hint: const Text('Select Section'),
                        items: sections.map((sec) {
                          return DropdownMenuItem<String>(
                            value: sec.id,
                            child: Text(sec.name),
                          );
                        }).toList(),
                        onChanged: (newId) {
                          if (newId != null) {
                            setState(() {
                              _selectedSectionId = newId;
                              _selectedSectionName = sections
                                  .firstWhere((s) => s.id == newId)
                                  .name;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Building and Floor
                  TextFormField(
                    controller: _buildingFloorController,
                    decoration: const InputDecoration(
                      labelText: 'Building & Floor *',
                      hintText: 'e.g. CS Block — 4th Floor',
                      prefixIcon: Icon(Icons.apartment_outlined),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Building/floor is required'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Room Number & Description
                  TextFormField(
                    controller: _roomDescController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Room Description / Features *',
                      hintText:
                          'e.g. Room 404, Testing Wing with 45 workstations',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Coordinates Section
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.blueGrey.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Geographical Coordinates *',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: _pickOnMap,
                                  icon: const Icon(Icons.map_outlined, size: 14),
                                  label: const Text('View on Map'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: _isFetchingGps
                                      ? null
                                      : _captureLiveGps,
                                  icon: _isFetchingGps
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.my_location, size: 14),
                                  label: const Text('Capture Live GPS'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _latController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Latitude',
                                  prefixIcon: Icon(Icons.north_east, size: 16),
                                ),
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _lngController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Longitude',
                                  prefixIcon: Icon(Icons.south_east, size: 16),
                                ),
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Optional Searchable Teacher Name
                  TextFormField(
                    controller: _teacherController,
                    decoration: const InputDecoration(
                      labelText: 'Teacher / In-charge Name (Optional)',
                      hintText: 'e.g. Dr. Tariq Mahmood, Engr. Ali',
                      prefixIcon: Icon(Icons.person_pin_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search Keywords
                  TextFormField(
                    controller: _keywordsController,
                    decoration: const InputDecoration(
                      labelText: 'Search Keywords (Comma-separated)',
                      hintText: 'e.g. testing, cs404, lab, computing',
                      prefixIcon: Icon(Icons.tag_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _saveLocation(sections),
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                        isEditing
                            ? 'Update Campus Location'
                            : 'Save New Location',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
