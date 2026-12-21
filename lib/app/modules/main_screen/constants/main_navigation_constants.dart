import 'package:flutter/material.dart';
import '../models/navigation_item_model.dart';

class MainNavigationConstants {
  MainNavigationConstants._();
  static const defaultSlotIds = <String>['home', 'sites', 'records', 'parties', 'more'];
  static const items = <NavigationItemModel>[
    NavigationItemModel(id:'home', titleKey:'home', icon:Icons.home_outlined, selectedIcon:Icons.home_rounded, isFixed:true),
    NavigationItemModel(id:'sites', titleKey:'sites', icon:Icons.agriculture_outlined, selectedIcon:Icons.agriculture),
    NavigationItemModel(id:'records', titleKey:'records', icon:Icons.receipt_long_outlined, selectedIcon:Icons.receipt_long),
    NavigationItemModel(id:'parties', titleKey:'parties', icon:Icons.people_outline, selectedIcon:Icons.people),
    NavigationItemModel(id:'attendance', titleKey:'attendance', icon:Icons.event_available_outlined, selectedIcon:Icons.event_available),
    NavigationItemModel(id:'reports', titleKey:'reports', icon:Icons.analytics_outlined, selectedIcon:Icons.analytics),
    NavigationItemModel(id:'activities', titleKey:'activities', icon:Icons.agriculture_outlined, selectedIcon:Icons.agriculture),
    NavigationItemModel(id:'entries', titleKey:'entries', icon:Icons.edit_note_outlined, selectedIcon:Icons.edit_note),
    NavigationItemModel(id:'more', titleKey:'more', icon:Icons.grid_view_outlined, selectedIcon:Icons.grid_view, isFixed:true),
  ];
  static List<NavigationItemModel> get configurableItems => items.where((item) => !item.isFixed).toList(growable:false);
  static NavigationItemModel itemById(String id) => items.firstWhere((item)=>item.id==id, orElse:()=>items.first);
}
