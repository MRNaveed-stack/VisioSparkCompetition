import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/section_model.dart';
import '../../models/location_model.dart';
import '../../models/waypoint_model.dart';
import '../../features/role_selection/role_selection_screen.dart';
import '../../features/visitor_shell/visitor_shell_screen.dart';
import '../../features/user/browsing/user_home_screen.dart';
import '../../features/user/search/search_results_screen.dart';
import '../../features/user/browsing/section_locations_screen.dart';
import '../../features/user/location_details/location_details_screen.dart';
import '../../features/user/navigation/navigation_map_screen.dart';
import '../../features/authentication/admin_login_screen.dart';
import '../../features/admin/dashboard/admin_dashboard_screen.dart';
import '../../features/admin/sections/section_management_screen.dart';
import '../../features/admin/locations/location_management_screen.dart';
import '../../features/admin/locations/add_edit_location_screen.dart';
import '../../features/admin/route_management/route_management_screen.dart';
import '../../features/settings/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // 1. Role Selection (Screen 1)
      GoRoute(
        path: '/',
        builder: (context, state) => const RoleSelectionScreen(),
      ),

      // 2. Visitor Navigation Shell (Explore, Search, Navigate bottom tabs)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return VisitorShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Explore (Home)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const UserHomeScreen(),
              ),
            ],
          ),
          // Branch 1: Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchResultsScreen(),
              ),
            ],
          ),
          // Branch 2: Navigate / Directory
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/navigate-tab',
                builder: (context, state) => const UserHomeScreen(),
              ),
            ],
          ),
        ],
      ),

      // Section Locations list
      GoRoute(
        path: '/section-details',
        builder: (context, state) {
          final section = state.extra as SectionModel;
          return SectionLocationsScreen(section: section);
        },
      ),

      // Location Details
      GoRoute(
        path: '/location-details',
        builder: (context, state) {
          final location = state.extra as LocationModel;
          return LocationDetailsScreen(location: location);
        },
      ),

      // Navigation Map
      GoRoute(
        path: '/navigation-map',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return NavigationMapScreen(
            destinationLocation: data['destination'] as LocationModel,
            startingPoint: data['startingPoint'] as WaypointModel,
            startPointName: data['startPointName'] as String,
          );
        },
      ),

      // Admin Login (Screen 5)
      GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),

      // Admin Dashboard (Screen 6)
      GoRoute(
        path: '/admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),

      // Admin Sections
      GoRoute(
        path: '/admin/sections',
        builder: (context, state) => const SectionManagementScreen(),
      ),

      // Admin Locations
      GoRoute(
        path: '/admin/locations',
        builder: (context, state) => const LocationManagementScreen(),
      ),

      // Admin Add/Edit Location
      GoRoute(
        path: '/admin/add-edit-location',
        builder: (context, state) {
          final loc = state.extra as LocationModel?;
          return AddEditLocationScreen(locationToEdit: loc);
        },
      ),

      // Admin Route Studio
      GoRoute(
        path: '/admin/route-studio',
        builder: (context, state) => const RouteManagementScreen(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
