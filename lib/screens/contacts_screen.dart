import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/models.dart';
import '../theme.dart';
import 'add_contacts_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _remove(BuildContext context, SosContact contact) async {
    final controller = AppScope.read(context);
    await controller.removeContact(contact);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${contact.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.addContacts([contact]),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = AppScope.of(context).contacts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
      children: [
        const Text(
          'SOS contacts',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        Text(
          contacts.isEmpty
              ? 'Nobody gets your SOS yet. Choose people who answer their '
                    'phone and would come for you.'
              : 'These people get a text when you send an SOS.',
        ),
        const SizedBox(height: 16),
        for (final contact in contacts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AmaanColors.blush,
                  child: Image.asset('assets/user.png', height: 28),
                ),
                title: Text(contact.name),
                subtitle: Text(contact.phone),
                trailing: IconButton(
                  tooltip: 'Remove ${contact.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remove(context, contact),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        FilledButton.icon(
          onPressed: () => openAddContacts(context),
          icon: const Icon(Icons.person_add_alt),
          label: Text(contacts.isEmpty ? 'Choose contacts' : 'Add more'),
        ),
      ],
    );
  }
}
