import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../sites/presentation/pages/site_form_page.dart';
import '../constants/main_navigation_constants.dart';
import '../controllers/main_screen_controller.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key, required this.scaffoldKey, required this.controller});
  final GlobalKey<ScaffoldState> scaffoldKey;
  final MainScreenController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final item = MainNavigationConstants.itemById(controller.activePageId.value);
    return AppBar(
      leading: IconButton(tooltip:'open_menu'.tr, icon:const Icon(Icons.menu), onPressed:()=>scaffoldKey.currentState?.openDrawer()),
      title:Text(item.titleKey.tr),
      actions: [
        if (controller.activePageId.value == 'sites')
          IconButton(
            tooltip: 'add_site'.tr,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.to(() => const SiteFormPage()),
          ),
        IconButton(
          tooltip: 'notifications'.tr,
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: controller.openNotifications,
        ),
      ],
    );
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
