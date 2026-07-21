import 'package:flutter/material.dart';

import '../../utils/constants.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class SlidableCaseCard extends StatelessWidget {
  const SlidableCaseCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.onEdit,
    required this.onDelete,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Slidable(
      key: ValueKey(title),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            icon: Icons.edit,
            label: 'Edit',
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            borderRadius: BorderRadius.circular(AdvocatoRadius.small),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            icon: Icons.delete,
            label: 'Delete',
            backgroundColor: colorScheme.errorContainer,
            foregroundColor: colorScheme.onErrorContainer,
            borderRadius: BorderRadius.circular(AdvocatoRadius.small),
          ),
        ],
      ),
      child: child,
    );
  }
}
