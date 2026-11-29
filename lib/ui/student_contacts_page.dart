// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../data/student_contacts.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class StudentContactsButton extends StatelessWidget {
  const StudentContactsButton(this.model, this.student, {super.key});
  final JournalViewModel model;
  final int student;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.contact_phone_outlined),
    label: Text(context.strings.parentContacts),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _StudentContactsPage(model, student),
      ),
    ),
  );
}

String _roleLabel(BuildContext context, ContactRole role) => switch (role) {
  ContactRole.mother => context.strings.contactMother,
  ContactRole.father => context.strings.contactFather,
  ContactRole.guardian => context.strings.contactGuardian,
};

class _StudentContactsPage extends StatefulWidget {
  const _StudentContactsPage(this.model, this.student);
  final JournalViewModel model;
  final int student;

  @override
  State<_StudentContactsPage> createState() => _StudentContactsPageState();
}

class _StudentContactsPageState extends State<_StudentContactsPage> {
  late var _contacts = widget.model.contacts.read(widget.student);
  bool _busy = false;

  Future<void> _change(Future<void> Function(StudentContacts) run) async {
    setState(() => _busy = true);
    final ok = await widget.model.updateContacts(run);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _contacts = widget.model.contacts.read(widget.student);
    });
    if (!ok) showSaveError(context);
  }

  Future<void> _edit(int slot, [StudentContact? current]) async {
    final result = await showDialog<StudentContact>(
      context: context,
      builder: (_) => _ContactEditor(slot, current),
    );
    if (result != null && mounted) {
      await _change((db) => db.save(widget.student, result));
    }
  }

  Future<void> _open(String action, String phone) async {
    try {
      final done = await const MethodChannel(
        'teacher_journal/contacts',
      ).invokeMethod<bool>(action, phone);
      if (done == true) return;
    } on PlatformException {
      // The external activity may not be installed.
    } on MissingPluginException {
      // External contact actions are provided by Android.
    }
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.contactAppUnavailable)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.parentContacts)),
      body: SafeArea(
        child: FutureBuilder(
          future: _contacts,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text(s.loadError));
            final contacts = snapshot.data;
            if (contacts == null)
              return const Center(child: CircularProgressIndicator());
            return PageList(
              children: [
                if (_busy) const LinearProgressIndicator(),
                for (final contact in contacts)
                  Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          title: Text(contact.name),
                          subtitle: Text(
                            '${_roleLabel(context, contact.role)} · ${contact.phone}',
                          ),
                          onTap: _busy
                              ? null
                              : () => _edit(contact.slot, contact),
                          trailing: IconButton(
                            tooltip: s.deleteForever,
                            icon: const Icon(LucideIcons.trash2),
                            onPressed: _busy
                                ? null
                                : () async {
                                    if (await confirmAction(
                                          context,
                                          '${s.deleteForever} · ${contact.name}',
                                        ) &&
                                        context.mounted) {
                                      await _change(
                                        (db) => db.remove(
                                          widget.student,
                                          contact.slot,
                                        ),
                                      );
                                    }
                                  },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                          child: Wrap(
                            spacing: 6,
                            children: [
                              TextButton.icon(
                                onPressed: () => _open('call', contact.phone),
                                icon: const Icon(Icons.call_outlined),
                                label: Text(s.contactCall),
                              ),
                              TextButton(
                                onPressed: () => _open('sms', contact.phone),
                                child: const Text('SMS'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _open('telegram', contact.phone),
                                child: const Text('Telegram'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _open('whatsapp', contact.phone),
                                child: const Text('WhatsApp'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (contacts.length < 3)
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _edit(
                            [1, 2, 3].firstWhere(
                              (slot) => !contacts.any(
                                (existing) => existing.slot == slot,
                              ),
                            ),
                          ),
                    icon: const Icon(LucideIcons.plus),
                    label: Text(s.contactAdd),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ContactEditor extends StatefulWidget {
  const _ContactEditor(this.slot, this.contact);
  final int slot;
  final StudentContact? contact;

  @override
  State<_ContactEditor> createState() => _ContactEditorState();
}

class _ContactEditorState extends State<_ContactEditor> {
  late String _name = widget.contact?.name ?? '';
  late String _phone = widget.contact?.phone ?? '';
  late ContactRole _role = widget.contact?.role ?? ContactRole.mother;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final normalized = StudentContact.normalizePhone(_phone);
    return AlertDialog(
      title: Text(s.parentContacts),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: _name,
            maxLength: 100,
            decoration: InputDecoration(labelText: s.contactName),
            onChanged: (value) => setState(() => _name = value),
          ),
          DropdownButtonFormField<ContactRole>(
            initialValue: _role,
            isExpanded: true,
            decoration: InputDecoration(labelText: s.contactRole),
            items: [
              for (final role in ContactRole.values)
                DropdownMenuItem(
                  value: role,
                  child: Text(_roleLabel(context, role)),
                ),
            ],
            onChanged: (value) => setState(() => _role = value!),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: s.contactPhone,
              errorText: _phone.isNotEmpty && normalized == null
                  ? s.contactPhoneInvalid
                  : null,
            ),
            onChanged: (value) => setState(() => _phone = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: normalized == null || _name.trim().isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  StudentContact(widget.slot, _name, _role, normalized),
                ),
          child: Text(s.save),
        ),
      ],
    );
  }
}
