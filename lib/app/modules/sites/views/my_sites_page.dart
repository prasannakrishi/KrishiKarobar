import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/u_button.dart';
import '../../../../common/widgets/u_empty_state.dart';
import '../../../../common/widgets/u_search_bar.dart';
import '../domain/entities/site.dart';
import '../presentation/controllers/sites_controller.dart';
import '../presentation/pages/site_form_page.dart';

class MySitesPage extends StatefulWidget {
  const MySitesPage({super.key});

  @override
  State<MySitesPage> createState() => _MySitesPageState();
}

class _MySitesPageState extends State<MySitesPage> {
  String _query = '';

  Future<void> _openCreate() async {
    await Get.to(() => const SiteFormPage());
  }

  Future<void> _openEdit(Site site) async {
    await Get.to(() => SiteFormPage(site: site));
  }

  List<Site> _filterSites(List<Site> sites) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return sites;
    return sites.where((site) {
      return site.name.toLowerCase().contains(query) ||
          site.farmTypes.any((type) => type.toLowerCase().contains(query)) ||
          (site.address ?? '').toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SitesController>();
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'sites'.tr,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF405A49),
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'add_site'.tr,
                onPressed: _openCreate,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: USearchBar(
            hintText: 'search_sites'.tr,
            onChanged: (value) => setState(() => _query = value),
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
            final visibleSites = _filterSites(controller.sites);
            return RefreshIndicator(
              onRefresh: controller.loadSites,
              child: visibleSites.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        UEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'no_sites_found'.tr,
                          message: 'no_sites_found_message'.tr,
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: visibleSites.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final site = visibleSites[index];
                        return _SiteOverviewCard(
                          site: site,
                          onTap: () => _openEdit(site),
                        );
                      },
                    ),
            );
          }),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: UButton(
              text: 'add_site'.tr,
              icon: const Icon(Icons.add_rounded),
              onPressed: _openCreate,
              isFullWidth: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _SiteOverviewCard extends StatelessWidget {
  const _SiteOverviewCard({required this.site, required this.onTap});

  final Site site;
  final VoidCallback onTap;

  String get _areaText {
    final area = site.area == site.area.roundToDouble()
        ? site.area.toStringAsFixed(0)
        : site.area.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    return '$area ${site.areaUnit}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = site.status.toLowerCase() == 'active';
    return Material(
      color: theme.cardColor,
      elevation: 1.5,
      shadowColor: const Color(0x1A52664F),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 158,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFF3EEDD),
                          Color(0xFFDCE0C8),
                          Color(0xFF7E9069),
                        ],
                        stops: [0, 0.58, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 24,
                    child: Icon(Icons.cloud_rounded, size: 34,
                        color: Colors.white.withValues(alpha: 0.48)),
                  ),
                  Positioned(
                    right: 42,
                    top: 28,
                    child: Icon(Icons.park_rounded, size: 74,
                        color: const Color(0xFF82936A).withValues(alpha: 0.8)),
                  ),
                  Positioned(
                    left: 28,
                    bottom: 12,
                    child: Icon(Icons.park_rounded, size: 64,
                        color: const Color(0xFF8D9A70).withValues(alpha: 0.9)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -28,
                    child: Icon(Icons.landscape_rounded, size: 220,
                        color: const Color(0xFF647B51).withValues(alpha: 0.8)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: Icon(Icons.home_work_rounded, size: 112,
                        color: const Color(0xFF53664B)),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          site.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            shadows: const [Shadow(color: Colors.black45, blurRadius: 8)],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          site.ownership.tr,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            shadows: const [Shadow(color: Colors.black45, blurRadius: 6)],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        child: Text(
                          _areaText,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: const Color(0xFF286B50),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _SiteMetric(
                      label: 'farm_type'.tr,
                      value: site.farmTypes.map((type) => type.tr).join(', '),
                    ),
                  ),
                  const _MetricDivider(),
                  Expanded(
                    child: _SiteMetric(label: 'site_area'.tr, value: _areaText),
                  ),
                  const _MetricDivider(),
                  Expanded(
                    child: _SiteMetric(
                      label: 'site_status'.tr,
                      value: site.status.tr,
                      valueColor: isActive
                          ? const Color(0xFF286B50)
                          : const Color(0xFF9A573F),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF9A9A88)),
                ],
              ),
            ),
            Container(
              color: const Color(0xFFFAF8F0),
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 13),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 17,
                      color: Color(0xFF71806A)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      (site.address ?? '').trim().isEmpty
                          ? 'location_not_added'.tr
                          : site.address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF667064),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.cloud_done_outlined,
                    size: 16,
                    color: site.syncStatus.toLowerCase() == 'synced'
                        ? const Color(0xFF286B50)
                        : const Color(0xFF9A8B65),
                  ),
                  const SizedBox(width: 4),
                  Text(site.syncStatus.tr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF77796D),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SiteMetric extends StatelessWidget {
  const _SiteMetric({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: const Color(0xFF92958C), letterSpacing: 0.35)),
          const SizedBox(height: 4),
          Text(value, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor ?? const Color(0xFF26332A),
                fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    width: 1,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: const Color(0xFFE7E6DE),
  );
}
