import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../data/parties_repository.dart';
import '../domain/party.dart';

class PartiesController extends GetxController {
  PartiesController(this.repository);
  final PartiesRepository repository;
  final parties = <Party>[].obs;
  final isLoading = false.obs;
  final showArchived = false.obs;
  final search = ''.obs;

  List<Party> get filteredParties {
    final query = search.value.trim().toLowerCase();
    return parties.where((party) => query.isEmpty ||
      party.name.toLowerCase().contains(query) ||
      (party.phone ?? '').toLowerCase().contains(query) ||
      party.roles.any((role) => role.toLowerCase().contains(query))).toList();
  }

  @override
  void onInit() { super.onInit(); load(); }

  Future<void> load() async {
    isLoading.value = true;
    try { parties.assignAll(await repository.getParties(includeArchived: showArchived.value)); }
    catch (error, stack) {
      debugPrint('[PartiesController.load] $error\n$stack');
      Get.snackbar('Parties', error.toString());
    } finally { isLoading.value = false; }
  }

  Future<bool> save(PartyDraft draft, {String? id}) async {
    try { await repository.save(draft, id: id); await load(); return true; }
    catch (error) { Get.snackbar('Could not save party', error.toString()); return false; }
  }

  Future<void> archive(Party party) async {
    try { await repository.setArchived(party.id, !party.isArchived); await load(); }
    catch (error) { Get.snackbar('Party update failed', error.toString()); }
  }
}
