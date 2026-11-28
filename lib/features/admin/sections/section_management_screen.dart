import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/app_providers.dart';
import '../../../models/section_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/campus_constants.dart';
import '../locations/map_coordinate_picker_screen.dart';

class SectionManagementScreen extends ConsumerWidget {
  const SectionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(sectionsStreamProvider);
    final repo = ref.read(campusRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Section Management'),
        actions: [
          IconButton(
            tooltip: 'Add Section',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSectionDialog(context, repo),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Section'),
        onPressed: () => _showAddSectionDialog(context, repo),
      ),
      body: sectionsAsync.when(
        data: (sections) {
          if (sections.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.folder_off_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No sections found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create sections such as Academic Blocks, Labs, etc.',
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showAddSectionDialog(context, repo),
                    child: const Text('Add Section'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            itemCount: sections.length,
            itemBuilder: (context, index) {
              final section = sections[index];
              return Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.accentBlue.withOpacity(0.12),
                    child: const Icon(
                      Icons.category,
                      color: AppTheme.accentBlue,
                    ),
                  ),
                  title: Text(
                    section.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    'ID: ${section.id}',
                    style: const TextStyle(fontSize: 11, color: Colors.black45),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Rename Section
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blueGrey,
                        ),
                        tooltip: 'Rename Section',
                        onPressed: () =>
                            _showRenameDialog(context, repo, section),
                      ),
                      // Delete Section with Cascading Confirmation
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Delete Section',
                        onPressed: () =>
                            _confirmDeleteSection(context, repo, section),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading sections: $err')),
      ),
    );
  }

  void _showAddSectionDialog(BuildContext context, dynamic repo) {
    final nameController = TextEditingController();
    LatLng? selectedPoint;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create New Section'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Section Name *',
                    hintText: 'e.g. Testing Wing, Academic Blocks',
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blueGrey.withOpacity(0.18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Campus Map Location (Optional)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedPoint != null
                            ? 'Pinned: ${selectedPoint!.latitude.toStringAsFixed(6)}, ${selectedPoint!.longitude.toStringAsFixed(6)}'
                            : 'No map pin set yet (uses COMSATS Wah center)',
                        style: TextStyle(
                          fontSize: 11,
                          color: selectedPoint != null
                              ? AppTheme.accentBlue
                              : Colors.black54,
                          fontWeight: selectedPoint != null
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final LatLng? picked = await Navigator.push<LatLng>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MapCoordinatePickerScreen(
                                initialLat: selectedPoint?.latitude ??
                                    CampusConstants.comsatsWahLat,
                                initialLng: selectedPoint?.longitude ??
                                    CampusConstants.comsatsWahLng,
                                title: 'Pin Section Center on Map',
                              ),
                            ),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedPoint = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.map_outlined, size: 14),
                        label: const Text('View & Pin on Map'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(ctx);
                  await repo.addSection(name);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Section "$name" created successfully!'),
                        backgroundColor: Colors.teal,
                      ),
                    );
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(
    BuildContext context,
    dynamic repo,
    SectionModel section,
  ) {
    final nameController = TextEditingController(text: section.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Section'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Renaming this section will also update the section name in all associated location records.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'New Section Name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                Navigator.pop(ctx);
                await repo.renameSection(section.id, newName);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Section renamed to "$newName"'),
                    backgroundColor: Colors.teal,
                  ),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSection(
    BuildContext context,
    dynamic repo,
    SectionModel section,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Cascading Deletion'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${section.name}"?\n\n'
          'IMPORTANT (SRS Requirement): Deleting this section will permanently delete all locations associated with it to prevent orphaned records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await repo.deleteSection(section.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Section "${section.name}" and associated locations deleted.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}
