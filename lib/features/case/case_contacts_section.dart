import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../database/app_database.dart';
import '../../services/profile_service.dart';
import '../../services/whatsapp_service.dart';
import '../../widgets/feedback_overlay.dart';

/// Contacts attached to a case (client, opposing party, witness…). Each can be
/// called or sent a WhatsApp case update. Kept compact: one row per contact,
/// actions behind a trailing menu so the list never feels crowded.
class CaseContactsSection extends StatelessWidget {
  const CaseContactsSection({super.key, required this.caseId});
  final int caseId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return StreamBuilder<List<CaseContact>>(
      stream: AppDatabase.instance.watchContactsForCase(caseId),
      builder: (context, snapshot) {
        final contacts = snapshot.data ?? const <CaseContact>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Contacts',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.primary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addOrEdit(context, caseId, null),
                  icon: const Icon(Icons.person_add_alt, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (contacts.isEmpty)
              Card(
                color: cs.surfaceContainerLowest,
                child: ListTile(
                  leading: Icon(
                    Icons.contacts_outlined,
                    color: cs.onSurfaceVariant,
                  ),
                  title: const Text('No contacts yet'),
                  subtitle: const Text(
                    'Add the client and any other party to message them updates',
                  ),
                  onTap: () => _addOrEdit(context, caseId, null),
                ),
              )
            else
              ...contacts.map((c) => _ContactTile(contact: c)),
          ],
        );
      },
    );
  }

  static Future<void> _addOrEdit(
    BuildContext context,
    int caseId,
    CaseContact? existing,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ContactEditor(caseId: caseId, contact: existing),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact});
  final CaseContact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.secondaryContainer,
          child: Text(
            contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
            style: TextStyle(color: cs.onSecondaryContainer),
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (contact.isPrimary) ...[
              const SizedBox(width: 6),
              Icon(Icons.star, size: 14, color: cs.tertiary),
            ],
          ],
        ),
        subtitle: Text('${contact.role} • ${contact.phone}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
              tooltip: 'WhatsApp update',
              onPressed: () => _sendWhatsApp(context, contact),
            ),
            PopupMenuButton<String>(
              onSelected: (v) => _onMenu(context, v, contact),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'call', child: Text('Call')),
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onMenu(BuildContext context, String value, CaseContact c) async {
    switch (value) {
      case 'call':
        HapticFeedback.selectionClick();
        final uri = Uri(scheme: 'tel', path: c.phone);
        if (await canLaunchUrl(uri)) await launchUrl(uri);
      case 'edit':
        CaseContactsSection._addOrEdit(context, c.caseId, c);
      case 'delete':
        await AppDatabase.instance.deleteCaseContact(c);
    }
  }

  Future<void> _sendWhatsApp(BuildContext context, CaseContact c) async {
    HapticFeedback.selectionClick();
    final choice = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Send case update to ${c.name}',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('English'),
              onTap: () => Navigator.pop(ctx, false),
            ),
            ListTile(
              leading: const Icon(Icons.translate),
              title: const Text('اردو (Urdu)'),
              onTap: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    final profile = await ProfileService.instance.getProfile();
    final message = await WhatsAppService.buildUpdateMessage(
      c.caseId,
      urdu: choice,
      senderName: profile.name,
    );
    final ok = await WhatsAppService.instance.send(c.phone, message);
    if (!context.mounted) return;
    if (!ok) {
      showErrorFeedback(context, 'Could not open WhatsApp for this number.');
    }
  }
}

class _ContactEditor extends StatefulWidget {
  const _ContactEditor({required this.caseId, this.contact});
  final int caseId;
  final CaseContact? contact;

  @override
  State<_ContactEditor> createState() => _ContactEditorState();
}

class _ContactEditorState extends State<_ContactEditor> {
  static const _roles = [
    'Client',
    'Petitioner',
    'Respondent',
    'Witness',
    'Other',
  ];
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late String _role;
  late bool _primary;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.contact?.name ?? '');
    _phone = TextEditingController(text: widget.contact?.phone ?? '');
    _role = widget.contact?.role ?? 'Client';
    _primary = widget.contact?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      showErrorFeedback(context, 'Name and phone are required');
      return;
    }
    final db = AppDatabase.instance;
    if (widget.contact != null) {
      await db.updateCaseContact(
        widget.contact!.copyWith(
          name: name,
          phone: phone,
          role: _role,
          isPrimary: _primary,
        ),
      );
    } else {
      await db.insertCaseContact(
        CaseContactsCompanion.insert(
          caseId: widget.caseId,
          name: name,
          phone: phone,
          role: Value(_role),
          isPrimary: Value(_primary),
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.contact != null ? 'Edit contact' : 'Add contact',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone (e.g. 0300 1234567)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(
              labelText: 'Role',
              border: OutlineInputBorder(),
            ),
            items: _roles
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: (v) => setState(() => _role = v ?? 'Client'),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _primary,
            onChanged: (v) => setState(() => _primary = v ?? false),
            title: const Text('Primary contact'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _save, child: const Text('Save')),
          ),
        ],
      ),
    );
  }
}
