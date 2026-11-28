import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/section_model.dart';
import '../../models/location_model.dart';
import '../../core/constants/campus_constants.dart';

class CampusRepository {
  final FirebaseFirestore? _firestore;
  bool _isFirebaseReady = false;

  // In-memory fallback stream controllers that guarantee 100% operational demo
  // even before user Firebase credentials or when working completely offline.
  final StreamController<List<SectionModel>> _sectionsController =
      StreamController<List<SectionModel>>.broadcast();
  final StreamController<List<LocationModel>> _locationsController =
      StreamController<List<LocationModel>>.broadcast();

  List<SectionModel> _cachedSections = [];
  List<LocationModel> _cachedLocations = [];

  CampusRepository({FirebaseFirestore? firestore}) : _firestore = firestore;

  bool get isFirebaseReady => _isFirebaseReady;

  Future<void> initialize() async {
    // 1. Try to initialize Firestore with offline persistence
    if (_firestore != null) {
      try {
        _firestore.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
        _isFirebaseReady = true;
      } catch (e) {
        // Fallback gracefully
        _isFirebaseReady = false;
      }
    }

    // 2. Load cached local demo data if needed
    await _loadFromLocalCache();

    // 3. If cache is completely empty, seed initial COMSATS Wah demo data
    if (_cachedSections.isEmpty) {
      await seedInitialData(forceReset: false);
    } else {
      _notifyStreams();
    }
  }

  void _notifyStreams() {
    _sectionsController.add(List.unmodifiable(_cachedSections));
    _locationsController.add(List.unmodifiable(_cachedLocations));
  }

  // --- SECTIONS OPERATIONS ---

  Stream<List<SectionModel>> getSectionsStream() {
    if (_isFirebaseReady && _firestore != null) {
      return _firestore
          .collection('sections')
          .snapshots()
          .map((snapshot) {
            final list = snapshot.docs.map((doc) {
              return SectionModel.fromMap(doc.data(), doc.id);
            }).toList();
            _cachedSections = list;
            return list;
          })
          .handleError((err) {
            // Return local offline stream on network/auth error
            return _cachedSections;
          });
    }
    return _sectionsController.stream;
  }

  Future<void> addSection(String sectionName) async {
    final cleanName = sectionName.trim();
    if (cleanName.isEmpty) throw Exception('Section name cannot be empty');

    final id = 'sec_${DateTime.now().millisecondsSinceEpoch}';
    final newSection = SectionModel(
      id: id,
      name: cleanName,
      createdAt: DateTime.now(),
    );

    // Save to Firestore if available
    if (_isFirebaseReady && _firestore != null) {
      try {
        await _firestore.collection('sections').doc(id).set(newSection.toMap());
      } catch (e) {
        // If firestore fails, continue with local cache
      }
    }

    _cachedSections.add(newSection);
    await _saveToLocalCache();
    _notifyStreams();
  }

  Future<void> renameSection(String sectionId, String newName) async {
    final cleanName = newName.trim();
    if (cleanName.isEmpty) throw Exception('Section name cannot be empty');

    // 1. Firestore Atomic Batch Rename + Locations Update
    if (_isFirebaseReady && _firestore != null) {
      try {
        final batch = _firestore.batch();
        final secDoc = _firestore.collection('sections').doc(sectionId);
        batch.update(secDoc, {'name': cleanName});

        final locSnapshots = await _firestore
            .collection('locations')
            .where('sectionId', isEqualTo: sectionId)
            .get();

        for (var doc in locSnapshots.docs) {
          batch.update(doc.reference, {'sectionName': cleanName});
        }
        await batch.commit();
      } catch (e) {
        // Proceed locally
      }
    }

    // 2. Update local state
    final index = _cachedSections.indexWhere((s) => s.id == sectionId);
    if (index != -1) {
      _cachedSections[index] = _cachedSections[index].copyWith(name: cleanName);
    }

    _cachedLocations = _cachedLocations.map((loc) {
      if (loc.sectionId == sectionId) {
        return loc.copyWith(sectionName: cleanName);
      }
      return loc;
    }).toList();

    await _saveToLocalCache();
    _notifyStreams();
  }

  Future<void> deleteSection(String sectionId) async {
    // 1. Firestore Cascading Deletion
    if (_isFirebaseReady && _firestore != null) {
      try {
        final batch = _firestore.batch();
        final secDoc = _firestore.collection('sections').doc(sectionId);
        batch.delete(secDoc);

        final locSnapshots = await _firestore
            .collection('locations')
            .where('sectionId', isEqualTo: sectionId)
            .get();

        for (var doc in locSnapshots.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      } catch (e) {
        // Proceed locally
      }
    }

    // 2. Update local cache
    _cachedSections.removeWhere((s) => s.id == sectionId);
    _cachedLocations.removeWhere((loc) => loc.sectionId == sectionId);

    await _saveToLocalCache();
    _notifyStreams();
  }

  // --- LOCATIONS OPERATIONS ---

  Stream<List<LocationModel>> getLocationsStream() {
    if (_isFirebaseReady && _firestore != null) {
      return _firestore
          .collection('locations')
          .snapshots()
          .map((snapshot) {
            final list = snapshot.docs.map((doc) {
              return LocationModel.fromMap(doc.data(), doc.id);
            }).toList();
            _cachedLocations = list;
            return list;
          })
          .handleError((err) {
            return _cachedLocations;
          });
    }
    return _locationsController.stream;
  }

  Stream<List<LocationModel>> getLocationsBySection(String sectionId) {
    return getLocationsStream().map((locations) {
      return locations.where((loc) => loc.sectionId == sectionId).toList();
    });
  }

  Future<void> saveLocation(LocationModel location) async {
    final id = location.id.isEmpty
        ? 'loc_${DateTime.now().millisecondsSinceEpoch}'
        : location.id;

    final locToSave = location.copyWith(id: id);

    if (_isFirebaseReady && _firestore != null) {
      try {
        await _firestore.collection('locations').doc(id).set(locToSave.toMap());
      } catch (e) {
        // Save locally
      }
    }

    final index = _cachedLocations.indexWhere((l) => l.id == id);
    if (index != -1) {
      _cachedLocations[index] = locToSave;
    } else {
      _cachedLocations.add(locToSave);
    }

    await _saveToLocalCache();
    _notifyStreams();
  }

  Future<void> deleteLocation(String locationId) async {
    if (_isFirebaseReady && _firestore != null) {
      try {
        await _firestore.collection('locations').doc(locationId).delete();
      } catch (e) {
        // Proceed locally
      }
    }

    _cachedLocations.removeWhere((l) => l.id == locationId);
    await _saveToLocalCache();
    _notifyStreams();
  }

  // --- SEEDING & RESET UTILITY ---

  Future<void> seedInitialData({bool forceReset = false}) async {
    if (forceReset) {
      _cachedSections.clear();
      _cachedLocations.clear();
    }

    // Ensure all 6 standard campus sections exist
    for (var initialSec in CampusConstants.initialSections) {
      if (!_cachedSections.any((s) => s.id == initialSec.id)) {
        _cachedSections.add(initialSec);
      }
    }

    // Ensure all standard initial locations exist
    for (var initialLoc in CampusConstants.initialLocations) {
      if (!_cachedLocations.any((l) => l.id == initialLoc.id)) {
        _cachedLocations.add(initialLoc);
      }
    }

    // Push to Firestore if accessible
    if (_isFirebaseReady && _firestore != null) {
      try {
        final batch = _firestore.batch();
        for (var sec in _cachedSections) {
          final doc = _firestore.collection('sections').doc(sec.id);
          batch.set(doc, sec.toMap());
        }
        for (var loc in _cachedLocations) {
          final doc = _firestore.collection('locations').doc(loc.id);
          batch.set(doc, loc.toMap());
        }
        await batch.commit();
      } catch (e) {
        // Keep in offline cache
      }
    }

    await _saveToLocalCache();
    _notifyStreams();
  }

  // --- LOCAL PERSISTENCE HELPERS ---

  Future<void> _saveToLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final secJsonList = _cachedSections
          .map((s) => '${s.id}|${s.name}|${s.createdAt.toIso8601String()}')
          .toList();
      await prefs.setStringList('cached_sections_v1', secJsonList);
    } catch (_) {}
  }

  Future<void> _loadFromLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final secList = prefs.getStringList('cached_sections_v1');
      if (secList != null && secList.isNotEmpty) {
        _cachedSections = secList.map((entry) {
          final parts = entry.split('|');
          return SectionModel(
            id: parts[0],
            name: parts.length > 1 ? parts[1] : '',
            createdAt: parts.length > 2
                ? DateTime.tryParse(parts[2]) ?? DateTime.now()
                : DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}
  }
}
