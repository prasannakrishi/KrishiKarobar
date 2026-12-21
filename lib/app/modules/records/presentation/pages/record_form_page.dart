import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/common/widgets/u_date_field.dart';
import 'package:krishikarobar/common/widgets/u_number_field.dart';
import 'package:krishikarobar/common/widgets/u_text_field.dart';
import '../../domain/entities/financial_record.dart';

class RecordFormPage extends StatefulWidget {
  const RecordFormPage({super.key, required this.type, required this.onSave});
  final FinancialRecordType type;
  final Future<void> Function(String title, String category, int amountMinor, DateTime date, String? partyId, DateTime? dueDate, String? note) onSave;
  @override
  State<RecordFormPage> createState() => _RecordFormPageState();
}
class _RecordFormPageState extends State<RecordFormPage> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController(), category = TextEditingController(), amount = TextEditingController(), party = TextEditingController(), note = TextEditingController();
  DateTime date = DateTime.now();
  DateTime? dueDate;
  bool saving = false;
  @override
  void dispose() { title.dispose(); category.dispose(); amount.dispose(); party.dispose(); note.dispose(); super.dispose(); }
  Future<void> submit() async {
    if (saving || !formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await widget.onSave(title.text.trim(), category.text.trim(), (double.parse(amount.text) * 100).round(), date, party.text.trim().isEmpty ? null : party.text.trim(), dueDate, note.text.trim().isEmpty ? null : note.text.trim());
      if (mounted) Get.back();
    } catch (_) { Get.snackbar('Save error', 'Could not save record.'); }
    finally { if (mounted) setState(() => saving = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.type == FinancialRecordType.income ? 'Add Income' : 'Add Expense')),
    body: Form(key: formKey, child: ListView(padding: const EdgeInsets.all(16), children: [
      UTextField(controller: title, labelText: 'Name / Description', required: true, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
      const SizedBox(height: 14),
      UTextField(controller: category, labelText: 'Category', required: true, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
      const SizedBox(height: 14),
      UNumberField(controller: amount, labelText: 'Total Amount', prefixText: 'Rs. ', isDecimal: true, required: true, validator: (v) { final n = double.tryParse(v ?? ''); return n == null || n <= 0 ? 'Enter a valid amount' : null; }),
      const SizedBox(height: 14),
      UDateField(labelText: 'Transaction Date', selectedDate: date, allowClear: false, onDateSelected: (v) { if (v != null) setState(() => date = v); }),
      const SizedBox(height: 14),
      UTextField(controller: party, labelText: 'Party ID (optional)'),
      const SizedBox(height: 14),
      UDateField(labelText: 'Due Date (optional)', selectedDate: dueDate, onDateSelected: (v) => setState(() => dueDate = v)),
      const SizedBox(height: 14),
      UTextField(controller: note, labelText: 'Note (optional)', maxLines: 2),
      const SizedBox(height: 24),
      FilledButton(onPressed: saving ? null : submit, child: saving ? const CircularProgressIndicator() : const Text('Save Record')),
    ])),
  );
}
