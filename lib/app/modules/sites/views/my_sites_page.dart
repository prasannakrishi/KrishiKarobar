import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/u_empty_state.dart';
import '../../../../common/widgets/u_search_bar.dart';

enum _SitesView { grid, list }
enum _SiteSort { newest, oldest, nameAsc, nameDesc, largest, smallest, updated }

class MySitesPage extends StatefulWidget {
  const MySitesPage({super.key});

  @override
  State<MySitesPage> createState() => _MySitesPageState();
}

class _MySitesPageState extends State<MySitesPage> {
  final _searchController = TextEditingController();
  _SitesView _view = _SitesView.grid;
  _SiteSort _sort = _SiteSort.newest;
  String? _farmType;
  String? _ownership;
  String? _location;
  RangeValues _areaRange = const RangeValues(0, 100);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddSiteMessage() {
    Get.snackbar(
      'add_site'.tr,
      'site_form_not_available'.tr,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  Future<void> _showFilters() async {
    String? farmType = _farmType;
    String? ownership = _ownership;
    String? location = _location;
    RangeValues areaRange = _areaRange;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20, 8, 20, 20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('filter_sites'.tr, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 20),
                  _filterDropdown(
                    context, 'farm_type'.tr, farmType,
                    ['crop'.tr, 'fruit'.tr, 'vegetable'.tr, 'livestock'.tr, 'dairy'.tr, 'fish'.tr],
                    (value) => setSheetState(() => farmType = value),
                  ),
                  const SizedBox(height: 16),
                  _filterDropdown(
                    context, 'ownership'.tr, ownership,
                    ['owned'.tr, 'leased'.tr, 'shared'.tr],
                    (value) => setSheetState(() => ownership = value),
                  ),
                  const SizedBox(height: 16),
                  _filterDropdown(
                    context, 'location'.tr, location,
                    ['local'.tr, 'outside_local'.tr],
                    (value) => setSheetState(() => location = value),
                  ),
                  const SizedBox(height: 18),
                  Text('area_range'.tr, style: Theme.of(context).textTheme.titleSmall),
                  RangeSlider(
                    values: areaRange,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    labels: RangeLabels(
                      areaRange.start.round().toString(),
                      areaRange.end.round().toString(),
                    ),
                    onChanged: (value) => setSheetState(() => areaRange = value),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _farmType = null;
                            _ownership = null;
                            _location = null;
                            _areaRange = const RangeValues(0, 100);
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: Text('clear_all'.tr),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _farmType = farmType;
                            _ownership = ownership;
                            _location = location;
                            _areaRange = areaRange;
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: Text('apply'.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterDropdown(
    BuildContext context,
    String label,
    String? value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: [
        DropdownMenuItem<String>(value: null, child: Text('all'.tr)),
        ...options.map((option) => DropdownMenuItem(value: option, child: Text(option))),
      ],
      onChanged: onChanged,
    );
  }

  String get _sortLabel {
    switch (_sort) {
      case _SiteSort.newest: return 'newest_first'.tr;
      case _SiteSort.oldest: return 'oldest_first'.tr;
      case _SiteSort.nameAsc: return 'name_az'.tr;
      case _SiteSort.nameDesc: return 'name_za'.tr;
      case _SiteSort.largest: return 'largest_area'.tr;
      case _SiteSort.smallest: return 'smallest_area'.tr;
      case _SiteSort.updated: return 'recently_updated'.tr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeFilters = [
      if (_farmType != null) _farmType!,
      if (_ownership != null) _ownership!,
      if (_location != null) _location!,
      if (_areaRange.start > 0 || _areaRange.end < 100) 'area_range'.tr,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: USearchBar(
                  controller: _searchController,
                  hintText: 'search_sites_hint'.tr,
                  onSubmitted: (_) => setState(() {}),
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'filter_sites'.tr,
                onPressed: _showFilters,
                icon: const Icon(Icons.tune_rounded),
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                tooltip: 'add_site'.tr,
                onPressed: _showAddSiteMessage,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              if (activeFilters.isNotEmpty)
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: activeFilters.map((filter) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InputChip(
                          label: Text(filter),
                          onDeleted: () => setState(() {
                            if (_farmType == filter) _farmType = null;
                            if (_ownership == filter) _ownership = null;
                            if (_location == filter) _location = null;
                            if (filter == 'area_range'.tr) _areaRange = const RangeValues(0, 100);
                          }),
                        ),
                      )).toList(),
                    ),
                  ),
                )
              else
                const Spacer(),
              PopupMenuButton<_SiteSort>(
                tooltip: 'sort_sites'.tr,
                initialValue: _sort,
                onSelected: (value) => setState(() => _sort = value),
                itemBuilder: (context) => [
                  _sortItem(_SiteSort.newest, 'newest_first'.tr),
                  _sortItem(_SiteSort.oldest, 'oldest_first'.tr),
                  _sortItem(_SiteSort.nameAsc, 'name_az'.tr),
                  _sortItem(_SiteSort.nameDesc, 'name_za'.tr),
                  _sortItem(_SiteSort.largest, 'largest_area'.tr),
                  _sortItem(_SiteSort.smallest, 'smallest_area'.tr),
                  _sortItem(_SiteSort.updated, 'recently_updated'.tr),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sort_rounded, size: 19),
                    const SizedBox(width: 4),
                    Text(_sortLabel, style: theme.textTheme.labelMedium),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              SegmentedButton<_SitesView>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: _SitesView.grid, icon: Icon(Icons.grid_view_rounded)),
                  ButtonSegment(value: _SitesView.list, icon: Icon(Icons.view_list_rounded)),
                ],
                selected: {_view},
                onSelectionChanged: (value) => setState(() => _view = value.first),
              ),
            ],
          ),
        ),
        if (activeFilters.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() {
                _farmType = null;
                _ownership = null;
                _location = null;
                _areaRange = const RangeValues(0, 100);
              }),
              child: Text('clear_all'.tr),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                UEmptyState(
                  icon: Icons.agriculture_outlined,
                  title: 'no_sites_yet'.tr,
                  message: 'no_sites_yet_message'.tr,
                  actionLabel: 'add_site'.tr,
                  onAction: _showAddSiteMessage,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<_SiteSort> _sortItem(_SiteSort value, String label) =>
      PopupMenuItem(value: value, child: Text(label));
}
