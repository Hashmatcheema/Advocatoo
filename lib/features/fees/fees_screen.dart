import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../utils/constants.dart';
import '../../widgets/feedback_overlay.dart';

/// Per-case fee ledger: the agreed fee, payments received, expenses, and the
/// outstanding balance a lawyer chronically loses track of.
class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key, required this.caseId});
  final int caseId;

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  Case? _case;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await AppDatabase.instance.getCaseById(widget.caseId);
    if (mounted) setState(() => _case = c);
  }

  final _money = NumberFormat.currency(
    locale: 'en_PK',
    symbol: 'Rs ',
    decimalDigits: 0,
  );

  Future<void> _editFee() async {
    final ctrl = TextEditingController(
      text: _case?.feeAgreed != null
          ? _case!.feeAgreed!.toStringAsFixed(0)
          : '',
    );
    final v = await showDialog<double?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agreed fee'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: 'Rs ',
            hintText: 'Total professional fee',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(ctrl.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (v == null || _case == null) return;
    await AppDatabase.instance.updateCase(
      _case!.copyWith(
        feeAgreed: Value(v),
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    await _load();
  }

  Future<void> _addEntry(String kind) async {
    final result = await showModalBottomSheet<(double, String, String?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PaymentEditor(kind: kind),
    );
    if (result == null) return;
    await AppDatabase.instance.insertPayment(
      PaymentsCompanion.insert(
        caseId: widget.caseId,
        kind: Value(kind),
        amount: result.$1,
        date: result.$2,
        note: Value(result.$3),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Fees & Payments')),
      body: StreamBuilder<List<Payment>>(
        stream: AppDatabase.instance.watchPaymentsForCase(widget.caseId),
        builder: (context, snapshot) {
          final payments = snapshot.data ?? const <Payment>[];
          final received = payments
              .where((p) => p.kind == 'fee_received')
              .fold<double>(0, (a, p) => a + p.amount);
          final expenses = payments
              .where((p) => p.kind == 'expense')
              .fold<double>(0, (a, p) => a + p.amount);
          final agreed = _case?.feeAgreed ?? 0;
          final outstanding = agreed - received;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: cs.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _summaryRow(
                        'Agreed fee',
                        agreed > 0 ? _money.format(agreed) : 'Not set',
                        cs.onPrimaryContainer,
                        onTap: _editFee,
                      ),
                      const Divider(height: 20),
                      _summaryRow(
                        'Received',
                        _money.format(received),
                        cs.onPrimaryContainer,
                      ),
                      const Divider(height: 20),
                      _summaryRow(
                        'Outstanding',
                        agreed > 0 ? _money.format(outstanding) : '—',
                        outstanding > 0 ? cs.error : cs.onPrimaryContainer,
                        bold: true,
                      ),
                      if (expenses > 0) ...[
                        const Divider(height: 20),
                        _summaryRow(
                          'Expenses (reimbursable)',
                          _money.format(expenses),
                          cs.onPrimaryContainer,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _addEntry('fee_received'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add payment'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _addEntry('expense'),
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('Add expense'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Ledger',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (payments.isEmpty)
                Card(
                  color: cs.surfaceContainerLowest,
                  child: const ListTile(
                    leading: Icon(Icons.account_balance_wallet_outlined),
                    title: Text('No payments recorded yet'),
                  ),
                )
              else
                ...payments.map((p) => _entryTile(p, cs)),
            ],
          );
        },
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value,
    Color color, {
    bool bold = false,
    VoidCallback? onTap,
  }) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: color)),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                fontSize: bold ? 18 : 15,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.edit, size: 14, color: color),
            ],
          ],
        ),
      ],
    );
    return onTap != null ? InkWell(onTap: onTap, child: row) : row;
  }

  Widget _entryTile(Payment p, ColorScheme cs) {
    final isExpense = p.kind == 'expense';
    final date = DateTime.tryParse(p.date);
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: Icon(
          isExpense ? Icons.south_west : Icons.north_east,
          color: isExpense ? cs.error : cs.primary,
        ),
        title: Text(_money.format(p.amount)),
        subtitle: Text(
          [
            isExpense ? 'Expense' : 'Payment',
            if (date != null)
              DateFormat(AppConstants.dateFormatPattern).format(date),
            if (p.note != null && p.note!.isNotEmpty) p.note!,
          ].join(' • '),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => AppDatabase.instance.deletePayment(p),
        ),
      ),
    );
  }
}

/// Returns (amount, isoDate, note).
class _PaymentEditor extends StatefulWidget {
  const _PaymentEditor({required this.kind});
  final String kind;

  @override
  State<_PaymentEditor> createState() => _PaymentEditorState();
}

class _PaymentEditorState extends State<_PaymentEditor> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = widget.kind == 'expense';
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
            isExpense ? 'Add expense' : 'Add payment',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              prefixText: 'Rs ',
              labelText: 'Amount',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date',
                border: OutlineInputBorder(),
              ),
              child: Text(
                DateFormat(AppConstants.dateFormatPattern).format(_date),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                final amt = double.tryParse(_amount.text.trim());
                if (amt == null || amt <= 0) {
                  showErrorFeedback(context, 'Enter a valid amount');
                  return;
                }
                Navigator.pop(context, (
                  amt,
                  DateFormat('yyyy-MM-dd').format(_date),
                  _note.text.trim().isEmpty ? null : _note.text.trim(),
                ));
              },
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}
