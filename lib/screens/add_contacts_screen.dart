import 'package:material_ui/material_ui.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../app.dart';
import '../core/models.dart';
import '../core/phone_number.dart';

Future<void> openAddContacts(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const AddContactsScreen()));

/// Pick people from the phonebook, or type a number. Typing works without
/// giving Amaan access to the phonebook.
class AddContactsScreen extends StatefulWidget {
  const AddContactsScreen({super.key});

  @override
  State<AddContactsScreen> createState() => _AddContactsScreenState();
}

class _AddContactsScreenState extends State<AddContactsScreen> {
  final Set<SosContact> _chosen = {};
  List<SosContact>? _phonebook;
  bool _refused = false;
  String _search = '';

  Future<void> _openPhonebook() async {
    final status = await FlutterContacts.permissions.request(
      PermissionType.read,
    );
    if (status != PermissionStatus.granted &&
        status != PermissionStatus.limited) {
      if (mounted) setState(() => _refused = true);
      return;
    }
    final people = await FlutterContacts.getAll(
      properties: {ContactProperty.phone},
    );
    final found = <SosContact>{
      for (final person in people)
        for (final phone in person.phones)
          if (cleanPhoneNumber(phone.number) case final number?)
            SosContact(name: person.displayName ?? number, phone: number),
    };
    if (!mounted) return;
    setState(() {
      _phonebook = found.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    });
  }

  Future<void> _typeNumber() async {
    final contact = await showModalBottomSheet<SosContact>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _TypeNumberSheet(),
    );
    if (contact == null || !mounted) return;
    _chosen.add(contact);
    await _save();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await AppScope.read(context).addContacts(_chosen);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final phonebook = _phonebook;
    return Scaffold(
      appBar: AppBar(title: const Text('Add SOS contacts')),
      body: phonebook == null ? _choices() : _list(phonebook),
      bottomNavigationBar: _chosen.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: _save,
                child: Text(
                  _chosen.length == 1
                      ? 'Add 1 person'
                      : 'Add ${_chosen.length} people',
                ),
              ),
            ),
    );
  }

  Widget _choices() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset('assets/add-contact.png', height: 110),
          const SizedBox(height: 16),
          Text(
            _refused
                ? 'Amaan may not read your phonebook. That is fine: type the number instead.'
                : 'Amaan only keeps the people you choose, and only on this phone.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _openPhonebook,
            child: const Text('Choose from phonebook'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: _typeNumber,
            child: const Text('Type a number'),
          ),
        ],
      ),
    );
  }

  Widget _list(List<SosContact> phonebook) {
    final wanted = _search.toLowerCase();
    final shown = [
      for (final contact in phonebook)
        if (contact.name.toLowerCase().contains(wanted) ||
            contact.phone.contains(wanted))
          contact,
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: TextField(
            onChanged: (value) => setState(() => _search = value.trim()),
            decoration: InputDecoration(
              labelText: 'Search',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text('Nobody found.'),
                TextButton(
                  onPressed: _typeNumber,
                  child: const Text('Type a number'),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (_, index) {
              final contact = shown[index];
              return CheckboxListTile(
                value: _chosen.contains(contact),
                title: Text(contact.name),
                subtitle: Text(contact.phone),
                onChanged: (on) => setState(
                  () => on! ? _chosen.add(contact) : _chosen.remove(contact),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TypeNumberSheet extends StatefulWidget {
  const _TypeNumberSheet();

  @override
  State<_TypeNumberSheet> createState() => _TypeNumberSheetState();
}

class _TypeNumberSheetState extends State<_TypeNumberSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _add() {
    final phone = cleanPhoneNumber(_phone.text);
    if (phone == null) {
      setState(() => _error = 'That does not look like a phone number.');
      return;
    }
    final name = _name.text.trim();
    Navigator.of(context)
        .pop(SosContact(name: name.isEmpty ? phone : name, phone: phone));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Add a number',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              labelText: 'Phone number',
              helperText: 'Add the country code if they live abroad',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _add, child: const Text('Add')),
        ],
      ),
    );
  }
}
