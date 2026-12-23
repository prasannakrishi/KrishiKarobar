import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/main_navigation_constants.dart';
import '../controllers/main_screen_controller.dart';

class MainNavigationDrawer extends StatelessWidget {
  const MainNavigationDrawer({super.key, required this.controller});
  final MainScreenController controller;

  @override
  Widget build(BuildContext context) => Drawer(child:SafeArea(child:Column(children:[
    DrawerHeader(
      margin:EdgeInsets.zero,
      decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer),
      child:Align(alignment:Alignment.bottomLeft, child:Text('app_name'.tr, style:Theme.of(context).textTheme.headlineSmall)),
    ),
    Expanded(child:ListView(padding:EdgeInsets.zero, children:[
      _destination('home', Icons.home_outlined),
      _destination('sites', Icons.agriculture_outlined),
      _destination('records', Icons.receipt_long_outlined),
      _destination('parties', Icons.people_outline),
      _destination('attendance', Icons.event_available_outlined),
      _destination('reports', Icons.analytics_outlined),
      _destination('activities', Icons.work_outline),
      _destination('entries', Icons.edit_note_outlined),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.category_outlined),
        title: const Text('Expenses Categories'),
        onTap: () => controller.openDrawerDestination('expenses_categories'),
      ),
      ListTile(leading:const Icon(Icons.tune), title:Text('customize_navigation'.tr), onTap:(){Get.back(); _showNavigationSettings();}),
      ListTile(leading:const Icon(Icons.settings_outlined), title:Text('settings'.tr), onTap:(){Get.back(); controller.openSettings();}),
    ])),
  ])));

  Widget _destination(String id, IconData icon) {
    final item=MainNavigationConstants.itemById(id);
    return ListTile(leading:Icon(icon), title:Text(item.titleKey.tr), onTap:()=>controller.openDrawerDestination(id));
  }

  void _showNavigationSettings() {
    final draft=controller.slotModuleIds.toList();
    Get.dialog(StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
      title:Text('customize_navigation'.tr),
      content:SizedBox(width:420, child:Column(mainAxisSize:MainAxisSize.min, children:List.generate(3,(offset) {
        final slotIndex=offset+1;
        final choices=controller.availableModulesForSlot(slotIndex,draft);
        return Padding(padding:const EdgeInsets.only(bottom:12), child:DropdownButtonFormField<String>(
          value:draft[slotIndex],
          decoration:InputDecoration(labelText:'navigation_slot'.tr + ' ' + (slotIndex+1).toString(), border:const OutlineInputBorder()),
          items:choices.map((id) {
            final item=MainNavigationConstants.itemById(id);
            return DropdownMenuItem<String>(value:id, child:Text(item.titleKey.tr));
          }).toList(growable:false),
          onChanged:(value){if(value!=null) setDialogState(()=>draft[slotIndex]=value);},
        ));
      }))),
      actions:[
        TextButton(onPressed:()=>Get.back(), child:Text('cancel'.tr)),
        FilledButton(onPressed:() async {final ok=await controller.saveSlotConfiguration(draft); if(ok) Get.back();}, child:Text('save'.tr)),
      ],
    )), barrierDismissible:false);
  }
}
