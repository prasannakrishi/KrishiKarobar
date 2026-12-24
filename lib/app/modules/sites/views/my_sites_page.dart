import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/u_empty_state.dart';
import '../domain/entities/site.dart';
import '../presentation/controllers/sites_controller.dart';
import '../presentation/pages/site_form_page.dart';

class MySitesPage extends StatelessWidget {
  const MySitesPage({super.key});

  Future<void> _openCreate() async {
    await Get.to(() => const SiteFormPage());
  }

  Future<void> _openEdit(Site site) async {
    await Get.to(() => SiteFormPage(site: site));
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SitesController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text('sites'.tr, style: Theme.of(context).textTheme.titleLarge),
              ),
              IconButton.filledTonal(
                tooltip: 'add_site'.tr,
                onPressed: _openCreate,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.sites.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.sites.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  UEmptyState(
                    icon: Icons.agriculture_outlined,
                    title: 'no_sites_yet'.tr,
                    message: 'no_sites_yet_message'.tr,
                    actionLabel: 'add_site'.tr,
                    onAction: _openCreate,
                  ),
                ],
              );
            }
            return RefreshIndicator(
              onRefresh: controller.loadSites,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: controller.sites.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final site = controller.sites[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(site.name, style: Theme.of(context).textTheme.titleMedium),
                              ),
                              Text(site.status, style: Theme.of(context).textTheme.labelMedium),
                              IconButton(
                                tooltip: 'edit_site'.tr,
                                onPressed: () => _openEdit(site),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                          Text(site.siteCode, style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: site.farmTypes.map((type) => Chip(
                              label: Text(type.tr),
                              visualDensity: VisualDensity.compact,
                            )).toList(),
                          ),
                          Text('${site.area} ${site.areaUnit} • ${site.ownership.tr}'),
                          if ((site.address ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(site.address!, style: Theme.of(context).textTheme.bodySmall),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.cloud_upload_outlined, size: 16),
                              const SizedBox(width: 5),
                              Text(site.syncStatus.tr, style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}
