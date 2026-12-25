import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/helper/nepali_date_time.dart';
import '../data/attendance_repository.dart';
import 'attendance_controller.dart';
import 'attendance_history_page.dart';

class AttendancePage extends GetView<AttendanceController> {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final workers = controller.workers;
    return SafeArea(child: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          Expanded(child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              IconButton(
                tooltip: 'Previous day',
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.changeDate(controller.selectedDate.value.subtract(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () async {
                  final today = DateTime.now();
                  final picked = await pickNepaliDate(
                    context: context,
                    initialDate: controller.selectedDate.value,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(today.year, today.month, today.day),
                  );
                  if (picked != null) controller.changeDate(picked);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.calendar_month_outlined, size: 19),
                    const SizedBox(width: 8),
                    Flexible(child: Text(_dateLabel(controller.selectedDate.value), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                  ]),
                ),
              )),
              IconButton(
                tooltip: 'Next day',
                visualDensity: VisualDensity.compact,
                onPressed: _isTodayOrFuture(controller.selectedDate.value)
                    ? null
                    : () => controller.changeDate(controller.selectedDate.value.add(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_right),
              ),
            ]),
          )),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(children: [
          Expanded(child: _Metric(label: 'Workers', value: '${workers.length}')),
          Expanded(child: _Metric(label: 'Marked', value: '${controller.markedCount}')),
          Expanded(child: _Metric(label: 'Present', value: '${controller.presentCount}')),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Divider(height: 16, thickness: 1),
      ),
      Expanded(child: controller.loading.value
        ? const Center(child: CircularProgressIndicator())
        : workers.isEmpty
          ? const _EmptyState()
          : RefreshIndicator(onRefresh: controller.load, child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: workers.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 58),
              itemBuilder: (context, index) => _WorkerTile(
                worker: workers[index],
                selected: controller.selectedIds.contains(workers[index].id),
                selectionMode: controller.selectionMode.value,
                onLongPress: () => controller.toggleSelection(workers[index].id),
                onTap: () {
                  if (controller.selectionMode.value) controller.toggleSelection(workers[index].id);
                },
                onMark: () {
                  controller.selectedIds.assignAll([workers[index].id]);
                  controller.selectionMode.value = true;
                  _openMarkSheet(context);
                },
              ),
            ))),
      if (controller.selectionMode.value)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(children: [
            TextButton(onPressed: controller.clearSelection, child: const Text('Cancel')),
            const Spacer(),
            FilledButton.icon(onPressed: () => _openMarkSheet(context), icon: const Icon(Icons.fact_check_outlined), label: const Text('Mark Attendance')),
          ]),
        ),
      const Divider(height: 1),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: _showAddWorker,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add Worker'),
            )),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton.icon(
              onPressed: () => Get.to(() => AttendanceHistoryPage(repository: controller.repository)),
              icon: const Icon(Icons.history),
              label: const Text('History'),
            )),
          ]),
        ),
      ),
    ]));
  });

  Future<void> _showAddWorker() async {
    final items = await controller.repository.getNonWorkers();
    if (!Get.context!.mounted) return;
    final chosen = await showModalBottomSheet<String>(
      context: Get.context!, showDragHandle: true, isScrollControlled: true,
      builder: (context) => SafeArea(child: SizedBox(
        height: 480,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(children: [
              Expanded(child: Text('Add Worker', style: Theme.of(context).textTheme.titleLarge)),
              TextButton.icon(
                onPressed: () => Navigator.pop(context, '__create__'),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Create new'),
              ),
            ]),
          ),
          const Divider(height: 1),
          Expanded(child: items.isEmpty
            ? const Center(child: Text('No unassigned Parties available. Create a new Worker.'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(items[i]['name']!),
                  subtitle: items[i]['phone']!.isEmpty ? null : Text(items[i]['phone']!),
                  trailing: const Icon(Icons.add_circle_outline),
                  onTap: () => Navigator.pop(context, items[i]['id']),
                ),
              )),
        ]),
      )),
    );
    if (chosen == null) return;
    if (chosen == '__create__') {
      await _createWorker();
    } else {
      try {
        await controller.addWorker(chosen);
        Get.snackbar('Worker added', 'The selected Party is now available in Attendance.');
      } catch (error) {
        Get.snackbar('Could not add worker', error.toString());
      }
    }
  }

  Future<void> _createWorker() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final rate = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String wageType = 'daily_wage';
    final saved = await showModalBottomSheet<bool>(
      context: Get.context!, showDragHandle: true, isScrollControlled: true, useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create Worker', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Worker name *', border: OutlineInputBorder()),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter worker name' : null,
              ),
              const SizedBox(height: 12),
              TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (optional)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: wageType,
                decoration: const InputDecoration(labelText: 'Wage type', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'daily_wage', child: Text('Daily wage')),
                  DropdownMenuItem(value: 'enter_wage_each_day', child: Text('Enter wage each day')),
                  DropdownMenuItem(value: 'attendance_only', child: Text('Attendance only')),
                  DropdownMenuItem(value: 'quantity_rate', child: Text('Quantity / rate')),
                ],
                onChanged: (value) => setState(() => wageType = value ?? wageType),
              ),
              if (wageType == 'daily_wage' || wageType == 'quantity_rate') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: rate,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Default rate (Rs.)', border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final parsed = double.tryParse(value.trim());
                    return parsed == null || parsed < 0 ? 'Enter a valid amount' : null;
                  },
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final parsedRate = double.tryParse(rate.text.trim());
                  try {
                    await controller.repository.createWorker(
                      name: name.text,
                      phone: phone.text,
                      wageType: wageType,
                      defaultRateMinor: parsedRate == null ? null : (parsedRate * 100).round(),
                    );
                    await controller.load();
                    if (sheetContext.mounted) Navigator.pop(sheetContext, true);
                  } catch (error) {
                    Get.snackbar('Could not create worker', error.toString());
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Create Worker'),
              ),
            ],
          )),
        ),
      )),
    );
    name.dispose();
    phone.dispose();
    rate.dispose();
    if (saved == true) Get.snackbar('Worker created', 'The new worker is ready for attendance.');
  }

  Future<void> _openMarkSheet(BuildContext context) async {
    final ids = controller.selectedIds.toList();
    if (ids.isEmpty) return;
    String status = 'present';
    DateTime date = controller.selectedDate.value;
    final note = TextEditingController();
    final names = controller.workers.where((w) => ids.contains(w.id)).map((w) => w.name).toList();
    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ids.length == 1 ? 'Mark Attendance — ${names.first}' : 'Mark Attendance', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${ids.length} worker${ids.length == 1 ? '' : 's'} selected'),
          const SizedBox(height: 18),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_today_outlined), title: const Text('Attendance Date'), subtitle: Text(_dateLabel(date)), trailing: const Icon(Icons.chevron_right), onTap: () async {
            final picked = await pickNepaliDate(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
            if (picked != null) setState(() => date = picked);
          }),
          const SizedBox(height: 8),
          const Text('Attendance Type'),
          const SizedBox(height: 8),
          SegmentedButton<String>(segments: const [
            ButtonSegment(value: 'present', label: Text('Present')),
            ButtonSegment(value: 'half_day', label: Text('Half Day')),
            ButtonSegment(value: 'absent', label: Text('Absent')),
          ], selected: {status}, onSelectionChanged: (v) => setState(() => status = v.first)),
          const SizedBox(height: 16),
          TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder())),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.pop(sheetContext, true), child: const Text('Confirm & Save Attendance')),
        ]),
      )),
    );
    if (saved == true) {
      try { await controller.save(status: status, note: note.text, date: date); }
      catch (e) { Get.snackbar('Attendance not saved', e.toString()); }
    }
    note.dispose();
  }

  static bool _isTodayOrFuture(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(date.year, date.month, date.day);
    return !selected.isBefore(today);
  }

  static String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(date.year, date.month, date.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final prefix = selected == today
        ? 'Today • '
        : selected == yesterday
            ? 'Yesterday • '
            : '';
    return '$prefix${formatNepaliDate(date, pattern: 'yyyy MMMM dd')}';
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(children: [Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), Text(label, style: Theme.of(context).textTheme.bodySmall)]);
}

class _WorkerTile extends StatefulWidget {
  const _WorkerTile({required this.worker, required this.selected, required this.selectionMode, required this.onTap, required this.onLongPress, required this.onMark});
  final AttendanceWorker worker;
  final bool selected, selectionMode;
  final VoidCallback onTap, onLongPress, onMark;
  @override
  State<_WorkerTile> createState() => _WorkerTileState();
}

class _WorkerTileState extends State<_WorkerTile> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final worker = widget.worker;
    final selected = widget.selected;
    final selectionMode = widget.selectionMode;
    final status = worker.status;
    final label = status == 'present' ? 'Present' : status == 'half_day' ? 'Half Day' : status == 'absent' ? 'Absent' : 'Not marked';
    final color = status == 'present' ? Colors.green : status == 'half_day' ? Colors.orange : status == 'absent' ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.outline;
    final wage = worker.wageType.replaceAll('_', ' ');
    return Material(
      color: selected ? Theme.of(context).colorScheme.primaryContainer.withOpacity(.45) : Colors.transparent,
      child: InkWell(
        onTap: () { if (selectionMode) widget.onTap(); else setState(() => expanded = !expanded); },
        onLongPress: widget.onLongPress,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Row(children: [
              if (selectionMode) Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? Theme.of(context).colorScheme.primary : null),
              ),
              CircleAvatar(radius: 19, child: Text(worker.name.isEmpty ? '?' : worker.name[0].toUpperCase())),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(worker.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('${wage[0].toUpperCase()}${wage.substring(1)}${worker.defaultRateMinor == null ? '' : ' • Rs. ${(worker.defaultRateMinor! / 100).toStringAsFixed(2)}'}', style: Theme.of(context).textTheme.bodySmall),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
                child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 4),
              Icon(expanded ? Icons.expand_less : Icons.expand_more, size: 20),
            ]),
          ),
          if (expanded) Padding(
            padding: const EdgeInsets.fromLTRB(58, 0, 8, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if ((worker.phone ?? '').isNotEmpty) Text('Phone: ${worker.phone}'),
              Text('Wage configuration: ${wage[0].toUpperCase()}${wage.substring(1)}'),
              if (worker.defaultRateMinor != null) Text('Default rate: Rs. ${(worker.defaultRateMinor! / 100).toStringAsFixed(2)}'),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: widget.onMark, icon: const Icon(Icons.edit_calendar_outlined), label: const Text('Mark this worker'))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.event_available_outlined, size: 52, color: Theme.of(context).colorScheme.primary),
    const SizedBox(height: 12), const Text('No workers added yet', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6), const Text('Add a Party as a Worker to start recording attendance.', textAlign: TextAlign.center),
  ])));
}
