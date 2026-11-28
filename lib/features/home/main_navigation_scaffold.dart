import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/app_providers.dart';
import '../role_switcher/role_switcher_widget.dart';
import '../user/browsing/user_home_screen.dart';
import '../admin/dashboard/admin_dashboard_screen.dart';

class MainNavigationScaffold extends ConsumerWidget {
  const MainNavigationScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRole = ref.watch(roleProvider);
    final isAdmin = currentRole == AppRole.admin;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAdmin ? 'Admin Dashboard' : 'Campus Navigator',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Persistent Role Switcher at top of view
          const RoleSwitcherWidget(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: isAdmin
                  ? const AdminDashboardScreen()
                  : const UserHomeScreen(),
            ),
          ),
        ],
      ),
    );
  }
}
