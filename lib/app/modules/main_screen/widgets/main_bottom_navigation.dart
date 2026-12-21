import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/main_navigation_constants.dart';
import '../controllers/main_screen_controller.dart';

class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({super.key, required this.controller});
  final MainScreenController controller;

  @override
  Widget build(BuildContext context) => Obx(()=>NavigationBar(
    selectedIndex:controller.currentIndex,
    onDestinationSelected:controller.selectSlot,
    destinations:controller.slotModuleIds.map((id) {
      final item=MainNavigationConstants.itemById(id);
      return NavigationDestination(icon:Icon(item.icon), selectedIcon:Icon(item.selectedIcon), label:item.titleKey.tr);
    }).toList(growable:false),
  ));
}
