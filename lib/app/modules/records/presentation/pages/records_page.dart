import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/financial_record.dart';
import '../../domain/entities/record_payment.dart';
import '../../domain/repositories/records_repository.dart';
import '../controllers/records_controller.dart';
import 'record_form_page.dart';

class RecordsPage extends GetView<RecordsController> {
  const RecordsPage({super.key});
  @override
  Widget build(BuildContext context) => Obx(() {
    final s = controller.summary.value;
    final groups = <String, List<RecordWithSettlement>>{};
    for (final r in controller.rows) {
      final d = r.record.transactionDate;
      groups.putIfAbsent('${d.year}-${d.month.toString().padLeft(2, '0')}', () => []).add(r);
    }
    return RefreshIndicator(onRefresh: controller.refreshRecords, child: ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 10, runSpacing: 10, children: [
        _Summary(label: 'Profit', value: s.profitMinor, color: Colors.green),
        _Summary(label: 'Income', value: s.incomeMinor, color: Colors.teal),
        _Summary(label: 'Expense', value: s.expenseMinor, color: Colors.orange),
        SizedBox(width: (MediaQuery.sizeOf(context).width - 42) / 2, child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Record Count'), Text('${s.recordCount}', style: Theme.of(context).textTheme.titleLarge)])))),
      ]),
      Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => Get.snackbar('Reports', 'Reporting module will be connected in its implementation stage.'), icon: const Icon(Icons.analytics_outlined), label: const Text('Reports'))),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton.tonalIcon(onPressed: () => _open(FinancialRecordType.income), icon: const Icon(Icons.add), label: const Text('Add Income'))),
        const SizedBox(width: 8),
        Expanded(child: FilledButton.tonalIcon(onPressed: () => _open(FinancialRecordType.expense), icon: const Icon(Icons.remove), label: const Text('Add Expense'))),
      ]),
      const SizedBox(height: 16),
      TextField(controller: controller.search, onChanged: (_) => controller.refreshRecords(), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search records', suffixIcon: IconButton(icon: const Icon(Icons.calendar_month_outlined), onPressed: controller.showDateFilter), border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: [
        _Chip(label: 'All', selected: controller.tab.value == 0, onTap: () => controller.selectTab(0)),
        _Chip(label: 'Income', selected: controller.tab.value == 1, onTap: () => controller.selectTab(1)),
        _Chip(label: 'Expense', selected: controller.tab.value == 2, onTap: () => controller.selectTab(2)),
        if (controller.fromDate.value != null || controller.status.value != null) ActionChip(label: const Text('Clear filters'), onPressed: controller.clearFilters),
        PopupMenuButton<RecordPaymentStatus?>(onSelected: controller.chooseStatus, itemBuilder: (_) => const [
          PopupMenuItem(value: null, child: Text('All statuses')),
          PopupMenuItem(value: RecordPaymentStatus.unpaid, child: Text('Unpaid')),
          PopupMenuItem(value: RecordPaymentStatus.partial, child: Text('Partially paid')),
          PopupMenuItem(value: RecordPaymentStatus.paid, child: Text('Paid')),
        ], child: const Chip(avatar: Icon(Icons.filter_alt_outlined), label: Text('Status'))),
      ]),
      const SizedBox(height: 12),
      if (controller.loading.value) const Center(child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator()))
      else if (groups.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No records yet. Add your first income or expense.')))
      else ...groups.entries.map((e) => Card(clipBehavior: Clip.antiAlias, child: ExpansionTile(title: Text(_month(e.key)), subtitle: Text('${e.value.length} records'), initiallyExpanded: true, children: e.value.map((r) => _RecordTile(item: r, onPayment: () => _payment(r))).toList()))),
    ]));
  });

  void _open(FinancialRecordType type) => Get.to(() => RecordFormPage(type: type, onSave: (title, category, amount, date, party, due, note) => controller.save(type: type, title: title, category: category, amountMinor: amount, date: date, partyId: party, dueDate: due, note: note)));

  Future<void> _payment(RecordWithSettlement item) async {
    final c = TextEditingController();
    final value = await Get.dialog<String>(AlertDialog(title: const Text('Add payment'), content: TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount', prefixText: 'Rs. ')), actions: [TextButton(onPressed: Get.back, child: const Text('Cancel')), FilledButton(onPressed: () => Get.back(result: c.text), child: const Text('Save'))]));
    c.dispose();
    if (value == null) return;
    final amount = double.tryParse(value);
    if (amount == null) return;
    try { await controller.addPayment(item, (amount * 100).round()); }
    catch (_) { Get.snackbar('Payment error', 'Amount must be within the outstanding balance.'); }
  }

  static String _month(String key) {
    final p = key.split('-'); final m = int.parse(p[1]);
    return '${const ['January','February','March','April','May','June','July','August','September','October','November','December'][m-1]} ${p[0]}';
  }
}
class _Summary extends StatelessWidget {
  const _Summary({required this.label, required this.value, required this.color});
  final String label; final int value; final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(width: (MediaQuery.sizeOf(context).width - 42) / 2, child: Card(margin: EdgeInsets.zero, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 6), Text('Rs. ${(value / 100).toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.bold))]))));
}
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
  final String label; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap());
}
class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.item, required this.onPayment});
  final RecordWithSettlement item; final VoidCallback onPayment;
  @override
  Widget build(BuildContext context) {
    final r = item.record; final s = item.settlement; final income = r.type == FinancialRecordType.income;
    return ListTile(
      leading: CircleAvatar(child: Icon(income ? Icons.south_west : Icons.north_east)),
      title: Text(r.title),
      subtitle: Text('${r.categoryId} • ${s.status.name} • Due: Rs. ${(s.outstandingMinor / 100).toStringAsFixed(2)}'),
      trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('Rs. ${(r.amountMinor / 100).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
        if (s.outstandingMinor > 0) InkWell(onTap: onPayment, child: const Text('Add payment', style: TextStyle(fontSize: 11))),
      ]),
    );
  }
}
