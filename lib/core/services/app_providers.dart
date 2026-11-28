import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/campus_repository.dart';
import '../../models/section_model.dart';
import '../../models/location_model.dart';

// Single repository provider
final campusRepositoryProvider = Provider<CampusRepository>((ref) {
  FirebaseFirestore? firestore;
  try {
    firestore = FirebaseFirestore.instance;
  } catch (_) {}
  final repo = CampusRepository(firestore: firestore);
  repo.initialize();
  return repo;
});

// App Role State (Admin Mode vs User/Visitor Mode)
enum AppRole { user, admin }

class RoleNotifier extends StateNotifier<AppRole> {
  RoleNotifier() : super(AppRole.user);

  void toggleRole() {
    state = state == AppRole.user ? AppRole.admin : AppRole.user;
  }

  void setRole(AppRole role) {
    state = role;
  }
}

final roleProvider = StateNotifierProvider<RoleNotifier, AppRole>((ref) {
  return RoleNotifier();
});

// Theme Mode Notifier (Light vs Dark with SharedPreferences persistence)
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', newMode == ThemeMode.dark);
  }
}

final themeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  return ThemeModeNotifier();
});

// Streams
final sectionsStreamProvider = StreamProvider<List<SectionModel>>((ref) {
  final repo = ref.watch(campusRepositoryProvider);
  return repo.getSectionsStream();
});

final locationsStreamProvider = StreamProvider<List<LocationModel>>((ref) {
  final repo = ref.watch(campusRepositoryProvider);
  return repo.getLocationsStream();
});

final locationsBySectionProvider =
    StreamProvider.family<List<LocationModel>, String>((ref, sectionId) {
      final repo = ref.watch(campusRepositoryProvider);
      return repo.getLocationsBySection(sectionId);
    });

// Global Search Query State
final searchQueryProvider = StateProvider<String>((ref) => '');

// Filtered Search Results Provider (Client-side fast search over streams)
final searchResultsProvider = Provider<List<LocationModel>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final locationsAsync = ref.watch(locationsStreamProvider);

  return locationsAsync.when(
    data: (locations) {
      if (query.isEmpty) return [];
      return locations.where((loc) {
        final nameMatch = loc.name.toLowerCase().contains(query);
        final sectionMatch = loc.sectionName.toLowerCase().contains(query);
        final floorMatch = loc.buildingFloor.toLowerCase().contains(query);
        final roomMatch = loc.roomDescription.toLowerCase().contains(query);
        final teacherMatch = (loc.teacherName ?? '').toLowerCase().contains(
          query,
        );
        final keywordMatch = loc.searchKeywords.any(
          (k) => k.toLowerCase().contains(query),
        );

        return nameMatch ||
            sectionMatch ||
            floorMatch ||
            roomMatch ||
            teacherMatch ||
            keywordMatch;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
