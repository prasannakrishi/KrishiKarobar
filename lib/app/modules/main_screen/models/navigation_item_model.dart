import 'package:flutter/material.dart';

class NavigationItemModel {
  const NavigationItemModel({required this.id, required this.titleKey, required this.icon, required this.selectedIcon, this.isFixed = false});
  final String id;
  final String titleKey;
  final IconData icon;
  final IconData selectedIcon;
  final bool isFixed;
}
