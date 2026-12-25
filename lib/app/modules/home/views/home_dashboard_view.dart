import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class HomeDashboardView extends GetView<HomeController> {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.loadDashboard,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.loadError.value) {
          return ListView(children: [
            const SizedBox(height: 100),
            const Icon(Icons.cloud_off_outlined, size: 42),
            const SizedBox(height: 12),
            Center(child: Text('could_not_load_dashboard'.tr)),
            Center(child: TextButton(
              onPressed: controller.loadDashboard,
              child: Text('try_again'.tr),
            )),
          ]);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _DashboardFilters(controller: controller),
            const SizedBox(height: 20),
            _SectionHeading(title: 'financial_overview'.tr, trailing: 'fiscal_year_to_date'.tr),
            const SizedBox(height: 12),
            const _FinancialUnavailable(),
            const SizedBox(height: 22),
            _SectionHeading(
              title: 'quick_actions'.tr,
              trailingWidget: TextButton.icon(
                onPressed: () => _showQuickActionEditor(context),
                icon: const Icon(Icons.tune, size: 17),
                label: Text('edit'.tr),
              ),
            ),
            const SizedBox(height: 10),
            _QuickActionsGrid(controller: controller),
            const SizedBox(height: 22),
            _SectionHeading(title: 'active_seasons'.tr),
            const SizedBox(height: 10),
            _EmptySection(
              icon: Icons.spa_outlined,
              title: 'no_active_seasons'.tr,
              message: 'season_module_unavailable'.tr,
            ),
            const SizedBox(height: 22),
            _SectionHeading(
              title: 'my_sites'.tr,
              trailingWidget: TextButton(
                onPressed: () => controller.openQuickAction('sites'),
                child: Text('view_all'.tr),
              ),
            ),
            const SizedBox(height: 10),
            if (controller.visibleFarms.isEmpty)
              _EmptySection(
                icon: Icons.agriculture_outlined,
                title: 'no_sites_added'.tr,
                message: 'add_site_to_start'.tr,
              )
            else
              ...controller.visibleFarms.map((farm) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SiteCard(
                  name: farm.name,
                  location: farm.location,
                  area: controller.areaLabel(farm.id),
                  onTap: () => controller.openQuickAction('sites'),
                ),
              )),
          ],
        );
      }),
    );
  }

  Future<void> _showQuickActionEditor(BuildContext context) async {
    final draft = controller.quickActions.toList();
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) {
          final available = HomeController.quickActionLabels.keys
              .where((id) => !draft.contains(id)).toList();
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.78,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('customize_quick_actions'.tr, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('select_reorder_shortcuts'.tr),
                    const SizedBox(height: 10),
                    Text('selected_drag_to_reorder'.tr, style: Theme.of(context).textTheme.titleSmall),
                    Expanded(
                      child: ReorderableListView(
                        buildDefaultDragHandles: false,
                        onReorderItem: (oldIndex, newIndex) => setState(() {
                          if (newIndex > oldIndex) newIndex -= 1;
                          final item = draft.removeAt(oldIndex);
                          draft.insert(newIndex, item);
                        }),
                        children: [
                          for (var i = 0; i < draft.length; i++)
                            ListTile(
                              key: ValueKey(draft[i]),
                              leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                              title: Text((HomeController.quickActionLabels[draft[i]] ?? draft[i]).tr),
                              trailing: IconButton(
                                tooltip: 'remove'.tr,
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() => draft.removeAt(i)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (available.isNotEmpty) ...[
                      Text('add_shortcuts'.tr, style: Theme.of(context).textTheme.titleSmall),
                      Wrap(
                        spacing: 8,
                        children: available.map((id) => ActionChip(
                          label: Text((HomeController.quickActionLabels[id] ?? id).tr),
                          onPressed: () => setState(() => draft.add(id)),
                        )).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(children: [
                      TextButton(
                        onPressed: () => setState(() {
                          draft
                            ..clear()
                            ..addAll(HomeController.defaultQuickActions);
                        }),
                        child: Text('reset'.tr),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text('cancel'.tr),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, draft),
                        child: Text('save'.tr),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (result != null) await controller.saveQuickActions(result);
  }
}

class _DashboardFilters extends StatelessWidget {
  const _DashboardFilters({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) => Obx(() => Row(
    children: [
      Expanded(
        child: DropdownButtonFormField<String>(
          initialValue: controller.selectedSiteId.value,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'sites'.tr,
            prefixIcon: Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: [
            DropdownMenuItem(value: '', child: Text('all_sites'.tr)),
            ...controller.farms.map((farm) => DropdownMenuItem(
              value: farm.id,
              child: Text(farm.name, overflow: TextOverflow.ellipsis),
            )),
          ],
          onChanged: (value) => controller.selectedSiteId.value = value ?? '',
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'season'.tr,
            prefixIcon: Icon(Icons.spa_outlined),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: Row(
            children: [
              Expanded(child: Text('all_seasons'.tr, overflow: TextOverflow.ellipsis)),
              Icon(Icons.lock_outline, size: 16),
            ],
          ),
        ),
      ),
    ],
  ));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing, this.trailingWidget});
  final String title;
  final String? trailing;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
      if (trailingWidget != null) trailingWidget!,
      if (trailing != null) Text(trailing!, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _FinancialUnavailable extends StatelessWidget {
  const _FinancialUnavailable();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(children: const [
        Expanded(child: _MetricCard(label: 'total_income', icon: Icons.south_west_rounded)),
        SizedBox(width: 10),
        Expanded(child: _MetricCard(label: 'total_expense', icon: Icons.north_east_rounded)),
      ]),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _MetricCard(label: 'net_profit', icon: Icons.account_balance_wallet_outlined)),
        SizedBox(width: 10),
        Expanded(child: _MetricCard(label: 'wages_to_pay', icon: Icons.payments_outlined)),
      ]),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Text('financial_records_unavailable'.tr,
          style: TextStyle(fontSize: 11, color: Colors.grey)),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 10),
        Text('—', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label.tr, style: Theme.of(context).textTheme.bodySmall),
      ]),
    ),
  );
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.controller});
  final HomeController controller;

  static const _icons = <String, IconData>{
    'add_income': Icons.add_circle_outline,
    'add_expense': Icons.remove_circle_outline,
    'attendance': Icons.event_available_outlined,
    'records': Icons.receipt_long_outlined,
    'my_crops': Icons.grass_outlined,
    'sites': Icons.agriculture_outlined,
    'parties': Icons.people_outline,
    'reports': Icons.analytics_outlined,
  };

  @override
  Widget build(BuildContext context) => Obx(() => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: controller.quickActions.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 8,
      childAspectRatio: 0.82,
    ),
    itemBuilder: (context, index) {
      final id = controller.quickActions[index];
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => controller.openQuickAction(id),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(_icons[id], color: Theme.of(context).colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 6),
            Text((HomeController.quickActionLabels[id] ?? id).tr,
              maxLines: 2, textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      );
    },
  ));
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.4)),
    ),
    child: Row(children: [
      Icon(icon, size: 30, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 3),
        Text(message, style: Theme.of(context).textTheme.bodySmall),
      ])),
    ]),
  );
}

class _SiteCard extends StatelessWidget {
  const _SiteCard({required this.name, required this.location, required this.area, required this.onTap});
  final String name;
  final String location;
  final String area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
      padding: const EdgeInsets.all(15),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(Icons.agriculture_outlined, color: Theme.of(context).colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(location.isEmpty ? 'location_not_set'.tr : location,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(area == 'Area not set' ? 'area_not_set'.tr : area, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 6),
          Row(children: [
            Text('${'income'.tr}: —', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(width: 12),
            Text('${'expense'.tr}: —', style: Theme.of(context).textTheme.labelSmall),
          ]),
        ])),
        const Icon(Icons.chevron_right),
      ]),
      ),
    ),
  );
}
