import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/modules/records/presentation/pages/records_page.dart';
import 'package:krishikarobar/app/modules/attendance/presentation/attendance_page.dart';

import '../../home/views/home_dashboard_view.dart';
import '../../parties/presentation/parties_page.dart';
import '../../sites/views/my_sites_page.dart';
import '../constants/main_navigation_constants.dart';
import '../controllers/main_screen_controller.dart';

class PageContainer extends StatelessWidget {
  const PageContainer({super.key, required this.controller});
  final MainScreenController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final pageId = controller.activePageId.value;
    if (pageId == 'home') return const HomeDashboardView();
    if (pageId == 'sites') return const MySitesPage();
    if (pageId == 'records') return const RecordsPage();
    if (pageId == 'parties') return const PartiesPage();
    if (pageId == 'attendance') return const AttendancePage();

    final item = MainNavigationConstants.itemById(pageId);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.selectedIcon, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(item.titleKey.tr, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'page_module_placeholder'.trParams({'page': item.titleKey.tr}),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  });
}
