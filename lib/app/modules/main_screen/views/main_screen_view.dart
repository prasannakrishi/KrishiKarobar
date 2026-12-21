import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_screen_controller.dart';
import '../widgets/main_app_bar.dart';
import '../widgets/main_bottom_navigation.dart';
import '../widgets/main_navigation_drawer.dart';
import '../widgets/page_container.dart';

class MainScreenView extends GetView<MainScreenController> {
  const MainScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey=GlobalKey<ScaffoldState>();
    return Scaffold(
      key:scaffoldKey,
      appBar:MainAppBar(scaffoldKey:scaffoldKey, controller:controller),
      drawer:MainNavigationDrawer(controller:controller),
      body:PageContainer(controller:controller),
      bottomNavigationBar:MainBottomNavigation(controller:controller),
    );
  }
}
