import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';
import '../data/parties_repository.dart';
import '../domain/party.dart';
import 'parties_controller.dart';

class PartiesPage extends GetView<PartiesController> {
  const PartiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(children: [
            Expanded(child: Text('Parties', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
            Obx(() => TextButton.icon(
              onPressed: () { controller.showArchived.toggle(); controller.load(); },
              icon: Icon(controller.showArchived.value ? Icons.inventory_2_outlined : Icons.archive_outlined),
              label: Text(controller.showArchived.value ? 'Archived' : 'Active'),
            )),
            IconButton(onPressed: () => _openForm(context), icon: const Icon(Icons.person_add_alt_1_rounded), tooltip: 'Add party'),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: TextField(
            onChanged: (value) => controller.search.value = value,
            decoration: InputDecoration(
              hintText: 'Search name, phone or role',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              suffixIcon: IconButton(onPressed: () => controller.search.value = '', icon: const Icon(Icons.close)),
            ),
          ),
        ),
        Expanded(child: Obx(() {
          if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());
          final items = controller.filteredParties;
          if (items.isEmpty) return _EmptyParties(onAdd: () => _openForm(context), archived: controller.showArchived.value);
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final party = items[index];
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    leading: CircleAvatar(child: Text(party.name.trim().isEmpty ? '?' : party.name.trim()[0].toUpperCase())),
                    title: Text(party.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (party.phone?.isNotEmpty == true) Padding(padding: const EdgeInsets.only(top: 3), child: Text(party.phone!)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 5, runSpacing: 4, children: party.roles.map((role) => Chip(
                        label: Text(role, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      )).toList()),
                    ]),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'edit') _openForm(context, party: party);
                        if (action == 'archive') await controller.archive(party);
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'archive', child: Text(party.isArchived ? 'Restore' : 'Archive')),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        })),
      ])),
    );
  }

  Future<Contact?> _chooseContact(BuildContext context) async {
    try {
      final granted = await FlutterContacts.requestPermission(readonly: true);
      if (!granted) {
        Get.snackbar('Contacts permission', 'Allow contacts access to import a saved contact.');
        return null;
      }
      final contacts = await FlutterContacts.getContacts(withProperties: true);
      if (!context.mounted) return null;
      if (contacts.isEmpty) {
        Get.snackbar('No contacts', 'No contacts were found on this device.');
        return null;
      }
      return await showDialog<Contact>(
        context: context,
        builder: (dialogContext) {
          var query = '';
          return StatefulBuilder(builder: (context, setDialogState) {
            final filtered = contacts.where((contact) {
              final value = query.trim().toLowerCase();
              if (value.isEmpty) return true;
              return contact.displayName.toLowerCase().contains(value) ||
                contact.phones.any((phone) => phone.number.toLowerCase().contains(value));
            }).toList();
            return AlertDialog(
              title: const Text('Choose a contact'),
              content: SizedBox(
                width: 440,
                height: 420,
                child: Column(children: [
                  TextField(
                    autofocus: true,
                    onChanged: (value) => setDialogState(() => query = value),
                    decoration: const InputDecoration(
                      hintText: 'Search contacts',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: filtered.isEmpty
                    ? const Center(child: Text('No matching contacts'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final contact = filtered[index];
                          final phone = contact.phones.isEmpty ? '' : contact.phones.first.number;
                          return ListTile(
                            leading: CircleAvatar(child: Text(contact.displayName.isEmpty ? '?' : contact.displayName[0].toUpperCase())),
                            title: Text(contact.displayName.isEmpty ? 'Unnamed contact' : contact.displayName),
                            subtitle: phone.isEmpty ? null : Text(phone),
                            onTap: () => Navigator.of(dialogContext).pop(contact),
                          );
                        },
                      )),
                ]),
              ),
              actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel'))],
            );
          });
        },
      );
    } catch (error) {
      Get.snackbar('Could not open contacts', error.toString());
      return null;
    }
  }

  Future<void> _openForm(BuildContext context, {Party? party}) async {
    final name = TextEditingController(text: party?.name ?? '');
    final phone = TextEditingController(text: party?.phone ?? '');
    final email = TextEditingController(text: party?.email ?? '');
    final address = TextEditingController(text: party?.address ?? '');
    final notes = TextEditingController(text: party?.notes ?? '');
    final roles = <String>{...?party?.roles}.obs;
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Form(key: formKey, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Expanded(child: Text(party == null ? 'Add party' : 'Edit party', style: Theme.of(context).textTheme.titleLarge)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            if (party == null) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final contact = await _chooseContact(context);
                  if (contact == null) return;
                  setState(() {
                    if (contact.displayName.trim().isNotEmpty) name.text = contact.displayName.trim();
                    if (contact.phones.isNotEmpty) phone.text = contact.phones.first.number;
                    if (contact.emails.isNotEmpty) email.text = contact.emails.first.address;
                  });
                },
                icon: const Icon(Icons.contacts_outlined),
                label: const Text('Import from phone contacts'),
              ),
              const SizedBox(height: 8),
              const Text('Contact details will be copied into this form. You can review and edit them before saving.', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
            ],
            TextFormField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Name *', border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a name' : null),
            const SizedBox(height: 10),
            TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextFormField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextFormField(controller: address, decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            Text('Party roles *', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 5),
            Obx(() => Wrap(spacing: 7, children: PartiesRepository.availableRoles.map((role) => FilterChip(
              label: Text(role), selected: roles.contains(role),
              onSelected: (selected) => selected ? roles.add(role) : roles.remove(role),
            )).toList())),
            const SizedBox(height: 10),
            TextFormField(controller: notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (roles.isEmpty) { Get.snackbar('Party roles', 'Select at least one role.'); return; }
                final saved = await controller.save(PartyDraft(
                  name: name.text, phone: phone.text, email: email.text,
                  address: address.text, notes: notes.text, roles: roles.toList(),
                ), id: party?.id);
                if (saved && context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.save_outlined), label: const Text('Save party'),
            ),
          ],
        ))),
      )),
    );
    name.dispose(); phone.dispose(); email.dispose(); address.dispose(); notes.dispose();
  }
}

class _EmptyParties extends StatelessWidget {
  const _EmptyParties({required this.onAdd, required this.archived});
  final VoidCallback onAdd;
  final bool archived;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(archived ? Icons.inventory_2_outlined : Icons.people_alt_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 12),
      Text(archived ? 'No archived parties' : 'No parties added yet', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      Text(archived ? 'Archived parties will appear here.' : 'Add customers, suppliers, employees or workers to keep their details in one place.', textAlign: TextAlign.center),
      if (!archived) ...[const SizedBox(height: 16), FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add party'))],
    ]),
  ));
}
