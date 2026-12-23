import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../sites/presentation/pages/site_form_page.dart';
import '../../expenses_categories/views/expense_category_form_page.dart';
import '../constants/main_navigation_constants.dart';
import '../controllers/main_screen_controller.dart';
import '../../expenses_categories/controllers/expense_categories_controller.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key, required this.scaffoldKey, required this.controller});
  final GlobalKey<ScaffoldState> scaffoldKey;
  final MainScreenController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final pageId = controller.activePageId.value;
    final item = MainNavigationConstants.itemById(pageId);
    final title = pageId == 'expenses_categories' ? 'Expenses Categories' : item.titleKey.tr;
    return AppBar(
      leading: IconButton(tooltip:'open_menu'.tr, icon:const Icon(Icons.menu), onPressed:()=>scaffoldKey.currentState?.openDrawer()),
      title:Text(title),
      actions: [
        if (pageId == 'sites')
          IconButton(
            tooltip: 'add_site'.tr,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.to(() => const SiteFormPage()),
          ),
        if (pageId == 'expenses_categories')
          IconButton(
            tooltip: 'Add category',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.to(() => const ExpenseCategoryFormPage()),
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
