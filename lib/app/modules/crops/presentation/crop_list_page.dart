import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../domain/crop.dart';
import 'crop_controller.dart';
import 'crop_form_page.dart';

class CropListPage extends StatefulWidget {
  const CropListPage({super.key});

  @override
  State<CropListPage> createState() => _CropListPageState();
}

class _CropListPageState extends State<CropListPage> {
  final _search = TextEditingController();
  String _query = '';
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() => _query = _search.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    await Get.to(() => const CropFormPage());
    if (mounted) setState(() {});
  }

  Future<void> _edit(Crop crop) async {
    await Get.to(() => CropFormPage(crop: crop));
    if (mounted) setState(() {});
  }

  Future<void> _showActions(Crop crop) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: const Text('Add Season'),
            subtitle: const Text('Start a crop cycle on a farm'),
            onTap: () => Navigator.pop(sheetContext, 'season'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit Crop'),
            subtitle: const Text('Update crop information'),
            onTap: () => Navigator.pop(sheetContext, 'edit'),
          ),
          ListTile(
            leading: const Icon(Icons.archive_outlined),
            title: const Text('Archive'),
            subtitle: const Text('Hide from the active crop master list'),
            onTap: () => Navigator.pop(sheetContext, 'archive'),
          ),
        ]),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _edit(crop);
    } else if (action == 'archive') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Archive crop?'),
          content: Text('Archive ${crop.name}? Existing crop history and records will remain unchanged.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Archive')),
          ],
        ),
      );
      if (confirmed == true) await Get.find<CropController>().archive(crop);
    } else if (action == 'season') {
      Get.snackbar('Add Season', 'Farm crop-cycle creation will be connected to My Crops.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CropController>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: Get.back),
        title: const Text('Crops'),
        actions: [
          IconButton(
            tooltip: 'Add Crop',
            onPressed: _create,
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search crops',
              prefixIcon: const Icon(Icons.tune),
              suffixIcon: IconButton(
                tooltip: 'Search',
                onPressed: () => FocusScope.of(context).unfocus(),
                icon: const Icon(Icons.search),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.crops.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.crops.isEmpty) {
              return const Center(child: Text('No crops available. Add a crop to begin.'));
            }
            final filtered = controller.crops.where((crop) {
              return crop.name.toLowerCase().contains(_query) ||
                  crop.categoryName.toLowerCase().contains(_query) ||
                  (crop.description ?? '').toLowerCase().contains(_query);
            }).toList();
            final grouped = <String, List<Crop>>{};
            for (final crop in filtered) {
              grouped.putIfAbsent(crop.categoryId, () => []).add(crop);
            }
            if (grouped.isEmpty) return const Center(child: Text('No matching crops found.'));
            return RefreshIndicator(
              onRefresh: controller.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  for (final entry in grouped.entries) ...[
                    _CategoryHeader(
                      title: entry.value.first.categoryName,
                      count: entry.value.length,
                      expanded: _query.isNotEmpty || _expanded.contains(entry.key),
                      onTap: () => setState(() {
                        if (_expanded.contains(entry.key)) {
                          _expanded.remove(entry.key);
                        } else {
                          _expanded.add(entry.key);
                        }
                      }),
                    ),
                    if (_query.isNotEmpty || _expanded.contains(entry.key))
                      ...entry.value.map((crop) => _CropRow(
                        crop: crop,
                        onMenu: () => _showActions(crop),
                      )),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            );
          }),
        ),
      ]),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.title, required this.count, required this.expanded, required this.onTap});
  final String title;
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        Text('$count', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(width: 8),
        Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
      ]),
    ),
  );
}

class _CropRow extends StatelessWidget {
  const _CropRow({required this.crop, required this.onMenu});
  final Crop crop;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final hasImage = crop.imagePath != null && File(crop.imagePath!).existsSync();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        child: Row(children: [
          const SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 46,
              height: 46,
              child: hasImage
                  ? Image.file(File(crop.imagePath!), fit: BoxFit.cover)
                  : ColoredBox(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Center(child: Text(crop.iconEmoji, style: const TextStyle(fontSize: 25))),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(crop.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(
                (crop.description?.trim().isNotEmpty ?? false) ? crop.description! : crop.categoryName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
              ),
            ],
          )),
          IconButton(
            tooltip: 'More actions',
            onPressed: onMenu,
            icon: const Icon(Icons.more_vert),
          ),
        ]),
      ),
    );
  }
}
