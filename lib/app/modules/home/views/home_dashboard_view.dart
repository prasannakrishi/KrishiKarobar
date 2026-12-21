import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class HomeDashboardView extends GetView<HomeController> {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
            Center(child: Text('Could not load your dashboard.')),
            Center(child: TextButton(
              onPressed: controller.loadDashboard,
              child: const Text('Try again'),
            )),
          ]);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _DashboardFilters(controller: controller),
            const SizedBox(height: 20),
            _SectionHeading(title: 'Financial Overview', trailing: 'Fiscal year to date'),
            const SizedBox(height: 12),
            const _FinancialUnavailable(),
            const SizedBox(height: 22),
            _SectionHeading(
              title: 'Quick Actions',
              trailingWidget: TextButton.icon(
                onPressed: () => _showQuickActionEditor(context),
                icon: const Icon(Icons.tune, size: 17),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(height: 10),
            _QuickActionsGrid(controller: controller),
            const SizedBox(height: 22),
            const _SectionHeading(title: 'Active Seasons'),
            const SizedBox(height: 10),
            const _EmptySection(
              icon: Icons.spa_outlined,
              title: 'No active seasons yet',
              message: 'Season tracking will appear here when the season module is available.',
            ),
            const SizedBox(height: 22),
            _SectionHeading(
              title: 'My Sites',
              trailingWidget: TextButton(
                onPressed: () => controller.openQuickAction('sites'),
                child: const Text('View all'),
              ),
            ),
            const SizedBox(height: 10),
            if (controller.visibleFarms.isEmpty)
              const _EmptySection(
                icon: Icons.agriculture_outlined,
                title: 'No sites added',
                message: 'Add a site to start organizing your farm locations.',
              )
            else
              ...controller.visibleFarms.map((farm) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SiteCard(
                  name: farm.name,
                  location: farm.location,
                  area: controller.areaLabel(farm.id),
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
        builder: (context, setState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customize Quick Actions', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text('Select and reorder shortcuts shown on Home.'),
                const SizedBox(height: 12),
                ...HomeController.quickActionLabels.entries.map((entry) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: draft.contains(entry.key),
                  title: Text(entry.value),
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      if (!draft.contains(entry.key)) draft.add(entry.key);
                    } else {
                      draft.remove(entry.key);
                    }
                  }),
                )),
                const SizedBox(height: 8),
                Row(children: [
                  TextButton(
                    onPressed: () => setState(() {
                      draft
                        ..clear()
                        ..addAll(HomeController.defaultQuickActions);
                    }),
                    child: const Text('Reset'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(sheetContext, draft),
                    child: const Text('Save'),
                  ),
                ]),
              ],
            ),
          ),
        ),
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
          value: controller.selectedSiteId.value,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Site',
            prefixIcon: Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('All Sites')),
            ...controller.farms.map((farm) => DropdownMenuItem(
              value: farm.id,
              child: Text(farm.name, overflow: TextOverflow.ellipsis),
            )),
          ],
          onChanged: (value) => controller.selectedSiteId.value = value ?? '',
        ),
      ),
      const SizedBox(width: 10),
      const Expanded(
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Season',
            prefixIcon: Icon(Icons.spa_outlined),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: Row(
            children: [
              Expanded(child: Text('All Seasons', overflow: TextOverflow.ellipsis)),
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
        Expanded(child: _MetricCard(label: 'Total Income', icon: Icons.south_west_rounded)),
        SizedBox(width: 10),
        Expanded(child: _MetricCard(label: 'Total Expense', icon: Icons.north_east_rounded)),
      ]),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _MetricCard(label: 'Net Profit', icon: Icons.account_balance_wallet_outlined)),
        SizedBox(width: 10),
        Expanded(child: _MetricCard(label: 'Wages to Pay', icon: Icons.payments_outlined)),
      ]),
      const SizedBox(height: 8),
      const Align(
        alignment: Alignment.centerLeft,
        child: Text('Financial totals will appear after Income and Expense records are implemented.',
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
        Text(label, style: Theme.of(context).textTheme.bodySmall),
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
            Text(HomeController.quickActionLabels[id] ?? id,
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
  const _SiteCard({required this.name, required this.location, required this.area});
  final String name;
  final String location;
  final String area;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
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
          Text(location.isEmpty ? 'Location not set' : location,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(area, style: Theme.of(context).textTheme.labelSmall),
        ])),
        const Icon(Icons.chevron_right),
      ]),
    ),
  );
}
