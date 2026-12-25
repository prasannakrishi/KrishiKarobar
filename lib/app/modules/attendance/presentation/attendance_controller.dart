import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../data/attendance_repository.dart';

class AttendanceController extends GetxController {
  AttendanceController(this.repository);
  final AttendanceRepository repository;
  final workers = <AttendanceWorker>[].obs;
  final selectedIds = <String>{}.obs;
  final selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day).obs;
  final loading = false.obs;
  final selectionMode = false.obs;

  int get markedCount => workers.where((w) => w.status != null).length;
  int get presentCount => workers.where((w) => w.status == 'present').length;

  @override
  void onInit() { super.onInit(); load(); }

  Future<void> load() async {
    loading.value = true;
    try { workers.assignAll(await repository.getWorkers(selectedDate.value)); }
    catch (e, st) { debugPrint('[Attendance] $e\n$st'); Get.snackbar('Attendance', e.toString()); }
    finally { loading.value = false; }
  }

  Future<void> changeDate(DateTime date) async {
    final selected = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (selected.isAfter(today)) return;
    selectedDate.value = selected;
    clearSelection();
    await load();
  }

  void toggleSelection(String id) {
    if (selectedIds.contains(id)) { selectedIds.remove(id); }
    else { selectedIds.add(id); }
    selectionMode.value = selectedIds.isNotEmpty;
  }

  void clearSelection() { selectedIds.clear(); selectionMode.value = false; }

  Future<void> save({required String status, String? note, DateTime? date}) async {
    await repository.saveAttendance(
      partyIds: selectedIds.toList(), date: date ?? selectedDate.value,
      status: status, note: note,
    );
    selectedDate.value = DateTime((date ?? selectedDate.value).year, (date ?? selectedDate.value).month, (date ?? selectedDate.value).day);
    clearSelection();
    await load();
  }

  Future<void> addWorker(String partyId) async {
    await repository.addExistingPartyAsWorker(partyId);
    await load();
  }
}
