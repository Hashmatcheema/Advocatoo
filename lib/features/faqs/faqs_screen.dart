import 'package:flutter/material.dart';

/// FAQs: exclusive accordion — opening one question closes the others so the
/// reader is never scanning two answers at once.
class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  static const List<({String q, String a})> faqs = [
    (
      q: 'How do I add a new case?',
      a: 'Tap the + button on the Home screen (bottom right). Fill in the case details. Only the case title is required. Tap Save when done.',
    ),
    (
      q: 'Can I have more than one hearing per case per day?',
      a: 'No. Advocato allows only one hearing per case per calendar day. If you need to record multiple events on the same day, you can add them in the hearing notes.',
    ),
    (
      q: 'Where are my documents stored?',
      a: 'Documents (photos) are stored on your device in app storage. Each case can have multiple folders. You can export a folder as PDF from the folder menu.',
    ),
    (
      q: 'How do daily reminders work?',
      a: 'If notifications are enabled in Settings, you will receive a daily reminder at 07:00 (Mon–Sat) with a summary of hearings in the next 7 days. You can turn this off in Settings.',
    ),
    (
      q: 'Is my data backed up?',
      a: 'In v1.0, all data is stored only on your device. Data backup and restore are planned for a future update.',
    ),
    (
      q: 'How do I change the court for a case?',
      a: 'Open the case, tap Edit (or the edit icon), and select a different court from the Court dropdown. You can add new courts from the Courts Manager in the Menu.',
    ),
  ];

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  late final List<ExpansibleController> _controllers = List.generate(
    FaqsScreen.faqs.length,
    (_) => ExpansibleController(),
  );

  void _onExpansionChanged(int index, bool expanded) {
    if (!expanded) return;
    for (var i = 0; i < _controllers.length; i++) {
      if (i != index && _controllers[i].isExpanded) {
        _controllers[i].collapse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('FAQs')),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: FaqsScreen.faqs.length,
        itemBuilder: (context, index) {
          final faq = FaqsScreen.faqs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              controller: _controllers[index],
              onExpansionChanged: (open) => _onExpansionChanged(index, open),
              shape: const Border(),
              collapsedShape: const Border(),
              leading: Icon(
                Icons.help_outline_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                faq.q,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    faq.a,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
